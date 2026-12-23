#!/bin/bash

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command')

DANGEROUS_PATTERNS=(
  "jj git push"
  "jj squash"
  "jj split"
  "jj rebase"
  "jj backout"
  "jj duplicate"
  "jj abandon"
  "jj restore"
  "jj bookmark delete"
  "jj bookmark forget"
  "jj bookmark move"
  "jj bookmark set"
  "jj op restore"
  "jj operation restore"
  "jj undo"
  "jj -R"
  "jj --repository"
)

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED: '$COMMAND' matches dangerous pattern '$pattern'. The user has prevented you from doing this." >&2
    exit 2
  fi
done

exit 0
