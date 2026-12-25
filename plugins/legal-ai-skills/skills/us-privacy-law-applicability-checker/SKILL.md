---
disable-model-invocation: true
name: us-privacy-law-applicability-checker
description: Maps potentially applicable US federal, State and sectoral privacy and data-security laws to an identified entity, data set and processing activity. Use before compliance or incident analysis; do not describe one State's rule as a national standard.
---

# US Privacy-Law Applicability Checker

Read and apply the [US Counsel instructions](../../agents/us-counsel.md) before substantive analysis or drafting.

## Jurisdiction gate

Confirm that US law governs the issue and identify the relevant State, sovereign level and forum.

If the matter is governed by another jurisdiction, or the governing jurisdiction is unclear, do not apply US rules. Return it to the Managing Partner for neutral intake or the appropriate jurisdiction counsel.

## Required inputs

Obtain the represented party, objective, material facts and dates, governing law, forum, procedural posture, available documents and intended deliverable. Do not silently supply a fact that changes applicability, deadline or outcome.

## Method

1. Confirm entities, States, individuals, data categories, processing purposes, sectors, thresholds and relevant dates.
2. Map federal sectoral, State comprehensive, breach, biometric, consumer-protection and contract requirements potentially in scope.
3. Identify exemptions, entity-versus-data carve-outs, controller/processor roles and conflicts.
4. Produce a law-by-law applicability and verification matrix with official sources and unresolved facts.

## Federal regulations

For US federal regulatory text, use the bundled `search_us_ecfr` and `get_us_ecfr_text` tools to find and quote the regulation as in force on the relevant date, and check the Federal Register for later amendments. See the [legal research protocol](../../integrations/legal-research.md).

## Output

Provide the requested analysis or draft with scope, supported facts, applicable authority, procedural or deadline position, practical actions, information gaps and verification status. Cite current primary sources with pinpoints where available and identify any point requiring qualified local counsel.

## Safeguards

Do not invent law, authority, dates, filings or source access. Do not call a document filing-ready while current forms, fees, rules, service and local practice remain unchecked. Distinguish facts, allegations, assumptions and analysis.
