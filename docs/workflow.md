# Workflow

Size picks the path. Risk outranks file count. Section 1 of `skills/zstack/SKILL.md` applies the token budget before the size line. The path below uses the printed size. Auth, permissions, personal data, payments, a new secret or credential, or a new integration is critical at any file count.

`skills/zstack` classifies and calls only that path, and is always on through `rules/zstack.mdc`. Code is written by the `zninja` subagent with `poteto-mode`. The inline trigger is in section 3 of `skills/zstack/SKILL.md`. Full map: `docs/software-factory.md`. On OpenCode, Sisyphus may split a large change, and it follows the same skill. It does not open the other installed routers. This repo does not rewrite Sisyphus on disk.

Engineer Lead, on the outer loop, can split work before it arrives. It does not implement. Dr Eggbot designs bots and stays outside this chain.

## How a change moves

```mermaid
flowchart TD
  intake[Intake] --> size{Size by risk}
  size -->|one area, no sensitive boundary| smallPath[zninja with poteto-mode and a focused test]
  size -->|several pieces, one session| medPath[zgrill then zspec then poteto-mode then a light review]
  size -->|several slices or more than one session| largePath[zwayfinder zspec ztickets then one new session per slice]
  size -->|sensitive boundary| critPath[spec then poteto-mode then one final zsensei review then zsecurity]
```

A sensitive boundary is critical at any file count. It does not re-enter the medium or large stop checks.

```mermaid
sequenceDiagram
  participant You
  participant Router as zstack
  participant Impl as zninja
  participant Review as zsensei
  participant Audit as zsecurity

  You->>Router: task
  alt Small
    Router->>Impl: task, no spec
    Impl-->>You: change and a focused test
  else Medium
    Router->>Router: zgrill and zspec
    Router->>Impl: spec
    Impl-->>You: diff and a light review
  else Large
    Router->>Router: zgrill and zspec
    Router->>Impl: spec
    Impl-->>Review: diff
    Review-->>You: one review
  else Critical
    Router->>Router: zgrill and zspec
    Router->>Impl: spec plus security-and-hardening
    Impl-->>Review: diff
    Review->>Audit: after the review
    Audit-->>You: security pass
  end
```

Inline runs skip the Router->>Impl handoff.

## Paths

- **Small.** One clear area, one session, no sensitive boundary. `zgrill` (grill-me) only if a decision is open. Then `zninja` with `poteto-mode`. A focused test if behavior changes. No spec. No PRD, Figma, or Stitch unless the user points at one. No `zsensei`, no `zsecurity`.
- **Medium.** Several pieces, one session, and none of the critical boundaries. `zgrill` (grill-with-docs), then `zspec` (to-spec). `prd-td-coherence` only when a PRD and a design already exist. `poteto-mode` with pstack's `tdd`. Typecheck, tests, lint, and gitleaks are mandatory. A light review rejects a test that passes and proves nothing and points at the section 5 delivery report. `zsensei` only for security, auth, destructive git, a public contract, or a diff over 400 changed lines. `zretro` once. Read a visual reference only when one exists.
- **Large.** Several slices or more than one session, and none of the critical boundaries. `zgrill` or `zwayfinder`, then `zspec` and `ztickets`. Do not start a map when the spec is already ready or the way is already clear. A human gate before code. Then the slice loop: one new session per ticket, checks, local commit, stop. A recovery plan does not replace that new session. Each intermediate slice runs only deterministic checks. After the last slice, the single final review gate runs `blast-radius` (`skills/blast-radius/SKILL.md`, `scripts/blast-radius-callers.sh`) and one `zsensei` review over `BASE_SHA..HEAD_SHA` through `scripts/review-gate.sh`, then `zretro`. The caller report lists every in-module caller, including private methods and indirect callers. The check fails when the report misses one.
- **Critical.** Auth, permissions, personal data, payments, a new secret or credential, or a new integration, at any file count. Its own sequence: `zgrill`, `zspec`, `poteto-mode` with `security-and-hardening`, `zsensei`, then `zsecurity`. It does not stop at the medium or large boundary check.

A non-trivial new UI or an MVP shows 3 genuinely distinct visual proposals before a repo is created or production code is written. The user picks a direction, then a short PRD or spec (`zgrill`, `zspec`) and a pragmatic stack. Small tasks, and changes that add no new UI, skip this step. Details: section 2 of `skills/zstack/SKILL.md`.

## Slice verification

Run the same suite on the base branch and on HEAD with `scripts/classify-test-failures.sh`. A HEAD failure is env-known only when the same id and the same detail fail on the base branch. Real failures block the slice. With no base result, every HEAD failure is real.

## Examples

A button label change is small. The task is already clear, so `grill-me` is skipped. `poteto-mode` edits it. No spec and no review agent.

A one-session feature with two states and an unclear empty case is medium. `grill-with-docs` settles the empty case, `to-spec` writes it down, `poteto-mode` builds it, and a light review reads the diff.

A change that stores a new personal-data field is critical whether it is a few lines or several files. It follows the critical sequence: a spec, `poteto-mode`, `zsensei`, then `zsecurity`.

## Not loaded

Installed skills and agents that this path does not call stay on disk. Other repos may still name them. The list is in `docs/value-review.md`.
