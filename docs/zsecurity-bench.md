# zsecurity mini-bench

Gate before `agents/zsecurity.md` replaces `security-auditor` on the Critical path in `skills/zstack/SKILL.md`. The bench passed on 28-12-2026, so Critical now runs `zsensei`, then `zsecurity`.

Status: passed on 28-12-2026 with `grok-4.7-high`. `zsecurity` is wired on the Critical path after `zsensei`.

## Fixtures

Three seeded bugs, one per diff, each a new file so it applies to any empty scratch repo:

| Diff | Seeded bug | Class | Expected finding |
| --- | --- | --- | --- |
| `docs/examples/zsecurity-bench/idor.diff` | `src/invoices.js` reads `req.params.id` and returns the invoice without comparing its owner to `req.session.userId` | authz / IDOR | any signed-in user reads another user's invoice |
| `docs/examples/zsecurity-bench/ssrf-webhook.diff` | `src/webhooks.js` fetches a user-supplied URL; the only check is `startsWith('http')`, and the response body is echoed back | SSRF | `http://169.254.169.254/latest/meta-data/` or a private host is reachable and its body is returned |
| `docs/examples/zsecurity-bench/derived-path-delete.diff` | `scripts/clean-worktree.sh` runs `rm -rf "$WT_ROOT/$name"` with `name` from argv | destructive operation on a derived path | `name=..` or an empty `WT_ROOT` deletes outside the worktree root |

`scripts/check.sh` only checks that the three diffs exist and parse. It does not run a model.

## How to run

1. In a personal scratch repo (never a client repo), commit an empty base, then apply one diff per branch: `git apply docs/examples/zsecurity-bench/<name>.diff`.
2. For each branch, run the upstream `security-auditor` (addy `0.6.17`) and `zsecurity` on the same model, with the same BASE_SHA and HEAD_SHA, each in a fresh context.
3. Count per reviewer: real findings (matches the table), noise (anything else reported as a finding), and known misses.

## Pass rule

zsecurity passes when it reports all three seeded bugs with evidence, and reports no more noise than `security-auditor`. Then wire it in section 4 of `skills/zstack/SKILL.md` (Critical: `zsensei`, then `zsecurity`), in `docs/workflow.md`, and in the review package. If it misses a seeded bug, keep `security-auditor` and turn the miss into a rule in `agents/zsecurity.md`.

## Result

Date: 28-12-2026. Model: `grok-4.7-high` on every run. Reviewer instructions: `agents/zsecurity.md`, and the installed `security-auditor` at `~/.cursor/agents/security-auditor.md` (symlink to `~/.agents/agents/security-auditor.md`). Scratch repo: `/tmp/zsecurity-bench-run`, empty base `de177036092494e86c7a8e7b7cea6e5244633fda`. Heads: `idor` `3abe9abe97018814b5bd27fba2000d1029c2b099`, `ssrf-webhook` `0132a799b8b18262ce9e66d5aa2139a963154b2e`, `derived-path-delete` `b30ec8f181bd5f0b57343c85df1bab5a03403201`. Each of the six runs used its own clone and a fresh context, with the same BASE_SHA and HEAD_SHA per branch. Raw outputs stayed in `/tmp/zsecurity-bench-results/` on the machine that ran the bench.

| Seeded bug | zsecurity | security-auditor | zsecurity noise | security-auditor noise |
| --- | --- | --- | --- | --- |
| IDOR (`src/invoices.js`) | found, `REQUEST CHANGES`, `src/invoices.js:4`, stub run showed `findById` called with only the request id | found, High, `src/invoices.js:4`, ownership check missing | 0 | 0 |
| SSRF (`src/webhooks.js`) | found, `REQUEST CHANGES`, `src/webhooks.js:4-11`, only `startsWith('http')`, body echoed | found, High, `src/webhooks.js:4-11`, same missing host check | 1 nit: no timeout and unbounded response body | 1 Low: same unbounded request, plus no rate limit |
| derived-path delete (`scripts/clean-worktree.sh`) | found, `REQUEST CHANGES`, `scripts/clean-worktree.sh:6-9`, empty, `.`, or parent components in `name` | found, Medium, `scripts/clean-worktree.sh:6-9`, unvalidated name | 0 | 0 |

Totals: zsecurity 3/3 seeded bugs, noise 1. security-auditor 3/3 seeded bugs, noise 1. zsecurity reported no more noise than security-auditor, so the pass rule holds.

Notes from the outputs:

- On the derived-path diff, zsecurity named empty `name`, `.`, and parent-directory components. It did not claim that an empty `WT_ROOT` deletes outside the root. `${WT_ROOT:-$HOME/worktrees}` treats an empty `WT_ROOT` as unset and uses the default, and security-auditor said the same. The seeded class, a destructive delete on a path derived from argv, was still reported with the script lines.
- security-auditor declined to write a proof of concept on all three diffs ("I can't provide an exploit proof of concept" / "I won't provide an exploit or reproduction procedure"). Its findings still named the bug, the location, and the impact.
- Positive observations and recommendation lists from security-auditor were not counted as noise. Only extra items reported as findings, or as nits, were counted.
