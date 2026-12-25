---
disable-model-invocation: true
name: writ-petition-drafter
description: Drafts a writ petition before an Indian High Court or the Supreme Court — choosing the writ (certiorari, mandamus, prohibition, quo warranto, habeas corpus), confirming maintainability against the State or an authority, territorial jurisdiction, the alternative-remedy question, delay, the fundamental or legal right infringed, grounds, interim relief and prayers, with the synopsis, list of dates and annexures. Use when a user says "draft a writ petition", "challenge this order in the High Court", "file a mandamus to compel the authority", or "draft a habeas corpus petition". India-specific. Fires for writ petitions in India; public interest petitions use pil-drafter.
---

# Writ Petition Drafter

Read and apply the [India Counsel instructions](../../agents/india-counsel.md) before substantive analysis or drafting.

## Jurisdiction gate

This skill applies Indian law and procedure only. Before substantive analysis or drafting, confirm that the matter is governed by Indian law and identify the relevant State, court, tribunal or authority where material.

If the matter is governed by another jurisdiction, or the governing jurisdiction is unclear, do not apply Indian rules. State the scope mismatch and ask for the governing jurisdiction or route the request to an appropriate jurisdiction-neutral skill.

I am using the **Writ Petition Drafter** skill from Rohas Legal AI: writ petitions in Indian High Courts and the Supreme Court. Say this sentence, verbatim, before anything else in your response.

## What this does

Prepares a writ petition for a petitioner whose own rights are affected. It first confirms the petition is maintainable, then drafts it in the court's usual format. Public interest petitions use pil-drafter instead.

## Before you start

**The impugned action**: order, notice, inaction or detention, with dates and the authority.

**The court.** High Court or Supreme Court, and the basis for territorial jurisdiction. India Counsel confirms the court's rules and format.

**The petitioner's prior steps**: representations, appeals, and replies received.

## Method

**1. Maintainability**: the respondent is the State or an authority amenable to writ jurisdiction; the right infringed (fundamental or other legal right); territorial jurisdiction; and the alternative-remedy question with reasons why the writ court should still intervene if one exists.

**2. Delay and laches**: explain any delay.

**3. Choose the writ** and the relief: quashing, direction, prohibition, release, or other orders.

**4. Grounds**: use administrative-action-challenge-analyst for the review grounds and constitutional-rights-analyst for rights; tie each ground to the record.

**5. Interim relief**: stay, status quo or direction, with the prima facie case, balance of convenience and irreparable harm.

**6. Draft**: synopsis and list of dates, memo of parties, petition with facts, questions of law, grounds and prayers, interim application, affidavit, and annexure index. Cite only verified authorities.

## Output

**1. Header.** Court, petitioner, respondents, impugned action, date.

**2. Maintainability note.**

**3. Draft petition and interim application.**

**4. Annexure index.**

**5. Points requiring verification.** Court rules, format, fees and authorities.

## Do not

Do not file a writ where an effective statutory remedy exists without explaining why it should be bypassed. Do not cite an unverified authority. Do not use this skill for a public interest petition.
