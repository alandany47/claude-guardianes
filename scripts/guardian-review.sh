#!/usr/bin/env bash
set -euo pipefail

# Uso: scripts/guardian-review.sh <guardian> [archivos...]  (sin archivos revisa el diff de git)
# Lo lee un modelo de OpenRouter para no gastar tokens de Claude en leer código.

cd "$(dirname "$0")/.."

NOMBRE="${1:?Uso: guardian-review.sh <nombre-guardian> [archivos...]}"
shift || true

REGLAS_FILE=".claude/guardian-rules/${NOMBRE}.md"
if [ ! -f "$REGLAS_FILE" ]; then
  echo "Error: no existen reglas en $REGLAS_FILE" >&2
  exit 1
fi

if [ "$#" -gt 0 ]; then
  CONTENIDO=$(cat "$@")
else
  CONTENIDO="$(git diff HEAD)"$'\n'"$(git diff --cached)"
fi

if [ -z "${CONTENIDO// /}" ]; then
  echo "No hay cambios ni archivos para revisar." >&2
  exit 1
fi

export SYSTEM_PROMPT
SYSTEM_PROMPT=$(cat "$REGLAS_FILE")

"$(dirname "$0")/consult-openrouter.sh" \
  "Revisa el siguiente diff/código siguiendo al pie de la letra las reglas del sistema. Da un veredicto claro (aprobado / bloqueado / requiere ajustes) y señala explícitamente cualquier regla que se rompa:

$CONTENIDO" \
  "${GUARDIAN_MODEL:-nvidia/nemotron-3-ultra-550b-a55b:free}"
