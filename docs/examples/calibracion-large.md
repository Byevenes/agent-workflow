# Large close (example)

This file is the shape of a Large close. It is not a live task. Copy the fields into the calibration file named in zstack section 5.

- tokens_estimados: 180000
- holgura: 1.2
- tickets: 2
- tokens_reales: 190000
- size by risk: Large
- printed size: Large

## Modelos

| subagent | role | preferred | effective | quota_fallback |
| --- | --- | --- | --- | --- |
| zninja | implement | grok-4.7-xhigh | grok-4.7-xhigh | no |
| zsensei | review | claude-opus-5-5-high | claude-opus-5-5-high | no |

The review row is the one final review of the branch, from `.scratch/<slug>/review-gate`. When the quota fallback ran, `effective` is `grok-4.7-high` and `quota_fallback` is `yes`.
