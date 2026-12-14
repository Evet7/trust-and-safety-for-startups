#!/usr/bin/env bash
# PreToolUse hook for Write and Edit in this repo. Same checks as the pre
# commit hook, but before the text reaches disk: deny list terms (company
# data) and anything that looks like a secret. Exit 2 blocks the edit.
# Without the private deny list (cloud sessions), only the secret check runs;
# the pre commit hook still guards every commit on the owner's machine.
set -u
input=$(cat)

denylist="${HOME}/.config/agent-team-skills/denylist.txt"
if [[ -f "$denylist" ]]; then
  while IFS= read -r term; do
    [[ -z "$term" || "$term" == \#* ]] && continue
    if printf '%s' "$input" | grep -qiE -- "$term"; then
      echo "Blocked by the data guard: a deny list term is in this edit or its file path. Replace it with a placeholder like <platform> or <vendor>." >&2
      exit 2
    fi
  done < "$denylist"
fi

secret_pattern="(sk""-ant-|lin""_api_|gh""p_|AK""IA[0-9A-Z]{16}|-----BEG""IN [A-Z ]*PRIVATE KEY)"
if printf '%s' "$input" | grep -qE -- "$secret_pattern"; then
  echo "Blocked by the data guard: this edit contains something that looks like a secret." >&2
  exit 2
fi
exit 0
