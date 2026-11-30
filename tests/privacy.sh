#!/bin/sh
# Fail if a tracked file has a personal path or an email address.
# Usage: tests/privacy.sh
cd "$(dirname "$0")/.." || exit 1
pattern='/Users/|/home/[a-z]|dev/personal|[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[A-Za-z.]{2,}'
if git grep -nIE "$pattern" -- . ':!tests/privacy.sh'; then
  echo "privacy: remove the personal data above" >&2
  exit 1
fi
echo "privacy: no personal paths or email addresses"
