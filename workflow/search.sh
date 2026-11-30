#!/bin/sh
# shellcheck disable=SC2154 # set by Alfred: alfred_workflow_cache and the workflow settings
# Alfred Script Filter: live file search in ~ with fd and fzf.
# Alfred runs this on each keystroke with the query in $1 and shows the JSON it prints.
# Query: fzf syntax ('exact suffix$ !not a|b; /$ = folders). Empty: recently used first.

PATH=/opt/homebrew/bin:/usr/local/bin:$PATH # Alfred's PATH has no Homebrew

# Dependencies (Homebrew formulae). If one is missing, show one item that
# copies the install command, instead of an empty list. No jq here: it can be
# the missing one.
missing=
for tool in fd fzf jq; do
  command -v "$tool" >/dev/null 2>&1 || missing="$missing $tool"
done
if [ -n "$missing" ]; then
  printf '{"items":[{"title":"Install the missing tools:%s","subtitle":"↩ copies the command: brew install fd fzf jq","arg":"brew install fd fzf jq","variables":{"action":"copy"}}]}\n' "$missing"
  exit 0
fi

# Setting cache_ttl: seconds before a cached list is rebuilt; 0 = no cache.
case $cache_ttl in '' | *[!0-9]*) TTL=60 ;; *) TTL=$cache_ttl ;; esac
cache=$alfred_workflow_cache/files
recent=$alfred_workflow_cache/recent

# macOS names can be composed (NFC) or decomposed (NFD) and fzf compares bytes,
# so paths and query are all made NFC. APFS opens a path in either form.
nfc() { iconv -c -f UTF-8-MAC -t UTF-8; }

# Excludes come from the workflow setting exclude_patterns: one fd glob per line
# (default /Library and /Applications).
files() {
  set --
  while read -r pattern; do
    [ -n "$pattern" ] && set -- "$@" --exclude "$pattern"
  done <<EOF
$exclude_patterns
EOF
  fd . "$HOME" "$@" | nfc
}

# The fd list from stdin, with Spotlight's recently used files first (newest
# first). Only paths in the fd list are shown, so the excludes apply.
recent_first() {
  # shellcheck disable=SC2016 # $time is Spotlight syntax
  { mdfind -onlyin "$HOME" -attr kMDItemLastUsedDate 'kMDItemLastUsedDate >= $time.today(-14)' |
      sed -n 's/^\(.*[^ ]\)  *kMDItemLastUsedDate = \(.*\)$/\2	\1/p' | sort -r | cut -f 2- | nfc
    echo # an empty line ends Spotlight's list; no path is empty
    cat
  } | awk '!sep { if ($0 == "") sep = 1; else rank[$0] = ++n; next }
           { list[++m] = $0; path = $0; sub(/\/$/, "", path); if (path in rank) hit[rank[path]] = m }
           END { for (i = 1; i <= n; i++) if (i in hit) { print list[hit[i]]; shown[hit[i]] = 1 }
                 for (j = 1; j <= m; j++) if (!(j in shown)) print list[j] }'
}
recent_from_cache() { recent_first <"$cache"; }

# cached FILE FUNCTION: FILE holds the output of FUNCTION.
# fd and Spotlight are too slow for each keystroke, so a cached file is always
# used. When it is older than TTL, a background job rebuilds it: Alfred stops
# this script on each keystroke, so a rebuild here would not finish while you
# type. The job ignores those stop signals, and touch keeps other keystrokes
# from starting a second job.
cached() {
  if [ ! -f "$1" ]; then
    $2 >"$1.$$"
    mv "$1.$$" "$1"
  elif [ $(($(date +%s) - $(stat -f %m "$1"))) -gt "$TTL" ]; then
    touch "$1"
    (trap '' HUP INT TERM; $2 >"$1.$$"; mv "$1.$$" "$1") </dev/null >/dev/null 2>&1 &
  fi
}

query=$(printf '%s' "$1" | nfc)

if [ "$TTL" -eq 0 ]; then # no cache: read the folders on each keystroke
  if [ -z "$query" ]; then files | recent_first; else files | fzf --scheme=path --filter "$query"; fi
else
  mkdir -p "$alfred_workflow_cache"
  cached "$cache" files
  if [ -z "$query" ]; then
    cached "$recent" recent_from_cache
    cat "$recent"
  else
    fzf --scheme=path --filter "$query" <"$cache"
  fi
fi | head -n 100 | jq -Rn --arg home "$HOME" \
  --arg return "${key_return:-open}" --arg cmd "${key_cmd:-reveal}" --arg shift "${key_shift:-copy}" '
  # A key runs one action (setting key_*).
  def key($action; $path):
    { open: "Open", reveal: "Reveal in Finder", copy: "Copy path" }[$action] as $label
    | if $label == null then { valid: false, subtitle: "No action for this key" }
      else { arg: $path, variables: { action: $action }, subtitle: $label } end;
  { items: [inputs | rtrimstr("/") as $path | ($path | split("/")) as $parts
    | { type: "file:skipcheck", title: $parts[-1], subtitle: ($parts[:-1] | join("/") | "~" + ltrimstr($home)),
        icon: { type: "fileicon", path: $path }, quicklookurl: $path,
        mods: { cmd: key($cmd; $path), shift: key($shift; $path) } }
      + (key($return; $path) | del(.subtitle)) ] }'
