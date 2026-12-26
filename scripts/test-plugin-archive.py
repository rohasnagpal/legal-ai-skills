#!/usr/bin/env python3
"""Verify the complete archive against the checkout and exclusion policy."""
import argparse, subprocess, tempfile, zipfile
from pathlib import Path
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('archive', type=Path)
a = parser.parse_args()
root = Path(__file__).resolve().parents[1] / 'plugins/legal-ai-skills'
expected = {p.relative_to(root).as_posix(): p for p in root.rglob('*') if p.is_file() and '__pycache__' not in p.parts and not p.name.endswith('.pyc') and '.sqlite3' not in p.name}
with zipfile.ZipFile(a.archive) as archive:
    actual = [n for n in archive.namelist() if not n.endswith('/')]
    if len(actual) != len(set(actual)) or set(actual) != set(expected):
        parser.exit(1, f'Archive file set mismatch: missing={set(expected)-set(actual)}, extra={set(actual)-set(expected)}\n')
    for name, source in expected.items():
        if archive.read(name) != source.read_bytes():
            parser.exit(1, f'Stale archive entry: {name}\n')
    with tempfile.TemporaryDirectory() as temp:
        archive.extractall(temp)
        subprocess.run(['ruby', str(root.parents[1] / 'scripts/check-removed-content.rb'), temp], check=True)
print(f'Archive contents verified: {len(expected)} files')
