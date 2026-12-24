#!/usr/bin/env bash
# Scan the repository for likely secrets before you commit or push.
# Usage (from repo root): bash scripts/check_secrets.sh
set -u

PATTERNS='[a-f0-9]{64}|[0-9]{8,10}:[A-Za-z0-9_-]{35}|BEGIN [A-Z ]*PRIVATE KEY|x-apikey"?[:=] *"?[A-Za-z0-9]{20,}|(password|passwd|token|secret)"? *[:=] *"?[^<"[:space:]][^"[:space:]]{3,}'

if grep -RInE --exclude-dir=.git --exclude=check_secrets.sh "$PATTERNS" . ; then
  echo
  echo "Possible secrets found above. Replace them with placeholders before committing."
  exit 1
fi

echo "No obvious secrets found. Still review your files manually."
