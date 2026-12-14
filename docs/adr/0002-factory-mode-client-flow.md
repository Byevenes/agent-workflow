# ADR 0002: Factory mode for client tickets

## Status

Accepted.

## Context

For some client tickets the TL writes a technical story before development. It already carries repo and base branch, scope, contracts, decisions, constraints and pointers for the developer. The analysis, the questionnaire and the TechSpec of section 0 would redo that work.

## Decision

Section 0 of `skills/zstack/SKILL.md` picks the path by one fact: a technical story from the TL exists for the ticket. If it does, factory mode reads the story with the HU and skips `to-analysis`, `client-questionnaire` and `to-techspec`. If it does not, the analysis flow stays as it was. The repo holds no list of clients.

No doubt goes straight to the ticket comment. The agent lists every doubt, marked blocking or non-blocking, for Brayan's conversation with the internal team. A blocking doubt stops development until the team answers. A non-blocking one does not stop development. After that conversation, Brayan decides which doubts really go in the ticket comment, and only then the agent drafts the comment with exactly those doubts.

The agent only drafts what leaves the machine: the ticket comment, the branch comment with its team chat text, the QA delivery document and the formal email. Brayan publishes or sends them. The client's PO moves the ticket states. Templates live in `docs/examples/factory/` and `scripts/check-draft-sections.sh` checks their headings.

## Consequences

- A ticket with a story skips three skills. A ticket without one costs what it cost before.
- Local Sonar before the final push becomes a required step in this mode, and "not run" is a valid result that is never reported as OK.
- The TLA+ model in `docs/statechart/` does not cover section 0, so it does not change.
