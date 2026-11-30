#!/bin/sh
# Smoke tests for workflow/search.sh on a demo home folder. macOS only
# (search.sh uses stat -f, iconv UTF-8-MAC and mdfind). Needs fd, fzf, jq.
# Usage: tests/smoke.sh   Exit status: number of failed checks.
set -u
cd "$(dirname "$0")/.." || exit 1
script=$PWD/workflow/search.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fails=0

check() { # check NAME EXPECTED ACTUAL
  if [ "$2" = "$3" ]; then
    echo "ok   $1"
  else
    echo "FAIL $1: expected '$2', got '$3'"
    fails=$((fails + 1))
  fi
}

# Demo home folder. The NFD name is "Jõgeva" with a decomposed õ.
home=$tmp/home
for f in Projects/website/README.md Projects/website/package.json Projects/api/README.md \
  Documents/Invoices/2025-03.pdf Library/hidden-by-exclude.txt; do
  mkdir -p "$home/$(dirname "$f")"
  : >"$home/$f"
done
: >"$home/Documents/$(printf 'Jo\314\203geva.txt')"

# search QUERY [VAR=VALUE ...]: run search.sh on the demo home with a new cache.
search() {
  query=$1
  shift
  rm -rf "$tmp/cache"
  env HOME="$home" alfred_workflow_cache="$tmp/cache" exclude_patterns='/Library
/Applications' "$@" "$script" "$query"
}

out=$(search 'proj readme')
check "top result is a README" "README.md" "$(echo "$out" | jq -r '.items[0].title')"
# shellcheck disable=SC2088 # a literal ~ is expected in the subtitle
check "subtitle is relative to ~" "~/Projects" "$(echo "$out" | jq -r '.items[0].subtitle | split("/")[:2] | join("/")')"
check "↩ opens by default" "open" "$(echo "$out" | jq -r '.items[0].variables.action')"
check "⌘↩ reveals by default" "reveal" "$(echo "$out" | jq -r '.items[0].mods.cmd.variables.action')"
check "⇧↩ copies by default" "copy" "$(echo "$out" | jq -r '.items[0].mods.shift.variables.action')"

out=$(search 'proj readme' key_return=none key_cmd=copy)
check "key setting Nothing makes ↩ invalid" "false" "$(echo "$out" | jq -r '.items[0].valid')"
check "key setting changes ⌘↩" "copy" "$(echo "$out" | jq -r '.items[0].mods.cmd.variables.action')"

check "excluded folder is not shown" "0" "$(search 'hidden-by-exclude' | jq '.items | length')"
check "NFD file name is found with an NFC query" "Jõgeva.txt" "$(search 'jõgeva' | jq -r '.items[0].title')"
check "empty query gives results" "true" "$(search '' | jq '.items | length > 0')"

search 'readme' cache_ttl=0 >/dev/null
check "cache_ttl=0 writes no cache" "no" "$([ -e "$tmp/cache/files" ] && echo yes || echo no)"
search 'readme' >/dev/null
check "cache is written by default" "yes" "$([ -e "$tmp/cache/files" ] && echo yes || echo no)"

# Missing tools: a copy of search.sh without the Homebrew PATH line, run with
# only the system folders, cannot find fd and fzf.
sed '/^PATH=/d' "$script" >"$tmp/nobrew.sh"
out=$(env PATH=/usr/bin:/bin HOME="$home" alfred_workflow_cache="$tmp/cache" sh "$tmp/nobrew.sh" readme)
check "missing tools give one install item" "1 brew install fd fzf jq" "$(echo "$out" | jq -r '"\(.items | length) \(.items[0].arg)"')"
check "missing tools are named" "true" "$(echo "$out" | jq '.items[0].title | test("fd") and test("fzf")')"
check "install item copies the command" "copy" "$(echo "$out" | jq -r '.items[0].variables.action')"

ref=$(search 'readme' | cksum)
for sh in /bin/sh /bin/dash /bin/bash /bin/ksh; do
  [ -x "$sh" ] || continue
  rm -rf "$tmp/cache"
  got=$(env HOME="$home" alfred_workflow_cache="$tmp/cache" exclude_patterns='/Library' "$sh" "$script" readme | cksum)
  check "same output with $sh" "$ref" "$got"
done

echo "$fails failed"
exit "$fails"
