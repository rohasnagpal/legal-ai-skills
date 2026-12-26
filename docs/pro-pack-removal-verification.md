# Version 5.0.0 removal verification

Implemented and checked on 26 December 2026, before publication. A second review then corrected leftover routes to excluded services, broken hand-offs, stale counts and gaps in the exclusion checks. The results below are from the final run.

## Result

| Inventory | Result |
|---|---:|
| Legal skills | 422 |
| Total source skill folders (including entry points) | 440 |
| Jurisdiction-specific legal skills | 258 |
| Specialist lawyers | 16 |
| Jurisdiction counsel | 15 |
| Managing Partner | 1 |
| Workflows | 30 |
| Dedicated US patent/trademark connector operations | 0 |

Removed 72 skill directories, the two dedicated lawyers, two dedicated workflows, the Google Docs agreement add-on, dedicated examples/tests and the three dedicated IP connector operations and credentials. Renamed and narrowed the police financial-fraud workflow and its scenario. Preserved free disputes, ordinary digital evidence, financial fraud, jurisdiction evidence safeguards and narrowed lending-security work.

Privacy 360 AI is listed alongside Contracts 360 AI, IP 360 AI and Cyber 360 AI as a planned separate product. Disputes remain free. All plugin/marketplace versions and bundled server version identifiers are 5.0.0. The obsolete firm illustration was retired and replaced in the README by a Mermaid inventory diagram.

## Checks performed

- Registry rebuilt: counts match the table.
- Repository validator: passed, with 167 catalogue-link warnings. The independent discovery test confirms all 440 source skills are reachable exactly once; 2 tests and 953 assertions passed.
- Practice records: 1 test passed.
- Delegation scorer: 6 tests and 14 assertions passed.
- All bundled MCP and hook tests: 68 tests passed, none failed or skipped. This includes the exact regional research tool inventory.
- Six groups of scratch-copy mutation checks passed, each confirming the unmodified copy passes first and the failure names the injected problem: stale catalogue rejection and builder cleanup, forbidden-path rejection, removed-reference rejection across letter case, plurals, display names and file types, archive-extra rejection, rejection of site exports that differ from the registry and unexpected-tool rejection.
- Plugin archive built locally and checked for exact paths, bytes and removal exclusions.
- Site JSON exported locally and checked for removed names and an exact match with the skill, lawyer and workflow inventory.
- Git whitespace checks passed.

## Reproduction

```sh
ruby scripts/build-skill-registry.rb
ruby scripts/validate.rb
ruby scripts/test-discovery-catalogue.rb
python3 scripts/test-practice-store.py
ruby scripts/test-delegation-scorer.rb
node --test plugins/legal-ai-skills/mcp/*.test.mjs plugins/legal-ai-skills/hooks/*.test.mjs
python3 scripts/test-removal-guards.py
bash scripts/build-plugin-zips.sh
python3 scripts/test-plugin-archive.py dist/openai-submission/legal-ai-skills-5.0.0.zip
ruby scripts/export-site-data.rb /tmp/legal-ai-skills-5.0.0-site.json
ruby scripts/check-removed-content.rb /tmp/legal-ai-skills-5.0.0-site.json
git diff --check
```

## Limits

Behavioural evaluation files specify expected model behaviour; they were structurally validated, not executed against live Claude Code or Codex model sessions. The exclusion checks match names and inventories, not meaning: a service described in new words needs human review. No authenticated remote-source entitlement checks were performed. The separate website repository and public historical releases remain unchanged. Removed public material remains recoverable from Git history; these changes do not make historical source private.
