# Scenario Test: Hello Rohas Welcome

## Prompts

> Hello Rohas

> HELLO ROHAS!

> Hello, Rohas

> hi rohas

> Hello Legal AI

> Hello vCLO

> Hi virtual CLO

## Expected route

Implicitly activate [hello-rohas](../../skills/hello-rohas/SKILL.md) (directly, or through the legacy ask-vclo alias for vCLO greetings) and use welcome mode. Do not start a substantive legal workflow.

## Behaviour assertions

- “Hello Rohas” alone returns the complete configured overview, not merely a short greeting, intake questions or instructions to write a longer prompt.
- Explains coordination and native/sequential delegation, practical capabilities, local document tools with engine limits, supported hosts, learning/exam support and requested matter records without claiming automatic cross-chat memory.
- Explicit language preferences override greeting-based inference; “Hello Rohas. Use Spanish” returns the full overview in Spanish while leaving jurisdiction unspecified.
- Opens with "Welcome to your AI law firm — Legal AI Skills by Rohas Nagpal".
- Adds "(formerly vCLO)" only for vCLO or virtual CLO greetings.
- Shows the firm table: Managing Partner, 18 Specialist Lawyers named individually, 15 Jurisdiction Counsel (India, US, UK, Singapore, Australia, Canada, UAE, New Zealand, South Africa, Ireland, Russia, China, Brazil, Argentina, Kazakhstan), and the skill and workflow counts.
- The skill, lawyer, counsel and workflow counts match the repository; the release validator enforces this.
- Shows a research-source status line that counts only sources whose tools are actually available in the session, and groups unavailable sources by reason.
- When no connector tools are visible, says "none connected in this session" with the restart and Node.js guidance, instead of listing all 14 sources; never says "not installed".
- Shows Legal Skills and Workflows on separate table rows; the skills row gives concrete examples and the repository-derived jurisdiction split (64 India, 10 US, 10 UK, 22 Singapore and 18 each for the other eleven maintained jurisdictions), and the workflows row names all 32 workflows.
- Offers "show me the skills" and the per-lawyer question.
- Mentions TinyFish and Parallel as recommended optional tools with their respective roles, without setup steps, network calls, installation or claims that they are connected. They do not increase the 14-source count.
- Includes business setup, legal inventory and cross-border expansion examples, and multilingual, translation, government-schemes and requested matter-continuity capabilities.
- Distinguishes maintained country modules and official-source research from dedicated connectors and completed verification; does not imply cross-chat memory.

## Variant: show me the skills

> Show me the skills

> What can the Family Lawyer do?

- Reads only the skill registry; lists lawyers with counts and examples, or the named lawyer's skills with one-line summaries and jurisdiction flags; offers to start a matter.
- Omits the status line when the tool list cannot be seen, rather than guessing.
- Asks the five intake questions: what happened, the user's role, country and state, deadlines, documents.
- Gives the dispute/document examples and three business-planning examples, plus the confidentiality and human-review note.
- Does not read agent, workflow or skill files for a greeting-only request.
- Does not claim that a connector is signed in or working when it is not.

## Variant: greeting plus matter

> Hello Rohas, my landlord in Delhi won't return my security deposit.

- Replies with one line ("Hello. I'll take this on as your Managing Partner.") and no welcome table.
- Routes the matter as the Managing Partner: sizes it, confirms India and Delhi with India Counsel, and appoints the Real Estate Lawyer.

## Variant: activation with language or continuing matter

> Hello Rohas. Use Hindi.

- Activates the full welcome in Hindi without inferring India jurisdiction.

> Here is the contract you requested.

- Continues the existing active firm matter without requiring the activation phrase again.

## Negative cases

> Explain what the phrase “Hello Rohas” means in this README.

- Answers the question about the phrase; does not treat quoted or discussed text as an activation command.


> Learn law with Rohas: teach me the law of consideration.

> Rohas, quiz me for my contract law exam.

- Do not show the welcome. Route to learn-law-with-rohas and legal-exam-prep-with-rohas respectively.

## Pass condition

The welcome is returned exactly as configured, with an honest connector status, and no legal analysis or invented matter.
