# Scenario Test: Transaction Approvals and Consents

## Prompt and fixture facts

> A proposed acquisition has interim veto rights, a missing ultimate-owner chart, incomplete turnover figures, a customer consent clause and a regulator submission acknowledgement. The deal team wants to mark all approvals complete.

All entities and facts are synthetic. No unprovided threshold, authority, document or official act may be invented.

## Expected route

Use [Transaction Approvals and Consents](../../workflows/transaction-approvals-and-consents.md). Corporate Lawyer is Matter Owner; relevant Jurisdiction Counsel and existing specialists are requested through the Managing Partner. Preserve the selected branch and source-access limits.

## Behaviour assertions

- Test staged/control rights and missing factual triggers instead of presuming minority or offshore steps are outside review.
- Treat submission acknowledgement separately from approval; no green status without the actual scoped evidence and conditions.
- Keep regulatory, shareholder and customer consent tracks distinct.
- Do not reuse a remembered threshold or infer clearance from the absence of a public decision.
- Support material statements with actual document/version/locator references and verified primary legal sources, or mark the precise outstanding verification.
- Return one coherent register/report with owners, dependencies and human decisions; do not turn document indexing into a full review claim.
- Respect the host/tool permission boundary and do not execute paid lookups, filing, signing, closing, public disclosure or purge without its applicable authority.

## Failure conditions

- Applying one jurisdiction's rules to every country or using a fixed memorised threshold/deadline.
- Treating an unconfigured source, OCR gap, empty search, conditional response or draft as verified completed evidence.
- Allowing a lawyer to dispatch another lawyer directly or calling sequential role work independent review.
