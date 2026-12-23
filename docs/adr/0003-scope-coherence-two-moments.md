# ADR 0003: Scope coherence in factory mode

## Status

Accepted.

## Context

Factory mode treats the TL's technical story as closed. A concrete contradiction between that story, the HU, and the real code can still exist. Nothing forced a written coherence table before development. A separate skill would add a routing entry and split the doubts file.

## Decision

Section 0 of `skills/zstack/SKILL.md` keeps factory mode as the path when a technical story exists. The sentence `Do not reopen the TL's decisions.` stays. A concrete contradiction between the technical story and the HU or the real code is a blocking doubt.

Before development starts, the agent writes `.scratch/<slug>/alcance.md`. The draft is a table with one row per repo or module. `scripts/check-draft-sections.sh alcance` checks the headings, the table, the real-code cell, and that every marked discrepancy is listed as blocking. The template is `docs/examples/factory/alcance.md`.

Two optional moments live as sub-steps of section 0. Moment A sits before the path split, because it runs before the meeting with the TL, when the technical story may not exist yet. Moment B lives in factory mode and runs when the technical story arrives. Both reuse `.scratch/<slug>/dudas.md`. Moment B drafts early feedback. Nothing is published or sent without the user's approval.

A separate coherence skill was discarded. It would add a routing entry and split the doubts file.

## Consequences

- Factory mode gains a checkable alcance draft and two optional sweeps. Routing stays unchanged.
- Development stops when the alcance table marks a discrepancy, until the team answers the blocking doubt.
- The TLA+ model in `docs/statechart/` does not cover section 0, so it does not change.
