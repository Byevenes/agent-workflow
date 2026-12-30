---
name: zretro
description: "zStack wrapper for Matt Pocock's retro. Use at the end of every Medium, Large or Critical task, on a Small task that had an error, and every time the user corrects the agent."
---

# zretro

Read `~/.agents/skills/retro/SKILL.md` and follow it, with these overrides:

- For each mistake, ask first: what change to the code or its structure would have made this mistake impossible, or caught it at once? The codebase is the prompt, so improve it before adding rules.
- Pick the fix in this order: a domain model or module boundary (one owner, a deep module with a small interface, a clear name in `GLOSSARY.md`), then a type that makes the bad state unrepresentable, then a behavior test, then a lint, hook or `scripts/check.sh` guard whose error names the fix. Prove it fails on the real mistake from this session.
- Rule or skill text is the last resort. Write `no structural fix because <reason>` before you add one.
- An added agent or a written rule is not ready unless the proposal says why a hook, lint, test, or type is not enough.
- When a barrier replaces a sentence in a skill, rule or AGENTS.md, delete the sentence in the same change.
- Start from `~/.cursor/skills/zstack/scripts/route-audit.sh` (agent-workflow: `scripts/route-audit.sh`): every inline edit without a reason and every Large or Critical branch close without zsensei is a mistake to retro. An intermediate slice without zsensei is not.
- An error that escapes a Medium review becomes a new deterministic check, not more skill text.
- Shift left: when a review or a later bug shows a repeatable error class, propose the type, lint, test, or CI check that catches it before the next review. If it cannot land now, leave it as an explicit pending item. If it cannot be automated, say why and delete the prose a barrier replaced.
- Review every pendiente in the retro log before proposing a new change.
- Confirm the row when the mistake did not return. The state becomes confirmado.
- Revert the row when the change did not help. The state becomes revertido, and the script restores the pre-change bytes when that is safe.
- In a personal repo, run `scripts/retro-log.sh begin` before the edit and `scripts/retro-log.sh seal` after it.
- A client proposal is not a log row until the change is applied.
- When the script is absent, write the same TSV by hand.
- At close, write `.scratch/<slug>/calibracion.md` with the fields zstack section 5 names.
- On a Large or Critical close, add a `## Modelos` table to that file, one row per subagent, using the shape in `docs/examples/calibracion-large.md`. Read `docs/model-matrix.md` for the preferred slug. The review role falls back to `grok-4.7-high` from 80% of Other Models or when that quota is exhausted; on Critical a fallback the owner has not chosen is stopped. Also read `.scratch/<slug>/review-gate`: more than one review on the branch without a recorded exception is a mistake to retro.
- Present the candidates ranked, as Matt's retro says. The user picks.
- Personal repos: implement the picked barriers in the same PR or a follow-up PR.
- Client repos: write the proposal to `.scratch/retro-<date>.md` only. Brayan approves before anything changes.
- When a picked improvement is meant for zStack itself (skills, scripts, hooks, or docs of agent-workflow), also route it to zLab, the bot that maintains agent-workflow. Append one entry to `docs/zstack-inbox.md` in the agent-workflow repo. Each entry has the date, a generic description of the improvement, the source retro file name, and `status: open`. Later states are `taken` and `done`. Keep the entry generic: no client names, ticket ids, people, client code, or client paths. If agent-workflow is not reachable, write the same entry to `.scratch/zstack-inbox-pending.md` for later copying. Still write the retro log.

If Matt's file does not exist, use the overrides above with the seven retro categories: navigation, automated checks, coding standards, steering files, tool economy, no-ops, information access.

## Metric and limits

- Measure a retro by outcome, not by process: which repeated mistake did the last change prevent, and how many defects escaped to review, CI or the user since the last retro. Write both in the retro. A change that prevented nothing is a candidate to remove.
- Keep at most 3 open PRs per repo. Merge or close one before you open another.
- No new gate (check.sh guard, hook, script or skill rule) unless the same change removes one, or the proposal names the escaped defect it would have caught. Remove unused gates at the next retro.
- The retro may report `scripts/revert-rate.sh` output for the period as a quality metric.
