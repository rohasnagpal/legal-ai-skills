require_relative 'skill_registry'
module DiscoveryCatalogue
  module_function
  ROOT = 'plugins/legal-ai-skills/discovery-index'
  def files
    skills = SkillRegistry.build.fetch('skills')
    groups = skills.group_by { |s| s['owner'] || 'entry-points' }
    files = {}
    index = "# Full capability index\n\nGenerated from the skill registry. Select an owner below, read its catalogue, then read the chosen source skill. All jurisdiction gates and review requirements remain in force. For unclear matters read the Managing Partner instructions first.\n\n"
    groups.sort.each do |owner, entries|
      areas = entries.map { |s| s['practice_area'] }.compact.uniq.join(', ')
      index += "- [#{owner}](#{owner}.md): #{areas}; #{entries.length} capabilities.\n"
      body = "# #{owner}\n\nRead the matching linked source before executing it. These summaries are routing hints, not legal authority.\n\n"
      entries.sort_by { |s| s['skill_id'] }.each do |s|
        body += "- [#{s['skill_id']}](../skills/#{s['skill_id']}/SKILL.md) — #{s['summary'].gsub(/\bvCLO\b|Chief Legal Officer|chief-legal-officer/, 'Managing Partner')} (jurisdiction: #{s['jurisdiction']})\n"
      end
      files["#{ROOT}/#{owner}.md"] = body
    end
    files["#{ROOT}/index.md"] = index
    files
  end
  def write
    Dir.mkdir(ROOT) unless Dir.exist?(ROOT)
    generated = files
    (Dir.glob("#{ROOT}/*.md") - generated.keys).each { |path| File.delete(path) }
    generated.each { |p, content| File.write(p, content) }
  end
end
