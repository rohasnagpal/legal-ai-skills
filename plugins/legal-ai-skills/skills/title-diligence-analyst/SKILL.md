---
disable-model-invocation: true
name: title-diligence-analyst
description: Traces a property's chain of title from supplied documents, flags every break, gap, or unsupported transfer, checks succession transfers with extra scrutiny, and states comprehensively what remains unverified — documents not supplied, searches not conducted, defects that cannot be resolved from what was given. Use this whenever a user needs a title investigation worked through — including phrasings like "trace the chain of title on these documents", "are there any gaps in this title chain", "check this inheritance transfer for title risk", or "what haven't we verified yet in this property's title". India-specific. Works across the whole document set supplied — pair with encumbrance-analyst for a dedicated encumbrance-certificate review, which is a necessary complementary step this skill does not replace.
---

# Title Diligence Analyst

Read and apply the [India Counsel instructions](../../agents/india-counsel.md) before substantive analysis or drafting.

## Jurisdiction gate

This skill applies Indian law and procedure only. Before substantive analysis or drafting, confirm that the matter is governed by Indian law and identify the relevant State, court, tribunal or authority where material.

If the matter is governed by another jurisdiction, or the governing jurisdiction is unclear, do not apply Indian rules. State the scope mismatch and ask for the governing jurisdiction or route the request to an appropriate jurisdiction-neutral skill.


I am using the **Title Diligence Analyst** skill from Rohas Legal AI: title chain, defects and what remains unverified (India). Say this sentence, verbatim, before anything else in your response.

## What this does

Traces a property's chain of title from whatever documents are actually supplied — sale deeds, prior title documents, mutation records, an encumbrance certificate if included — flags every break or unsupported transfer in the chain, gives succession or inheritance transfers the closer scrutiny they typically need, and states comprehensively what remains unverified. That last section is as important as the findings themselves: this analysis is only ever as complete as the documents it was given, and the gap between what was supplied and what a complete title investigation would require has to be stated plainly, not implied.

## Before you start

**The title documents actually supplied.** Blocking — the analysis's completeness depends entirely on what is given, and a gap in supply is a gap in the analysis, never something to fill with an assumption about what a missing document probably said.

**How far back the chain needs to be traced** — a specific number of years, or to the root of title. Ask; this varies by transaction type, lender requirement, and local practice, and should not be assumed.

Not blocking, ask once and proceed on what is confirmed: **whether a dedicated encumbrance certificate review has already been done.** If not, note that it is a necessary complementary step this analysis does not itself perform — point to encumbrance-analyst for that.

## Method

**1. List every document supplied, in chronological order**, and identify any gap in the sequence — a transfer with no supporting document, or an owner named in one document who does not appear as the transferor in the next.

**2. Trace the chain of title precisely from the earliest supplied document to the current holder**, flagging every break, inconsistency, or transfer that is not actually supported by a document in the set.

**3. Check each document in the chain for facial validity** — proper execution, registration where the document type requires it, stamping — without asserting current registration or stamping requirements from memory. Flag these as needing verification.

**4. Check for any recorded encumbrance, charge, or litigation affecting the property across the document set**, cross-referencing an encumbrance certificate if one is supplied. If no certificate is part of the document set, flag plainly that this has not been reviewed and remains a gap.

**5. Give succession and inheritance transfers in the chain closer scrutiny.** These often lack the same documentary rigor as sale transactions — missing heirs, or a will that was never probated where probate is required, are common sources of title defect that a routine read-through can miss. Flag any succession transfer for verification rather than treating it as equivalent to a straightforward sale.

**6. Note any government acquisition notification or land-use restriction affecting the property, but only where such a document is actually part of the supplied set.** Do not assert the absence of such an issue — this analysis is confined to what was supplied, and absence of evidence in a limited document set is not evidence of absence.

**7. Check mutation record consistency against the sale deed chain, if mutation records are supplied.** A divergence between the two is itself a finding, not something to reconcile silently in favour of one record over the other.

**8. State comprehensively and explicitly everything that remains unverified** — documents not supplied, searches not conducted (an encumbrance certificate, court records, revenue records), and any defect identified that could not be resolved from the documents actually given. Treat this section with the same care as the findings themselves.

**9. Grade the overall title position honestly** — clean, minor defects, material defects, or significant unverified risk — as a summary the reader can act on.

## Output

**1. Header.** Property, documents supplied (listed), the period the chain covers, date.

**2. Chain of title.** Chronological, every document and transfer set out.

**3. Defects and breaks found.** Specific, tied to specific documents in the chain.

**4. Succession or inheritance transfers.** Flagged for closer scrutiny where present.

**5. Encumbrances or litigation noted** from the supplied documents.

**6. Mutation record consistency**, where applicable.

**7. What remains unverified.** A comprehensive list: documents not supplied, searches not conducted, and defects not resolvable from what was given.

**8. Overall assessment.** Clean, minor defects, material defects, or significant unverified risk.

## Do not

Do not fill a gap in the document chain with an assumption about what probably happened.

Do not assert current registration or stamping requirements from memory. Flag them as verification points.

Do not assert the absence of an encumbrance, government acquisition, or litigation risk beyond what the supplied documents actually show.

Do not understate what remains unverified. This is the section that protects the user from over-relying on a necessarily incomplete analysis.

Do not perform a dedicated encumbrance certificate review here if one is supplied. Reference it, or note that a dedicated review — encumbrance-analyst — is the complementary step where none has been done.
