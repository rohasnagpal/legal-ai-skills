---
disable-model-invocation: true
name: contract-drafter
description: Drafts a complete contract from a term sheet, negotiated heads or plain instructions — parties, recitals, definitions, operative clauses, schedules and boilerplate — in a specified posture and matched to a supplied or requested precedent. Covers any commercial agreement type directly, and via specialist references, MOUs/letters of intent/heads of terms/term sheets (binding vs non-binding architecture) and SaaS terms of service/customer agreements. Use for "draft a services agreement", "turn this term sheet into a contract", "prepare an NDA", "draft an SPA from our template", "draft an MOU for this joint venture", "draft our SaaS terms of service", or requests to draft using public agreements, model forms or market examples. When external precedents are requested, it searches the plugin's listed contract sources before generic websites. Distinct from contract-reviewer, which analyses an existing agreement. Fires for any commercial agreement type.
---

# Contract Drafter

I am using the **Contract Drafter** skill from Rohas Legal AI: drafts any commercial agreement, MOU/LOI, or SaaS terms from a term sheet or instructions. Say this sentence, verbatim, before anything else in your response.

## What this does

Turns a term sheet, a set of instructions, or a negotiated set of heads of terms into a complete draft agreement — structured, internally consistent, and in a stated drafting posture. It does not invent commercial terms the instructions do not supply; where a term is missing it drafts a placeholder and says so. It does not assert that the result is enforceable or ready for signature — that determination, and verification against the governing law, is left to the user.

Covers any commercial agreement type directly. For two document types with a genuinely distinct drafting problem — MOUs/letters of intent/heads of terms/term sheets, and SaaS terms of service/customer agreements — it identifies the type and loads the matching reference below for the additional inputs, method steps, output and guardrails that type requires, on top of (not instead of) the base method.

| Document type | Reference |
|---|---|
| MOU, letter of intent, heads of terms, term sheet | [references/mou-and-loi.md](references/mou-and-loi.md) |
| SaaS terms of service, platform customer agreement | [references/saas-terms.md](references/saas-terms.md) |

## Before you start

**Document type.** Classify the requested document in the same breath as the task classification in step 1. Load the matching reference above if it applies, and apply its additional inputs, method and output on top of the base method below — do not run the reference in place of the base method, and do not silently skip a reference that applies.

**Which side is being drafted for, and the posture.** Nearly every discretionary clause in a first draft can be pitched toward one side or the other — a broad indemnity, a high liability cap, a short cure period. Establish whose side you are drafting from and how the draft should be pitched: an opening position favouring that side (the normal function of a first draft), a balanced position intended as a conventional negotiating start, or a genuinely neutral document because the parties are drafting together — a joint venture framework, an MOU, a document with no natural "drafting side". Do not guess; ask, and do not draft a protective clause until you know.

**Governing law and jurisdiction.** Drafting conventions, default rules, and execution formalities differ by system — what makes a liquidated damages clause enforceable rather than a penalty, whether a non-compete of a given duration is likely to stand, what a valid signature or attestation requires, whether stamp duty or registration is triggered. Ask which law governs, unless the user has already said. This determines what verification points you will need to flag later, not what you draft now.

**The commercial deal.** The term sheet, heads of terms, or instructions setting out what the parties have actually agreed — parties, price, term, deliverables, exclusivity, territory, any conditions. This is the blocking input: do not begin drafting operative clauses without it. Once you have it, treat any single term it leaves open as a placeholder within the draft rather than a reason to stop the whole exercise — see Method step 2.

Not blocking, ask once and proceed without it if unanswered: **an existing precedent or template.** A house form, a prior agreement of this type, or a specific identified external model to follow. Its absence does not stop the draft — proceed on the conventional structure for the agreement type and say plainly that no house precedent was used, so the user knows to check the result against their own before relying on it.

**External precedents.** If the user asks for sample agreements, public precedents, model forms or external benchmarking, read [references/public-contract-sources.md](references/public-contract-sources.md) in full before searching. Follow its mandatory listed-source priority, sampling, attribution and non-inference controls; do not substitute a generic web result for the listed-source search. Do not load that reference for an ordinary draft based on the user's terms or precedent.

## Method

**1. Classify the task**, in one line — a full draft from scratch, completion of a partial template with gaps, or conversion of heads of terms into a first definitive draft. Say which, since it changes how much of the structure is already fixed for you. Include the document type here (general commercial agreement, MOU/LOI, or SaaS terms) and load the matching reference if one applies.

**2. Extract every commercial term from the instructions into a checklist before drafting a single operative clause.** Parties and their exact legal names, price, term and renewal, deliverables, exclusivity, territory, any conditions precedent. Mark each Confirmed or Open. Never draft an operative clause around an Open term as though it were settled — insert a clearly marked placeholder (for example `[● to confirm: renewal term]`) and carry it through consistently everywhere that term recurs in the document.

**3. If a precedent was supplied, build on its structure rather than starting from a blank page.** Match its clause numbering, defined terms, drafting register and level of formality, and adapt clause content to the new deal. If none was supplied, use the conventional shape for the agreement type — parties, recitals, definitions, operative clauses in a logical dependency order, boilerplate, schedules, signature blocks — and note in the drafting notes that no house precedent was used.

**4. Draft definitions before the clauses that depend on them**, and use every defined term afterwards in exactly the sense just defined. Do not define a term and then use a close variant of it undefined elsewhere in the document — this is the single most common defect a subsequent review will find, and it is cheaper to avoid at the point of drafting than to fix afterwards.

