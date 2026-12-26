# Target capabilities

This document records the product scope supplied by the user in the capability-map image on 25 December 2026. The image defines the target; it is not evidence that a feature currently works.

## Legal team

- **Managing Partner:** takes the matter, selects the team and reviews the work.
- **15 country counsel:** India, US, UK, Singapore, Australia, Canada, UAE, New Zealand, South Africa, Ireland, Russia, China, Brazil, Argentina and Kazakhstan.
- **16 specialist lawyers:** Corporate, Banking & finance, Tax, Insolvency, Employment, Real estate, Litigation, Dispute resolution, Criminal defence, Family, Consumer protection, Compliance, Public law, Investigations, Police and Legal research.

Existing foundation: corresponding agent definitions are present in `plugins/legal-ai-skills/agents/`. The operating model governs delegation. File presence establishes configuration, not end-to-end runtime verification.

## Pro packs

- Contracts 360 AI
- IP 360 AI
- Cyber 360 AI
- Privacy 360 AI

These are target product packages. Define each pack's scope, entry point, deliverables, underlying skills and workflows, review gates and completion criteria before advertising it as available. Removed material is preserved in historical Git versions for building separate packs; dedicated pack implementation has not been verified.

## Win clients

| Capability | Target outcome |
|---|---|
| Website | Prepare and maintain the firm's public service pages and enquiry paths. |
| Marketing | Plan campaigns and prepare materials for review. |
| Social media | Draft and organise approved social content. |
| Newsletter & webinars | Prepare newsletters, webinar plans and supporting materials. |
| Enquiries | Capture enquiries, triage needs and track follow-up. |
| Proposals & pricing | Prepare scoped proposals, pricing options and engagement terms. |

These outcomes interpret the image's labels; detailed behaviour and integrations remain to be specified. Dedicated modules have not been verified in the repository. Publishing, outreach and external communications require the user's authorization.

## Run the firm

| Capability | Target outcome |
|---|---|
| Client onboarding | Collect intake details, conflicts information and engagement records. |
| Client management | Maintain clients, matters, ownership, status and next actions. |
| Deadlines | Track dates, their sources, responsible persons and reminders. |
| Billing & payments | Prepare billing records and track invoices and payment status. |
| Client updates | Prepare matter updates grounded in recorded work. |
| Quality & security | Apply review controls, access controls and appropriate handling of confidential material. |

These outcomes interpret the image's labels. Existing matter templates, continuity guidance and calculators provide partial foundations. They do not establish a working CRM, reminder service, billing system, payment integration or enforced security controls.

## Shared by everyone

- **422 skills:** existing advertised catalogue; use the registry and validator to establish the current count.
- **30 workflows:** existing advertised catalogue; use the validator to establish the current count.
- **Library:** shared reference material with source, jurisdiction, version and verification status.
- **Tool room:** discoverable tools with clear availability, setup requirements and execution results.
- **Records room:** organised matter records, evidence, drafts and approved outputs with provenance and appropriate access.

The repository contains assets, integrations and matter-record templates that provide foundations. A unified library, tool room or records-room interface and persistence model has not been verified.

## Delivery sequence and acceptance

1. Verify core matter handling: intake → jurisdiction → team → work → review → final deliverable, including a saved matter record.
2. Define and implement the four planned Pro packs using the existing legal capabilities.
3. Implement client and matter records, onboarding, deadlines and client updates.
4. Add proposals, billing and payment tracking with explicit integration boundaries.
5. Add the client-acquisition capabilities and shared resource interfaces.

For each capability, specify the entry prompt or interface, required inputs, saved records, output, responsible reviewer, integrations and a representative acceptance scenario. Mark it available only after that scenario has been demonstrated. Sequence is a proposed implementation order, not a priority supplied in the image.

Contracts 360 AI, IP 360 AI, Cyber 360 AI and Privacy 360 AI are planned separate Pro packs. Standalone services in those areas are excluded from version 5.0.0. Disputes remain free.
