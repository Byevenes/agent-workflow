#!/bin/sh
set -eu
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_COMMON_DIR GIT_PREFIX

usage() {
  echo "usage: scripts/push-audit.sh <base> <head> [--scope <file>] [--email <addr>] [--slug <slug>]" >&2
  echo "base may be empty or all zeros for a new branch; then commits are those on head that are not on any remote" >&2
  exit 2
}

[ $# -ge 2 ] || usage
base=$1
head=$2
shift 2
scope=${PUSH_AUDIT_SCOPE:-}
email=${PUSH_AUDIT_EMAIL:-}
slug=''

while [ $# -gt 0 ]; do
  case $1 in
    --scope)
      [ $# -ge 2 ] || usage
      scope=$2
      shift 2
      ;;
    --email)
      [ $# -ge 2 ] || usage
      email=$2
      shift 2
      ;;
    --slug)
      [ $# -ge 2 ] || usage
      slug=$2
      shift 2
      ;;
    *) usage ;;
  esac
done

empty_base=0
case $base in
  '') empty_base=1 ;;
  *[!0]*) ;;
  *) empty_base=1 ;;
esac
head_hex=$(git rev-parse --verify "$head")
if [ "$empty_base" -eq 0 ]; then
  base_hex=$(git rev-parse --verify "$base")
fi

if [ -z "$slug" ]; then
  branch=$(git rev-parse --abbrev-ref HEAD)
  if [ "$branch" = HEAD ]; then slug=detached; else slug=$(printf '%s' "$branch" | tr '/' '-'); fi
fi

if [ -z "$scope" ] && [ -f ".scratch/$slug/scope.txt" ]; then
  scope=.scratch/$slug/scope.txt
fi

failed=0
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

report() {
  printf '%s %s\n' "$1" "$2"
  if [ "$1" = fail ]; then
    failed=1
  fi
}

glob_match() {
  awk -v path="$1" -v pat="$2" '
    function glob2re(g,    i, c, re, n) {
      re = "^"
      n = length(g)
      for (i = 1; i <= n; i++) {
        c = substr(g, i, 1)
        if (c == "*") re = re ".*"
        else if (c == "?") re = re "."
        else if (c ~ /[\\.^$+()[\]{}|]/) re = re "\\" c
        else re = re c
      }
      return re "$"
    }
    BEGIN {
      if (path == pat) exit 0
      if (index(pat, "*") == 0 && index(pat, "?") == 0 && index(path, pat "/") == 1) exit 0
      exit (path ~ glob2re(pat) ? 0 : 1)
    }
  '
}

in_scope() {
  path=$1
  list=$2
  while IFS= read -r pat || [ -n "${pat:-}" ]; do
    [ -n "$pat" ] || continue
    case $pat in
      \#*) continue ;;
    esac
    if glob_match "$path" "$pat"; then
      return 0
    fi
  done <"$list"
  return 1
}

if [ -n "$scope" ] && [ -f "$scope" ]; then
  if [ "$empty_base" -eq 1 ]; then
    git rev-list "$head_hex" --not --remotes >"$work/commits"
    : >"$work/names.raw"
    while IFS= read -r sha || [ -n "${sha:-}" ]; do
      [ -n "$sha" ] || continue
      git diff-tree --no-commit-id --name-only -r --root "$sha" >>"$work/names.raw"
    done <"$work/commits"
    sort -u "$work/names.raw" >"$work/names"
  else
    git diff --name-only "$base_hex" "$head_hex" >"$work/names"
  fi
  while IFS= read -r path || [ -n "${path:-}" ]; do
    [ -n "$path" ] || continue
    if ! in_scope "$path" "$scope"; then
      report fail "scope: $path"
    fi
  done <"$work/names"
else
  report skip "scope: no declared scope"
fi

if [ -z "$email" ]; then
  email=$(git config user.email 2>/dev/null || true)
fi
if [ -z "$email" ]; then
  report skip "foreign: no identity"
