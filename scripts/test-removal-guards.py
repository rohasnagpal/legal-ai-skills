#!/usr/bin/env python3
"""Mutation checks: prove each removal guard rejects reintroduced content."""
import json
from pathlib import Path
import shutil
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]

def run(args, cwd, succeeds=True, expect=''):
    result = subprocess.run(args, cwd=cwd, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    assert (result.returncode == 0) == succeeds, result.stdout
    assert expect in result.stdout, f'Expected {expect!r} in: {result.stdout}'
    return result

with tempfile.TemporaryDirectory(prefix='legal-removal-guards-') as temporary:
    checkout = Path(temporary) / 'repo'
    shutil.copytree(ROOT, checkout, ignore=shutil.ignore_patterns('.git', 'dist', '__pycache__'))
    plugin = checkout / 'plugins/legal-ai-skills'
    policy = json.loads((checkout / 'scripts/removed-content.yaml').read_text())
    run(['ruby', 'scripts/check-removed-content.rb'], checkout)
    run(['ruby', 'scripts/validate.rb'], checkout)
    # 1. A stale catalogue must fail even when its name is not on the removal list.
    stale = plugin / 'discovery-index/unexpected-owner.md'
    stale.write_text('# Unexpected catalogue\n')
    run(['ruby', 'scripts/test-discovery-catalogue.rb'], checkout, False)
    run(['ruby', 'scripts/validate.rb'], checkout, False, 'Discovery catalogue file set differs')
    run(['ruby', 'scripts/build-skill-registry.rb'], checkout)
    assert not stale.exists(), 'Builder failed to remove stale catalogue'
    print('PASS: exact catalogues and builder cleanup')
    # 2. A removed file with harmless contents must still fail.
    for relative in policy['files']:
        removed = checkout / relative
        removed.parent.mkdir(parents=True, exist_ok=True)
        removed.write_text('# Reintroduced file\n')
        run(['ruby', 'scripts/check-removed-content.rb'], checkout, False, f'Removed path exists: {relative}')
        removed.unlink()
    print('PASS: removed path detection')
    # 3. An otherwise retained file must reject a removed whole-name reference.
    retained = plugin / 'assets/probe.md'
    lawyer = next(name for name in policy['names'] if name.endswith(' Lawyer'))
    variants = [policy['names'][0], policy['skills'][0].replace('-', ' ').title(), lawyer.lower(), lawyer.upper(), lawyer + 's']
    for variant in variants:
        retained.write_text(variant + '\n')
        run(['ruby', 'scripts/check-removed-content.rb'], checkout, False, 'assets/probe.md:1: removed reference')
    for name in ('probe.txt', 'probe.svg', 'probe.toml', 'PROBE'):
        other = plugin / 'assets' / name
        other.write_text(policy['names'][0] + '\n')
        run(['ruby', 'scripts/check-removed-content.rb'], checkout, False, f'assets/{name}:1: removed reference')
        other.unlink()
    retained.write_text('prefix-' + policy['names'][0] + '-suffix\n')
    run(['ruby', 'scripts/check-removed-content.rb'], checkout)
    retained.unlink()
    print('PASS: removed references and whole-name boundaries')
    # 4. Unexpected archive entries must be rejected.
    run(['bash', 'scripts/build-plugin-zips.sh'], checkout)
    archive = next((checkout / 'dist/openai-submission').glob('*.zip'))
    run(['python3', 'scripts/test-plugin-archive.py', str(archive)], checkout)
    with zipfile.ZipFile(archive, 'a') as output:
        output.writestr('assets/unexpected.md', '# Unlisted archive entry\n')
    run(['python3', 'scripts/test-plugin-archive.py', str(archive)], checkout, False, 'Archive file set mismatch')
    print('PASS: exact archive')
    # 5. Validate clean export, then inject a removed skill name without changing counts.
    export = Path(temporary) / 'site.json'
    run(['ruby', 'scripts/export-site-data.rb', str(export)], checkout)
    run(['ruby', 'scripts/check-removed-content.rb', str(export)], checkout)
    data = json.loads(export.read_text())
    original = json.dumps(data)
    def reject(change, expect):
        altered = json.loads(original)
        change(altered)
        export.write_text(json.dumps(altered))
        run(['ruby', 'scripts/check-removed-content.rb', str(export)], checkout, False, expect)
    reject(lambda d: d['skills'][0].update(id=policy['skills'][0]), 'removed reference')
    reject(lambda d: d['skills'][0].update(name='Agreement Markup Service'), 'differ from the registry')
    reject(lambda d: d['skills'].__setitem__(0, d['skills'][1]), 'differ from the registry')
    reject(lambda d: d['lawyers'][1].update(id='unexpected-lawyer'), 'lawyers differ')
    reject(lambda d: d.clear(), 'must list skills')
    print('PASS: clean site export')
    # 6. Exact tool inventory must reject an added tool independently of name checking.
    tool_test = ['node', '--test', '--test-name-pattern=regional research tools match', 'plugins/legal-ai-skills/mcp/regional-connectors.test.mjs']
    run(tool_test, checkout, True, 'pass 1')
    connector = plugin / 'mcp/regional-research-connectors.mjs'
    connector.write_text(connector.read_text().replace('RESEARCH_TOOLS = [', "RESEARCH_TOOLS = [\n  tool('unexpected_probe', 'Probe', {}, []),", 1))
    run(tool_test, checkout, False, 'regional research tools match')
    print('PASS: exact tool list')
print('All six mutation checks passed')
