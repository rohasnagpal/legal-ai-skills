#!/usr/bin/env python3
"""Verify release-critical plugin files and their contents in a built archive."""
import argparse
from pathlib import Path
import zipfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('archive', type=Path)
a = parser.parse_args()
root = Path(__file__).resolve().parents[1] / 'plugins/legal-ai-skills'
required = [root / '.codex-plugin/plugin.json', root / '.claude-plugin/plugin.json', root / 'skill-registry.yaml']
for directory in ('skills', 'discovery', 'discovery-index', 'tools'):
    required.extend(p for p in (root / directory).rglob('*') if p.is_file() and '__pycache__' not in p.parts and p.suffix != '.pyc')
with zipfile.ZipFile(a.archive) as archive:
    for source in required:
        relative = source.relative_to(root).as_posix()
        if relative not in archive.namelist():
            parser.exit(1, f'Missing archive entry: {relative}\n')
        if archive.read(relative) != source.read_bytes():
            parser.exit(1, f'Stale archive entry: {relative}\n')
print(f'Archive contents verified: {len(required)} release-critical files')
