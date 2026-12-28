# Model matrix

Each zStack role has one preferred model and a quota fallback. Client repos do not load this page.

The live pstack override stays in the user rule file pstack-models.mdc, outside this repo. It uses the same default slugs.

## Roles

| Role | Agent | Preferred | Large or Critical | Quota fallback |
| --- | --- | --- | --- | --- |
| implement | zninja | `grok-4.7-high` | `grok-4.7-xhigh` | `inherit-parent` |
| spec | zgrill, zspec, ztickets | `grok-4.7-high` | `grok-4.7-xhigh` | `inherit-parent` |
| review | zsensei | `claude-opus-5-5-medium` | `claude-opus-5-5-high`, also before a client push | `grok-4.7-high` from 80% of Other Models, or when that quota is exhausted |

No `-fast` variant in background work (delegated runs, subagents, routines). A `-fast` slug is only for interactive work the owner is waiting on live.

The review role prefers Claude Opus (`claude-opus-5-5-medium`, or `claude-opus-5-5-high` on Large, Critical, or before a client push). From 75% of the Other Models quota, warn. From 80%, or when that quota is exhausted, the documented fallback is `grok-4.7-high`. On Critical, ask the owner before applying that fallback. `scripts/review-gate.sh` applies this rule before a review launch.

`inherit-parent` is the quota fallback for implement and spec. It is already a valid pstack value. It does not apply to the review role.

OpenCode is unchanged. Client work still forbids `opencode/*`. zninja and zsensei still inherit the OpenCode agent model. See `agents/opencode/zstack.md`.

## Close

A Large or Critical close records the effective model of each subagent in the calibration file zstack section 5 already names. The fields already required stay. Those are tokens_estimados, holgura, tickets, tokens_reales, the size by risk, and the printed size. The same file gains a `## Modelos` table. One row per subagent. Columns are subagent, role, preferred, effective, and quota_fallback.

`quota_fallback` is `no`, `yes`, or `stopped`. `yes` on the review role means the documented fallback to `grok-4.7-high` ran. `stopped` means Critical asked the owner and the owner has not chosen.

The shape of a Large close is `docs/examples/calibracion-large.md`. The example config is `docs/examples/model-matrix.toml`. Client repos do not load that file.
