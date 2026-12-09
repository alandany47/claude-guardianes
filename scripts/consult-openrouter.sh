#!/usr/bin/env bash
set -euo pipefail

# Uso: scripts/consult-openrouter.sh "<prompt>" [modelo]

cd "$(dirname "$0")/.."

if [ -f .env.local ]; then
  set -a
  # shellcheck disable=SC1091
  source .env.local
  set +a
fi

if [ -z "${OPENROUTER_API_KEY:-}" ]; then
  echo "Error: OPENROUTER_API_KEY no está definida en .env.local" >&2
  exit 1
fi

PROMPT="${1:?Uso: consult-openrouter.sh \"<prompt>\" [modelo]}"
MODEL="${2:-nvidia/nemotron-3-ultra-550b-a55b:free}"

BODY=$(jq -n --arg model "$MODEL" --arg prompt "$PROMPT" --arg sys "${SYSTEM_PROMPT:-}" '
  if $sys != "" then
    {model: $model, messages: [{role: "system", content: $sys}, {role: "user", content: $prompt}]}
  else
    {model: $model, messages: [{role: "user", content: $prompt}]}
  end
')

RESPONSE=$(curl -sS https://openrouter.ai/api/v1/chat/completions \
  -H "Authorization: Bearer $OPENROUTER_API_KEY" \
  -H "Content-Type: application/json" \
  -d "$BODY")

echo "$RESPONSE" | jq -r '.choices[0].message.content // (.error.message // "Sin respuesta de OpenRouter")'
