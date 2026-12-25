---
disable-model-invocation: true
name: bail-advisor-and-drafter
description: Determines the correct bail posture in India — anticipatory (pre-arrest), or regular, interim, statutory/default, medical, or appellate (post-arrest) — advises on strategy and evidence, and drafts the application when requested. Use when a person fears arrest, has received a notice, summons, or is named in an FIR (anticipatory posture); or is already arrested or in custody and needs an application, custody calculation, or hearing note (post-arrest posture) — including "will anticipatory bail work here", "draft our bail application", "we've been arrested, what are our options", "check if default bail is available", or "draft the appellate bail application". India-specific; retrieves current statutory text and controlling authority rather than relying on memory. Distinct from quashing-petition-drafter (attacks the proceeding itself, not custody) and legal-ai-skills:defence-strategy-planner (whole-case strategy, not the bail question specifically).
---

# Bail Advisor and Drafter (India)

Read and apply the [India Counsel instructions](../../agents/india-counsel.md) before substantive analysis or drafting.

## Jurisdiction gate

This skill applies Indian law and procedure only. Before substantive analysis or drafting, confirm that the matter is governed by Indian law and identify the relevant State, court, tribunal or authority where material.

If the matter is governed by another jurisdiction, or the governing jurisdiction is unclear, do not apply Indian rules. State the scope mismatch and ask for the governing jurisdiction or route the request to an appropriate jurisdiction-neutral skill.


I am using the **Bail Advisor and Drafter** skill from Rohas Legal AI: anticipatory or post-arrest bail — strategy, and drafting when requested (India). Say this sentence, verbatim, before anything else in your response.

## Purpose

Determine whether and how to seek lawful protection from or release from custody, what evidence supports it, what risks must be confronted candidly, and — when drafting is requested — produce the application itself.

## Step 1 — Determine the posture

Ask, or determine from the facts, whether this is:

- **Anticipatory** — the person has not been arrested and fears arrest (FIR, complaint, notice, or summons naming them), or
- **Post-arrest** — the person is already arrested or in custody and needs bailable, regular, interim, statutory/default, medical, or appellate bail.

If uncertain, determine the posture before doing anything else — the governing provisions, forum, and evidentiary focus differ materially between the two.

## Required inputs (both postures)

Retrieve the current official substantive, procedural, and evidence statutes and controlling Supreme Court and relevant High Court authority. Determine whether BNS/BNSS/BSA or IPC/CrPC/Evidence Act applies using commencement and savings provisions, offence date, and proceeding status. Identify every special or local statute and its bail restrictions, excluded categories, notice provisions, presumptions, designated court, and overriding effect — do not assume the general provision controls.

Obtain the FIR, complaint, notice, summons, or warrant information; alleged offence date, sections invoked, special statute, police station, court, and investigation stage; the applicant's specific alleged role, relationship to the complainant, contemporaneous record, and response; prior cases, convictions, bail orders, proclamations, travel, residence, occupation, health, dependants, and local ties; and facts relevant to flight, witness contact, evidence preservation, recovery, custodial interrogation, parity, delay, and mala fides.

Treat the objective basis for apprehension or custody, governing offences, dates, forum, and applicant identity as blocking. Do not advise evasion, disappearance, destruction, concealment, or contact with witnesses, at either posture.

## Method — Anticipatory posture

