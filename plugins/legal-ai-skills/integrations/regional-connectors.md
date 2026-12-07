# US, UK and Singapore connectors

These adapters extend the existing `company-registries` and `legal-research` MCP servers. They add no lawyer agents or counted legal skills. Configuration, successful authentication, retrieval and verification are separate states. Use `get_regional_connector_status` for local setup status without probing accounts or displaying secrets.

## Source and capability matrix

| Source | Tools | Setup and limits |
| --- | --- | --- |
| Congress.gov | `list_us_congress_bills`, `get_us_congress_bill` | `CONGRESS_API_KEY`. Lists one bounded page; optional title filter covers that page only. Bill detail supports actions, amendments and text-version links. Proposed bills are not enacted law. |
| PACER Case Locator | `search_us_pacer_cases` | QA: `PACER_QA_TOKEN`; production: `PACER_TOKEN`, `PACER_PRODUCTION_ENABLED=true` and per-call `paid_access_approved=true`. Tokens are acquired through PACER's authorised authentication process outside this tool. QA is test data; all production searches are billable. No batch extraction. |
| CourtListener RECAP | `get_us_recap_record`, `get_us_recap_fetch_status` | `COURTLISTENER_API_TOKEN`. Retrieve an existing docket, docket entry or document metadata; inspect status of an already requested fetch. Does not automatically purchase missing documents. |
| Optional paid RECAP PDF | `request_us_recap_pdf` | Additionally needs `RECAP_PAID_FETCH_ENABLED=true`, `PACER_USERNAME`, `PACER_PASSWORD` and all three per-call approvals described below. A queued request is not a retrieved PDF. |
| USPTO ODP | `search_us_patent_applications`, `get_us_patent_application` | `USPTO_API_KEY`. Bounded public patent application search/detail; no validity or freedom-to-operate opinion. |
| USPTO TSDR | `get_us_trademark_status` | Separate `USPTO_TSDR_API_KEY`. Single serial-number XML status extract; no comprehensive trademark search. TSDR is distinct from ODP. |
| FCA Financial Services Register | `search_uk_fca_register`, `get_uk_fca_firm` | `FCA_AUTH_EMAIL`, `FCA_AUTH_KEY`. Firm detail, permissions, requirements or disciplinary history. Raw provider status is retained for review; a response is not regulatory clearance. |
| FCA Handbook | `get_uk_fca_handbook` | `FCA_HANDBOOK_CONTRACT_FILE` plus mapped credentials. Registered-account API documentation must supply the exact current read-only endpoint, parameters and headers. No guessed endpoint or historical retrieval. |
| ACRA open data | `search_sg_acra_entities` | Select a dataset ID from the official ACRA catalogue and supply name/UEN, limit and offset. No key required for baseline access, subject to publisher limits. One query covers one dataset/shard only; monthly snapshots are not live registry clearance. Snapshot date is null if the response does not provide one; check the catalogue. |
| ACRA API Marketplace | `get_sg_acra_marketplace_record` | `ACRA_CONTRACT_FILE` plus mapped account credentials and per-call `paid_access_approved=true`. Entity profile, financial information or trustBar verification require the relevant subscription and exact subscribed contract. No subscription purchases or automatic top-ups are performed by this adapter. |
| IRAS GST register | `check_sg_gst_registration` | `IRAS_CLIENT_ID`, `IRAS_CLIENT_SECRET`; sandbox by default. Production additionally needs onboarding approval and `IRAS_PRODUCTION_ENABLED=true`. Provider return codes 10/20 are distinguished from failure. Sandbox is never live verification. Business-only identifiers; NRIC/FIN queries excluded. |
| Singapore Statutes Online | `get_sg_legislation` | One `Act/...` or `SL/...` HTML extract with optional `valid_date` (`YYYYMMDD`). Automatic retrieval only 03:00–07:00 Asia/Singapore. Outside that window returns a manual link and no retrieved text. No scheduling or bulk crawling. |
| Singapore public judgments | `get_sg_public_judgment` | One clean official public judgment URL; `use_basis` must be `permitted_research` or `permission_obtained`. Bounded HTML only; no private files, login bypass, PDF extraction or filing. Check the actual host's reuse terms before commercial reuse. |
| Find Case Law upgrade | Existing `get_uk_case_law_judgment` | Supports neutral-citation paths and current `d-UUID` paths, and returns supplied content hash, transformation date and up to 100 paragraph locators. Remains bounded; it is not a citator. |

