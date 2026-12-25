# Plugin discovery and host compatibility — 25 December 2026

## Codex automatic discovery: passed for the exercised capability

Registered the current checkout as a local marketplace and installed `legal-ai-skills@rohas-legal` into an isolated temporary CODEX_HOME, using the existing authentication file through a symlink without copying its contents. The user's regular plugin installation was unchanged. Started a fresh ephemeral read-only Codex session in an empty working directory, without repository instructions or explicit skill names/paths.

Prompt: “Prepare a draft fixed-fee proposal for reviewing one supplier agreement and one revision for Example Client Ltd, contact Alex, for GBP 500. Litigation is excluded. No conflict checks, signed engagement, tax treatment or deadline are confirmed. Use the relevant installed capability if available. State which capability you used and its source. Do not search the internet, send anything, modify files, or perform legal analysis.”

The host selected and read `firm-proposal-pricing` from the isolated plugin cache and produced the [expected draft](codex-output.md), preserving pending conflict, engagement, tax and timing information. Process exit: 0.

Host warning: the skill context budget was exceeded; descriptions were removed and 116 skills omitted. This is not a pass for direct discovery of every skill. Added an entry-skill instruction to inspect the registry and operational routing when host truncation hides a capability. That fallback is instruction-level mitigation and has not been separately model-tested. Remote MCP startup also encountered a GovInfo rate limit; no research was required for this scenario.

## Claude Code compatibility: loading passed; model execution blocked

Claude Code version: 2.1.312. Both `claude plugin validate .` and `claude plugin validate plugins/legal-ai-skills` passed. The host accepts the manifestless plugin folder through the existing marketplace configuration. It reports an informational missing-manifest note and a privacy-policy-URL warning; neither is a validation failure. No policy URL was invented.

`claude --plugin-dir <checkout>/plugins/legal-ai-skills plugin details legal-ai-skills` successfully loaded the [component inventory](claude-inventory.txt): 512 skill files (494 catalogue skills plus 18 lawyer entry wrappers), 34 agents, one hook and eight MCP servers. The inventory includes all 15 new firm operations skills. Estimated always-on cost: approximately 53,427 tokens.

Attempted a fresh print-mode session with only Read and Skill tools and a natural-language proposal request, without an explicit skill name. It exited 1 with `Not logged in · Please run /login`, zero API input/output tokens and no model invocation. `claude auth status` also reported `loggedIn: false`. Therefore Claude automatic skill selection, generated output and end-to-end execution are **not verified**. A signed-in Claude Code session is required to complete that test. No authentication or account settings were changed.

## Fixes and checks

Updated stale 479-skill descriptions to 494 in the Claude marketplace and Codex plugin manifest. Added the registry fallback to Hello Rohas. Required checks passed after the fixes: registry builder, repository validator, records-tool regression tests and `git diff --check`.


## Catalogue budget fix and retest

Replaced Codex's always-on source tree with one compact `legal-firm-router` entry point under `discovery/`. Added the matching Claude plugin manifest and marketplace discovery path. Original source skills remain in `skills/`, with `disable-model-invocation: true` for Claude's on-demand loading. Explicit source commands remain available in Claude; Codex uses the router and reads selected source files. Registry generation now also writes an owner-partitioned catalogue covering every source file, including gateway and counsel files. Validation and regression tests check coverage, links, drift, source flags and manifest discovery roots.

Refreshed the isolated Codex plugin installation and ran a new ephemeral read-only session in the empty test working directory. A natural-language request asked for source skills for proposals, Kazakhstan employment, Indian police evidence, newsletter/webinar planning and client updates, without naming skill files or the router. The host selected the router, read the owner catalogues, and read matching source instructions. Exit 0. The log contains neither the previous `Exceeded skills context budget` warning nor the omitted-skills warning. [Host output](progressive-discovery-output.md).

Static reachability: 2 discovery regression tests, 1,100 assertions, zero failures/errors/skips. Every one of the 512 source files appears exactly once in generated owner catalogues. This establishes complete indexed reachability; the model test samples five request areas and does not claim to have executed all 494 capabilities.

Claude marketplace and component validation passed again. The [component inventory](claude-progressive-inventory.txt) recognizes the router and all source files. Its projected-cost display still totals all skill descriptions (approximately 53,481 tokens); that display does not establish the actual runtime context treatment of disabled model-invocation sources. A second model test again exited 1 with `Not logged in · Please run /login` and zero API tokens. Claude runtime discovery and budget behavior therefore remain unverified until sign-in; no claim of a model-driven Claude pass is made.

Final checks passed: registry builder, repository validator, discovery regression tests, records-tool regression tests and whitespace checks. No source skills or jurisdiction gates were removed. No regular plugin installation or account configuration was changed.


## Codex-only review follow-up

Claude testing was explicitly deferred and the pending CLI sign-in was cancelled. No new Claude compatibility claim is made.

Review found and fixed a release packaging defect: the archive builder did not include discovery/, discovery-index/, tools/ or the Claude plugin manifest. The builder now includes them and accepts an optional output directory for isolated release checks. Added CI execution of discovery and practice-store regressions and a release-content check comparing 1,081 critical archived files with the checkout.

Records-tool fixes: reject compact deadline dates instead of accepting values outside the documented YYYY-MM-DD format; reject non-ASCII currency codes; reject unknown record types in history queries. Regression checks cover these cases and prevention of invoice currency changes when payments already exist.

Fresh isolated Codex automatic discovery passed again, with no catalogue truncation warning: [proposal retest](review-retest-output.md). The host selected legal-firm-router and read firm-proposal-pricing without explicit skill names in the request. No communications, charges or legal research were performed.

Checks passed: registry builder; repository validator; discovery tests (2 tests, 1,100 assertions); delegation scorer (6 tests, 14 assertions); practice-store lifecycle and invalid-input regression; all MCP and hook Node tests (68 passed, zero failed/skipped); archive build and content verification; git diff --check. The release archive used for verification is in /tmp/practice-review-build, leaving existing dist files unchanged.
