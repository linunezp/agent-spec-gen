#!/usr/bin/env bash

set -euo pipefail

FORCE="false"
TARGET_PATH=""

for arg in "$@"; do
  if [[ "$arg" == "--force" ]]; then
    FORCE="true"
  elif [[ -z "$TARGET_PATH" ]]; then
    TARGET_PATH="$arg"
  else
    echo "Uso: $0 [ruta-proyecto] [--force]"
    exit 1
  fi
done

TARGET_PATH="${TARGET_PATH:-$PWD}"
PACK_ROOT="${OPENCODE_PACK_ROOT:-$HOME/.opencode/prompt-pack/v1}"

if [[ ! -d "$PACK_ROOT" ]]; then
  echo "No existe el pack global en: $PACK_ROOT"
  echo "Primero ejecuta: ./scripts/install-global-opencode.sh"
  exit 1
fi

mkdir -p "$TARGET_PATH/docs"
mkdir -p "$TARGET_PATH/scripts"
mkdir -p "$TARGET_PATH/.github/workflows"

copy_recursive() {
  local src="$1"
  local dst="$2"

  if [[ "$FORCE" == "true" ]]; then
    rm -rf "$dst"
    cp -R "$src" "$dst"
    return
  fi

  if [[ -e "$dst" ]]; then
    echo "Se omite (ya existe): $dst"
    return
  fi

  cp -R "$src" "$dst"
}

copy_file() {
  local src="$1"
  local dst="$2"

  if [[ "$FORCE" == "true" ]]; then
    cp "$src" "$dst"
    return
  fi

  if [[ -e "$dst" ]]; then
    echo "Se omite (ya existe): $dst"
    return
  fi

  cp "$src" "$dst"
}

copy_recursive "$PACK_ROOT/opencode" "$TARGET_PATH/opencode"
copy_file "$PACK_ROOT/docs/engineering-playbook.md" "$TARGET_PATH/docs/engineering-playbook.md"
copy_file "$PACK_ROOT/github/pull_request_template.md" "$TARGET_PATH/.github/pull_request_template.md"
copy_file "$PACK_ROOT/github/workflows/validate-pr-metadata.yml" "$TARGET_PATH/.github/workflows/validate-pr-metadata.yml"
copy_file "$PACK_ROOT/github/workflows/sync-confluence.yml" "$TARGET_PATH/.github/workflows/sync-confluence.yml"

for script_file in "$PACK_ROOT"/scripts/*.sh; do
  if [[ -f "$script_file" ]]; then
    script_name="$(basename "$script_file")"
    copy_file "$script_file" "$TARGET_PATH/scripts/$script_name"
    chmod +x "$TARGET_PATH/scripts/$script_name"
  fi
done

echo "Pack OpenCode aplicado en: $TARGET_PATH"
echo "Modo: $( [[ "$FORCE" == "true" ]] && echo "overwrite" || echo "safe-copy" )"
