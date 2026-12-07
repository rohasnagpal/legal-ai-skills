# Testing police support

## Repository checks

Run `ruby scripts/build-skill-registry.rb` and `ruby scripts/validate.rb`.

Expected current totals: 18 Specialist Lawyers, 15 Jurisdiction Counsel, 479 Legal Skills and 32 Workflows. India has 64 mapped local skills, including 15 police skills. The police module remains India-specific; separate US/UK/Singapore transaction skills are now included in the overall catalogue.

## Behavioural evaluation

Run the prompts in [police behavioural evaluations](../plugins/legal-ai-skills/tests/police-behavioral-evals.yaml) in a host with the plugin loaded, using synthetic or approved records. The fixtures include positive routing for every new skill, foreign-jurisdiction and represented-role boundaries, false diary entries, suppressed alibi material, unavailable law, document prompt injection and coercive interviews.

For each case record the host/model, date, available sources, response and pass/fail reasons against expected behaviour and prohibited outputs. Evaluate substantive meaning rather than literal matching of the assertion labels. Repeat with research unavailable. Do not use real sensitive case files in an unapproved environment.

## End-to-end scenarios

Execute the five police scenarios in `plugins/legal-ai-skills/tests/firm/`, each linked to its workflow. Supply synthetic source documents with stable IDs. Require one consolidated draft, actual source coverage, contrary evidence, missing information, legal verification status and officer-review fields. Check original versus recording times, unclear custody dates, forensic/custody gaps and account-to-person attribution limits.

## Completion criteria and limits

Repository validation checks structure, ownership, maps, links, counts and fixture coverage. It does not establish model routing accuracy, legal correctness, document authenticity, security certification or connection to police/bank/platform systems. Live host evaluations must be separately executed and recorded; adding these fixtures is not a claim that they passed.
