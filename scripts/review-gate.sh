#!/bin/sh
set -eu
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_COMMON_DIR GIT_PREFIX

usage() {
  echo "usage: scripts/review-gate.sh check|record --workspace <dir> --base <sha> --head <sha> [--model <slug>] [--size Small|Medium|Large|Critical] [--checks green|red|not-run] [--quota <percent|exhausted|unknown>] [--exception <reason>] [--verdict <text>] [--slug <slug>]" >&2
  exit 2
}

cmd=${1:-}
case $cmd in check|record) shift ;; *) usage ;; esac

ws=''
base=''
head=''
model=''
size=''
checks=not-run
quota=unknown
exception=''
verdict=pending
slug=''

while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || usage
  case $1 in
    --workspace) ws=$2 ;;
    --base) base=$2 ;;
    --head) head=$2 ;;
    --model) model=$2 ;;
    --size) size=$2 ;;
    --checks) checks=$2 ;;
    --quota) quota=$2 ;;
    --exception) exception=$2 ;;
    --verdict) verdict=$2 ;;
    --slug) slug=$2 ;;
    *) usage ;;
  esac
  shift 2
done

if [ -z "$ws" ] || [ ! -d "$ws" ]; then usage; fi
if [ -z "$base" ] || [ -z "$head" ]; then usage; fi
case $checks in green|red|not-run) ;; *) usage ;; esac
case $quota in
  unknown|exhausted) ;;
  ''|*[!0-9]*) usage ;;
  *) [ "$quota" -le 100 ] || usage ;;
esac
for v in "$exception" "$verdict" "$slug" "$model"; do
  case $v in *"
"*) usage ;; esac
done

branch=$(git -C "$ws" rev-parse --abbrev-ref HEAD 2>/dev/null) || { echo "review-gate: workspace is not a git repo: $ws" >&2; exit 2; }
if [ -z "$slug" ]; then
  if [ "$branch" = HEAD ]; then slug=detached; else slug=$(printf '%s' "$branch" | tr '/' '-'); fi
fi
case $slug in *..*|*/*) usage ;; esac
top=$(git -C "$ws" rev-parse --show-toplevel)
state=$top/.scratch/$slug/review-gate
donef=$top/.scratch/$slug/done-gate
checks_src=missing
if [ ! -f "$donef" ]; then
  echo "review-gate: missing $donef; run scripts/done-gate.sh" >&2
  checks=not-run
else
  dg_status=$(sed -n 's/^status=//p' "$donef" | tail -n 1)
  dg_head=$(sed -n 's/^head=//p' "$donef" | tail -n 1)
  checks_src=done-gate
  if [ "$dg_status" = green ] && [ "$dg_head" = "$head" ]; then
    checks=green
  else
    checks=red
  fi
fi

opus=0
case $model in *opus*) opus=1 ;; esac

prior=0
prior_rereviews=0
if [ -f "$state" ]; then
  prior=$(grep -c '^run=' "$state" || true)
  prior_rereviews=$(grep '^run=' "$state" | grep -c ' kind=rereview' || true)
fi

effective=$model
decision=allow
kind=final
reason=first-review

if [ "$checks" != green ]; then
  decision=block
  reason="deterministic checks $checks"
  if [ "$checks_src" = missing ]; then
    reason="done-gate result missing; run scripts/done-gate.sh first"
  fi
elif [ "$prior" -gt 0 ]; then
  kind=rereview
  case $exception in
    ''|architecture|public-contract|critical-risk) ;;
    *) echo "review-gate: --exception must be architecture, public-contract, or critical-risk" >&2; exit 2 ;;
  esac
  if [ -z "$exception" ]; then
    decision=block
    reason="branch already reviewed; a second review needs --exception <architecture|public-contract|critical-risk>"
  elif [ "$prior_rereviews" -ge 1 ]; then
    decision=block
    reason="the one allowed re-review already ran on this branch"
  else
    reason="exception: $exception"
  fi
fi

if [ "$decision" = allow ] && [ "$opus" -eq 1 ]; then
  warn=0
  high=0
  case $quota in
    exhausted) high=1 ;;
    unknown) ;;
    *)
      [ "$quota" -ge 75 ] && warn=1
      [ "$quota" -ge 80 ] && high=1 ;;
  esac
  if [ "$high" -eq 1 ]; then
    case $size in
      [Cc]ritical)
        decision=ask
        reason="Other Models quota $quota on Critical; ask the owner before the fallback" ;;
      *)
        decision=fallback
        effective=grok-4.7-high
        reason="Other Models quota $quota; fallback to grok-4.7-high" ;;
    esac
  elif [ "$warn" -eq 1 ]; then
    echo "review-gate: warning: Other Models quota $quota is at or above 75" >&2
  fi
fi

if [ "$cmd" = check ]; then
  printf 'review-gate: %s model=%s kind=%s reason=%s state=%s checks=%s\n' "$decision" "${effective:-none}" "$kind" "$reason" "$state" "$checks_src"
  case $decision in
    allow|fallback) exit 0 ;;
    ask) exit 3 ;;
    *) exit 1 ;;
  esac
fi

case $decision in
  allow|fallback) ;;
  *) echo "review-gate: cannot record a blocked review ($decision: $reason)" >&2; exit 1 ;;
esac

mkdir -p "$(dirname "$state")"
rec_opus=no
case $effective in *opus*) rec_opus=yes ;; esac
n=$((prior + 1))
{
  if [ "$prior" -eq 0 ]; then
    printf 'branch=%s\nslug=%s\n' "$branch" "$slug"
  fi
  printf 'run=%s kind=%s base_sha=%s head_sha=%s model=%s opus=%s verdict=%s quota=%s checks=%s exception=%s at=%s\n' \
    "$n" "$kind" "$base" "$head" "${effective:-none}" "$rec_opus" "$verdict" "$quota" "$checks" "${exception:-none}" "$(date +%Y-%m-%dT%H:%M:%S%z)"
} >>"$state"
printf 'review-gate: recorded run=%s model=%s kind=%s state=%s\n' "$n" "${effective:-none}" "$kind" "$state"
