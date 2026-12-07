# M&A Legal Due Diligence

## Trigger and objective

Use for buyer-side, seller-side or lender-focused legal due diligence on an acquisition, investment, merger or comparable transaction. Identify evidence-supported legal risks and information gaps, explain transaction impact, and recommend practical action without inventing materiality.

## Required inputs

- represented party and diligence perspective;
- target entity and transaction type;
- relevant jurisdictions and material dates;
- scope, exclusions and user-approved materiality criteria;
- available transaction documents or access to an authorised document source.

Optional inputs include the term sheet, transaction timetable, data-room index, request list, risk appetite, reporting format and prior diligence.

## Branches

- **Buyer-side:** red flags and transaction responses.
- **Seller-side (vendor diligence):** disclosure readiness and remediation.
- **Lender-side:** credit and security risks.
- **Scope tier:** red-flag only, or full report, as agreed.

The Matter Owner chooses the branch and records it in the matter record.

## Matter Owner and team

The [Corporate Lawyer](../agents/corporate-lawyer.md) leads. Use the [Contracts Lawyer](../agents/contracts-lawyer.md), [Employment Lawyer](../agents/employment-lawyer.md), [IP Lawyer](../agents/ip-lawyer.md), [Litigation Lawyer](../agents/litigation-lawyer.md), [Compliance Lawyer](../agents/compliance-lawyer.md) and [Legal Research Lawyer](../agents/legal-research-lawyer.md) where the scope requires them.

Core skills are [m-and-a-diligence-checker](../skills/m-and-a-diligence-checker/SKILL.md), [cap-table-analyst](../skills/cap-table-analyst/SKILL.md), [contract-reviewer](../skills/contract-reviewer/SKILL.md), [ip-portfolio-analyst](../skills/ip-portfolio-analyst/SKILL.md), [litigation-strategy-planner](../skills/litigation-strategy-planner/SKILL.md) and [regulatory-applicability-analyst](../skills/regulatory-applicability-analyst/SKILL.md). For an Indian target, invoke `legal-ai-skills:india-counsel` and use `legal-ai-skills:labour-compliance-checker` where employment compliance is in scope. Select additional skills only for issues actually in scope.

## Helpful capability categories

- [document sources](../integrations/document-sources.md) for the data room;
- [local data-room ingestion and retrieval](../integrations/data-room.md), when the user authorises persistent storage: inventory, immutable versions, cited chunks, access scope and extraction gaps;
- [company registries](../integrations/company-registries.md) for official entity and filing checks;
- [email and calendar](../integrations/email-and-calendar.md) for authorised instructions and deadlines;
- [GitHub](../integrations/github.md) for software ownership and licence diligence;
- [legal research](../integrations/legal-research.md) for material legal propositions.

## Execution sequence

1. Confirm perspective, jurisdiction, target, transaction type, scope and materiality criteria. If none are supplied, use no invented threshold: report significance qualitatively and ask the user to set one where needed.
2. Locate the documents. If none are accessible, request upload or an available connected source and stop document-dependent conclusions.
3. Build the document inventory against the expected request list, including source, document/version ID, fingerprint, date, signed/draft status, missing schedules, extraction status and review owner. When persistent local storage is expressly authorised and configured, use `get_data_room_status`, scoped ingestion and the coverage/inventory tools; otherwise maintain the same evidence fields manually from accessible files. Do not claim an unconfigured service ran.
   - Use targeted, permission-scoped `search_data_room` queries and exact chunk reads; retain the real PDF page or native paragraph/row/slide locator. Record what was actually retrieved and reviewed, separately from what was indexed. Search silence, deferred files and failed/OCR extraction are gaps, not proof of absence.
   - Set a review baseline and use current manifests/versions. If a document changes, identify affected findings and re-review them; do not silently answer from a superseded readable version. Give each supporting lawyer only its authorised evidence scope; sharing a host principal does not establish agent isolation.
4. Corporate workstream: structure, capitalization, governance, filings, approvals, related parties and closing authority.
5. Contracts workstream: material agreements, change of control, assignment, termination, exclusivity, indemnity, liability and consent requirements. Run the CUAD contract sweep in m-and-a-diligence-checker across the agreed material-contracts scope and produce the material-contracts matrix and consents schedule.
6. Employment workstream: key personnel, terms, disputes, benefits, restrictive covenants and compliance.
7. IP workstream: ownership, assignments, licences, registrations, repositories and open-source issues where relevant.
8. Litigation and compliance workstreams: disputes, investigations, orders, licences, regulatory exposure and data/privacy issues.
9. Legal Research workstream: verify only material legal propositions requiring external authority.
10. Select the task-specific US/UK/Singapore transaction skills from the jurisdiction maps for governance, contracts, IP, employment, approval screens or registry reconciliation where the issue is actually in scope. Existing general applicability skills remain the route when the task or local nexus is unclear.
11. Feed proposed structure questions into [Cross-Border Merger and Restructuring](cross-border-merger-and-restructuring.md), approval/consent findings into [Transaction Approvals and Consents](transaction-approvals-and-consents.md), and accepted conditions/actions into [Completion and Post-Completion Integration](completion-and-post-completion-integration.md). These are hand-offs for the requested phase, not a requirement to run every workflow or a declaration that a deal is feasible or complete.

Steps 4–8 may run in parallel where supported. Each workstream must use the same document inventory, scope, severity definitions and finding schema.

## Consolidation

The Corporate Lawyer as Matter Owner accepts and reconciles cross-functional contributions, removes duplicates, identifies contradictions and links related issues, then sends one consolidated work product to the Managing Partner for final review. Each finding must state:

- ID, area and issue;
- severity: Critical, High, Medium, Low or Information gap;
- evidence with document, page, clause or registry locator;
- legal and business impact;
- recommended pre-signing, closing, drafting, indemnity, price, remediation or post-closing action;
- owner, status and verification state.

Critical means a potentially transaction-blocking or fundamentally value-altering issue on the available evidence. High means material exposure requiring a transaction response. Do not upgrade a finding solely because evidence is missing; use Information gap unless the supported consequence independently warrants another rating.

## Review checkpoints

1. Scope, materiality and side confirmed before review starts.
2. Data-room inventory reconciled against the expected request list and extraction/retrieval/review coverage disclosed before findings are graded; indexing is not complete substantive review.
3. Each workstream's contribution checked against its request before consolidation.
4. Consolidated issue register reviewed before the executive report, with a recheck for replaced/superseded versions and outstanding registry/legal verifications.

## Verification

Run [consistency-checker](../skills/consistency-checker/SKILL.md) across ownership, dates, names and amounts; [assumption-flagger](../skills/assumption-flagger/SKILL.md) on conclusions; and [authority-validator](../skills/authority-validator/SKILL.md) where law is material. Use [citation-integrity-checker](../skills/citation-integrity-checker/SKILL.md) or [adversarial-reviewer](../skills/adversarial-reviewer/SKILL.md) when proportionate.

## Escalation to human review

Escalate to the client or a qualified lawyer: Critical findings that may block the deal, ownership inconsistencies, any finding relying on unverified registry data, and price or indemnity recommendations.

## Deliverable

Use the [due diligence report template](../assets/firm/due-diligence-report-template.md) and [issue register](../assets/firm/issue-register-template.md). Include an executive summary, red flags, detailed findings, source references, recommended actions, unresolved items and verification status.

## Fallback behaviour

Without subagents, execute workstreams sequentially and preserve their headings. Without integrations, work from supplied files. If a registry or live legal source is unavailable, continue where possible and identify the exact outstanding check. Never treat absence from the supplied data room as proof that a document or liability does not exist.
