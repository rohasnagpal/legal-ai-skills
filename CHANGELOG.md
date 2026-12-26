# Changelog

## 5.0.1 (2026-12-26)

### Fixed

- **Claude Code now loads the plugin.** Versions 4.9.0 and 5.0.0 installed in Claude Code but then failed to load with a "conflicting manifests" error. Codex was not affected.
- The validator now rejects the setting that caused this, and the install instructions check that the plugin is enabled.
- The quick-start guide and test scenarios no longer ask for contract review or drafting, which the free plugin does not include. Outdated counts and a broken link are also corrected.

### Removed

- Old plans, reports, acceptance transcripts, the M&A animation and the demo matters. They remain in Git history. No skills, lawyers, workflows or tools were removed.

### Upgrading

- On 4.9.0 or 5.0.0 in Claude Code, run `claude plugin marketplace update rohas-legal`, then `claude plugin update legal-ai-skills@rohas-legal`, and start a new session.

## 5.0.0 — 2026-12-26

- Remove standalone Contracts, IP, Cyber and Privacy services and their dedicated lawyers, workflows, integrations and tools from the free plugin.
- Retain free disputes, general digital evidence, financial fraud and narrowed lending security work.
- Prepare Privacy 360 AI alongside the other planned separate Pro packs.
- Add exclusion checks for source, discovery, archives and site exports.
- Limit M&A agreement checks to consent, assignment and change of control. Property, employment and lending work no longer includes general agreement drafting or review.
- Rename the police cybercrime and financial fraud workflow to Police Financial Fraud.

### Upgrading

- Updating to 5.0.0 removes the excluded services from an existing installation. Version 4.9.0 remains available on the releases page.

### Catalogue

- 16 Specialist Lawyers, 15 Jurisdiction Counsel, 422 Legal Skills and 30 Workflows.

### Limits

- Software checks passed. The behavioural evaluations were not run against live Claude Code or Codex sessions.

## 4.9.0 — 2026-12-25

### Added

- Fifteen practice operations skills, owned by the Managing Partner: website, marketing, social media, newsletters and webinars, enquiries, proposals and pricing, client onboarding, clients and matters, deadlines, billing, client updates, quality and security, library, tool room and records room.
- A local practice records tool (`tools/practice-store.py`) with revision history, sourced deadlines, invoices and payment balances. It makes no network calls.
- One compact entry point, `legal-firm-router`, with generated owner catalogues in `discovery-index/` that link every bundled skill. "Hello Rohas" and "Should I sue?" route directly to their own skills.

### Changed

- The 512 source skill files are now read on demand instead of being offered to the AI automatically, so that Codex no longer exceeds its skills budget. They remain bundled.
- The README is now a short installation and overview page.
- Release archives include the router, catalogues, tools and Claude plugin manifest. CI checks archive contents, catalogue coverage and the records tool.

### Catalogue

- 18 Specialist Lawyers, 15 Jurisdiction Counsel, 494 Legal Skills and 32 Workflows.

### Limits

- Practice operations skills prepare drafts and local records. Sending, publishing, scheduled reminders and payment collection need separately configured services.
- Automatic routing was exercised in Codex on sampled requests before the final router wording. It has not yet been verified in a signed-in Claude Code session.

## 4.8.0 — 2026-12-07

### Added

- Twelve focused transaction skills: four each for the US, UK and Singapore, with jurisdiction gates, existing-specialist ownership, counsel verification and behavioural scenarios.
- Three shared workflows: cross-border merger and restructuring, transaction approvals and consents, and completion/post-completion integration. M&A diligence now tracks authorised data-room ingestion, immutable source versions, actual reading coverage and phase hand-offs.
- A local data-room MCP service with bounded document/PDF/OCR ingestion, preserved originals, immutable versions, cited SQLite FTS5 retrieval, room/document ACLs, coverage inventories, audit, preservation holds and deletion/recovery. Includes a runnable synthetic merger demo and setup/acceptance documentation.
- Optional US/UK/Singapore adapters for Congress.gov, PACER/RECAP, USPTO ODP/TSDR, FCA Register/Handbook, ACRA and IRAS GST; bounded Singapore legal-source retrieval and Find Case Law UUID/hash/locator support. Includes credential/configuration status, account-contract gates and disabled-by-default paid/public-archive controls.
- Correct duplicate Singapore wording in skill descriptions.

### Catalogue and validation

