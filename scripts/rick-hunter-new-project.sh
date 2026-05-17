#!/usr/bin/env bash

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Uso: $0 <ruta-proyecto> [--force]"
  exit 1
fi

PROJECT_PATH="$1"
FORCE_ARG="${2:-}"

mkdir -p "$PROJECT_PATH"

if ! command -v opencode-bootstrap >/dev/null 2>&1; then
  echo "No existe el comando global opencode-bootstrap."
  echo "Ejecuta primero: ./scripts/install-global-opencode.sh"
  exit 1
fi

if [[ "$FORCE_ARG" == "--force" ]]; then
  opencode-bootstrap "$PROJECT_PATH" --force
else
  opencode-bootstrap "$PROJECT_PATH"
fi

echo "Rick Hunter inicializo el proyecto en: $PROJECT_PATH"
