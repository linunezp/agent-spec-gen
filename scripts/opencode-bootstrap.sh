#!/usr/bin/env bash

set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Uso: $0 <ruta-proyecto> [--force]"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_PATH="$1"
FORCE_ARG="${2:-}"

if [[ -x "${SCRIPT_DIR}/install-global-opencode.sh" ]]; then
  "${SCRIPT_DIR}/install-global-opencode.sh"
else
  echo "Usando instalacion global existente en ~/.opencode/prompt-pack/v1"
fi

if [[ "$FORCE_ARG" == "--force" ]]; then
  opencode-init-project "$TARGET_PATH" --force
else
  opencode-init-project "$TARGET_PATH"
fi

echo "Bootstrap completado para: $TARGET_PATH"