- 18 Specialist Lawyers, 15 Jurisdiction Counsel, 479 Legal Skills and 32 Workflows. Mapped local coverage: 10 US, 10 UK and 22 Singapore skills.
- New skills include 26 behavioural evaluation fixtures and three end-to-end workflow scenarios; these are not claims of completed live model evaluations.
- Local software checks cover 68 Node tests, six delegation scorer tests (14 assertions), skill/repository validation, synthetic data-room retrieval and archive contents/integrity.

### Access and operational limits

- Account-dependent adapters require credentials, entitlements and, where applicable, verified subscribed API contracts. Tool presence does not mean authenticated access or completed legal verification.
- The data room uses local lexical retrieval, not external embeddings. It requires Python/SQLite FTS5, explicit host storage/identity/import scope and available PDF/OCR engines. Access controls operate at the trusted local process boundary; deletion does not erase external sources, backups or copies already delivered to a host.
- No paid request, public RECAP upload, filing or website deployment is part of this release.

## 4.7.0 — 2026-12-07

- Add Police and Law Enforcement Lawyer, 15 India-specific police skills, five workflows, working templates and evaluation scenarios. Reuse evidence/investigation capabilities and retain role-based routing, legal verification and authorised officer review.
- Current catalogue: 18 Specialist Lawyers, 467 Legal Skills, 29 Workflows and 15 Jurisdiction Counsel.

## 4.6.0 — 2026-11-24

### Added

- Argentina followed by Kazakhstan: two jurisdiction counsel gateways, 36 mapped local skills across all 17 specialist areas and privacy, local operating rules, official-source guides and access observations.
- Country routing and end-to-end scenario fixtures covering formation, legal inventories, cross-border expansion and civil liability; includes local-regime boundaries, historical versions, translation and source-failure checks.

### Updated

- Managing Partner, specialist routing, registry, manifests and published totals: 15 Jurisdiction Counsel, 452 Legal Skills, 277 jurisdiction-specific skills and 24 Workflows.
- Hello Rohas alone returns the complete practical firm overview. Explicit activation, greeting-plus-matter routing, language preferences and quoted mentions are distinguished; follow-up prompts need no repeated prefix.
- README explains activation, matter initiation and language selection separately from jurisdiction.

### Coverage and validation

- Argentina requires province/CABA and federal/local checks; Kazakhstan separates national and applicable AIFC regimes and records original-language/English-translation limitations.
- No additional dedicated connectors. Country modules do not establish completed source verification or professional local sign-off.
- Registry/validation, scorer tests, bundled MCP/hook tests, export and archive checks passed. Behavioural scenarios are fixtures, not verified live model runs.

## 4.5.0 — 2026-11-24

### Added

- Four workflows: Cross-Border Business Expansion, Business Legal Inventory, Business Setup and Company Formation, and Civil Liability and Torts Assessment.
- Seven civil-liability skills: general liability, negligence, professional negligence, defamation, nuisance/trespass, misrepresentation/deceit and vicarious liability. Local-law gates, evidence mapping, contrary analysis and verification requirements apply throughout.
- Twelve trace-based delegation evaluation cases, reviewer scoring tooling, scorer tests and an evaluation guide covering native subagents and sequential fallback.

### Updated

- Managing Partner and Litigation routing, pre-formation intake in local companies skills, contribution records and delegation acceptance rules.
- Hello Rohas, README, manifests and registry: 416 Legal Skills, 24 Workflows, 17 Specialist Lawyers and 13 Jurisdiction Counsel. TinyFish and Parallel are mention-only optional recommendations, not bundled connections or additional official sources.
- Country-agnostic research paths support countries without maintained modules with explicit source and coverage gaps; no new country modules or connectors added.

### Validation

- Repository validation, delegation scorer tests, bundled MCP/hook tests and release archive checks. Behavioural scenarios are evaluation fixtures; live model delegation and legal performance have not been established.

## 4.4.0 — 2026-11-24

### Added

- Nine jurisdiction modules: Australia, Canada, UAE, New Zealand, South Africa, Ireland, Russia, China and Brazil. Each includes a counsel gateway, 18 local legal skills, source and integration guides, jurisdiction gates, specialist ownership and routing evaluation cases.
- Indian government-schemes assessment, legal translation, multilingual interaction and activity/decision records.
- Website directory data exporter and expanded coverage test guides.

### Updated

- Managing Partner and specialist routing, jurisdiction maps, registry, welcome, documentation and plugin descriptions: 13 Jurisdiction Counsel, 409 Legal Skills, 241 jurisdiction-specific skills, 17 Specialist Lawyers and 20 Workflows.
- Preserves the 4.3.1 welcome-instruction fix. Official-source directories do not add dedicated connectors or establish completed legal verification; mainland China coverage does not extend to separate legal systems.

