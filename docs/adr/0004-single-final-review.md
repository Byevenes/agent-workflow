# ADR 0004: One final review per branch

## Status

Accepted.

## Context

The review role runs on a model from the Other Models quota. Reviews repeated on every slice, every fix, and every intermediate session, with up to three rounds per change. Repeated reviews of code that later slices changed again spent that quota without adding a finding the final review would miss. Deterministic checks already cover the repeatable mistakes.

## Decision

- An intermediate slice runs only deterministic checks: lint, typecheck or build, and tests. No intermediate review is required.
- One review per branch, at the single final review gate: every slice committed locally, deterministic checks green, one zsensei review over `BASE_SHA..HEAD_SHA`, fixes applied, local static analysis when the repo uses it, then the push. A deterministic check that failed or did not run blocks the review.
- After the review, minor fixes and static-analysis fixes are validated with deterministic checks, optionally with an independent `grok-4.7-high` session over the delta. One re-review over the delta is allowed only when the architecture, a public contract, or critical risk changed.
- Quota: warn from 75% of Other Models. From 80%, or when that quota is exhausted, the review falls back to `grok-4.7-high`. On Critical, ask the owner before the fallback.
- `scripts/review-gate.sh` records each review per branch in `.scratch/<slug>/review-gate` and blocks a second review unless the exception `architecture`, `public-contract`, or `critical-risk` is recorded. `scripts/cursor-delegate.sh --role review` runs it.
- Shift left (`docs/routing.md`): a repeatable error class found by a review or a later bug becomes a type, lint, test, or CI check before the next review, or an explicit pending item.

Keeping up to three review rounds was discarded because each round re-read fixes that deterministic checks can validate.

## Consequences

- A branch spends at most one review, plus one re-review for a recorded exception.
- `scripts/route-audit.sh` judges a missing review at branch or task close, not on intermediate slices.
- The review can run on the documented fallback model when the Other Models quota is high.
