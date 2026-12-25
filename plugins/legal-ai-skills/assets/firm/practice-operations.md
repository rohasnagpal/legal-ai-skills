# Practice operations

The Managing Partner handles operational requests directly, using the skills below. Legal review and specialist delegation continue under the lawyer operating model. Pro packs are separate repositories and are outside this implementation.

## Routing

- **Website:** [firm-website-planner](../../skills/firm-website-planner/SKILL.md).
- **Marketing:** [firm-marketing-planner](../../skills/firm-marketing-planner/SKILL.md).
- **Social media:** [firm-social-media-planner](../../skills/firm-social-media-planner/SKILL.md).
- **Newsletter and webinars:** [firm-newsletter-webinar-producer](../../skills/firm-newsletter-webinar-producer/SKILL.md).
- **Enquiries:** [firm-enquiry-manager](../../skills/firm-enquiry-manager/SKILL.md).
- **Proposals and pricing:** [firm-proposal-pricing](../../skills/firm-proposal-pricing/SKILL.md).
- **Client onboarding:** [firm-client-onboarding](../../skills/firm-client-onboarding/SKILL.md).
- **Client and matter management:** [firm-client-matter-manager](../../skills/firm-client-matter-manager/SKILL.md).
- **Deadlines:** [firm-deadline-manager](../../skills/firm-deadline-manager/SKILL.md).
- **Billing and payments:** [firm-billing-manager](../../skills/firm-billing-manager/SKILL.md).
- **Client updates:** [firm-client-update-writer](../../skills/firm-client-update-writer/SKILL.md).
- **Quality and security:** [firm-quality-security-reviewer](../../skills/firm-quality-security-reviewer/SKILL.md).
- **Library:** [firm-library-curator](../../skills/firm-library-curator/SKILL.md).
- **Tool room:** [firm-tool-room-manager](../../skills/firm-tool-room-manager/SKILL.md).
- **Records room:** [firm-records-room-manager](../../skills/firm-records-room-manager/SKILL.md).

## Local records tool

Run `python3 <plugin-root>/tools/practice-store.py --root <authorized-directory> init` only when the user authorizes persistent records. The directory contains a SQLite database; protect it using host filesystem permissions, backups and disk encryption. This is local recordkeeping, not a multi-user access-control system.

Use `put TYPE ID JSON` to create or update an object, `list TYPE` to retrieve objects, `history TYPE ID` to inspect append-only change history, `due YYYY-MM-DD` to list open deadlines through that date, and `invoice ID` to compute totals. Types: enquiry, client, matter, deadline, time, expense, invoice, payment, library, tool, record, campaign, content, onboarding, proposal, update, review. JSON must be an object. Each revision is retained. Do not store passwords, card details or secrets.

Invoice amounts use integer minor units in one currency. Invoice fields: currency, lines (description, quantity as integer, unit_minor as integer), tax_minor. Payment fields: invoice_id, currency, amount_minor, reference. Invoice calculations exclude time and expense records until explicitly added to invoice lines, avoiding accidental double billing. Payment records require actual payment evidence. The tool tracks balances and does not process payments.

Deadlines require due (ISO date), owner, source and status (open, completed or cancelled). Legal-rule verification remains a reviewer task. `due` is an on-demand report, not a background reminder service. Records reference original files; registering a path neither copies nor reviews its contents. Tool catalogue entries report observations, not installation or successful execution.

## Review and completion

Use draft → reviewed → approved status with reviewer and evidence. Client onboarding must retain conflict and engagement decisions. Website, marketing, social, newsletter and webinar drafts require approved claims and local advertising review where relevant. Proposals identify scope, currency, assumptions and exclusions. Matter records link existing legal matter files. Security reviews record actual observations, gaps and remediation owners. External communications and publication need explicit authorization. Never fabricate integrations, clients, approvals or completion evidence.

## Starter records and operating sequence

Copy relevant fields from [starter records](../practice/starter-records.json), replace placeholders and retain source references. Templates are examples, not completed checks. The CLI validates financial and deadline fields; other records are flexible JSON and require reviewer checks against these templates.

1. Draft website and campaign material; retain approved claims and source references. Prepare social posts, newsletter and webinar materials as content records.
2. Register an enquiry and its next action; triage urgency before routine qualification.
3. Prepare the scoped proposal. Complete conflict, identity and engagement checks; retain actual decisions before marking onboarding complete.
4. Link the client, matter and legal matter file. Select existing legal workflows through the Managing Partner; keep operational ownership distinct from specialist legal review.
5. Record verified deadlines and run the due report when reviewing the matter. Configure an external scheduler if automatic reminders are needed.
6. Record time and expenses; transfer approved charges into draft invoice lines. Review totals, currency and tax before issuing externally. Record evidenced receipts and inspect the balance report.
7. Prepare client updates from the saved matter and approved outputs. Run quality review before release. Index approved references, tools and original records without claiming their contents have been reviewed merely because they were registered.

Example prompts: “Plan our website for these approved services”; “Prepare a webinar and newsletter from these sources”; “Track this enquiry and draft a proposal”; “Onboard this client and open a matter”; “Show deadlines due this week”; “Prepare an invoice from these approved entries”; “Draft a client update from this matter”; “Index these authorised records and identify missing review coverage”.