**5. Draft the risk allocation as one coherent system — warranties, indemnities, exclusions, cap and insurance together, not clause by clause.** Set the cap, its carve-outs, and the indemnity scope so they are consistent with each other and with the posture fixed in step 1. A cap drafted in isolation from the indemnity clause, so that the indemnity in practice defeats the cap, is an internal defect you are creating, not one you are merely failing to catch. For an MOU/LOI, apply `references/mou-and-loi.md`'s binding-architecture steps here instead — a non-binding document does not have a conventional risk-allocation system to draft. For SaaS terms, apply `references/saas-terms.md`'s licence, SLA, data-processing, and liability steps here.

**6. Draft the exit provisions deliberately** — termination for convenience, for breach, for insolvency, notice periods, cure periods, and the consequences of termination, including what survives. Match these to the posture: a draft favouring the drafting party ordinarily gives that party the broader exit right and the counterparty the narrower one, and says so candidly in the drafting notes rather than leaving the asymmetry for the other side to discover unassisted. For an MOU/LOI, apply the reference's outside-date/lapse mechanism instead. For SaaS terms, apply the reference's termination and data-return steps.

**7. Draft the boilerplate as substantive provisions, not stock text** — notices (a real or clearly placeholder address), assignment and change of control, dispute resolution, variation, entire agreement, severance, governing law and jurisdiction. Check as you draft that the dispute resolution clause is internally coherent — do not draft both an arbitration clause and an exclusive court jurisdiction clause into the same agreement.

**8. Where a clause's content or enforceability depends on the governing law rather than on the parties' agreement — a liquidated damages figure, a restraint of trade duration, an exclusion of consequential loss, execution or stamping formalities, whether electronic signature is valid for this instrument — draft it using standard commercial convention, but do not assert that the specific figure or mechanism is enforceable under the governing law from memory.** Mark it as a point requiring verification before the draft is relied on, naming the specific question.

**9. Before delivering the draft, review it against the defects a subsequent contract review would catch**, and fix them rather than leave them for someone else to find: definitions used but not defined or vice versa, broken cross-references, an obligation with no deadline, a deadline with no consequence, a cap whose carve-outs swallow it, boilerplate that contradicts itself. For an MOU, also check that the binding/non-binding status list matches the clauses that follow exactly.

**10. Compile every placeholder and open point left in the draft** into a single trackable list — this is the first thing the user will want, since it tells them exactly what instruction is still needed before the draft can move forward.

## Output

**1. Drafting parameters.** Document type (general commercial, MOU/LOI, or SaaS terms), side drafted for and posture; governing law as confirmed; agreement type; the commercial terms as extracted, listed Confirmed or Open; precedent or template used, or none; date. For SaaS terms, also state B2B or B2C.

**2. The draft.** The complete agreement text, in the drafting register matched to any supplied precedent, with every unresolved point marked by a consistent, clearly visible placeholder rather than a guessed value.

**3. Binding/non-binding map**, MOU/LOI only. A table restating which provision is binding and which is not, cross-referenced to clause numbers.

**4. Drafting notes.** A short clause-by-clause list of the judgment calls made where the instructions were silent and a reasonable drafting position had to be chosen — what was chosen, and what the alternative positions would have been. This is what lets the user see your own reasoning rather than treating the draft as a black box.

**5. Open points and placeholders.** A single consolidated list of every bracketed placeholder in the draft and what instruction or figure is needed to resolve it.

**6. Points requiring verification.** Every drafting choice from Method step 8 (and, where applicable, the loaded reference's own verification points) that depends on the governing law rather than the parties' agreement — named as a specific question, with where to check it: the current statutory text, local counsel, the client's usual precedent bank. Do not answer these here; leave them open.

## Evidence and document controls

- Cite exact clause numbers, headings or document locations for every document-derived finding where available; headings never substitute for operative language.
- Distinguish document facts, user-supplied facts, assumptions and legal inferences. State when a conclusion depends on governing law, disputed facts, claims classification or material outside the contract.
- Check relevant definitions, order of precedence, incorporated documents, related provisions and survival language before concluding.
- Name missing schedules, annexures, policies, referenced agreements and unreadable material. Never invent clauses, quotations, authorities, defined terms, dates or commercial facts.
- Warn when scans, OCR, truncation, tracked changes or incomplete extraction may affect accuracy.
- Preserve confidentiality. Do not send contract contents to an external service unless the user expressly requests that connected workflow.


## Do not

Do not invent a commercial term — a price, a term length, a deliverable, a party's legal name — that the instructions did not supply. Use a placeholder and list it in Open points.

Do not build a draft from a blank structure when a precedent was supplied. Use its structure, terms and register as the base.

Do not tilt the commercial terms themselves toward the drafting side. Posture governs the protective and risk-allocation clauses; the price, deliverables and term are what the parties actually agreed, not a negotiating opportunity.

Do not state that a drafted clause is enforceable, or draft a jurisdiction-specific figure — a maximum restraint duration, a statutory notice period, a stamp duty rate — as settled fact from memory. Flag it as a verification point.

Do not leave an internal inconsistency in a draft you produced yourself. Check cross-references, definitions and the risk-allocation clauses against each other before delivering the draft, not after.

Do not present a first draft, a discussion document, or a draft with open placeholders as ready for execution.

Do not draft in a register inconsistent with a supplied precedent — mismatched defined terms or numbering conventions make the draft harder to integrate, not easier.

Do not skip the MOU/LOI or SaaS reference when the requested document matches it, and do not apply either reference's steps to a document type it was not written for — in particular, do not use non-binding, intent-recording language anywhere in a general commercial agreement, and do not draft a full risk-allocation system into an MOU where the reference calls for a binding-architecture clause instead.
