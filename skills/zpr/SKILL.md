---
name: zpr
description: "zStack wrapper for Matt Pocock's pr skill. Use whenever you write a PR or MR body."
---

# zpr

Read `~/.agents/skills/pr/SKILL.md` and follow it (Summary visual, Evidence, Merge Danger), with these additions in this order:

1. `## Why` first: what changes and why, in 2 or 3 sentences, in the user's goal words.
2. `## Summary`: Matt's smallest visual. Use Mermaid when a flow or the architecture changes.
3. `## Files`: one table, rows grouped by intent (for example hooks, docs, scripts), one line per file.
4. `## Evidence`: only checks that actually ran, each with its real output or result. Say what was not verified. For a UI, TUI, or visible-flow change, attach a screenshot, a terminal recording or trace, or a Mermaid diagram, since the diff alone is not the review.
5. `## Merge Danger`: door, blast radius, and how to roll back.
6. `## Left out`: follow-ups and known gaps.

Write in the repo's language. Never paste secrets, tokens or client data.

Open the PR only after the single final review gate in section 4 of `skills/zstack/SKILL.md`: deterministic checks green, one review over `BASE_SHA..HEAD_SHA`, fixes applied, and local static analysis run when the repo uses it. In `## Evidence`, name the review once, with its verdict and the model that ran, from `.scratch/<slug>/review-gate`.

- Personal repos: use this for every PR. CI fails a body without `## Why`, `## Summary` and `## Merge Danger`.
- Client repos (the clients root from local config, `$CLIENTS_ROOT/**`, GitLab client MRs): write a suggested body to `.scratch/pr-body.md` for Brayan. Never post it or open the PR or MR yourself.

If Matt's file does not exist, use the six sections above on their own.
