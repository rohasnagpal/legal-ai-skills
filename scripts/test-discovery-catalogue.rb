require 'minitest/autorun'
require 'json'
require_relative 'discovery_catalogue'
class DiscoveryCatalogueTest < Minitest::Test
  def setup
    Dir.chdir(File.expand_path('..', __dir__))
    @files = DiscoveryCatalogue.files
  end
  def test_every_source_is_reachable_once
    assert_equal @files.keys.sort, Dir.glob("#{DiscoveryCatalogue::ROOT}/*.md").sort
    expected = SkillRegistry.skill_names.sort
    targets = @files.values.join.scan(%r{\.\./skills/([a-z0-9-]+)/SKILL\.md}).flatten
    assert_equal expected, targets.sort
    assert_equal expected.length, targets.uniq.length
    @files.each do |path, content|
      assert_equal content, File.read(path)
      content.scan(/\[[^\]]+\]\(([^)]+)\)/).flatten.each do |link|
        assert File.file?(File.expand_path(link, File.dirname(path))), "broken catalogue link #{link}"
      end
    end
  end
  def test_hosts_use_compact_discovery
    root = SkillRegistry::PLUGIN_ROOT
    assert_equal './discovery/', JSON.parse(File.read("#{root}/.codex-plugin/plugin.json"))['skills']
    assert_equal './discovery/', JSON.parse(File.read("#{root}/.claude-plugin/plugin.json"))['skills']
    assert_equal ['./discovery/'], JSON.parse(File.read('.claude-plugin/marketplace.json'))['plugins'][0]['skills']
    sources = Dir.glob("#{root}/skills/*/SKILL.md")
    sources.each do |path|
      assert_equal true, YAML.safe_load(File.read(path).split(/^---\s*$/m)[1])['disable-model-invocation'], path
    end
    routers = Dir.glob("#{root}/discovery/*/SKILL.md")
    assert_equal 1, routers.length
    assert_operator routers.sum { |p| File.read(p).split(/^---\s*$/m)[1].bytesize }, :<=, 1500
  end
end
