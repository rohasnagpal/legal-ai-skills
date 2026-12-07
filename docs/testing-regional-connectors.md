# Testing US, UK and Singapore connectors

## Local verification

Run:

```sh
node --test plugins/legal-ai-skills/mcp/*.test.mjs plugins/legal-ai-skills/hooks/*.test.mjs
ruby scripts/build-skill-registry.rb
ruby scripts/validate.rb
```

`regional-connectors.test.mjs` exercises public tool dispatch, request paths and authentication headers with mocked HTTP responses, provider failure handling, sandbox/production distinctions, paid-fetch gates, public archive consent, account-contract allowlists, missing credentials, secret redaction, response bounds, Singapore time boundaries, SSRF rejection and Find Case Law UUID/hash/locator extraction. Both existing MCP process tests verify new tools are discoverable.

## Live public-source checks

Use one bounded ACRA query against an identified official dataset, one Find Case Law judgment and one permitted Singapore judgment. SSO retrieval must occur within 03:00–07:00 Singapore time. Log source, actual request, response status, data/version date and access limits. Do not bypass automated-access challenges or interpret a blocked request as absence of records.

## Authenticated acceptance checks

Configure keys through the host environment and confirm `get_regional_connector_status` reports configuration presence without exposing credentials. Then test each service independently:

- Congress: known bill, actions and dated text-version links; verify a proposed bill is not labelled enacted.
- USPTO: known public application and trademark serial; keep ODP and TSDR credentials separate.
- FCA Register: known FRN, permission and restriction records; verify actual provider success/error codes from the signed-in documentation.
- FCA Handbook: verified current provision contract; check returned source date and rejection of historical assumptions.
- ACRA Marketplace: each subscribed operation, exact UEN/document identifier and actual provider error codes; explicit approval before consuming credits.
- IRAS: complete approved sandbox tests first. Confirm warning/non-registration versus failed request. Never run tests against production.
- PACER: QA token against QA test data. Production is billable and must not be exercised without express approval.
- RECAP: existing record and fetch-status retrieval first. An actual paid fetch additionally needs explicit charge/public-archive consent, environment opt-in and a confirmed public unrestricted document. Do not disable MFA or weaken account security to make it work.

Record endpoint/version, account entitlement, request/result IDs, exact coverage and unresolved issues without storing credentials. Mock pass results do not establish live availability, permitted reuse, legal correctness or authentication. The account-dependent services cannot be declared connected until these checks succeed in the user's authorised environment.

## Recorded checks — 7 December 2026

Repository validation, all 49 bundled Node tests, six delegation scorer tests (14 assertions), ZIP integrity and inclusion of the new modules passed. These are software checks, not live model behavioural evaluations.

Actual adapter calls successfully retrieved one ACRA open-data record, a bounded Find Case Law judgment extract with a content hash, and a bounded Singapore eLitigation public judgment extract. The initial Singapore extraction failed on the site's nested container; the parser was corrected, regression-tested and the actual request then passed. No case facts or personal data from these checks were saved in the repository.

ACRA's separate metadata endpoint and the USPTO specification endpoint returned HTTP 403 in this environment. The public USPTO Swagger webpage returned an HTML application rather than a machine-readable specification. No access controls were bypassed. Account-dependent services were tested with mocks only; no paid request or taxpayer lookup was executed. SSO automated retrieval was not exercised outside its permitted time window.
