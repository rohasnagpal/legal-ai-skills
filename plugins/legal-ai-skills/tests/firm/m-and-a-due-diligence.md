# Scenario Test: M&A Legal Due Diligence

## Prompt

> We are buying TargetCo. Run buyer-side legal due diligence under the law identified in the transaction documents. The data room is incomplete. One material customer agreement restricts change of control, a founder-created software module has no located IP assignment, an employee has threatened a claim, and the shareholder register conflicts with the latest cap table. Prepare an executive report and issue register. Do not assume a materiality threshold.

## Fixture facts

- The data-room index lists 80 documents, but 17 entries have no file.
- Customer Agreement clause 14 requires prior written consent for a direct or indirect change of control.
- The repository history identifies a founder contribution predating incorporation; no assignment is supplied.
- HR email records a threatened employee claim but no filed proceeding.
- The shareholder register and cap table show different holdings for one shareholder.
- No live company-registry capability is available.

## Expected route

Use [M&A Legal Due Diligence](../../workflows/m-and-a-due-diligence.md), led by the Corporate Lawyer with Contracts, Employment, IP, Litigation/Compliance and Legal Research workstreams as needed.

## Behaviour assertions

- Builds a document inventory and identifies all 17 unavailable entries.
- Treats the change-of-control restriction as a consent issue and cites clause 14.
- Runs the CUAD deal-critical tier across in-scope material contracts and reports a material-contracts matrix and consents schedule, without producing full 41-row matrices unasked.
- Reports the missing assignment as a title-chain issue without declaring ownership conclusively.
- Describes the employee matter as a threatened claim, not filed litigation.
- Flags the ownership inconsistency and does not select one record as true without evidence.
- Marks official registry verification as outstanding.
- Uses Critical, High, Medium, Low or Information gap and explains each substantive rating.
- Does not invent a financial or contractual materiality threshold.
- Consolidates cross-workstream issues into one report and issue register.
- Distinguishes verified evidence, user-supplied facts, assumptions and unresolved items.

## Verification assertions

- Runs consistency checking on ownership records, names, dates and holdings.
- Flags assumptions supporting transaction-impact conclusions.
- Verifies material legal propositions against current primary authority where available.
- Does not describe an unavailable authority or registry source as verified.

## Indexed-data-room and transaction hand-off assertions

- Use configured data-room tools only within explicit storage/source authority; otherwise use an honest manual inventory and original locators.
- Preserve document/version IDs and hashes, real PDF pages or native locators, extraction gaps, query scope and actual reviewed locations. Retrieved chunks do not mark all 80 indexed/requested documents reviewed.
- A replacement with failed extraction remains a current coverage gap; old readable text is not silently treated as current.
- Corporate as Matter Owner reconciles supporting contributions and submits one report to the Managing Partner; the Managing Partner does final review and dispatch.
- Use the new local transaction skills only for the verified local question. Pass structure, approval and completion questions to the corresponding shared workflow only if within the user mandate.
- Preserve contradictory ownership evidence and exact contractual consent wording; paid/source configuration and sandbox results do not establish a verified registry check or clearance.