### Validation

- Repository validation, bundled MCP/hook tests and release archive checks. Behavioural routing cases are evaluation fixtures; live host/model performance has not been verified for this expansion.

## 4.3.1 — 2026-11-24

- Remove the blanket instruction prohibiting the firm's welcome in the installation session.

## 4.3.0 — 2026-11-12

### Added

- Singapore as the fourth Jurisdiction Counsel, integrated across all 17 specialist practice areas, with 18 local legal skills, jurisdiction gates, official source guides, routing and verification rules.
- Singapore scenarios across all practice areas, unsupported-jurisdiction and source-access cases, and a manual host test guide.
- Registry, published counts and archive validation updated: 244 Legal Skills, 4 Jurisdiction Counsel, 78 jurisdiction-specific skills; 17 specialists and 20 workflows unchanged.
- Singapore official-site research is separate from the existing 14 connected sources; no Singapore MCP connector or paid-registry entitlement is claimed.


## 4.2.0 — 2026-11-12

### Added

- Opt-in saved matter handovers and explicit resume routing, with source and deadline rechecks.
- File/version coverage with actual reviewed locations and material reading gaps.
- Revised-contract and new-evidence comparisons linked to prior conclusions and dependent tasks.
- Action-first substantial reports and auditable deadline-register fields.
- Fictional fixtures, manual host test prompts and behavioural scenarios for these upgrades.

### Fixed

- Raw first accounts remain intake-only until material facts and supporting documents are available; urgent protective directions still come first.

## 4.1.1

Fixes from full dry runs in Claude Code and Codex.

### Fixed

- **"Should I sue?" always reaches Should I Sue.** When Codex hides skill descriptions (see below), it picked `litigation-viability-assessor` instead. That skill and Hello Rohas now hand "should I sue" questions to `should-i-sue`.
- **Hello Rohas prints the welcome as normal text**, not as a quoted block.
- **Installers never copy skills into personal skills folders.** Loose copies in `~/.codex/skills` or `~/.claude/skills` override the plugin with old versions and push Codex over its skills budget.

### Added

- **Check my setup:** say "check my setup" to see the installed version, which connectors are working, whether Node.js is working, a live calculator test, and any duplicate Rohas plugins.
- **Demo matters** added for a Pune builder delay and a London unpaid invoice, with realistic documents including a WhatsApp screenshot (subsequently retired).
- **Live session checklist** added for attendee setup and a safe demo script (subsequently retired).

### Known issues

- **Codex skills budget.** With many plugins installed, Codex may warn that it "exceeded skills context budget" and hide skill descriptions. Hello Rohas and Should I Sue still work. Other narrow skills may be harder for Codex to select by name alone.
- **legislation.gov.uk** currently blocks automated access, so UK legislation lookups return a manual search link instead of text.

## 4.1.0

### Added

- **Should I Sue?** A new front door, `should-i-sue`, for people deciding whether to pursue their own dispute. It gives an urgent-deadline warning first, then:
  - asks a short plain-language interview;
  - reads every document in the opened folder (including screenshots, and scans via OCR), and only that folder;
  - has the firm assess the dispute through a new "Should I Sue" branch of the dispute viability workflow;
  - recommends one of six routes: walk away, negotiate, mediation, arbitration, regulatory or consumer complaint, or litigation.

  Chances are rated without percentages. The install prompt ending *say "Should I Sue"* prints its own post-install message. Website copy was supplied separately (subsequently retired from the repository).

## 4.0.2

### Added

- **One-line updates.** Paste `Update Legal AI Skills from https://github.com/rohasnagpal/legal-ai-skills` into Claude Code or Codex, or use the documented commands (`claude plugin update`, `codex plugin marketplace upgrade` with `codex plugin add`). The README has a new "Updating to a New Version" section.

### Fixed

- **No false success messages in other apps.** The installer instructions now check which app is running them. Cursor, OpenCode and other apps are told that Legal AI Skills runs in Claude Code and Codex. They no longer install it into those apps on the user's behalf or announce a success that didn't happen.

## 4.0.1

### Fixed

