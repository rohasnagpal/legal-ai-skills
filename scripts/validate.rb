#!/usr/bin/env ruby
# Validates the repo's structure: SKILL.md frontmatter, plugin manifests,
# marketplace catalogs, and README links. Run locally with
# `ruby scripts/validate.rb` before pushing, or let CI run it on every
# push and pull request (see .github/workflows/validate.yml).
#
# The repository ships one installable Legal AI Skills plugin. Jurisdiction modules live
# inside that plugin so users get the complete legal team in one installation.
require 'yaml'
require 'json'
require 'set'
require_relative 'skill_registry'

Dir.chdir(File.expand_path('..', __dir__))

errors = []
warnings = []

NAME_RE = /\A[a-z0-9]+(-[a-z0-9]+)*\z/
CORE_PLUGIN = 'legal-ai-skills'
EXPECTED_PLUGINS = [CORE_PLUGIN].freeze

# ---- 0. Expected plugin directories ----
plugin_dirs = Dir.glob('plugins/*/').map { |d| d.chomp('/').split('/').last }.sort
if plugin_dirs != EXPECTED_PLUGINS
  unexpected = plugin_dirs - EXPECTED_PLUGINS
  missing = EXPECTED_PLUGINS - plugin_dirs
  errors << "plugins/: unexpected plugin director#{unexpected.length == 1 ? 'y' : 'ies'}: #{unexpected.join(', ')}" unless unexpected.empty?
  errors << "plugins/: missing plugin director#{missing.length == 1 ? 'y' : 'ies'}: #{missing.join(', ')}" unless missing.empty?
end

# Progressive discovery must cover the complete source catalogue without drift.
require_relative 'discovery_catalogue'
DiscoveryCatalogue.files.each do |path, expected|
  errors << "#{path}: discovery catalogue missing or stale; run registry builder" unless File.file?(path) && File.read(path) == expected
end
source_skills = Dir.glob('plugins/legal-ai-skills/skills/*/SKILL.md')
source_skills.each do |path|
  data = YAML.safe_load(File.read(path).split(/^---\s*$/m)[1])
  errors << "#{path}: source skills must load on demand" unless data['disable-model-invocation'] == true
end
router_files = Dir.glob('plugins/legal-ai-skills/discovery/*/SKILL.md')
errors << 'discovery: expected one compact router' unless router_files.length == 1
errors << 'discovery: router metadata exceeds budget' if router_files.sum { |p| File.read(p).split(/^---\s*$/m)[1].bytesize } > 1500

