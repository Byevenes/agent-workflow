#!/bin/sh
set -eu
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_COMMON_DIR GIT_PREFIX
root=${DOC_REFS_ROOT:-$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)}
cd "$root"
[ "$#" -gt 0 ] || set -- skills/zstack/SKILL.md docs/routing.md docs/architecture.md
fail=0
for f in "$@"; do
  spans=$(grep -o '`[^`]*`' "$f" | tr -d '`' || true)
  for p in $(printf '%s\n' "$spans" | grep -E '^(scripts|skills|docs|agents|hooks|rules)/[A-Za-z0-9_./-]+(#[A-Za-z0-9_-]+)?$' || true); do
    [ -e "${p%%#*}" ] || { echo "$f: cited path does not exist: $p"; fail=1; }
  done
  nums=$(grep -oE 'section [0-9]+' "$f" | cut -d' ' -f2 | sort -u || true)
  for n in $nums; do
    grep -q "^## $n\\. " skills/zstack/SKILL.md || { echo "$f: section $n has no heading in skills/zstack/SKILL.md"; fail=1; }
  done
  agent_bad=$(printf '%s\n' "$spans" | grep -E '^agent -p .' | while IFS= read -r s; do
    case $s in (*' --trust'*' --workspace '*) ;; (*) echo "$f: agent invocation needs --trust and --workspace: $s" ;; esac
    case $s in (*-fast*) echo "$f: agent invocation names a -fast model: $s" ;; esac
  done || true)
  [ -z "$agent_bad" ] || { printf '%s\n' "$agent_bad"; fail=1; }
done
exit "$fail"
