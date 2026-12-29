---
name: project-goals
description: "Define what success means for a project and its subsystems, and check work against those goals. Use when goals are missing, when planning a change, or when judging whether work moved a named metric."
---

# Project goals

Define what success means for a project and its subsystems, and check work against it.

Two layers. Project goals are 3 to 5 outcomes. Each subsystem goal traces to a project goal.

Mark the file as a draft until the owner confirms it.

The canonical file lives in the target repo at docs/project-goals.md. Other docs in that repo link to the file and never copy it. This home repo does not hold that file.

Pick subsystems from the repo's own map (commands, modules, services, or the feature map). Both layers use the same fields and one `G-n` sequence.

Each goal has an id (`G-1` and up), an outcome, a metric, a measurement method as an exact command or check, a baseline, a target, and a guardrail. The baseline is measured, with date and commit, or `not measured`. The guardrail names what must not get worse. A goal missing a metric, a method, or a guardrail is not ready to judge work by.

Never invent numbers. Baselines come from real runs. If a run did not happen, write `not measured`. When the method is a whole suite, the suite result is the baseline; a per-file or per-assertion count that was not printed separately is `not measured`. An expected failure counts as passing only while it stays expected, and the goal says so.

Shape: a `# Project goals` title, the draft line, `## Project goals`, `## Subsystem goals` (each naming the project goal it serves), a `## Met` section, and a changelog line with date and commit.

## Judge work

- Before a change, state which goal it serves, or label it honestly as serving none.
- After the change, report before and after from the named method, with the guardrail.
- If the target improves and a guardrail breaks, treat it as a tradeoff to escalate. Judge that tradeoff with design-principles.

## Maintain

- Review the goals per release.
- Retire a met goal visibly into a "met" section.
- The owner approves project-level goal changes.

Follow the target repo's naming rules for examples. Never put client, company or person names, or client data, in the file.