# ---- 1. SKILL.md frontmatter ----
skill_files = Dir.glob('plugins/*/skills/*/SKILL.md').sort
skill_names = []
skill_files.each do |f|
  folder = File.basename(File.dirname(f))
  content = File.read(f, encoding: 'UTF-8')
  parts = content.split(/^---\s*$/m)
  if parts.length < 3
    errors << "#{f}: malformed frontmatter delimiters"
    next
  end

  begin
    data = YAML.safe_load(parts[1])
  rescue => e
    errors << "#{f}: YAML parse error in frontmatter -- #{e.message}"
    next
  end

  unless data.is_a?(Hash)
    errors << "#{f}: frontmatter did not parse to a mapping"
    next
  end

  name = data['name']
  desc = data['description']
  unexpected_keys = data.keys - %w[name description disable-model-invocation]
  errors << "#{f}: unexpected frontmatter keys: #{unexpected_keys.join(', ')}" unless unexpected_keys.empty?

  errors << "#{f}: missing name field" if name.nil?
  if name
    errors << "#{f}: name '#{name}' does not match folder '#{folder}'" if name != folder
    errors << "#{f}: name '#{name}' is not kebab-case" unless NAME_RE.match?(name)
    errors << "#{f}: name too long (#{name.length}, max 64)" if name.length > 64
    skill_names << [name, f]
  end

  errors << "#{f}: missing description field" if desc.nil?
  if desc
    errors << "#{f}: description too long (#{desc.length}, max 1024)" if desc.length > 1024
    errors << "#{f}: description must not contain angle brackets" if desc.include?('<') || desc.include?('>')
    warnings << "#{f}: description suspiciously short (#{desc.length} chars)" if desc.length < 100
  end

  body = parts[2..].join('---')
  errors << "#{f}: contains an unresolved [TODO placeholder" if body.include?('[TODO')
  errors << "#{f}: empty body after frontmatter" if body.strip.empty?

  body.scan(/\[[^\]]+\]\(([^)]+)\)/).flatten.each do |link|
    next if link.match?(%r{\A(?:https?://|mailto:|#)})

    target = File.expand_path(link.sub(/#.*\z/, ''), File.dirname(f))
    errors << "#{f}: broken relative link to #{link}" unless File.exist?(target)
  end
end

known_skill_names = skill_names.map(&:first).to_set
known_skill_ids = skill_names.map do |name, path|
  plugin = path.split('/')[1]
  "#{plugin}:#{name}"
end.to_set
skill_reference_suffixes = %w[
  advisor analyst assessor builder calculator checker collector comparator documenter
  drafter estimator explainer extractor flagger interpreter mapper monitor organizer
  planner preparer quantifier reviewer summariser synthesiser tracer validator
]
skill_reference_re = /\b[a-z0-9]+(?:-[a-z0-9]+)+-(?:#{skill_reference_suffixes.join('|')})\b/
skills_by_plugin = skill_names.each_with_object(Hash.new { |hash, key| hash[key] = Set.new }) do |(name, path), index|
  index[path.split('/')[1]] << name
end
skill_files.each do |f|
  content = File.read(f, encoding: 'UTF-8')
  current_plugin = f.split('/')[1]
  content.scan(skill_reference_re).uniq.each do |reference|
    unless known_skill_names.include?(reference)
      errors << "#{f}: references unknown skill '#{reference}'"
      next
    end
    next if skills_by_plugin[current_plugin].include?(reference)

    owning_plugins = skills_by_plugin.select { |_plugin, names| names.include?(reference) }.keys
    namespaced = owning_plugins.any? { |plugin| content.include?("#{plugin}:#{reference}") }
    errors << "#{f}: cross-plugin skill '#{reference}' must use an explicit plugin namespace" unless namespaced
  end
end

# India-only skills must fail closed when the governing jurisdiction is foreign
# or unclear. The internal jurisdiction map is the scope declaration; the
# corresponding in-skill gate is the enforceable behavior.
india_map_path = "plugins/#{CORE_PLUGIN}/jurisdictions/india/skill-map.yaml"
india_module_readme_path = "plugins/#{CORE_PLUGIN}/jurisdictions/india/README.md"
india_map = nil
mapped_india_skills = []
begin
  india_map = YAML.safe_load(File.read(india_map_path, encoding: 'UTF-8'))
  mapped_india_skills = india_map.fetch('skills').values.flatten
  errors << "#{india_map_path}: jurisdiction must be india" unless india_map['jurisdiction'] == 'india'
  errors << "#{india_map_path}: agent must be india-counsel" unless india_map['agent'] == 'india-counsel'
  errors << "#{india_map_path}: skill_count does not match mapped skills" unless india_map['skill_count'] == mapped_india_skills.length
  errors << "#{india_map_path}: duplicate skill entries" unless mapped_india_skills.uniq.length == mapped_india_skills.length
rescue => e
  errors << "#{india_map_path}: invalid jurisdiction skill map -- #{e.message}"
end
india_skill_names = mapped_india_skills.to_set
india_guard_heading = '## Jurisdiction gate'
india_guard_text = 'If the matter is governed by another jurisdiction, or the governing jurisdiction is unclear, do not apply Indian rules.'
india_skill_names.each do |name|
  skill_path = "plugins/#{CORE_PLUGIN}/skills/#{name}/SKILL.md"
  unless File.file?(skill_path)
    errors << "#{india_map_path}: India-specific skill '#{name}' does not exist"
    next
  end
  content = File.read(skill_path, encoding: 'UTF-8')
  errors << "#{skill_path}: India-specific skill is missing '#{india_guard_heading}'" unless content.include?(india_guard_heading)
  errors << "#{skill_path}: India-specific skill is missing the non-India stop rule" unless content.include?(india_guard_text)
  counsel_link = '[India Counsel instructions](../../agents/india-counsel.md)'
  errors << "#{skill_path}: does not load India Counsel" unless content.include?(counsel_link)
end

hybrid_india_references = %w[
  arbitration-interim-relief-drafter
  deficiency-analyst
  india-counsel
  product-liability-analyst
]
skill_files.each do |f|
  content = File.read(f, encoding: 'UTF-8')
  parts = content.split(/^---\s*$/m)
  metadata = YAML.safe_load(parts[1]) rescue nil
  next unless metadata.is_a?(Hash)
  name = metadata['name']
  description = metadata['description'].to_s
  explicitly_india_scoped = description.match?(/\b(?:Indian|India-specific)\b/i)
  next unless explicitly_india_scoped
  next if india_skill_names.include?(name) || hybrid_india_references.include?(name)

  errors << "#{f}: description is India-specific but the India jurisdiction map does not include it"
end

# India Counsel owns every India-only skill through one machine-readable map,
# and the internal India catalogue must expose every mapped capability.
if File.file?(india_module_readme_path)
  india_module_readme = File.read(india_module_readme_path, encoding: 'UTF-8')
  mapped_india_skills.each do |name|
    link = "../../skills/#{name}/SKILL.md"
    errors << "#{india_module_readme_path}: missing mapped skill link #{link}" unless india_module_readme.include?("(#{link})")
  end
end

# Every jurisdiction module must have one counsel agent, one callable gateway,
# a source guide, operating rules, integrations and a valid ownership map.
Dir.glob("plugins/#{CORE_PLUGIN}/jurisdictions/*/skill-map.yaml").sort.each do |map_path|
  jurisdiction = File.basename(File.dirname(map_path))
  begin
    jurisdiction_map = YAML.safe_load(File.read(map_path, encoding: 'UTF-8'))
    mapped_skills = jurisdiction_map.fetch('skills').values.flatten
    expected_agent = "#{jurisdiction}-counsel"
    errors << "#{map_path}: jurisdiction must be #{jurisdiction}" unless jurisdiction_map['jurisdiction'] == jurisdiction
    errors << "#{map_path}: agent must be #{expected_agent}" unless jurisdiction_map['agent'] == expected_agent
    errors << "#{map_path}: skill_count does not match mapped skills" unless jurisdiction_map['skill_count'] == mapped_skills.length
    errors << "#{map_path}: duplicate skill entries" unless mapped_skills.uniq.length == mapped_skills.length
    errors << "#{map_path}: missing counsel agent" unless File.file?("plugins/#{CORE_PLUGIN}/agents/#{expected_agent}.md")
    counsel_skill_path = "plugins/#{CORE_PLUGIN}/skills/#{expected_agent}/SKILL.md"
    errors << "#{map_path}: missing counsel skill" unless File.file?(counsel_skill_path)
    %w[README.md operating-rules.md authoritative-sources.md integrations.md].each do |required|
      path = File.join(File.dirname(map_path), required)
      errors << "#{map_path}: missing jurisdiction resource #{required}" unless File.file?(path)
    end

    local_rule_names = { 'india' => 'Indian', 'us' => 'US', 'uk' => 'UK', 'singapore' => 'Singapore', 'australia' => 'Australian', 'canada' => 'Canadian', 'uae' => 'UAE', 'new-zealand' => 'New Zealand', 'south-africa' => 'South African', 'ireland' => 'Irish', 'russia' => 'Russian', 'china' => 'Chinese', 'brazil' => 'Brazilian', 'argentina' => 'Argentine', 'kazakhstan' => 'Kazakhstani' }
    local_rule_name = local_rule_names[jurisdiction]
    if local_rule_name
      stop_rule = "If the matter is governed by another jurisdiction, or the governing jurisdiction is unclear, do not apply #{local_rule_name} rules."
      counsel_link = "[#{ { 'india' => 'India', 'us' => 'US', 'uk' => 'UK', 'singapore' => 'Singapore', 'australia' => 'Australia', 'canada' => 'Canada', 'uae' => 'UAE', 'new-zealand' => 'New Zealand', 'south-africa' => 'South Africa', 'ireland' => 'Ireland', 'russia' => 'Russia', 'china' => 'China', 'brazil' => 'Brazil', 'argentina' => 'Argentina', 'kazakhstan' => 'Kazakhstan' }.fetch(jurisdiction) } Counsel instructions](../../agents/#{expected_agent}.md)"
      if File.file?(counsel_skill_path)
        counsel_content = File.read(counsel_skill_path, encoding: 'UTF-8')
        errors << "#{counsel_skill_path}: missing jurisdiction gate" unless counsel_content.include?('## Jurisdiction gate')
        errors << "#{counsel_skill_path}: missing non-local stop rule" unless counsel_content.include?(stop_rule)
      end
    end

    mapped_skills.each do |name|
      path = "plugins/#{CORE_PLUGIN}/skills/#{name}/SKILL.md"
      unless File.file?(path)
        errors << "#{map_path}: mapped skill '#{name}' does not exist"
        next
      end
      next unless local_rule_name

      content = File.read(path, encoding: 'UTF-8')
      errors << "#{path}: missing jurisdiction gate" unless content.include?('## Jurisdiction gate')
      errors << "#{path}: missing non-local stop rule" unless content.include?(stop_rule)
      errors << "#{path}: does not load #{expected_agent}" unless content.include?(counsel_link)
    end
  rescue => e
    errors << "#{map_path}: invalid jurisdiction skill map -- #{e.message}"
  end
end

# Flag near-identical descriptions for manual review -- not a hard failure,
# since two skills can legitimately share most of their wording while
# differing in the one clause that actually distinguishes them.
def description_tokens(desc)
  desc.to_s.downcase.scan(/[a-z0-9]+/).to_set
end

descriptions = skill_files.map do |f|
  content = File.read(f, encoding: 'UTF-8')
  parts = content.split(/^---\s*$/m)
  next if parts.length < 3

  data = YAML.safe_load(parts[1]) rescue nil
  next unless data.is_a?(Hash) && data['description']

  [f, data['description'], description_tokens(data['description'])]
end.compact

descriptions.combination(2).each do |(file_a, desc_a, tokens_a), (file_b, desc_b, tokens_b)|
  next if tokens_a.empty? || tokens_b.empty?

  overlap = (tokens_a & tokens_b).size.to_f / (tokens_a | tokens_b).size
  next if overlap < 0.6

  warnings << "#{file_a} and #{file_b}: descriptions are #{(overlap * 100).round}% similar by word overlap -- review for routing ambiguity"
end

# ---- 2. .codex-plugin/plugin.json ----
Dir.glob('plugins/*/.codex-plugin/plugin.json').sort.each do |f|
  begin
    data = JSON.parse(File.read(f, encoding: 'UTF-8'))
  rescue => e
    errors << "#{f}: invalid JSON -- #{e.message}"
    next
  end

  plugin_root = File.expand_path('../..', f)
  folder_name = File.basename(plugin_root)
  name = data['name']
  version = data['version']
  iface = data['interface']

  errors << "#{f}: name '#{name}' does not match folder '#{folder_name}'" unless name == folder_name
  errors << "#{f}: version '#{version}' is not strict semver" unless version.to_s.match?(/\A\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?\z/)

  skills_path = data['skills']
  if skills_path.to_s.empty? || !skills_path.start_with?('./')
    errors << "#{f}: skills must be a relative path beginning with ./"
  else
    resolved_skills_path = File.expand_path(skills_path, plugin_root)
    errors << "#{f}: skills path does not resolve to a directory" unless Dir.exist?(resolved_skills_path)
  end

  mcp_path = data['mcpServers']
  if mcp_path.is_a?(String)
    unless mcp_path.start_with?('./')
      errors << "#{f}: mcpServers must be a relative path beginning with ./"
    else
      resolved_mcp_path = File.expand_path(mcp_path, plugin_root)
      if !File.file?(resolved_mcp_path)
        errors << "#{f}: mcpServers path does not resolve to a file"
      else
        begin
          mcp_data = JSON.parse(File.read(resolved_mcp_path, encoding: 'UTF-8'))
          servers = mcp_data['mcpServers']
          unless servers.is_a?(Hash) && !servers.empty?
            errors << "#{resolved_mcp_path}: mcpServers must be a non-empty object"
          else
            servers.each do |server_name, server|
              unless server.is_a?(Hash)
                errors << "#{resolved_mcp_path}: server '#{server_name}' must be an object"
                next
              end
              command = server['command']
              if command.to_s.start_with?('./')
                command_path = File.expand_path(command, plugin_root)
                errors << "#{resolved_mcp_path}: server '#{server_name}' command does not exist" unless File.file?(command_path)
                errors << "#{resolved_mcp_path}: server '#{server_name}' command is not executable" if File.file?(command_path) && !File.executable?(command_path)
              elsif command.to_s.empty? && server['url'].to_s.empty?
                errors << "#{resolved_mcp_path}: server '#{server_name}' needs a command or URL"
              end
            end
          end
        rescue => e
          errors << "#{resolved_mcp_path}: invalid MCP JSON -- #{e.message}"
        end
      end
    end
  elsif mcp_path.is_a?(Hash)
    if mcp_path.empty?
      errors << "#{f}: mcpServers must not be empty"
    else
      mcp_path.each do |server_name, server|
        unless server.is_a?(Hash)
          errors << "#{f}: MCP server '#{server_name}' must be an object"
          next
        end
        command = server['command']
        if command.to_s.start_with?('./')
          command_path = File.expand_path(command, plugin_root)
          errors << "#{f}: MCP server '#{server_name}' command does not exist" unless File.file?(command_path)
          errors << "#{f}: MCP server '#{server_name}' command is not executable" if File.file?(command_path) && !File.executable?(command_path)
        elsif command.to_s.empty? && server['url'].to_s.empty?
          errors << "#{f}: MCP server '#{server_name}' needs a command or URL"
        end
      end
    end
  elsif !mcp_path.nil?
    errors << "#{f}: mcpServers must be a path or object"
  end

  unless iface.is_a?(Hash)
    errors << "#{f}: missing interface object"
    next
  end

  {
    'displayName' => 30,
    'shortDescription' => 30,
    'longDescription' => 4000,
    'developerName' => 80
  }.each do |key, limit|
    value = iface[key]
    errors << "#{f}: interface.#{key} is required" if value.to_s.strip.empty?
    errors << "#{f}: interface.#{key} too long (#{value.length}, max #{limit})" if value.is_a?(String) && value.length > limit
  end

  prompts = iface['defaultPrompt']
  unless prompts.is_a?(Array) && !prompts.empty?
    errors << "#{f}: interface.defaultPrompt must be a non-empty array"
  else
    errors << "#{f}: interface.defaultPrompt has #{prompts.length} entries (max 3)" if prompts.length > 3
    prompts.each_with_index do |prompt, index|
      errors << "#{f}: interface.defaultPrompt[#{index}] must be a string" unless prompt.is_a?(String)
      errors << "#{f}: interface.defaultPrompt[#{index}] too long (#{prompt.length}, max 128)" if prompt.is_a?(String) && prompt.length > 128
    end
  end

  %w[composerIcon logo].each do |key|
    relative_path = iface[key]
    if relative_path.to_s.empty?
      errors << "#{f}: interface.#{key} is required"
      next
    end

    unless relative_path.start_with?('./')
      errors << "#{f}: interface.#{key} must begin with ./"
      next
    end

    asset_path = File.expand_path(relative_path, plugin_root)
    unless asset_path.start_with?("#{plugin_root}#{File::SEPARATOR}") && File.file?(asset_path)
      errors << "#{f}: interface.#{key} does not reference a file inside the plugin"
      next
    end

    extension = File.extname(asset_path).downcase
    errors << "#{f}: interface.#{key} uses unsupported image type '#{extension}'" unless %w[.png .jpg .jpeg .webp .svg].include?(extension)
    errors << "#{f}: interface.#{key} exceeds 5 MiB" if File.size(asset_path) > 5 * 1024 * 1024

    next unless extension == '.svg'

    svg = File.read(asset_path, encoding: 'UTF-8')
    unless svg.match?(/<svg\b/i)
      errors << "#{f}: interface.#{key} is not a valid SVG document"
      next
    end

    width = svg[/<svg\b[^>]*\bwidth=["']([0-9.]+)["']/i, 1]&.to_f
    height = svg[/<svg\b[^>]*\bheight=["']([0-9.]+)["']/i, 1]&.to_f
    view_box = svg[/<svg\b[^>]*\bviewBox=["']([^"']+)["']/i, 1]&.split&.map(&:to_f)
    if width && height
      errors << "#{f}: interface.#{key} must be square" unless width == height
      errors << "#{f}: interface.#{key} must be at least 48x48" if width < 48 || height < 48
    elsif view_box&.length == 4
      errors << "#{f}: interface.#{key} viewBox must be square" unless view_box[2] == view_box[3]
      errors << "#{f}: interface.#{key} viewBox must be at least 48x48" if view_box[2] < 48 || view_box[3] < 48
    else
      errors << "#{f}: interface.#{key} needs numeric width/height or a viewBox"
    end
  end
end

# ---- 3. agents/openai.yaml, where present ----
Dir.glob('plugins/*/skills/*/agents/openai.yaml').sort.each do |f|
  data = YAML.safe_load(File.read(f, encoding: 'UTF-8'))
  iface = data['interface']
  unless iface && iface['display_name'] && iface['short_description'] && iface['default_prompt']
    errors << "#{f}: missing a required interface key (display_name, short_description, default_prompt)"
    next
  end
  skill_name = File.basename(File.dirname(File.dirname(f)))
  plugin_name = f.split('/')[1]
  prompt = iface['default_prompt'].to_s
  expected_invocation = /\$(?:[a-z0-9-]+:)?#{Regexp.escape(skill_name)}\b/
  errors << "#{f}: default_prompt must invoke $#{skill_name}" unless prompt.match?(expected_invocation)
rescue => e
  errors << "#{f}: YAML parse error -- #{e.message}"
end

# ---- 3a. Claude Code MCP manifest ----
claude_mcp_path = 'plugins/legal-ai-skills/.mcp.json'
begin
  claude_mcp = JSON.parse(File.read(claude_mcp_path, encoding: 'UTF-8'))
  claude_servers = claude_mcp['mcpServers']
  if !claude_servers.is_a?(Hash) || claude_servers.empty?
    errors << "#{claude_mcp_path}: mcpServers must be a non-empty object"
  else
    claude_servers.each do |server_name, server|
      unless server.is_a?(Hash)
        errors << "#{claude_mcp_path}: server '#{server_name}' must be an object"
        next
      end
      unsupported = server.keys & %w[cwd env_vars startup_timeout_sec tool_timeout_sec]
      errors << "#{claude_mcp_path}: server '#{server_name}' uses Codex-only keys: #{unsupported.join(', ')}" unless unsupported.empty?
      if server['url']
        errors << "#{claude_mcp_path}: remote server '#{server_name}' must use type 'http'" unless server['type'] == 'http'
        errors << "#{claude_mcp_path}: remote server '#{server_name}' must use an HTTPS URL" unless server['url'].to_s.start_with?('https://')
      else
        errors << "#{claude_mcp_path}: server '#{server_name}' must use command 'node' for cross-platform startup" unless server['command'] == 'node'
        args = server['args']
        script_arg = args.is_a?(Array) && args.find { |arg| arg.is_a?(String) && arg.start_with?('${CLAUDE_PLUGIN_ROOT}/') }
        if script_arg.nil?
          errors << "#{claude_mcp_path}: server '#{server_name}' needs a ${CLAUDE_PLUGIN_ROOT}/... script argument"
        else
          resolved_script = script_arg.sub('${CLAUDE_PLUGIN_ROOT}', File.expand_path('plugins/legal-ai-skills'))
          errors << "#{claude_mcp_path}: server '#{server_name}' script does not exist" unless File.file?(resolved_script)
        end
      end
    end
  end
rescue => e
  errors << "#{claude_mcp_path}: invalid MCP JSON -- #{e.message}"
end

# ---- 4. Routing and behaviour fixtures, where present ----
def known_skill_reference?(reference, current_plugin, known_skill_ids)
  return false if reference.to_s.empty?

  skill_id = reference.include?(':') ? reference : "#{current_plugin}:#{reference}"
  known_skill_ids.include?(skill_id)
end

Dir.glob('plugins/*/tests/*.{yaml,yml}').sort.each do |f|
  begin
    data = YAML.safe_load(File.read(f, encoding: 'UTF-8'))
  rescue => e
    errors << "#{f}: YAML parse error -- #{e.message}"
    next
  end

  cases = data.is_a?(Hash) ? data['cases'] : nil
  unless cases.is_a?(Array) && !cases.empty?
    errors << "#{f}: cases must be a non-empty array"
    next
  end

  ids = []
  cases.each_with_index do |test_case, index|
    unless test_case.is_a?(Hash)
      errors << "#{f}: case #{index + 1} must be a mapping"
      next
    end

    %w[id prompt expected_behavior].each do |key|
      errors << "#{f}: case #{index + 1} missing #{key}" if test_case[key].to_s.strip.empty?
    end
    ids << test_case['id'] if test_case['id']
  end
  ids.group_by { |id| id }.each { |id, occ| errors << "#{f}: duplicate case id '#{id}'" if occ.length > 1 }

  if File.basename(f) == 'delegation-evaluations.yaml'
    errors << "#{f}: version must be 1" unless data['version'] == 1
    errors << "#{f}: plugin must be legal-ai-skills" unless data['plugin'] == CORE_PLUGIN
    errors << "#{f}: must cover native and sequential modes" unless cases.map { |c| c['mode'] }.uniq.sort == %w[native sequential]
    cases.each do |test_case|
      criteria = test_case['criteria']
      unless criteria.is_a?(Array) && !criteria.empty? && criteria.all? { |c| c.is_a?(Hash) && !c['id'].to_s.strip.empty? && !c['description'].to_s.strip.empty? && c['critical'] == true }
        errors << "#{f}: #{test_case['id']} needs nonempty, required observable criteria"
        next
      end
      errors << "#{f}: #{test_case['id']} has duplicate criterion IDs" unless criteria.map { |c| c['id'] }.uniq.length == criteria.length
    end
  end

  current_plugin = f.split('/')[1]

  if File.basename(f).end_with?('-behavioral-evals.yaml')
    errors << "#{f}: version must be 1" unless data['version'] == 1
    errors << "#{f}: plugin '#{data['plugin']}' must be '#{current_plugin}'" unless data['plugin'] == current_plugin
    errors << "#{f}: risk_tier must be high" unless data['risk_tier'] == 'high'

    positive_count = 0
    negative_count = 0

    cases.each_with_index do |test_case, index|
      next unless test_case.is_a?(Hash)

      errors << "#{f}: case #{index + 1} must declare expected_skill (use null for a negative case)" unless test_case.key?('expected_skill')
      expected_skill = test_case['expected_skill']
      if expected_skill.nil?
        negative_count += 1
      else
        positive_count += 1
        errors << "#{f}: case #{test_case['id']} references unknown skill '#{expected_skill}'" unless known_skill_reference?(expected_skill, current_plugin, known_skill_ids)
      end

      %w[must_include must_not_include].each do |key|
        value = test_case[key]
        errors << "#{f}: case #{test_case['id']} #{key} must be a non-empty string array" unless value.is_a?(Array) && !value.empty? && value.all? { |item| item.is_a?(String) && !item.strip.empty? }
      end
    end

    errors << "#{f}: needs at least 5 positive cases" if positive_count < 5
    errors << "#{f}: needs at least 1 negative case" if negative_count < 1
  elsif File.basename(f) == 'contracts-routing-behavior.yaml'
    covered_skills = cases.map { |test_case| test_case['expected_skill'] }.compact.uniq
    covered_skills.each do |skill|
      errors << "#{f}: case references unknown skill '#{skill}'" unless known_skill_reference?(skill, current_plugin, known_skill_ids)
    end
    positive_count = cases.count { |test_case| !test_case['expected_skill'].nil? }
    negative_count = cases.count { |test_case| test_case.key?('expected_skill') && test_case['expected_skill'].nil? }
    errors << "#{f}: needs at least 5 positive cases" if positive_count < 5
    errors << "#{f}: needs at least 3 negative cases" if negative_count < 3
  elsif File.basename(f) == 'contracts-submission-cases.yaml'
    positive_cases = cases.select { |test_case| test_case['kind'] == 'positive' }
    negative_cases = cases.select { |test_case| test_case['kind'] == 'negative' }
    errors << "#{f}: needs at least 5 positive cases" if positive_cases.length < 5
    errors << "#{f}: needs at least 3 negative cases" if negative_cases.length < 3

    positive_cases.each do |test_case|
      %w[expected_skill expected_result_shape fixture_data].each do |key|
        errors << "#{f}: positive case #{test_case['id']} missing #{key}" if test_case[key].to_s.strip.empty?
      end
      expected_skill = test_case['expected_skill']
      errors << "#{f}: positive case #{test_case['id']} references unknown skill '#{expected_skill}'" if expected_skill && !known_skill_reference?(expected_skill, current_plugin, known_skill_ids)
    end
    negative_cases.each do |test_case|
      %w[reason fixture_data].each do |key|
        errors << "#{f}: negative case #{test_case['id']} missing #{key}" if test_case[key].to_s.strip.empty?
      end
    end

    invalid_kinds = cases.reject { |test_case| %w[positive negative].include?(test_case['kind']) }
    errors << "#{f}: every case needs kind positive or negative" unless invalid_kinds.empty?
  end
end

# ---- 5. Marketplace manifests ----
def load_json(path, errors)
  JSON.parse(File.read(path, encoding: 'UTF-8'))
rescue => e
  errors << "#{path}: invalid JSON -- #{e.message}"
  nil
end

claude_mp = load_json('.claude-plugin/marketplace.json', errors)
agents_mp = load_json('.agents/plugins/marketplace.json', errors)

if claude_mp && agents_mp
  claude_names = claude_mp['plugins'].map { |p| p['name'] }
  agents_names = agents_mp['plugins'].map { |p| p['name'] }

  claude_names.group_by { |n| n }.each { |n, occ| errors << ".claude-plugin/marketplace.json: duplicate plugin '#{n}'" if occ.length > 1 }
  agents_names.group_by { |n| n }.each { |n, occ| errors << ".agents/plugins/marketplace.json: duplicate plugin '#{n}'" if occ.length > 1 }

  only_claude = claude_names.uniq - agents_names.uniq
  only_agents = agents_names.uniq - claude_names.uniq
  errors << "plugins in .claude-plugin but not .agents: #{only_claude.join(', ')}" unless only_claude.empty?
  errors << "plugins in .agents but not .claude-plugin: #{only_agents.join(', ')}" unless only_agents.empty?

  # Every declared plugin must actually have committed skill files behind it --
  # this is the exact class of bug that broke the mediation release earlier.
  claude_mp['plugins'].each do |p|
    path = p['source'].to_s.sub(%r{\A\./}, '')
    count = Dir.glob(File.join(path, 'skills', '*', 'SKILL.md')).length
    errors << "plugin '#{p['name']}': source '#{path}' has zero SKILL.md files" if count.zero?
  end

  core_manifest_path = "plugins/#{CORE_PLUGIN}/.codex-plugin/plugin.json"
  core_manifest = load_json(core_manifest_path, errors)
  if core_manifest
    expected_version = core_manifest['version']
    claude_entry = claude_mp['plugins'].find { |plugin| plugin['name'] == CORE_PLUGIN }
    errors << ".claude-plugin/marketplace.json: #{CORE_PLUGIN} version must match #{expected_version}" unless claude_entry && claude_entry['version'] == expected_version

    %w[company-registry-server.mjs document-production-server.mjs legal-research-server.mjs legal-calculators-server.mjs sanctions-screening-server.mjs].each do |server_file|
      path = "plugins/#{CORE_PLUGIN}/mcp/#{server_file}"
      source = File.read(path, encoding: 'UTF-8')
      server_version = source[/const VERSION = "([^"]+)";/, 1]
      errors << "#{path}: VERSION '#{server_version}' must match plugin version '#{expected_version}'" unless server_version == expected_version
    end
  end
end

# ---- 6. Firm structure and links ----
firm_required_files = %w[
  AGENTS.md
  plugins/legal-ai-skills/skill-registry.yaml
  plugins/legal-ai-skills/skills/hello-rohas/SKILL.md
  plugins/legal-ai-skills/skills/hello-rohas/agents/openai.yaml
  plugins/legal-ai-skills/skills/matter-planner/SKILL.md
  plugins/legal-ai-skills/assets/firm/lawyer-operating-model.md
  plugins/legal-ai-skills/assets/firm/contribution-template.md
  plugins/legal-ai-skills/assets/firm/matter-record-template.yaml
  plugins/legal-ai-skills/tests/firm/delegation-and-review.md
  plugins/legal-ai-skills/tests/firm-practice-areas-behavioral-evals.yaml
  plugins/legal-ai-skills/skills/ask-vclo/SKILL.md
  plugins/legal-ai-skills/skills/ask-vclo/agents/openai.yaml
  plugins/legal-ai-skills/agents/managing-partner.md
  plugins/legal-ai-skills/agents/contracts-lawyer.md
  plugins/legal-ai-skills/agents/corporate-lawyer.md
  plugins/legal-ai-skills/agents/dispute-resolution-lawyer.md
  plugins/legal-ai-skills/agents/litigation-lawyer.md
  plugins/legal-ai-skills/agents/compliance-lawyer.md
  plugins/legal-ai-skills/agents/employment-lawyer.md
  plugins/legal-ai-skills/agents/ip-lawyer.md
  plugins/legal-ai-skills/agents/investigations-lawyer.md
  plugins/legal-ai-skills/agents/legal-research-lawyer.md
  plugins/legal-ai-skills/agents/family-lawyer.md
  plugins/legal-ai-skills/agents/real-estate-lawyer.md
  plugins/legal-ai-skills/agents/criminal-defence-lawyer.md
  plugins/legal-ai-skills/agents/tax-lawyer.md
  plugins/legal-ai-skills/agents/insolvency-lawyer.md
  plugins/legal-ai-skills/agents/banking-finance-lawyer.md
  plugins/legal-ai-skills/agents/consumer-protection-lawyer.md
  plugins/legal-ai-skills/agents/public-law-lawyer.md
  plugins/legal-ai-skills/agents/india-counsel.md
  plugins/legal-ai-skills/agents/us-counsel.md
  plugins/legal-ai-skills/agents/uk-counsel.md
  plugins/legal-ai-skills/workflows/m-and-a-due-diligence.md
  plugins/legal-ai-skills/workflows/contract-review-and-negotiation.md
  plugins/legal-ai-skills/workflows/litigation-preparation.md
  plugins/legal-ai-skills/workflows/dispute-viability-assessment.md
  plugins/legal-ai-skills/workflows/regulatory-compliance-review.md
  plugins/legal-ai-skills/workflows/data-breach-response.md
  plugins/legal-ai-skills/workflows/internal-investigation.md
  plugins/legal-ai-skills/integrations/README.md
  plugins/legal-ai-skills/integrations/document-sources.md
  plugins/legal-ai-skills/integrations/document-production.md
  plugins/legal-ai-skills/integrations/email-and-calendar.md
  plugins/legal-ai-skills/integrations/company-registries.md
  plugins/legal-ai-skills/integrations/legal-research.md
  plugins/legal-ai-skills/integrations/github.md
  plugins/legal-ai-skills/.mcp.json
  plugins/legal-ai-skills/mcp/launch-company-registry
  plugins/legal-ai-skills/mcp/company-registry-server.mjs
  plugins/legal-ai-skills/mcp/company-registry-server.test.mjs
  plugins/legal-ai-skills/mcp/launch-document-production
  plugins/legal-ai-skills/mcp/document-production-server.mjs
  plugins/legal-ai-skills/mcp/document-production-server.test.mjs
  plugins/legal-ai-skills/mcp/launch-legal-research
  plugins/legal-ai-skills/mcp/legal-research-server.mjs
  plugins/legal-ai-skills/mcp/legal-research-server.test.mjs
  plugins/legal-ai-skills/mcp/launch-legal-calculators
  plugins/legal-ai-skills/mcp/legal-calculators-server.mjs
  plugins/legal-ai-skills/mcp/legal-calculators-server.test.mjs
  plugins/legal-ai-skills/integrations/legal-calculators.md
  plugins/legal-ai-skills/mcp/launch-sanctions-screening
  plugins/legal-ai-skills/mcp/sanctions-screening-server.mjs
  plugins/legal-ai-skills/mcp/sanctions-screening-server.test.mjs
  plugins/legal-ai-skills/integrations/sanctions-screening.md
  plugins/legal-ai-skills/mcp/README.md
  plugins/legal-ai-skills/hooks/hooks.json
  plugins/legal-ai-skills/hooks/block-courtlistener-alerts.mjs
  plugins/legal-ai-skills/hooks/block-courtlistener-alerts.test.mjs
  plugins/legal-ai-skills/assets/firm/due-diligence-report-template.md
  plugins/legal-ai-skills/assets/firm/issue-register-template.md
  plugins/legal-ai-skills/assets/firm/legal-matter-summary-template.md
  plugins/legal-ai-skills/assets/firm/litigation-viability-report-template.html
  plugins/legal-ai-skills/assets/firm/verification-status-template.md
  plugins/legal-ai-skills/tests/firm/m-and-a-due-diligence.md
  plugins/legal-ai-skills/tests/firm/contract-review.md
  plugins/legal-ai-skills/tests/firm/litigation-preparation.md
  plugins/legal-ai-skills/tests/firm/graceful-degradation.md
  plugins/legal-ai-skills/tests/firm/welcome.md
  plugins/legal-ai-skills/skills/india-counsel/SKILL.md
  plugins/legal-ai-skills/skills/india-counsel/agents/openai.yaml
  plugins/legal-ai-skills/jurisdictions/india/README.md
  plugins/legal-ai-skills/jurisdictions/india/operating-rules.md
  plugins/legal-ai-skills/jurisdictions/india/authoritative-sources.md
  plugins/legal-ai-skills/jurisdictions/india/integrations.md
  plugins/legal-ai-skills/jurisdictions/india/skill-map.yaml
  plugins/legal-ai-skills/tests/jurisdiction-routing-behavioral-evals.yaml
  plugins/legal-ai-skills/skills/us-counsel/SKILL.md
  plugins/legal-ai-skills/skills/us-counsel/agents/openai.yaml
  plugins/legal-ai-skills/jurisdictions/us/README.md
  plugins/legal-ai-skills/jurisdictions/us/operating-rules.md
  plugins/legal-ai-skills/jurisdictions/us/authoritative-sources.md
  plugins/legal-ai-skills/jurisdictions/us/integrations.md
  plugins/legal-ai-skills/jurisdictions/us/skill-map.yaml
  plugins/legal-ai-skills/tests/us-jurisdiction-routing-behavioral-evals.yaml
  plugins/legal-ai-skills/skills/uk-counsel/SKILL.md
  plugins/legal-ai-skills/skills/uk-counsel/agents/openai.yaml
  plugins/legal-ai-skills/jurisdictions/uk/README.md
  plugins/legal-ai-skills/jurisdictions/uk/operating-rules.md
  plugins/legal-ai-skills/jurisdictions/uk/authoritative-sources.md
  plugins/legal-ai-skills/jurisdictions/uk/integrations.md
  plugins/legal-ai-skills/jurisdictions/uk/skill-map.yaml
  plugins/legal-ai-skills/tests/uk-jurisdiction-routing-behavioral-evals.yaml
]

firm_required_files += %w[
  plugins/legal-ai-skills/agents/singapore-counsel.md
  plugins/legal-ai-skills/skills/singapore-counsel/SKILL.md
  plugins/legal-ai-skills/skills/singapore-counsel/agents/openai.yaml
  plugins/legal-ai-skills/jurisdictions/singapore/README.md
  plugins/legal-ai-skills/jurisdictions/singapore/operating-rules.md
  plugins/legal-ai-skills/jurisdictions/singapore/authoritative-sources.md
  plugins/legal-ai-skills/jurisdictions/singapore/integrations.md
  plugins/legal-ai-skills/jurisdictions/singapore/skill-map.yaml
  plugins/legal-ai-skills/tests/singapore-jurisdiction-routing-behavioral-evals.yaml
  plugins/legal-ai-skills/agents/australia-counsel.md
  plugins/legal-ai-skills/skills/australia-counsel/SKILL.md
  plugins/legal-ai-skills/skills/australia-counsel/agents/openai.yaml
  plugins/legal-ai-skills/jurisdictions/australia/README.md
  plugins/legal-ai-skills/jurisdictions/australia/operating-rules.md
  plugins/legal-ai-skills/jurisdictions/australia/authoritative-sources.md
  plugins/legal-ai-skills/jurisdictions/australia/integrations.md
  plugins/legal-ai-skills/jurisdictions/australia/skill-map.yaml
  plugins/legal-ai-skills/tests/australia-jurisdiction-routing-behavioral-evals.yaml
]

firm_required_files += %w[plugins/legal-ai-skills/tests/delegation-evaluations.yaml plugins/legal-ai-skills/tests/torts-behavioral-evals.yaml scripts/score-delegation-evaluations.rb scripts/test-delegation-scorer.rb docs/testing-delegation.md]
firm_required_files.each do |f|
  errors << "firm: required file is missing: #{f}" unless File.file?(f)
end

# ---- 6a. Firm operating model ----
# Every Specialist Lawyer follows the shared operating model, and no lawyer or
# workflow tells one lawyer to start another: only the Managing Partner
# dispatches work, which keeps delegation identical across hosts.
Dir.glob('plugins/legal-ai-skills/agents/*-lawyer.md').sort.each do |f|
  content = File.read(f, encoding: 'UTF-8')
  errors << "#{f}: missing '## Firm role' section" unless content.include?('## Firm role')
  errors << "#{f}: does not link the lawyer operating model" unless content.include?('../assets/firm/lawyer-operating-model.md')
end
Dir.glob('plugins/legal-ai-skills/{agents,workflows}/*.md').sort.each do |f|
  next if f.end_with?('managing-partner.md')

  content = File.read(f, encoding: 'UTF-8')
  if content.match?(/\b(?:spawn|start|invoke)s? the [A-Z][A-Za-z& ]+ Lawyer\b/)
    errors << "#{f}: lawyers must request other lawyers through the Managing Partner, not start them"
  end
end

# ---- 6b. Skill registry, ownership and published counts ----
registry = SkillRegistry.build
committed_registry = File.file?(SkillRegistry::REGISTRY_PATH) ? File.read(SkillRegistry::REGISTRY_PATH, encoding: 'UTF-8') : ''
errors << "#{SkillRegistry::REGISTRY_PATH}: out of date; run ruby scripts/build-skill-registry.rb" unless committed_registry == SkillRegistry.render(registry)
registry['skills'].each do |skill|
  errors << "skill '#{skill['skill_id']}' has no owning lawyer, counsel or Managing Partner reference" if skill['owner'].nil?
end

counts = registry['counts']
welcome_path = 'plugins/legal-ai-skills/skills/hello-rohas/SKILL.md'
if File.file?(welcome_path)
  welcome = File.read(welcome_path, encoding: 'UTF-8')
  {
    "**#{counts['specialist_lawyers']} Specialist Lawyers**" => 'specialist lawyer count',
    "**#{counts['jurisdiction_counsel']} Jurisdiction Counsel**" => 'jurisdiction counsel count',
    "**#{counts['legal_skills']} Legal Skills**" => 'legal skill count',
    "**#{counts['workflows']} Workflows**" => 'workflow count'
  }.each do |expected, label|
    errors << "#{welcome_path}: welcome #{label} must read #{expected}" unless welcome.include?(expected)
  end
  by_jurisdiction = registry['skills'].select { |skill| skill['counts_as_legal_skill'] }.group_by { |skill| skill['jurisdiction'] }.transform_values(&:length)
  split = "#{counts['jurisdiction_specific_skills']} are jurisdiction-specific: #{by_jurisdiction['india'].to_i} India · #{by_jurisdiction['us'].to_i} US · #{by_jurisdiction['uk'].to_i} UK · #{by_jurisdiction['singapore'].to_i} Singapore · #{by_jurisdiction['australia'].to_i} Australia · #{by_jurisdiction['canada'].to_i} Canada · #{by_jurisdiction['uae'].to_i} UAE · #{by_jurisdiction['new-zealand'].to_i} New Zealand · #{by_jurisdiction['south-africa'].to_i} South Africa · #{by_jurisdiction['ireland'].to_i} Ireland · #{by_jurisdiction['russia'].to_i} Russia · #{by_jurisdiction['china'].to_i} China · #{by_jurisdiction['brazil'].to_i} Brazil · #{by_jurisdiction['argentina'].to_i} Argentina · #{by_jurisdiction['kazakhstan'].to_i} Kazakhstan"
  errors << "#{welcome_path}: welcome jurisdiction split must read '#{split}'" unless welcome.include?(split)
  welcome_workflow_row = welcome[/^> \| \*\*\d+ Workflows\*\* \| (.+) \|$/, 1].to_s
  listed = welcome_workflow_row.split(' · ').length
  errors << "#{welcome_path}: welcome lists #{listed} workflows; expected #{counts['workflows']}" unless listed == counts['workflows']
end
published_count_files = %w[README.md AGENTS.md]
published_count_files.each do |path|
  next unless File.file?(path)

  text = File.read(path, encoding: 'UTF-8')
  {
    "#{counts['specialist_lawyers']} Specialist Lawyers" => 'specialist lawyer count',
    "#{counts['jurisdiction_counsel']} Jurisdiction Counsel" => 'jurisdiction counsel count',
    "#{counts['legal_skills']} Legal Skills" => 'legal skill count',
    "#{counts['workflows']} Workflows" => 'workflow count'
  }.each do |expected, label|
    errors << "#{path}: #{label} must read '#{expected}'" unless text.include?(expected)
  end
end

# ---- 6c. Retired names ----
retired_allowed = %w[
  plugins/legal-ai-skills/skills/ask-vclo/SKILL.md
  plugins/legal-ai-skills/skills/ask-vclo/agents/openai.yaml
  plugins/legal-ai-skills/skills/hello-rohas/SKILL.md
  plugins/legal-ai-skills/tests/firm/welcome.md
  plugins/legal-ai-skills/tests/firm-practice-areas-behavioral-evals.yaml
  plugins/legal-ai-skills/skill-registry.yaml
  plugins/legal-ai-skills/.codex-plugin/plugin.json
  CHANGELOG.md
  README.md
  AGENTS.md
  docs/upgrade-plan.md
  docs/two-minute-start.md
]
Dir.glob('{plugins/legal-ai-skills/**/*,docs/*,examples/*,*.md}', File::FNM_DOTMATCH).sort.each do |f|
  next unless File.file?(f) && f.match?(/\.(md|ya?ml|json|mjs|html)\z/)
  next if retired_allowed.include?(f)

  content = File.read(f, encoding: 'UTF-8')
  errors << "#{f}: uses the retired name vCLO or Chief Legal Officer" if content.match?(/\bvCLO\b|Chief Legal Officer|chief-legal-officer/)
end

claude_hooks_path = 'plugins/legal-ai-skills/hooks/hooks.json'
if File.file?(claude_hooks_path)
  begin
    claude_hooks = JSON.parse(File.read(claude_hooks_path, encoding: 'UTF-8'))
    pre_tool_hooks = claude_hooks.dig('hooks', 'PreToolUse')
    matcher = pre_tool_hooks.is_a?(Array) ? pre_tool_hooks.first&.fetch('matcher', '') : ''
    %w[create_search_alert delete_search_alert subscribe_to_docket_alert unsubscribe_from_docket_alert].each do |tool|
      errors << "#{claude_hooks_path}: CourtListener write tool '#{tool}' is not blocked" unless matcher.include?(tool)
    end
  rescue => e
    errors << "#{claude_hooks_path}: invalid hook configuration -- #{e.message}"
  end
end

# The legal-source registry is maintained product behavior, not a loose list of
# links. Keep the core safeguards and authoritative starting points from being
# accidentally removed in later edits.
legal_research_policy_path = 'plugins/legal-ai-skills/integrations/legal-research.md'
if File.file?(legal_research_policy_path)
  legal_research_policy = File.read(legal_research_policy_path, encoding: 'UTF-8')
  [
    '## Jurisdiction and temporal scope',
    '## Source hierarchy',
    '## Source provenance',
    '## Source failure and no-web mode',
    'material adverse authority',
    'UNVERIFIED — LIVE LEGAL RESEARCH UNAVAILABLE'
  ].each do |requirement|
    errors << "#{legal_research_policy_path}: missing required research safeguard '#{requirement}'" unless legal_research_policy.include?(requirement)
  end
end

legal_source_requirements = {
  'plugins/legal-ai-skills/jurisdictions/india/authoritative-sources.md' => %w[
    https://indiacode.gov.in/
    https://egazette.gov.in/
    https://www.sci.gov.in/
    https://scr.sci.gov.in/scrsearch/
    https://indiankanoon.org/
  ],
  'plugins/legal-ai-skills/jurisdictions/us/authoritative-sources.md' => %w[
    https://uscode.house.gov/
    https://www.congress.gov/
    https://www.govinfo.gov/
    https://www.ecfr.gov/
    https://www.supremecourt.gov/opinions/opinions.aspx
    https://www.courtlistener.com/
  ],
  'plugins/legal-ai-skills/jurisdictions/uk/authoritative-sources.md' => %w[
    https://www.legislation.gov.uk/
    https://caselaw.nationalarchives.gov.uk/
    https://www.supremecourt.uk/cases
    https://www.bailii.org/
  ]
}
legal_source_requirements.each do |path, required_urls|
  next unless File.file?(path)

  content = File.read(path, encoding: 'UTF-8')
  required_urls.each do |url|
    errors << "#{path}: missing maintained source #{url}" unless content.include?(url)
  end
end

litigation_report_template_path = 'plugins/legal-ai-skills/assets/firm/litigation-viability-report-template.html'
if File.file?(litigation_report_template_path)
  litigation_report_template = File.read(litigation_report_template_path, encoding: 'UTF-8')
  [
    '@page',
    'application/ld+json',
    '{{SOURCES_VERIFIED}}',
    '{{CLAIMS_ANALYSIS}}',
    '{{EVIDENCE_MATRIX}}',
    '{{OPPOSING_CASE}}',
    '{{LIMITATION_TABLE}}',
    '{{PRACTICALITY_AND_ENFORCEMENT}}',
    '{{LAWYER_BRIEFING_NOTE}}',
    '{{SOURCES_AND_VERIFICATION}}'
  ].each do |requirement|
    errors << "#{litigation_report_template_path}: missing required report feature '#{requirement}'" unless litigation_report_template.include?(requirement)
  end
  errors << "#{litigation_report_template_path}: must not load external JavaScript" if litigation_report_template.match?(%r{<script\b[^>]+src=}i)
end

firm_markdown_files = Dir.glob('plugins/*/{agents,workflows,integrations,jurisdictions,assets/firm,tests/firm}/**/*.md').sort
firm_markdown_files.each do |f|
  content = File.read(f, encoding: 'UTF-8')
  errors << "#{f}: empty Markdown document" if content.strip.empty?

  content.scan(/\[[^\]]+\]\(([^)]+)\)/).flatten.each do |link|
    next if link.match?(%r{\A(?:https?://|mailto:|#)})

    target = File.expand_path(link.sub(/#.*\z/, ''), File.dirname(f))
    errors << "#{f}: broken relative link to #{link}" unless File.exist?(target)
  end
end

agent_headings = ['## Purpose', '## Inputs', '## Output', '## Verification']
Dir.glob('plugins/*/agents/*.md').sort.each do |f|
  content = File.read(f, encoding: 'UTF-8')
  parts = content.split(/^---\s*$/m)
  if parts.length < 3
    errors << "#{f}: missing YAML frontmatter"
  else
    begin
      metadata = YAML.safe_load(parts[1])
      expected_name = File.basename(f, '.md')
      errors << "#{f}: frontmatter name must be '#{expected_name}'" unless metadata.is_a?(Hash) && metadata['name'] == expected_name
      errors << "#{f}: frontmatter description is required" unless metadata.is_a?(Hash) && !metadata['description'].to_s.strip.empty?
    rescue => e
      errors << "#{f}: invalid YAML frontmatter -- #{e.message}"
    end
  end
  agent_headings.each do |heading|
    errors << "#{f}: missing required agent section beginning '#{heading}'" unless content.include?(heading)
  end
end

workflow_headings = ['## Trigger', '## Required inputs', '## Branches', '## Matter Owner and team', '## Review checkpoints', '## Verification', '## Escalation to human review', '## Deliverable', '## Fallback behaviour']
workflow_files = Dir.glob('plugins/legal-ai-skills/workflows/*.md').sort
errors << "firm: expected 32 workflows, found #{workflow_files.length}" unless workflow_files.length == 32
workflow_files.each do |f|
  content = File.read(f, encoding: 'UTF-8')
  workflow_headings.each do |heading|
    errors << "#{f}: missing required workflow section beginning '#{heading}'" unless content.include?(heading)
  end
end

workflow_test_names = {
  'contract-review-and-negotiation' => 'contract-review'
}
workflow_files.each do |workflow|
  workflow_name = File.basename(workflow, '.md')
  test_name = workflow_test_names.fetch(workflow_name, workflow_name)
  test_path = "plugins/legal-ai-skills/tests/firm/#{test_name}.md"
  unless File.file?(test_path)
    errors << "#{workflow}: missing end-to-end scenario test #{test_path}"
    next
  end
  test_content = File.read(test_path, encoding: 'UTF-8')
  relative_workflow_link = "../../workflows/#{workflow_name}.md"
  errors << "#{test_path}: does not link to its workflow" unless test_content.include?(relative_workflow_link)
end

# Every jurisdiction-owned local skill needs at least one positive behavioural
# routing case. This prevents high-risk local skills from shipping untested.
covered_behavioral_skills = Dir.glob('plugins/legal-ai-skills/tests/*-behavioral-evals.yaml').flat_map do |path|
  data = YAML.safe_load(File.read(path, encoding: 'UTF-8'))
  Array(data['cases']).map { |test_case| test_case['expected_skill']&.split(':')&.last }.compact
end.to_set
Dir.glob("plugins/#{CORE_PLUGIN}/jurisdictions/*/skill-map.yaml").sort.each do |map_path|
  jurisdiction_map = YAML.safe_load(File.read(map_path, encoding: 'UTF-8'))
  jurisdiction_map.fetch('skills').values.flatten.each do |skill|
    errors << "#{map_path}: mapped skill '#{skill}' has no positive behavioural routing case" unless covered_behavioral_skills.include?(skill)
  end
end

# Full practice-area modules retain every specialist, privacy route and counsel gateway.
{ 'singapore' => 'Singapore', 'australia' => 'Australia', 'canada' => 'Canada', 'uae' => 'UAE', 'new-zealand' => 'New Zealand', 'south-africa' => 'South Africa', 'ireland' => 'Ireland', 'russia' => 'Russia', 'china' => 'China', 'brazil' => 'Brazil', 'argentina' => 'Argentina', 'kazakhstan' => 'Kazakhstan' }.each do |jurisdiction, label|
  map_path = "plugins/#{CORE_PLUGIN}/jurisdictions/#{jurisdiction}/skill-map.yaml"
  next unless File.file?(map_path)
  jurisdiction_map = YAML.safe_load(File.read(map_path, encoding: 'UTF-8'))
  mapped_ids = jurisdiction_map.fetch('skills').values.flatten
  mapped_rows = registry['skills'].select { |skill| mapped_ids.include?(skill['skill_id']) }
  # Police has an India-only module; foreign modules retain their existing specialist coverage.
  expected_owners = Dir.glob("plugins/#{CORE_PLUGIN}/agents/*-lawyer.md").map { |path| File.basename(path, '.md') }.reject { |name| name == 'police-law-enforcement-lawyer' }.sort
  missing_owners = expected_owners - mapped_rows.map { |skill| skill['owner'] }.uniq
  errors << "#{map_path}: missing #{label} practice-area owners: #{missing_owners.join(', ')}" unless missing_owners.empty?
  errors << "#{map_path}: missing dedicated privacy route" unless mapped_ids.include?("#{jurisdiction}-data-protection-compliance-checker")
  gateway = registry['skills'].find { |skill| skill['skill_id'] == "#{jurisdiction}-counsel" }
  errors << "#{label} gateway must be a jurisdiction-owned entry point, not a counted legal skill" unless gateway && gateway['owner'] == "#{jurisdiction}-counsel" && gateway['jurisdiction'] == jurisdiction && !gateway['counts_as_legal_skill']
  mapped_rows.each do |skill|
    errors << "#{skill['skill_id']}: must retain #{label} Counsel in ownership" unless ([skill['owner']] + skill['shared_with']).include?("#{jurisdiction}-counsel")
  end
  catalogue = File.read(File.join(File.dirname(map_path), 'README.md'), encoding: 'UTF-8')
  mapped_ids.each do |id|
    errors << "#{label} catalogue: missing mapped skill #{id}" unless catalogue.include?("(../../skills/#{id}/SKILL.md)")
  end
end

# Police module: preserve its local scope and required review/evidence controls.
police_agent_path = "plugins/#{CORE_PLUGIN}/agents/police-law-enforcement-lawyer.md"
police_template_path = "plugins/#{CORE_PLUGIN}/assets/firm/police-casework-templates.md"
police_eval_path = "plugins/#{CORE_PLUGIN}/tests/police-behavioral-evals.yaml"
[police_agent_path, police_template_path, police_eval_path].each do |path|
  errors << "police module: missing #{path}" unless File.file?(path)
end
police_skills = india_map.fetch('skills', {}).fetch('police_and_law_enforcement', [])
errors << 'police module: expected 15 India-mapped police skills' unless police_skills.length == 15
police_skills.each do |id|
  row = registry['skills'].find { |skill| skill['skill_id'] == id }
  unless row && row['owner'] == 'police-law-enforcement-lawyer' && row['jurisdiction'] == 'india' && row['shared_with'].include?('india-counsel')
    errors << "police module: #{id} must retain police ownership and India Counsel verification"
  end
  path = "plugins/#{CORE_PLUGIN}/skills/#{id}/SKILL.md"
  next unless File.file?(path)
  content = File.read(path, encoding: 'UTF-8')
  ['DRAFT — FOR AUTHORISED OFFICER REVIEW', 'UNVERIFIED — LIVE LEGAL RESEARCH UNAVAILABLE', 'commencement/savings', 'contrary evidence', '../../assets/firm/police-casework-templates.md'].each do |requirement|
    errors << "#{path}: missing police safeguard #{requirement}" unless content.include?(requirement)
  end
end
police_workflows = %w[police-complaint-to-investigation police-investigation-and-evidence police-arrest-custody-and-remand police-cybercrime-and-financial-fraud police-investigation-completion]
manager = File.read("plugins/#{CORE_PLUGIN}/agents/managing-partner.md", encoding: 'UTF-8')
police_workflows.each do |id|
  path = "plugins/#{CORE_PLUGIN}/workflows/#{id}.md"
  errors << "police module: missing workflow #{id}" unless File.file?(path)
  errors << "police module: Managing Partner does not route #{id}" unless manager.include?("../workflows/#{id}.md")
end

# The local data-room runtime, protocol and lifecycle tests must ship together.
%w[mcp/data-room-server.mjs mcp/data-room-worker.py mcp/data_room_extraction.py mcp/launch-data-room mcp/data-room-server.test.mjs integrations/data-room.md].each do |relative|
  path = "plugins/#{CORE_PLUGIN}/#{relative}"
  errors << "data room: missing #{path}" unless File.file?(path)
end
errors << 'data room: missing deployment test guide' unless File.file?('docs/testing-data-room.md')
errors << 'data room: missing runnable synthetic demo' unless File.file?('scripts/demo-data-room.mjs')

# Focused transaction modules retain specialist ownership and their local counsel layer.
transaction_skill_owners = {
  'us-private-company-governance-reviewer' => ['us', 'corporate-lawyer'],
  'us-transaction-approvals-checker' => ['us', 'compliance-lawyer'],
  'us-commercial-contract-reviewer' => ['us', 'contracts-lawyer'],
  'us-ip-ownership-diligence-checker' => ['us', 'ip-lawyer'],
  'uk-transaction-approvals-checker' => ['uk', 'compliance-lawyer'],
  'uk-business-transfer-employment-reviewer' => ['uk', 'employment-lawyer'],
  'uk-commercial-contract-reviewer' => ['uk', 'contracts-lawyer'],
  'uk-ip-ownership-diligence-checker' => ['uk', 'ip-lawyer'],
  'singapore-restructuring-and-amalgamation-planner' => ['singapore', 'corporate-lawyer'],
  'singapore-transaction-approvals-checker' => ['singapore', 'compliance-lawyer'],
  'singapore-financial-services-licensing-assessor' => ['singapore', 'banking-finance-lawyer'],
  'singapore-corporate-registry-diligence-reviewer' => ['singapore', 'corporate-lawyer'],
}
transaction_skill_owners.each do |id, (jurisdiction, owner)|
  row = registry['skills'].find { |skill| skill['skill_id'] == id }
  unless row && row['owner'] == owner && row['jurisdiction'] == jurisdiction && row['shared_with'].include?("#{jurisdiction}-counsel")
    errors << "transaction support: #{id} must retain #{owner} ownership and #{jurisdiction} counsel verification"
  end
end
%w[transaction-review-protocol.md transaction-execution-register-template.md].each do |name|
  errors << "transaction support: missing #{name}" unless File.file?("plugins/#{CORE_PLUGIN}/assets/firm/#{name}")
end
%w[cross-border-merger-and-restructuring transaction-approvals-and-consents completion-and-post-completion-integration].each do |name|
  path = "plugins/#{CORE_PLUGIN}/workflows/#{name}.md"
  errors << "transaction support: missing workflow #{name}" unless File.file?(path)
  manager = File.read("plugins/#{CORE_PLUGIN}/agents/managing-partner.md", encoding: 'UTF-8')
  errors << "transaction support: missing Managing Partner workflow route #{name}" unless manager.include?("../workflows/#{name}.md")
end
%w[plugins/legal-ai-skills/tests/transaction-support-behavioral-evals.yaml docs/testing-transaction-support.md].each do |path|
  errors << "transaction support: missing #{path}" unless File.file?(path)
end

# ---- 7. Public and jurisdiction catalogue links resolve, and every skill is linked ----
readme = File.read('README.md', encoding: 'UTF-8')
readme.scan(%r{\]\((plugins/[^)]+)\)}).flatten.each do |link|
  errors << "README.md: broken link to #{link}" unless File.exist?(link)
end
catalogue_text = readme
Dir.glob("plugins/#{CORE_PLUGIN}/jurisdictions/*/README.md").sort.each do |catalogue|
  catalogue_text += File.read(catalogue, encoding: 'UTF-8')
end
skill_files.each do |f|
  relative_from_india_catalogue = "../../skills/#{File.basename(File.dirname(f))}/SKILL.md"
  linked = readme.include?("(#{f})") || catalogue_text.include?("(#{relative_from_india_catalogue})")
  warnings << "catalogues: #{f} is not linked anywhere" unless linked
end

# ---- Report ----
puts "Checked #{skill_files.length} skills in #{plugin_dirs.length} plugin#{plugin_dirs.length == 1 ? '' : 's'} (#{plugin_dirs.join(', ')})."
puts

unless warnings.empty?
  puts "#{warnings.length} warning(s):"
  warnings.each { |w| puts "  - #{w}" }
  puts
end

if errors.empty?
  puts '✔ All checks passed.'
  exit 0
else
  puts "✘ #{errors.length} error(s):"
  errors.each { |e| puts "  - #{e}" }
  exit 1
end
