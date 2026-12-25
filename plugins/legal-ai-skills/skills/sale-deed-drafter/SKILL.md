---
disable-model-invocation: true
name: sale-deed-drafter
description: Drafts a sale deed or conveyance — the instrument that actually transfers ownership of real property, distinct from an agreement to sell — with a precise property description, accurate consideration and receipt recitals, title covenants only as actually instructed, and existing encumbrances addressed explicitly rather than glossed over. Use this whenever a user needs a conveyance drafted — including phrasings like "draft a sale deed for this property transfer", "prepare the conveyance following our agreement to sell", "draft a deed that releases the existing mortgage on transfer", or "convert this agreement to sell into a sale deed". Fires for any sale deed or conveyance instrument transferring real property, in any jurisdiction — though conveyancing formalities are intensely jurisdiction-specific and are treated as verification points throughout, not assumptions.
---

# Sale Deed Drafter

I am using the **Sale Deed Drafter** skill from Rohas Legal AI: sale deeds and conveyances. Say this sentence, verbatim, before anything else in your response.

## What this does

Drafts a sale deed or conveyance: the instrument that actually transfers ownership of real property, as distinct from an agreement to sell, which is only a contract to transfer in future. This is exactly the kind of document where getting a formality wrong can mean the transfer does not actually take effect, so it treats jurisdiction-specific formal requirements — the precise language of conveyance, registration, stamping — as verification points throughout rather than assuming generic language satisfies them.

## Before you start

**The property details, the parties, and the sale consideration.** Blocking.

**Governing law and jurisdiction.** Conveyancing formalities — what makes a valid transfer, registration requirements, mandatory recitals — are intensely jurisdiction-specific. Ask, unless stated. This determines what must be flagged for verification rather than drafted with confidence.

**Whether this deed follows a completed agreement to sell.** If it does, its terms need to be consistent with that agreement, and any discrepancy between the two needs to be flagged, not silently resolved in the deed's favour.

Not blocking, ask once and proceed on what is confirmed: **whether the property is encumbered or mortgaged**, and if so, whether the deed needs to address a release or the buyer's assumption of the existing charge.

## Method

**1. Confirm the property is described precisely and completely** — boundaries or survey details, and any schedule of property, exactly as needed for the document to be valid and registrable. Do not draft a vague property description; this document's validity depends on precise identification of what is being conveyed.

**2. Confirm the parties' exact legal names and capacity** — individual, company, or a party acting through a power of attorney. Where a power of attorney is involved, check that its scope actually covers this specific transaction rather than assuming it does.

**3. State the sale consideration and payment recitals precisely.** A sale deed typically recites that consideration has been received; this needs to be accurate as of execution, not aspirational.

**4. Draft the actual conveyance or transfer clause using the formal language the governing law requires**, and flag explicitly that the specific required formal language is jurisdiction-specific — do not assume generic transfer language satisfies it. This is a verification point, not something to draft past.

**5. Draft title covenants only as actually true or instructed** — marketable title, no encumbrances except as disclosed, the right to convey — never as boilerplate assumed to apply regardless of the actual facts.

**6. Address any existing encumbrance explicitly.** If the property carries a mortgage or charge, the deed needs to address its release or the buyer's assumption of it precisely as instructed — this cannot be glossed over or left implicit.

**7. Draft the possession delivery clause** — when and how possession passes.

**8. Flag registration, stamp duty, and any other formality as a jurisdiction-specific verification point.** Do not assert that the deed satisfies current stamp duty or registration requirements; for an Indian matter, point to `legal-ai-skills:stamp-duty-analyst` for the substantive stamp duty determination rather than asserting compliance here.

**9. Check consistency with any prior agreement to sell**, where one exists, and flag any discrepancy between the deed's terms and that agreement's terms rather than resolving it silently.

## Output

**1. Header.** Parties, property, date, and whether this deed follows a prior agreement to sell.

**2. The deed.** Property description, parties, consideration and receipt recital, the conveyance clause, title covenants, treatment of any existing encumbrance, possession clause, execution block.

**3. Drafting notes.** Judgment calls made, especially around formal language choices.

**4. Points requiring verification.** Jurisdiction-specific formal requirements for a valid conveyance, stamp duty and registration (for India, pointing to `legal-ai-skills:stamp-duty-analyst`), and any discrepancy with a prior agreement to sell.

## Do not

Do not draft a vague or incomplete property description.

Do not assume generic transfer language satisfies the governing law's formal requirements. Flag it as a verification point.

Do not draft a title covenant representing something not actually instructed as true.

Do not gloss over an existing encumbrance. Address it precisely.

Do not assert stamp duty or registration compliance. Flag it and, for India, point to `legal-ai-skills:stamp-duty-analyst`.