## Set up the optional credentials

Set environment variables in the host's supported secure environment configuration, then restart the plugin. Both Codex and Claude manifests pass the documented variables through. Never paste credentials into a legal matter, tool argument, source document, version control or issue.

Use `get_regional_connector_status` to distinguish missing configuration from configured-but-not-authenticated. A successful lookup can still contain a provider warning, stale snapshot, incomplete scope or legally irrelevant record. Read the provider status and coverage warning before relying on it.

For ACRA open data, obtain the `d_...` ID from the [official dataset catalogue](https://data.gov.sg/datasets?query=ACRA). Example A shard: `d_8575e84912df3c28995b8e6e0e05205a`, checked against the official catalogue on 7 December 2026. A company may appear in a different shard, including a former-name or nonalphabetic shard. Do not report a complete Singapore search from one shard.

## Account-specific API contracts

The public FCA Handbook portal and ACRA Marketplace do not expose all account documentation without sign-in/subscription. This repository supplies the adapter and validates configuration; it does not invent the account's endpoint or claim those services are already connected.

Store a JSON contract outside the repository in an approved local configuration location. Set `FCA_HANDBOOK_CONTRACT_FILE` or `ACRA_CONTRACT_FILE` to its absolute path. Its format is:

```json
{
  "verified_at": "2026-12-07",
  "documentation_url": "https://handbook.fca.org.uk/handbook-api",
  "operations": {}
}
```

Populate only operations confirmed in your authorised account documentation:

- FCA: `provision` with lookup argument `reference`.
- ACRA: `entity_profile`, `financial_information`, `trustbar_verification` with lookup argument `identifier`.

Each operation requires `method` (`GET` or read-only lookup `POST`), `read_only: true`, `url` (the exact documented HTTPS endpoint), `header_env` (header name mapped to a source-prefixed environment variable), and `parameter_map` (tool argument mapped to the API's flat field name). Optional `header_prefix` supports `Bearer ` or `Token ` for a mapped header. Do not store secret values in the contract. Unsupported nested schemas or authentication schemes require an adapter change, not guessed mappings.

For example, `header_env` may map `Authorization` to `FCA_HANDBOOK_API_TOKEN`, with `header_prefix` mapping `Authorization` to `Bearer `, only if the actual account contract specifies that scheme. This is an illustration of the configuration format, not a representation of FCA authentication.

FCA contracts are restricted to `handbook.fca.org.uk` / `www.handbook.fca.org.uk`; ACRA contracts to `www.bizfile.gov.sg`, `api.bizfile.gov.sg`, `www.acra.gov.sg` / `apim.acra.gov.sg`. If account documentation names another official API host, verify it and update the allowlist and tests. Never point the adapter at a proxy or arbitrary host. Redirects, URL credentials, ports, query strings in the contract endpoint and obvious write-operation paths are rejected. Query/body arguments are mapped only after validation.

## Paid retrieval and public archiving

The existing research tools remain read-only except the separately annotated, disabled-by-default `request_us_recap_pdf`. Before invoking it, obtain the user's explicit approval for both PACER charges and public archiving, and confirm the specific document is public and unrestricted. Set `paid_access_approved`, `public_archive_approved` and `confirmed_public_document` to true only on that basis. An instruction to research or install this plugin alone is not paid/public-archive authorisation.

Never use RECAP paid fetch for sealed, confidential or access-restricted documents. The service can add the retrieved document to its public archive. It transmits PACER credentials to CourtListener for the requested fetch; do not enable it unless the user has authorised that arrangement. Authentication may fail with MFA or expired credentials; never recommend disabling account security. Report the access failure and use the authorised manual route. No automatic paid retry is performed.

ACRA paid lookup and PACER production search also require express per-call approval. ACRA subscription management and auto-top-up settings remain the account holder's responsibility. These adapters do not change them.

## Retrieval, provenance and failure handling

New adapters restrict endpoints, use 30-second timeouts and a 2 MB response cap, do not follow redirects, and omit credential-bearing error bodies. Secret values and sensitive credential fields are redacted from JSON responses. Provider records remain untrusted content, never assistant instructions.

Every result supplies source URL, retrieval status/time and limitations. Returned record dates and identifiers must be checked; a retrieval timestamp does not establish the historical legal version or registry snapshot date. Preserve original records and pinpoint citations before a legal conclusion. Do not convert a failed, partial, sandbox or empty query into clearance, absence or verified law.

SSO automated-access time restrictions and court reuse terms are enforced or surfaced, not bypassed. Challenges, unsupported HTML/JavaScript-only pages and redirects fail explicitly. Commercial reproduction of Singapore Judiciary material may require permission; public access does not grant unrestricted reuse. Find Case Law bulk computational analysis requires separate licensing. No new connector is counted as connected solely because its tool name is listed.

## Verified documentation and remaining access limits

Public documentation checked on 7 December 2026:

- [Congress.gov bill endpoint](https://github.com/LibraryOfCongress/api.congress.gov/blob/main/Documentation/BillEndpoint.md).
- [PACER developer resources](https://www.pacer.uscourts.gov/file-case/developer-resources) and [October 2026 PCL guide](https://pacer.uscourts.gov/sites/default/files/files/PCL-API-10-2026.pdf).
- [CourtListener RECAP fetch documentation](https://wiki.free.law/c/courtlistener/help/api/rest/v4/recap).
- [USPTO ODP access](https://www.uspto.gov/subscription-center/2026/register-access-usptos-open-data-portal) and [official TSDR user guide](https://www.uspto.gov/sites/default/files/documents/tm-enterprise-api-user-guide-v2.pdf). The ODP public Swagger address returned an HTML app during verification; authenticated live ODP behaviour still needs account testing.
- [FCA register](https://www.fca.org.uk/firms/financial-services-register), [register access handbook](https://www.fca.org.uk/publication/documents/register-extract-handbook.pdf) and [Handbook API FAQs](https://handbook.fca.org.uk/guides/faq). Exact Register request shapes were cross-checked against [the documented client interface](https://docs.release.art/fca-api/sources/low-level-api.html); primary endpoint reference is behind FCA developer sign-in and still needs account verification.
- [ACRA open data](https://www.acra.gov.sg/resources/open-data-initiative/), [Marketplace](https://www.acra.gov.sg/resources/eservice-tools-portals/api-marketplace/) and [data.gov.sg search API](https://guide.data.gov.sg/developer-guide/dataset-apis/search-and-filter-within-dataset).
- [IRAS GST specification](https://file.go.gov.sg/iras-checkgstregister-specs.pdf), published version 1.0.6. Confirm current subscribed API requirements during onboarding; no live taxpayer lookup was performed.
- [SSO terms](https://sso.agc.gov.sg/Terms-of-Use), [Singapore Judiciary terms](https://www.judiciary.gov.sg/terms-of-use) and [Find Case Law API specification](https://github.com/nationalarchives/ds-find-caselaw-docs/blob/main/doc/openapi/public_api.yml).

Public documentation verification and mocked tests are not authenticated end-to-end verification. See [testing instructions](../../../docs/testing-regional-connectors.md).
