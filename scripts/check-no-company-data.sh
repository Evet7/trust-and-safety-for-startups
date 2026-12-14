#!/usr/bin/env bash
set -euo pipefail

denylist="${HOME}/.config/agent-team-skills/denylist.txt"
if [[ ! -f "$denylist" ]]; then
  echo "check-no-company-data: deny list missing at $denylist, refusing to commit" >&2
  exit 1
fi

staged=$(git diff --cached --name-only --diff-filter=ACM)
[[ -z "$staged" ]] && exit 0

hits=0
while IFS= read -r term; do
  [[ -z "$term" || "$term" == \#* ]] && continue
  while IFS= read -r file; do
    if git show ":$file" 2>/dev/null | grep -niE -- "$term" >/dev/null; then
      echo "blocked: '$term' found in $file" >&2
      hits=1
    fi
    if echo "$file" | grep -iE -- "$term" >/dev/null; then
      echo "blocked: '$term' found in file name $file" >&2
      hits=1
    fi
  done <<< "$staged"
done < "$denylist"

while IFS= read -r file; do
  if [[ "$file" == chapters/*/SKILL.md ]] && ! git show ":$file" | grep -qE '^## Verify'; then
    echo "blocked: $file has no '## Verify' section" >&2
    hits=1
  fi
done <<< "$staged"

secret_pattern="(sk""-ant-|lin""_api_|gh""p_|AK""IA[0-9A-Z]{16}|-----BEG""IN [A-Z ]*PRIVATE KEY)"
if git diff --cached | grep -nE "$secret_pattern" >/dev/null; then
  echo "blocked: something that looks like a secret is staged" >&2
  hits=1
fi

exit $hits
