# Data-room tests and acceptance checks

## Automated checks

```sh
node --test plugins/legal-ai-skills/mcp/data-room-server.test.mjs
node scripts/demo-data-room.mjs
ruby scripts/build-skill-registry.rb
ruby scripts/validate.rb
```

Tests use only synthetic temporary source files, stores and trusted principals. They cover ingestion/source preservation, exact citations, version conflicts/history, current-version retrieval, role and document restrictions, revocation, identity spoofing, unapproved paths/symlinks, failed/deferred inventories, DOCX and XLSX locators, PDF pages and no-text gaps when a PDF engine is available, soft deletion/restoration, holds, confirmed purge, source-file preservation, audit-chain verification, original tampering, concurrent writers, room purge and recovery inventories/orphan reconciliation. PDF fixtures are generated without an extra library. Native-PDF tests explicitly skip if no PDF extractor is installed; CI installs Poppler so that page-extraction coverage is exercised. A skip is not a pass for PDF extraction.

The synthetic merger demo ingests five fixture documents and prints actual retrieval citations and coverage. It creates and deletes only temporary local storage; it does not simulate registry/API results as verified evidence or invoke paid services.

## Deployment acceptance

1. Confirm the approved Python/SQLite FTS5 environment and `get_data_room_status` output. Check available PDF/OCR engines and languages; do not advertise unsupported extraction.
2. Configure storage and import roots outside the repository on an approved volume with owner-only permissions, appropriate disk encryption and backup policy. Confirm the host-configured identity cannot be supplied/changed by tool arguments or case documents.
3. Using separate trusted host contexts, create an owner, writer and reader. Verify grants, document restrictions, denied direct citation reads, room separation, latest/history boundaries and immediate revocation on the next request.
4. Ingest known PDFs, scans, mixed PDFs, DOCX files with changes/notes, spreadsheets with cached formulas, presentations, CSVs, emails with attachments and unsupported files. Compare extracted units and page/row/paragraph references with the original bytes. Missing text and unsupported embedded content must appear in coverage.
5. Run task-specific retrieval queries with paraphrases and alternative terms. Evaluate precision and recall against a human-labelled expected evidence set. Lexical BM25 is not semantic search, and a successful query does not prove exhaustive coverage.
6. Update and concurrently replace documents. Confirm stale writes fail, original versions remain immutable, and old citations are labelled superseded. Tamper with a synthetic retained original and confirm retrieval refuses stale excerpts.
7. Test soft deletion, restoration, purge permission/confirmation, hold protection and pending-purge recovery. Confirm managed blobs and SQLite indexed text are removed after purge; original source files and external copies are deliberately untouched. Do not claim backup/provider/physical-media erasure.
8. Interrupt synthetic ingestion/purge in a controlled test. Check coverage, pending-deletion inventory and `reconcile_data_room_storage`. Verify a partial purge remains hidden and cannot be restored; explicit cleanup must respect holds.
9. Confirm no real source content, credentials, local data-room store, Python cache or database is included in a plugin ZIP, commit, test log or issue. Review the remaining same-OS-user/host/model access boundary.

The local suite verifies software behaviour, not enterprise security certification, authenticated cloud data-room connections, professional review completeness or legal correctness. End-to-end host/agent evaluation, actual OCR quality, operational backup recovery and matter-specific retrieval recall must be recorded separately in the deployment environment.
