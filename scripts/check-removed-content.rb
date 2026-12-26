#!/usr/bin/env ruby
require 'yaml'
require 'json'
module RemovedContent
  ROOT = File.expand_path('..', __dir__)
  LIST = YAML.load_file(File.join(__dir__, 'removed-content.yaml'))
  EXEMPT = ['CHANGELOG.md', 'docs/upgrade-plan.md', 'docs/pro-pack-removal-manifest.md', 'scripts/removed-content.yaml', 'scripts/check-removed-content.rb'].freeze
  # Match skill ids and their spaced display names, in any letter case, with an optional plural.
  NAMES = LIST['names'].map { |n| n.match?(/\A[a-z]+(?:-[a-z]+)+\z/) ? Regexp.escape(n).gsub('\\-', '[- ]') : Regexp.escape(n) }
  PATTERN = /(?<![a-zA-Z0-9_-])(?:#{NAMES.join('|')})s?(?![a-zA-Z0-9_-])/i
  def self.errors(target = ROOT)
    target = File.expand_path(target)
    errors = []
    if File.directory?(target)
      plugin_root = File.directory?(File.join(target, 'skills'))
      (LIST['files'] + LIST['folders']).each do |relative|
        relative = relative.sub('plugins/legal-ai-skills/', '') if plugin_root
        errors << "Removed path exists: #{relative}" if File.exist?(File.join(target, relative))
      end
      paths = Dir.glob(File.join(target, '**', '*'), File::FNM_DOTMATCH).select { |p| File.file?(p) }
    else
      paths = [target]
    end
    paths.each do |path|
      relative = path.sub(target + '/', '')
      next if EXEMPT.include?(relative) || relative.start_with?('.git/', 'dist/', 'docs/acceptance/') || relative.split('/').include?('__pycache__')
      raw = File.binread(path)
      next if raw.include?("\0") # binary file
      raw.force_encoding('UTF-8').scrub.each_line.with_index(1) do |line, n|
        errors << "#{relative}:#{n}: removed reference #{line[PATTERN]}" if line.match?(PATTERN)
      end
    end
    if File.file?(target) && File.extname(target) == '.json'
      d = JSON.parse(File.read(target, encoding: 'UTF-8'))
      if !d.is_a?(Hash) || !%w[skills lawyers workflows].all? { |k| d[k].is_a?(Array) }
        errors << 'Site export must list skills, lawyers and workflows'
      else
        plugin = File.join(ROOT, 'plugins/legal-ai-skills')
        registry = YAML.load_file(File.join(plugin, 'skill-registry.yaml'))['skills'].select { |s| s['counts_as_legal_skill'] }
        fields = %w[skill_id name summary]
        actual = d['skills'].map { |s| [s['id'], s['name'], s['summary']] }
        errors << 'Site export skills differ from the registry' unless actual.sort_by(&:to_s) == registry.map { |s| fields.map { |k| s[k].to_s.strip } }.sort_by(&:to_s)
        %w[agents workflows].zip(%w[lawyers workflows]).each do |folder, key|
          files = Dir.glob(File.join(plugin, folder, '*.md')).map { |p| File.basename(p, '.md') }.sort
          errors << "Site export #{key} differ from #{folder}/" unless d[key].map { |x| x['id'] }.sort == files
        end
        errors << 'Site export must contain 422 skills' unless d['skills'].length == 422
        expected = {'managing_partner'=>1, 'specialist_lawyers'=>16, 'jurisdiction_counsel'=>15, 'legal_skills'=>422, 'workflows'=>30}
        errors << 'Site export counts mismatch' unless d['counts'] == expected
        errors << 'Site export lawyer/workflow inventory mismatch' unless d.fetch('lawyers', []).length == 32 && d.fetch('workflows', []).length == 30
      end
    end
    errors
  end
end
if $PROGRAM_NAME == __FILE__
  errors = RemovedContent.errors(ARGV[0] || RemovedContent::ROOT)
  abort errors.join("\n") unless errors.empty?
  puts 'Removed-content checks passed'
end
