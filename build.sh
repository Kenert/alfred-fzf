#!/bin/sh
# Build dist/fzf.alfredworkflow: a zip of the workflow/ folder contents, with
# README.md as the readme that Alfred shows on import and in the workflow.
# Usage: ./build.sh [VERSION]   VERSION (for example 1.2.0) goes into the
# package's info.plist; without it, the version in workflow/info.plist is used.
set -eu
cd "$(dirname "$0")"
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cp -R workflow/. "$stage"
rm -f "$stage/prefs.plist" # holds local setting values; Alfred makes it on install
# Alfred shows no images, so the README header image line is left out.
plutil -replace readme -string "$(grep -v '^<p align="center"><img ' README.md)" "$stage/info.plist"
if [ $# -gt 0 ]; then
  case $1 in
    [0-9]*.[0-9]*.[0-9]*) plutil -replace version -string "$1" "$stage/info.plist" ;;
    *) echo "build.sh: version must look like 1.2.3, not '$1'" >&2; exit 1 ;;
  esac
fi
out=$PWD/dist/fzf.alfredworkflow
mkdir -p dist
rm -f "$out"
(cd "$stage" && zip -q -r -X "$out" . -x '.*')
echo "dist/fzf.alfredworkflow (version $(plutil -extract version raw "$stage/info.plist"))"
