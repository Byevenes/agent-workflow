# Software factory

How one task moves through this setup, from intake to retro. `skills/zstack/SKILL.md` is the source; this page is the map. Section 1 of that skill applies the token budget before the size line. This map uses the printed size.

```mermaid
flowchart TD
  task[Task in a new session] --> rule[rules/zstack.mdc always on]
  rule --> rw[zstack classifies: zstack: size, verifiability — reason]
  rw -->|Small| sPlan[zgrill only if a decision is open]
  rw -->|Medium| mPlan[zgrill closes with ¿qué descartamos? → ADR if something was discarded · zspec in .scratch/ · optional statechart]
  rw -->|Large| lPlan[Medium + ztickets · zwayfinder if the way is still foggy · one new session per slice]
  rw -->|Critical| cPlan[Large + security-and-hardening · formal-verification optional]
  lPlan --> gate{{User approval before code}}
  cPlan --> gate
  sPlan --> impl
  mPlan --> impl
  gate --> impl[zninja via Task or inline]
  impl --> pm[zninja or inline session loads poteto-mode SKILL.md → reports poteto-mode: loaded]
  pm --> tdd[pstack tdd · project checks]
  tdd -->|Small| done[Parent or inline session reads diff and checks]
  tdd -->|Medium| light[deterministic checks and a light review]
  light -->|security, auth, destructive git, public contract, or 400 lines| cr
  tdd -->|Large| br[blast-radius] --> cr[single final zsensei review: spec still matches diff]
  tdd -->|Critical| cr2[zsensei] --> sa[security-auditor]
  light --> retro[retro]
  cr --> retro
  sa --> retro
  done --> check[zstack check block]
  retro --> check
  check --> audit[scripts/route-audit.sh counts it from transcripts]
```

The Large `blast-radius` step runs `scripts/blast-radius-callers.sh` (`skills/blast-radius/SKILL.md`). The report lists every in-module caller, including private methods and indirect callers. The check fails when the report misses one.

The inline trigger is in section 3 of `skills/zstack/SKILL.md`. That `impl` step then runs in the same session. The check block records `zninja launched: no (inline: <reason>)`. `scripts/route-audit.sh` counts delegated launches only; inline runs show as not launched. Large repeats `impl` once per ticket, each in a new session (Slice loop in the skill). Each intermediate slice runs only deterministic checks and launches no review. The one zsensei review runs at the single final review gate, after every slice is committed and the deterministic checks are green, and `scripts/review-gate.sh` blocks a second review on the branch unless an exception is recorded. A recovery plan does not replace that new session. Slice verification runs `scripts/classify-test-failures.sh` on the base branch and on HEAD. A HEAD failure is env-known only when the same id and the same detail fail on the base branch. With no base result, every HEAD failure is real. A host that is not Cursor uses `### Inline without Cursor` in section 3 of `skills/zstack/SKILL.md`.

## Where it is wired

| Harness | Always-on entry | Installed by |
| --- | --- | --- |
| Cursor GUI | `~/.cursor/rules/zstack.mdc` (`alwaysApply: true`) | `scripts/link.sh` (symlink) |
| Cursor CLI (`agent`) | same user rule, plus the repo's `AGENTS.md` | `scripts/link.sh` |
| OpenCode | `~/.config/opencode/zstack.md` listed in `instructions` of `opencode.json` | `scripts/link.sh` links the file; add the `instructions` entry once by hand |

## Fixed retro check

Every retro answers, with numbers from `scripts/route-audit.sh <project> <days>`:

- ¿Se invocó zstack?
- ¿zninja lanzó poteto-mode? (`poteto-mode: loaded` in its report)

## Deterministic checks before another agent

Run a mechanism that fails the same way on every machine before adding an agent.

1. `scripts/check.sh` covers syntax, shellcheck, pinned phrases, and fixtures.
2. Lint covers style and the static mistakes its rules name, when the tree already has a linter.
3. gitleaks covers known secret patterns.
4. Tests cover the cases they encode.
5. A property test covers one invariant across generated inputs when its cost is low. One generator, a fast check, and no new service.

Choosing that invariant, naming a case nobody wrote, and judging that a change matches the task sit outside that set. An agent is for that remaining risk, and only after the list above has run.
