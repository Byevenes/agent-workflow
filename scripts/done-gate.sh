#!/bin/sh
set -eu
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_OBJECT_DIRECTORY GIT_COMMON_DIR GIT_PREFIX

usage() {
  echo "usage: scripts/done-gate.sh [--workspace <dir>] [--base <ref>] [--slug <slug>] [--check <command>]..." >&2
  exit 2
}

ws=$(pwd)
base=''
slug=''
custom=''

while [ $# -gt 0 ]; do
  case $1 in
    --workspace)
      [ $# -ge 2 ] || usage
      ws=$2
      shift 2
      ;;
    --base)
      [ $# -ge 2 ] || usage
      base=$2
      shift 2
      ;;
    --slug)
      [ $# -ge 2 ] || usage
      slug=$2
      shift 2
      ;;
    --check)
      [ $# -ge 2 ] || usage
      [ -n "$2" ] || usage
      case $2 in *"
"*) usage ;; esac
      custom="${custom}${custom:+
}$2"
      shift 2
      ;;
    *) usage ;;
  esac
done

[ -d "$ws" ] || usage
top=$(git -C "$ws" rev-parse --show-toplevel 2>/dev/null) || { echo "done-gate: workspace is not a git repo: $ws" >&2; exit 2; }
cd "$top"

if [ -z "$slug" ]; then
  branch=$(git rev-parse --abbrev-ref HEAD)
  if [ "$branch" = HEAD ]; then slug=detached; else slug=$(printf '%s' "$branch" | tr '/' '-'); fi
