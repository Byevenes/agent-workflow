---
name: design-principles
description: "Record, maintain, and consult a target repo's durable design principles. Use before a design decision or review, when that file is missing, or when the user asks to draft or change those principles."
---

# Design principles

A principle is a decision rule that picks a side in a tradeoff. Write it as "when X conflicts with Y, choose X, because Z". It names something it rejects. A value statement is not a principle.

The canonical file lives in the target repo at docs/design-principles.md. Other docs in that repo link to the file and never copy it. This home repo does not hold that file.

## Record

Use this when the file is missing, or when the user asks to draft it.

1. Mine evidence first. Read README, AGENTS.md, CONTRIBUTING, docs/adr, other docs (commands, feature map, retro, learning notes), lint and config, CI workflows, tests, code shape, and repeated decisions in git history.
2. Merge overlapping candidates into one principle, then draft 5 to 9. Each has an id (`DP-1` and up), a name, the rule, the tradeoff it resolves, evidence as repo paths, and one thing it would reject.
3. Use this shape: a `# Design principles` title, a draft line until the owner confirms, one `## DP-n. <name>` section per principle with the rule and bullets for tradeoff, evidence and rejects, and a `## Changelog` table (date, change, evidence) that starts with the first draft. Link the file from the target repo's AGENTS.md when that file exists.
4. Order the list by priority. The first principle wins when two conflict.
5. Mark the file as a draft until the owner confirms. Propose. The owner approves every change to the principles.

## Consult

Before a design decision or a review, load the file.

- Name the 1 to 3 principles that bear on the decision. State the choice each one pushes toward.
- If principles conflict, apply the higher-ranked one and flag the tension.
- If none covers the decision, decide, record the choice as a candidate principle, and surface it.
- End by naming the principles that shaped the decision and what they changed, or say none applied.

## Maintain

- Amend or retire a principle rather than add another that overlaps it.
- Keep a short changelog with the date, the change, and the evidence.
- Never silently let code and a principle diverge. If they diverge, flag it and propose an amend, a retire, or a code change.

Follow the target repo's naming rules for examples (for example placeholder names it requires). Never put client, company or person names, or client data, in the file.
