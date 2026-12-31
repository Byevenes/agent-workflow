# Routing

Which host runs which kind of work. This is the only host map. It does not copy models, size thresholds or permissions; those live where they are enforced.

| Host | Runs | Never |
| --- | --- | --- |
| Orchestrator (chat bot) | Coordinates: classifies, plans, delegates, short reports | Heavy code research or long edits on a client project |
| Cursor `agent -p` on the Mac | Heavy work: implementation, code research, technical analyses, reviews, scanner runs, zStack edits, always inside a worktree | Work outside the task worktree |
| OpenCode | Exploration and second opinions on non-client work | Any client project (`$CLIENTS_ROOT/**`) |
| Cloud Agents | Only on an explicit order from the owner | Default host for anything |

## Home repo

`agent-workflow` is the home repo. Shared skills, steering files and the wiki live here. Project-specific context does not.

- Each project repo keeps a minimal `AGENTS.md` at its root, with that repo's own context (commands, map, conventions).
- This home only points at those repos. It never copies their project context into this tree.
- Worktrees live inside each clone, not in the home.
- Issues that cross repos are filed in this home.

The first personal-repo pointer is `Byevenes/zwt` (`AGENTS.md` at the repo root). An agent starting from this home should read that file for zwt context instead of duplicating it here.

## Verification ladder (escalera de verificación)

Seven layers, from most to least deterministic.

1. Code shape: types, deep modules, codemods, deleting dead code.
2. Static analysis: custom lint, import boundaries, unused exports.
3. Tests: property, mutation, golden.
4. Formal methods: TLA+, Lean.
5. Runtime: checks that fail while the program runs.
6. Feedback loop: CI, evals.
7. Agent judgment: rules and skills, only for what no tool decides.

Every new rule goes in the lowest-numbered layer that can check it. Prose in a rule or skill file is layer 7; write it only when layers 1 to 6 cannot hold the rule, and delete it when a lower layer starts enforcing it.

An agent that changes how a zStack skill behaves passes `scripts/check.sh` (or that skill's eval, when it has one) before the PR and pastes the result. An update that only refreshes stale data (a pin, a date, a path, a count) goes straight to the PR.

## Shift left

When a review, or a bug found after it, shows a repeatable class of error, turn that class into a type, a lint rule, a test, or a CI check before the next review. When the conversion cannot land in the same change, leave an explicit pending item that names the class and the barrier it should become. When the class cannot be automated, write why no lower layer of the verification ladder can hold it, and delete the prose that a barrier already replaced.

An intermediate slice runs only deterministic checks: lint, typecheck or build, and tests. It does not launch a review. The review runs once, at the end of the branch, after every slice is committed locally and those checks are green.

## Delivery evidence

Frontend, backend and CLI deliveries show observable evidence before and after the change, with one verdict: `VERIFIED`, `NOT VERIFIED` or `INCONCLUSIVE`. The template, the frontend and backend checks, the retry cap and the sanitizing rules are in `docs/delivery-evidence.md`. Section 5 of `skills/zstack/SKILL.md` asks for that block, and `skills/zpr/SKILL.md` puts it in `## Evidence`.

## UI research

Before implementing a non-trivial UI, research the interaction the way `/ui-research` does: state the decision, open real references instead of recalling them, cite how each finding was known, and close with one recommendation and what to skip. The planning rule is in section 2 of `skills/zstack/SKILL.md`. Do not install a research tool for this.

## Visual proposals

Before creating a repo or writing production code for a non-trivial new UI or an MVP, show 3 genuinely distinct visual proposals so the user can pick a direction. The proposals differ in layout and interaction, not only in color. Combine `principle-exhaust-the-design-space` with `/ui-research`, keep the look clean and free of AI slop, and use synthetic data. After the direction is chosen, write a short PRD or spec with `zgrill` and `zspec`, choose a pragmatic stack for that MVP without over-engineering day 1 and only in technologies the owner controls, then implement and show the delivery evidence. Small tasks, and changes that add no new UI, skip this step. The planning rule is in section 2 of `skills/zstack/SKILL.md`.

## Design principles

Before a design decision or a review, load the target repo's design principles with `design-principles`. The canonical file is docs/design-principles.md in that target repo. This home does not copy it. If the file is missing, or the user asks to draft it, record 5 to 9 principles from repo evidence and leave the file as a draft until the owner confirms. The planning rule is in section 2 of `skills/zstack/SKILL.md`.

## Project goals

When success for a project or a subsystem is undefined, or when judging a change against a named metric, use `project-goals`. The canonical file is docs/project-goals.md in the target repo. This home does not copy it. Never invent a baseline. If a measurement did not run, write `not measured`. The planning rule is in section 2 of `skills/zstack/SKILL.md`.

## Sharpen

On Large and Critical only, zStack runs the pstack `sharpen` skill on the task or prompt before sending it to Cursor CLI or to zninja. Sharpen deepens the task and does not enlarge its scope. Small and Medium skip it. Read the skill by path; it is user-invoked. Record `sharpen: applied`, `sharpen: skipped (Small)`, `sharpen: skipped (Medium)`, or `sharpen: not run (<reason>)`. A missing skill is `not run`, and the run continues. The planning rule is in section 2 of `skills/zstack/SKILL.md`.

## zStack inbox

When a retro produces an improvement for zStack itself (skills, scripts, hooks, or docs of this repo), zretro also appends an open entry to `docs/zstack-inbox.md`. zLab, the bot that maintains agent-workflow, picks up open entries. If this repo is not reachable, the entry goes to `.scratch/zstack-inbox-pending.md`. Entries stay generic.

## Personal repos and zwt

In a personal repo, when `zwt` is installed, create the task worktree with `zwt new <slug>` and check the checkout with `zwt doctor --output json`. Pin the reader to `schemaVersion` 1; a reader pinned to 1 ignores fields it does not know. `scripts/setup-check.sh` reports this as an info line when `zwt` is installed, and never fails the setup for it. Client repos do not use `zwt`.

## Where the rest lives

- Models per role and quota fallback: `docs/model-matrix.md`.
- Client user story pre-stage, including factory mode when the TL wrote a technical story: section 0 of `skills/zstack/SKILL.md`.
- Review by size: section 4 of `skills/zstack/SKILL.md`.
- Delivery, merge, push and client commit rules: section 5 of `skills/zstack/SKILL.md`.

When this table and one of those sections disagree, the section wins and this table gets fixed.
