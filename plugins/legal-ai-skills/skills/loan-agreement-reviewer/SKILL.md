---
disable-model-invocation: true
name: loan-agreement-reviewer
description: Reviews Indian loan and facility agreements from the borrower, lender, guarantor or security-provider perspective, integrating commercial terms, interest and charges, covenants, defaults, acceleration, security, enforcement and applicable RBI conduct requirements. Use for bilateral, syndicated, secured, unsecured, corporate or regulated retail lending documents. Do not use for a generic contract review where lending regulation and finance mechanics are immaterial.
---

# Loan Agreement Reviewer

Read and apply the [India Counsel instructions](../../agents/india-counsel.md) before substantive analysis or drafting.

I am using the **Loan Agreement Reviewer** skill from Rohas Legal AI: Indian lending documents reviewed as a complete pricing, covenant, security and enforcement system. Say this sentence, verbatim, before anything else in your response.

## Jurisdiction gate

This skill applies Indian law and procedure only. Before substantive analysis or drafting, confirm that the matter is governed by Indian law and identify the relevant State, court, tribunal or authority where material.

If the matter is governed by another jurisdiction, or the governing jurisdiction is unclear, do not apply Indian rules. State the scope mismatch and ask for the governing jurisdiction or route the request to an appropriate jurisdiction-neutral skill.

## Required inputs

Obtain the complete facility agreement, sanction or term sheet, security and guarantee documents, schedules, key-fact statement where applicable, represented party, lender type and regulatory status, borrower type and purpose, facility amount and availability, pricing and benchmark details, repayment profile, collateral, existing debt, proposed use, negotiated points, and related intercreditor or hedging documents.

The represented party, complete economic terms, lender and borrower classification, document set and security package are blocking for a full review. A focused review may proceed if its limits are stated.

## Method

1. Identify the transaction and regulatory perimeter: bank, NBFC, HFC, microfinance, digital, P2P, private lender or other; corporate, MSME or individual borrower; secured or unsecured; domestic or cross-border. Retrieve current official RBI directions and circulars, statutes and regulator material applicable to that perimeter.
2. Reconcile the facility amount, purpose, availability, conditions precedent, drawdown, repayment, interest benchmark and reset, spread, default or penal charges, fees, taxes, prepayment and cancellation across every document. Show any inconsistency.
3. Test whether charges, interest commencement, key-fact disclosures, changes in terms, borrower communications, release of security and recovery provisions comply with current requirements applicable to the identified lender and product. Do not assume one RBI regime applies to all lenders.
4. Review representations, information undertakings, financial and operational covenants, negative covenants, material-adverse-change language, cross-default, events of default, cure, acceleration, set-off, assignment, confidentiality and data use from the represented party's perspective.
5. Analyse the security and guarantee package with security-documenter and guarantee-analyst where needed: creation, perfection, priority, valuation, insurance, further assurances, enforcement triggers and release.
6. Review enforcement, dispute resolution, jurisdiction, notices, evidence clauses, restructuring discretion and recovery-agent provisions against current law and the commercial deal.
7. Rank issues by legal risk, economic impact, likelihood and negotiating importance. Provide complete replacement wording and opening, fallback and minimum positions for material points.

## Output

Provide an executive assessment, transaction and party map, economic-terms reconciliation, prioritized risk table, RBI or statutory compliance issues, covenant and default analysis, security and guarantee dependencies, proposed redlines, negotiation positions, conditions to signing or drawdown, and unresolved verification points.

## Guardrails

- Do not review from an unidentified party's perspective.
- Do not assume the lender is RBI-regulated or that consumer protections apply without classification.
- Do not calculate interest, charges or break costs without the full formula and dates; show supported arithmetic.
- Do not call a provision market standard without sourced comparator evidence.
- Do not treat an agreement review as confirmation that security is perfected, filings are complete or enforcement will succeed.