else
  if [ "$empty_base" -eq 1 ]; then
    git log --format='%H %ae' "$head_hex" --not --remotes >"$work/authors"
  else
    git log --format='%H %ae' "$base_hex..$head_hex" >"$work/authors"
  fi
  while IFS= read -r line || [ -n "${line:-}" ]; do
    [ -n "$line" ] || continue
    sha=${line%% *}
    ae=${line#* }
    if [ "$ae" != "$email" ]; then
      report fail "foreign: $sha $ae"
    fi
  done <"$work/authors"
fi

json_version() {
  git show "$1:$2" 2>/dev/null | awk '
    {
      if (match($0, /"version"[[:space:]]*:[[:space:]]*"[^"]+"/)) {
        s = substr($0, RSTART, RLENGTH)
        sub(/^"version"[[:space:]]*:[[:space:]]*"/, "", s)
        sub(/"$/, "", s)
        print s
        exit
      }
    }
  '
}

file_version() {
  git show "$1:$2" 2>/dev/null | awk 'NF { print; exit }'
}

semver_cmp() {
  awk -v a="$1" -v b="$2" '
    function part(v, n,    x) {
      split(v, x, ".")
      if (n in x) return x[n] + 0
      return 0
    }
    BEGIN {
      sub(/^v/, "", a)
      sub(/^v/, "", b)
      for (i = 1; i <= 3; i++) {
        pa = part(a, i)
        pb = part(b, i)
        if (pa < pb) { print -1; exit }
        if (pa > pb) { print 1; exit }
      }
      print 0
    }
  '
}

version_at() {
  ref=$1
  if git cat-file -e "$ref:package.json" 2>/dev/null; then
    json_version "$ref" package.json
    return 0
  fi
  if git cat-file -e "$ref:VERSION" 2>/dev/null; then
    file_version "$ref" VERSION
    return 0
  fi
  return 1
}

head_ver=''
if version_at "$head_hex" >"$work/headver"; then
  head_ver=$(cat "$work/headver")
fi

if [ -z "$head_ver" ]; then
  report skip "version: no version file"
else
  main_ref=origin/main
  if git rev-parse --verify --quiet "$main_ref" >/dev/null 2>&1; then
    main_ver=''
    if version_at "$main_ref" >"$work/mainver"; then
      main_ver=$(cat "$work/mainver")
    fi
    if [ -n "$main_ver" ]; then
      cmp=$(semver_cmp "$head_ver" "$main_ver")
      if [ "$cmp" -lt 0 ]; then
        report fail "version: $head_ver is lower than $main_ref $main_ver"
      fi
      if [ "$head_ver" != "$main_ver" ]; then
        current=$(git rev-parse --abbrev-ref HEAD)
        git for-each-ref --format='%(refname:short)' refs/heads refs/remotes >"$work/refs"
        : >"$work/repeats"
        while IFS= read -r ref || [ -n "${ref:-}" ]; do
          [ -n "$ref" ] || continue
          case $ref in
            origin/HEAD|HEAD) continue ;;
          esac
          [ "$ref" = "$current" ] && continue
          ref_tip=$(git rev-parse --verify "$ref^{commit}" 2>/dev/null || true)
          [ "$ref_tip" = "$head_hex" ] && continue
          ref_branch=$ref
          case $ref_branch in
            */*) ref_branch=${ref_branch#*/} ;;
          esac
          [ "$ref_branch" = "$current" ] && continue
          if git merge-base --is-ancestor "$ref" "$main_ref" 2>/dev/null; then
            continue
          fi
          other=''
          if version_at "$ref" >"$work/otherver"; then
            other=$(cat "$work/otherver")
          fi
          if [ -n "$other" ] && [ "$other" = "$head_ver" ]; then
            printf 'fail version: repeated %s on %s\n' "$head_ver" "$ref" >>"$work/repeats"
          fi
        done <"$work/refs"
        if [ -s "$work/repeats" ]; then
          cat "$work/repeats"
          failed=1
        fi
      fi
    else
      report skip "version: $main_ref has no version file"
    fi
  else
    report skip "version: origin/main missing"
  fi
fi

if [ "$failed" -ne 0 ]; then
  exit 1
fi
printf '%s\n' 'ok push-audit'