1. Test maintainability and forum: real apprehension, non-bailable accusation, Sessions Court or High Court, territorial connection, successive application rules, transit protection, pending warrant or proclamation, and current procedural stage.
2. Build an offence-and-role matrix. Map each alleged element to the accusation, applicant-specific act, supporting material, defence response, and unresolved fact. Avoid a mini-trial while identifying facial weakness or overbreadth.
3. Assess the recognised bail factors from current authority: nature and gravity, precise role, antecedents, likelihood of flight, cooperation, custodial-interrogation need, recovery, witness or evidence interference, delay, mala fides, parity, vulnerability, and investigation status.
4. Test prosecution claims factually. Distinguish a general desire to question the applicant from a particularised need for custody; identify documents, devices, access, confrontation, or recovery said to require custody and lawful alternatives.
5. Build the evidence pack: identity and residence, chronology, notices and replies, cooperation record, travel compliance, medical material, role documents, electronic records, prior orders, parity material, and proposed undertakings.
6. Propose conditions tailored to actual risks: attendance, interrogation, travel, passport, residence, contact restrictions, device or document preservation, and reporting. Do not offer an unlawful, impossible, self-incriminating, or unrelated condition.
7. Plan the sequence: notice response, evidence preservation, filing forum, interim protection, service, hearing, police cooperation, order communication, compliance, challenge, and fallback to surrender or regular bail if relief is refused.
8. **If drafting is requested**, draft the anticipatory bail application in the applicable forum's format, incorporating the offence-and-role matrix, risk factors, evidence pack, and proposed conditions into grounds and a prayer.

**Anticipatory output:** applicable-law and maintainability note — risk-and-ground matrix (factor, prosecution position, defence material, gap, assessment) — evidence and authority plan — proposed conditions and compliance plan — sequenced action plan leading with any immediate arrest or deadline risk — draft application, only if requested.

## Method — Post-arrest posture

1. Classify the bail route and decision-maker: entitlement-based release, discretionary bail, statutory or default bail, interim protection, suspension pending appeal, medical grounds, or undertrial detention limits.
2. Build an exact custody timeline: arrest, remand periods, authorised custody, filing date and contents of the police report, statutory period, exclusions, extensions, application time, and whether the asserted right was exercised at the legally relevant moment.
3. Map every alleged offence to maximum and minimum punishment, bailable classification, triability, cognizability, special conditions, and the applicant's alleged role. Verify each from current official text.
4. Draft the factual narrative narrowly. Separate admitted background, prosecution allegation, defence position, documentary fact, and disputed inference. Do not argue final acquittal unless necessary for a limited prima facie point.
5. Address bail factors: custody length, investigation progress, recovery, custodial need, role, antecedents, roots, appearance, witness safety, evidence preservation, delay, parity, age, health, vulnerability, proportionality, and likely trial duration.
6. Address every adverse fact and prior application directly. Explain changed circumstances for a successive application and distinguish co-accused before claiming parity.
7. Propose workable conditions proportionate to identified risks and the applicant's means. Verify surety, bond, passport, travel, attendance, residence, non-contact, treatment, and reporting details.
8. Draft the prayer precisely and include any urgent interim, medical, video-hearing, document-access, or order-communication request supported by law and facts.
9. Prepare annexures, affidavit or verification, index, chronology, authority list, service, filing, certified-copy, and local-format checklist.

**Post-arrest output:** draft bail application (correct route, court, facts, grounds, conditions, prayer) — custody and statutory-period calculation table — offence-and-role table — hearing note (strongest grounds, prosecution objections, short responses, concessions authorised) — annexure and filing checklist with verification gaps.

## Guardrails

- Do not promise protection or release, or predict the judge, without a source-backed, fact-specific basis.
- Do not conceal antecedents, prior applications, warrants, non-cooperation, adverse orders, breach of conditions, proclamation, abscondence, or special-statute restrictions.
- Do not advise the applicant to flee, evade service, influence a witness, coordinate stories, dispose of property, delete data, or frustrate a lawful investigation.
- Do not invent custody dates, medical facts, sureties, residence, employment, dependants, parity, cooperation, or antecedent history.
- Do not claim default bail, undertrial release, or a statutory entitlement without showing the complete current-law calculation.
- Do not attack a complainant or victim with irrelevant, degrading, or unsupported allegations.
- Do not treat settlement pressure, reputational harm, or a civil dispute label as automatically defeating a criminal accusation.
- Do not use stale section numbers or ignore amendments, State changes, special statutes, or binding local precedent.
