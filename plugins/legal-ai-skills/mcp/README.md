# Bundled MCP servers

## Company registries

This dependency-free Node.js MCP server is bundled with Legal AI Skills and exposes read-only tools for:

- SEC EDGAR company and filing data for US SEC filers;
- GLEIF legal-entity and LEI data globally; and
- UK Companies House company, filing, officer, control and charge data.

SEC EDGAR and GLEIF need no API key. Companies House requires a free developer API key in `COMPANIES_HOUSE_API_KEY`. SEC requests use a project name and maintainer contact email by default. Set `VCLO_SEC_USER_AGENT` to a descriptive user agent containing your organisation or application name and contact details if you want your own identity used instead.

Codex uses the bundled launcher, which selects `CODEX_MCP_NODE_PATH` when available and otherwise falls back to `node` on `PATH`. Claude Code starts the same server directly with `node`, including on Windows. The server intentionally does not represent these sources as universal company registries. SEC coverage is limited to SEC filers, GLEIF coverage is limited to entities with an LEI, and Companies House covers the UK public record. An empty result is not proof that an entity or liability does not exist.

Run the local protocol and formatting tests with:

```bash
node --test mcp/company-registry-server.test.mjs
```

## Document production

The dependency-free Node.js `document-production` MCP adapter keeps document operations local and exposes tools to:

- report available document engines;
- list bundled Markdown and HTML legal-document templates, including the Litigation Viability Report;
- create or convert DOCX, PDF, ODT, RTF, HTML and text files;
- create searchable PDFs through OCR; and
- assemble ordered PDF bundles.

The adapter itself is bundled and free. It invokes free local engines only when they are present: Pandoc, a LaTeX engine, LibreOffice, OCRmyPDF, pdfunite or qpdf. No file is uploaded. Markdown-to-PDF through Pandoc requires `pdflatex`, `xelatex` or `lualatex`. LibreOffice can report success without producing a converted file when another LibreOffice process has locked its profile; close LibreOffice and retry, or use a separate profile. Use `get_document_toolchain_status` before relying on an operation. Override executable discovery with `VCLO_PANDOC_PATH`, `VCLO_LATEX_PATH`, `VCLO_SOFFICE_PATH`, `VCLO_OCRMYPDF_PATH`, `VCLO_PDFUNITE_PATH` or `VCLO_QPDF_PATH`.

The server preserves source files and refuses to replace an existing output unless the caller expressly sets `overwrite` to `true`. It does not sign, file, serve, email or publish documents.

Run its tests with:

```bash
node --test mcp/document-production-server.test.mjs
```

## Legal research

Legal AI Skills includes two hosted official MCP connections and one bundled read-only adapter:

- **CourtListener MCP:** US case law, dockets, RECAP material, judges, oral arguments and citation discovery. A free CourtListener account and user authorisation are required.
- **GovInfo MCP:** official US federal publications. Set `GOVINFO_API_KEY` to a free api.data.gov key for normal use; the shared `DEMO_KEY` is heavily rate-limited and suitable only for limited initial testing.
- **Bundled legal-research adapter:** eCFR, Federal Register, Regulations.gov, legislation.gov.uk, The National Archives Find Case Law and The Gazette. Set `REGULATIONS_GOV_API_KEY` for Regulations.gov; the other included sources do not require a key.

The standard bundled research tools are dependency-free and read-only; the separately gated paid RECAP action is an explicit exception. It exposes bounded search and retrieval operations, includes source URLs and retrieval timestamps, and never submits regulatory comments, performs filing actions or bulk-downloads a collection. The separately annotated optional `request_us_recap_pdf` is a paid action that adds a public document to RECAP; it is disabled by default and requires express charge/public-archive approval. CourtListener's hosted server also publishes account-alert tools; Codex disables those tools and a bundled Claude Code hook blocks them, blocking those account-alert writes on both hosts. Find Case Law use must remain fair and reasonable; bulk computational analysis requires separate permission from The National Archives.

Run its tests with:

```bash
node --test mcp/legal-research-server.test.mjs
```

## Legal calculators

This dependency-free Node.js MCP server computes deadlines (`calculate_deadline`), periods between dates (`calculate_period_between`) and simple or compound interest (`calculate_interest`). It runs locally, makes no network calls and needs no key. Dates are handled as calendar dates, without time zones, and money as exact integer minor units with stated rounding. It applies only the rules supplied in each call; see the [usage guide](../integrations/legal-calculators.md).

Run its tests with:

```bash
node --test mcp/legal-calculators-server.test.mjs
```

## Sanctions screening

This dependency-free Node.js MCP server downloads the US OFAC SDN and consolidated lists, the UK Sanctions List and the UN Security Council Consolidated List from their official publishers, caches them locally for 24 hours (in `LEGAL_AI_SANCTIONS_CACHE` if set, otherwise the system temporary folder), and screens names locally with fuzzy matching across primary names and aliases. Screened names are never transmitted. Results are potential matches for human review; see the [usage guide](../integrations/sanctions-screening.md).

Run its tests, which use fixtures and no network access, with:

```bash
node --test mcp/sanctions-screening-server.test.mjs
```


## US, UK and Singapore additions

The existing registry and research servers import `regional-registry-connectors.mjs`, `regional-research-connectors.mjs` and shared `connector-utils.mjs`. No additional MCP process or lawyer agent is required. Setup, provider access contracts, exact tool coverage and paid/public-archive restrictions are in [regional connectors](../integrations/regional-connectors.md). Run `get_regional_connector_status` to inspect local configuration without network calls. Optional tools being listed does not mean their accounts are authenticated.

## Local data-room service

`data-room-server.mjs` exposes local ingestion, immutable versions, lexical cited retrieval, coverage, room/document ACLs, preservation holds, audit and deletion/recovery. It calls the bundled Python standard-library worker; native PDF extraction and OCR use optional installed engines. No default case store or external upload is created. [Setup, supported formats, trust boundary and deletion scope](../integrations/data-room.md). The service is registered for both hosts and is separate from document production.
