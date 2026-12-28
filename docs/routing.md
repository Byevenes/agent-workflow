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

## Where the rest lives

- Models per role and quota fallback: `docs/model-matrix.md`.
- Client user story pre-stage, including factory mode when the TL wrote a technical story: section 0 of `skills/zstack/SKILL.md`.
- Review by size: section 4 of `skills/zstack/SKILL.md`.
- Delivery, merge, push and client commit rules: section 5 of `skills/zstack/SKILL.md`.

When this table and one of those sections disagree, the section wins and this table gets fixed.