fi
case $slug in *..*|*/*|'') usage ;; esac

if [ -z "$base" ]; then
  base=$(git merge-base HEAD origin/main 2>/dev/null || git rev-parse HEAD)
fi
git rev-parse --verify "$base" >/dev/null

head=$(git rev-parse HEAD)
state_dir=$top/.scratch/$slug
state=$state_dir/done-gate
mkdir -p "$state_dir"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

git diff --name-only --diff-filter=ACMR "$base" >"$work/changed"
git ls-files --others --exclude-standard >>"$work/changed"
sort -u "$work/changed" >"$work/files"
: >"$work/exist"
while IFS= read -r path || [ -n "${path:-}" ]; do
  [ -n "$path" ] || continue
  [ -f "$path" ] || continue
  case $path in
    .scratch/*|.atl/*) continue ;;
  esac
  printf '%s\n' "$path" >>"$work/exist"
done <"$work/files"

pkg_script() {
  [ -f package.json ] || return 1
  awk -v key="$1" '
    BEGIN { in_scripts = 0; depth = 0 }
    {
      line = $0
      if (!in_scripts && line ~ /"scripts"[[:space:]]*:/) in_scripts = 1
      if (in_scripts) {
        n = gsub(/\{/, "{", line)
        m = gsub(/\}/, "}", line)
        depth += n - m
        if (line ~ ("\"" key "\"[[:space:]]*:")) found = 1
        if (depth <= 0 && n + m > 0) in_scripts = 0
      }
    }
    END { exit found ? 0 : 1 }
  ' package.json
}

has_stylelint() {
  pkg_script stylelint && return 0
  pkg_script lint:css && return 0
  [ -f .stylelintrc ] && return 0
  [ -f .stylelintrc.json ] && return 0
  [ -f .stylelintrc.js ] && return 0
  [ -f .stylelintrc.cjs ] && return 0
  [ -f stylelint.config.js ] && return 0
  [ -f stylelint.config.cjs ] && return 0
  [ -f package.json ] || return 1
  grep -q '"stylelint"' package.json
}

pm=''
if [ -f bun.lock ] || [ -f bun.lockb ]; then
  pm=bun
elif [ -f pnpm-lock.yaml ]; then
  pm=pnpm
elif [ -f package-lock.json ] || [ -f package.json ]; then
  pm=npm
fi

run_pm() {
  script=$1
  shift
  case $pm in
    bun) bun run "$script" "$@" ;;
    pnpm) pnpm run "$script" "$@" ;;
    npm) npm run "$script" "$@" ;;
    *) return 127 ;;
  esac
}

make_target() {
  [ -f Makefile ] || return 1
  grep -q "^$1:" Makefile
}

ran=0
failed=0
notrun=0
: >"$work/lines"

record() {
  printf '%s\n' "$1" >>"$work/lines"
  printf '%s\n' "$1"
}

run_check() {
  name=$1
  shift
  ran=1
  rc=0
  "$@" >"$work/out" 2>&1 || rc=$?
  record "$name exit=$rc"
  if [ "$rc" -ne 0 ]; then
    failed=1
  fi
}

run_pm_check() {
  name=$1
  shift
  ran=1
  rc=0
  run_pm "$@" >"$work/out" 2>&1 || rc=$?
  record "$name exit=$rc"
  if [ "$rc" -ne 0 ]; then
    failed=1
  fi
}

skip_check() {
  record "skip $1: not configured"
}

notrun_check() {
  record "$1 not-run: $2"
  notrun=1
}

need_pm() {
  [ -n "$pm" ] || return 1
  command -v "$pm" >/dev/null 2>&1
}

lint_name=''
if pkg_script lint; then
  lint_name=lint
fi

if [ -n "$lint_name" ]; then
  if need_pm; then
    if [ -s "$work/exist" ]; then
      set --
      while IFS= read -r path || [ -n "${path:-}" ]; do
        [ -n "$path" ] || continue
        set -- "$@" "$path"
      done <"$work/exist"
      run_pm_check lint "$lint_name" -- "$@"
    else
      run_pm_check lint "$lint_name"
    fi
  else
    notrun_check lint "$pm missing"
  fi
elif make_target lint; then
  if command -v make >/dev/null 2>&1; then
    run_check lint make lint
  else
    notrun_check lint "make missing"
  fi
else
  skip_check lint
fi

css_script=''
if pkg_script lint:css; then
  css_script=lint:css
elif pkg_script stylelint; then
  css_script=stylelint
fi

if [ -n "$css_script" ] || has_stylelint; then
  : >"$work/css"
  while IFS= read -r path || [ -n "${path:-}" ]; do
    [ -n "$path" ] || continue
    case $path in
      *.css|*.scss|*.sass|*.less) printf '%s\n' "$path" >>"$work/css" ;;
    esac
  done <"$work/exist"
  if [ -n "$css_script" ]; then
    if need_pm; then
      if [ -s "$work/css" ]; then
        set --
        while IFS= read -r path || [ -n "${path:-}" ]; do
          [ -n "$path" ] || continue
          set -- "$@" "$path"
        done <"$work/css"
        run_pm_check stylelint "$css_script" -- "$@"
      else
        run_pm_check stylelint "$css_script"
      fi
    else
      notrun_check stylelint "$pm missing"
    fi
  elif [ -x node_modules/.bin/stylelint ]; then
    if [ -s "$work/css" ]; then
      set --
      while IFS= read -r path || [ -n "${path:-}" ]; do
        [ -n "$path" ] || continue
        set -- "$@" "$path"
      done <"$work/css"
      run_check stylelint node_modules/.bin/stylelint "$@"
    else
      skip_check stylelint
      record "skip stylelint: no matching files"
    fi
  else
    notrun_check stylelint "stylelint binary missing"
  fi
else
  skip_check stylelint
fi

tc_name=''
if pkg_script typecheck; then
  tc_name=typecheck
elif pkg_script type-check; then
  tc_name=type-check
elif pkg_script tsc; then
  tc_name=tsc
fi

if [ -n "$tc_name" ]; then
  if need_pm; then
    run_pm_check typecheck "$tc_name"
  else
    notrun_check typecheck "$pm missing"
  fi
elif make_target typecheck; then
  if command -v make >/dev/null 2>&1; then
    run_check typecheck make typecheck
  else
    notrun_check typecheck "make missing"
  fi
else
  skip_check typecheck
fi

if pkg_script test; then
  if need_pm; then
    run_pm_check test test
  else
    notrun_check test "$pm missing"
  fi
elif make_target test; then
  if command -v make >/dev/null 2>&1; then
    run_check test make test
  else
    notrun_check test "make missing"
  fi
else
  skip_check test
fi

if [ -n "$custom" ]; then
  printf '%s\n' "$custom" >"$work/custom"
  while IFS= read -r cmd || [ -n "${cmd:-}" ]; do
    [ -n "$cmd" ] || continue
    ran=1
    rc=0
    sh -c "$cmd" </dev/null >"$work/out" 2>&1 || rc=$?
    record "check: $cmd exit=$rc"
    if [ "$rc" -ne 0 ]; then
      failed=1
    fi
  done <"$work/custom"
fi

dirty=no
if ! git diff --quiet || ! git diff --cached --quiet || [ -n "$(git ls-files --others --exclude-standard)" ]; then
  dirty=$({
    git diff
    git diff --cached
    git ls-files --others --exclude-standard
  } | cksum | awk '{ print $1 }')
fi

status=green
if [ "$ran" -eq 0 ]; then
  status=not-run
elif [ "$failed" -ne 0 ]; then
  status=red
elif [ "$notrun" -ne 0 ]; then
  status=not-run
fi

{
  printf 'head=%s\n' "$head"
  printf 'dirty=%s\n' "$dirty"
  printf 'status=%s\n' "$status"
  cat "$work/lines"
} >"$state"

printf 'done-gate: %s\n' "$status"

if [ "$status" != green ]; then
  exit 1
fi
exit 0
