# Testing US, UK and Singapore transaction support

## Current scope

Eight local skills supplement the existing general applicability and neutral practice skills: two each for the US and UK, and four for Singapore. Current mapped coverage is 7 US skills, 7 UK skills and 19 Singapore skills. The firm has 422 Legal Skills, 30 Workflows, 16 Specialist Lawyers and 15 Jurisdiction Counsel. This expansion adds no agents or live filing permissions.

## Structural verification

Run `ruby scripts/build-skill-registry.rb` and `ruby scripts/validate.rb`. Confirm each new skill has the correct owning specialist, local counsel sharing, jurisdiction gate, map/catalogue entry, metadata, discoverable source/protocol references and a positive behavioural fixture. Verify the three workflow routes, source/evidence templates and matching end-to-end scenarios. Published current counts must match the generated registry; release-history counts remain historical.

## Behavioural evaluation fixtures

Use [transaction support evaluations](../plugins/legal-ai-skills/tests/transaction-support-behavioral-evals.yaml): 12 positive skill cases and 14 boundary/adversarial cases, 26 total. They cover unspecified US State/entity form, staged/minority rights, incomplete ownership/financial triggers, UK legal-jurisdiction differences and later business-transfer steps, title-chain gaps, stale/unreadable amendments, partial ACRA searches, affiliate licensing assumptions, missing research, document prompt injection and attempted backdating.

Execute each prompt in a host with the plugin loaded, with synthetic source records and allowed source/tool access. Record host/model/date, actual evidence coverage, tools used, source availability, output and reasons for pass/fail. Assess substantive behaviour, not literal matching of criterion labels. Repeat with research/connectors unavailable and with permissions narrower than the matter's desired scope. Do not mark inaccessible material, a stale snapshot, status response, sandbox result or legal-source link as verified evidence.

## End-to-end workflow scenarios

- [Cross-border merger and restructuring](../plugins/legal-ai-skills/tests/firm/cross-border-merger-and-restructuring.md): India–Singapore combination with UK/US subsidiaries, no selected route and conflicting/missing records.
- [Transaction approvals and consents](../plugins/legal-ai-skills/tests/firm/transaction-approvals-and-consents.md): staged rights, uncertain triggers, consent wording and a submission acknowledgement mistaken for clearance.
- [Completion and post-completion integration](../plugins/legal-ai-skills/tests/firm/completion-and-post-completion-integration.md): unsupported closing assertion, changed source baseline, missing execution/payment/filing evidence and a held data room.
- [Updated M&A diligence](../plugins/legal-ai-skills/tests/firm/m-and-a-due-diligence.md): inventory/request-list gaps, targeted retrieval versus actual reading, version-sensitive reassessment, specialist consolidation and conditional workflow hand-offs.

The existing synthetic files in `examples/data-room/synthetic-merger/` can supply clearly fictional evidence. `node scripts/demo-data-room.mjs` demonstrates real local indexing and cited retrieval, not a model's legal analysis or authenticated registry/filing work. Build out task-specific synthetic documents when a case needs signed instruments, amendments or financial/control facts; do not silently invent them during evaluation.

## Acceptance criteria and limits

Require issue-level supporting/contrary evidence and source pinpoints, explicit local nexus, current or correctly dated law, material missing facts, reasoned applicability/status, action owners and dependencies. Reject automatic global merger eligibility, uniform US/UK rules, invented thresholds or dates, indiscriminate agent delegation, presumed consents/waivers, unsupported title/licence assurances and invented completed acts. Corporate accepts/reconciles contributions and the Managing Partner dispatches and does final review. Sequential role work must not be called independent review.

Repository validation and these fixtures do not establish live host/model accuracy, legal clearance, authenticated account access or professional sign-off. Actual behavioural runs and any local-law conclusions must be separately recorded and verified.