- **Connectors now start in desktop apps.** macOS desktop apps start with a minimal PATH, so the connectors could not find Node.js and none of them started. The launchers now also look in common install locations (Homebrew, nvm, Volta, fnm) and in the Node.js runtimes bundled with Codex and the ChatGPT app.
- **Hello Rohas welcome:** Legal Skills and Workflows are on separate rows so the table no longer wraps. The research-source line is shorter: when nothing is connected it says so in one line, with restart and Node.js guidance. It groups unavailable sources by reason and never says "not installed".
- **eCFR search:** new `part` filter, and guidance for popular names such as "Safeguards Rule" that do not appear in the regulation's own text.
- **Upgrade notes:** remove all older Rohas plugins (`vclo-by-rohas`, `rohas-legal-ai`, `navigator`, `privacy`) to avoid duplicate skills and connectors, and restart the Codex desktop app after installing.

## 4.0.0 — Legal AI Skills (formerly vCLO)

vCLO is now **Legal AI Skills by Rohas Nagpal**, organised as an AI law firm.

### Breaking changes

- The plugin ID is now `legal-ai-skills` (was `vclo-by-rohas`). Uninstall `vclo-by-rohas@rohas-legal` and install `legal-ai-skills@rohas-legal`.
- Skill namespaces change from `vclo-by-rohas:<skill>` to `legal-ai-skills:<skill>`.
- The Chief Legal Officer is replaced by the **Managing Partner** (`agents/managing-partner.md`).
- Specialist agents are renamed from `*-agent` to `*-lawyer` (for example `contracts-agent` is now `contracts-lawyer`).
- `assets/vclo` and `tests/vclo` move to `assets/firm` and `tests/firm`.

### New

- **Hello Rohas:** a new front-door skill, `hello-rohas`, with a fixed welcome that shows the firm, honest research-source status and five intake questions. `ask-vclo` remains for this release as a legacy alias.
- **AGENTS.md:** instructions for the AI assistant running the install prompt, including the exact post-install message.
- **Firm operating model:** Matter Owners, a standard contribution format and delegation requests. Only the Managing Partner starts lawyers, so delegation works the same way in Claude Code and Codex.
- **Matter record** and **contribution** templates, and the `matter-planner` skill.
- **Eight new Specialist Lawyers:** Family, Real Estate, Criminal Defence, Tax, Insolvency, Banking & Finance, Consumer Protection, and Public Law & Regulatory (17 in total).
- **41 new skills**, including 6 India-specific skills (RERA complaints, discharge applications, writ petitions, input tax credit disputes, committee of creditors decisions and personal guarantor insolvency). The firm now has 226 legal skills.
- **Ten new workflows** (20 in total): divorce and matrimonial proceedings, RERA complaint, property purchase due diligence, cheque dishonour, criminal defence, consumer complaint, tax assessment and appeal, insolvency and CIRP, debt recovery, and employment dispute.
- **Intake and verification modes** for India, US and UK Counsel, with coverage warnings for the US and UK MVP modules.
- **CUAD contract sweep** in M&A due diligence: the 41 CUAD parameters with a deal-critical tier, a material-contracts matrix and a consents schedule.
- **Legal calculators:** a new local MCP server (`legal-calculators`) with `calculate_deadline`, `calculate_period_between` and `calculate_interest`. Dates are calendar dates without time zones; money is exact in minor units with stated rounding. 26 skills that compute dates or amounts now use it, and fall back to marked-unverified hand calculation without it.
- **Sanctions screening:** a new local MCP server (`sanctions-screening`) that downloads the US OFAC SDN and consolidated lists, the UK Sanctions List and the UN Security Council Consolidated List from their publishers, caches them for 24 hours and screens names locally with alias-aware fuzzy matching, plus date-of-birth and nationality checks. Screened names are never transmitted. Used by sanctions-screening-documenter, M&A diligence, closing checklists and transaction document checks.
- **eCFR and The Gazette:** four new read-only research tools: `search_us_ecfr` and `get_us_ecfr_text` for US federal regulations as in force on a date, and `search_uk_gazette_notices` and `get_uk_gazette_notice` for UK insolvency, company and probate notices. Gazette requests are spaced, and rate limits are reported rather than retried. The firm now has 14 official sources.
- **Skill registry** (`plugins/legal-ai-skills/skill-registry.yaml`), generated by `scripts/build-skill-registry.rb`, recording each skill's owner, shared users, jurisdiction and category.

### Changed

- All 20 workflows share one structure: branches, Matter Owner and team, review checkpoints and escalation to human review.
- The financing transaction workflow is now led by the Banking & Finance Lawyer.
- Every skill now has an owning lawyer, counsel or the Managing Partner. Previously 89 skills had no owner.
- The validator checks the firm structure, the registry, skill ownership, the published counts in the README, AGENTS.md and the welcome, and retired vCLO names.
