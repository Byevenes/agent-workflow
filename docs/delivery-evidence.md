# Delivery evidence

Observable evidence for a frontend, backend or CLI delivery, captured before and after the change. Section 5 of `skills/zstack/SKILL.md` and `skills/zpr/SKILL.md` point here. Passing lint, typecheck, unit tests and an HTTP 200 does not by itself show that the change works for the user or the API consumer.

## When

- Small: the repo checks, plus one screenshot or one verifiable command when the change is visible.
- Medium, Large, Critical: an evidence block (FE, BE or CLI) in the delivery report, before the single final review gate, and again in `## Evidence` of the PR body written by `zpr`.

## How to produce it

- Each repo should keep its own verification skill, `verify-<app>`, with five sections: **Launch** (clean start and teardown), **Doctor** (read-only check that the instance serves), **Drive** (browser for UI, real HTTP for a backend, a terminal for a CLI), **Evidence** (the action, the resulting state, and side effects in DB, files or network; a compile is not evidence), **Cleanup** (stop only what this run started, keep the evidence). In a client repo that skill stays local, outside the repo.
- Compare the same command, request or screen before and after, under the same environment.
- Browser and Playwright checks run after the logic works, not at the start of the loop.

## Frontend

- Screenshot before and after when the change is visual, taken against the local build or dev server.
- No new console errors, and no new network 5xx.
- At least one edge or error state.
- Mobile and desktop viewports when the change touches layout.
- When the change touches CSS, accessibility or states, include the measured value (`getComputedStyle`) when it matters.

## Backend

- The test that failed before and passes now, or the console, HTTP or CLI output that changed.
- A real call against the running service: status and the relevant payload, sanitized.
- The persisted effect when the change writes: a query, a created or updated record, the schema after a migration, an emitted event, or stdout plus the exit code for a CLI. A 200 is not enough if the stored state is wrong. Check idempotency when the operation claims it.
- One validation or error case (4xx) when the contract has one.
- A destructive migration is a one-way door. Name its blast radius in `## Merge Danger`.

## Verdict

Close with one verdict: `VERIFIED`, `NOT VERIFIED` or `INCONCLUSIVE`.

If the environment (Docker, local DB, dev server) does not start after 1 or 2 attempts, stop and report `INCONCLUSIVE` with the exact error. Do not keep retrying, and do not call the change verified because the code reads as if it works.

Say which states or screens were not exercised, and why.

## Sanitize

No secrets, tokens, cookies or real personal data in screenshots, curl output, logs, or request and response examples. Use seed or synthetic data. Redact `Authorization` and `Cookie` headers before saving or pasting evidence.

## Keep verify-<app> current

When a PR changes routes, ports or endpoints, update `verify-<app>` in the same PR.

## Merge Danger

State whether the merge is a one-way door or a two-way door, the blast radius, and how to roll back.

## Template

```markdown
### Evidence (<FE | BE | CLI>)
- Before: <screenshot | failing test run | HTTP/CLI output>
- After: <screenshot | passing test run | HTTP/CLI output>
- Console / network (FE): <no new errors | list>
- Edge or error state: <what was exercised and the result>
- Persisted effect (BE): <query or state checked | not applicable>
- Not exercised: <none | what and why>
- Verdict: <VERIFIED | NOT VERIFIED | INCONCLUSIVE>
```
