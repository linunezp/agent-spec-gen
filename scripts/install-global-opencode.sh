#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

GLOBAL_ROOT="${HOME}/.opencode/prompt-pack/v1"
BIN_DIR="${HOME}/.local/bin"

mkdir -p "$GLOBAL_ROOT"
mkdir -p "$GLOBAL_ROOT/docs"
mkdir -p "$GLOBAL_ROOT/scripts"
mkdir -p "$GLOBAL_ROOT/github/workflows"
mkdir -p "$BIN_DIR"

rm -rf "$GLOBAL_ROOT/opencode"
cp -R "$REPO_ROOT/opencode" "$GLOBAL_ROOT/opencode"
cp "$REPO_ROOT/docs/engineering-playbook.md" "$GLOBAL_ROOT/docs/engineering-playbook.md"
rm -rf "$GLOBAL_ROOT/scripts"
mkdir -p "$GLOBAL_ROOT/scripts"
cp "$REPO_ROOT/scripts/publish-confluence.sh" "$GLOBAL_ROOT/scripts/publish-confluence.sh"
cp "$REPO_ROOT/scripts/opencode-init-project.sh" "$GLOBAL_ROOT/scripts/opencode-init-project.sh"
cp "$REPO_ROOT/scripts/install-global-opencode.sh" "$GLOBAL_ROOT/scripts/install-global-opencode.sh"
cp "$REPO_ROOT/scripts/opencode-bootstrap.sh" "$GLOBAL_ROOT/scripts/opencode-bootstrap.sh"
cp "$REPO_ROOT/scripts/rick-hunter-new-project.sh" "$GLOBAL_ROOT/scripts/rick-hunter-new-project.sh"
cp "$REPO_ROOT/.github/pull_request_template.md" "$GLOBAL_ROOT/github/pull_request_template.md"
cp "$REPO_ROOT/.github/workflows/validate-pr-metadata.yml" "$GLOBAL_ROOT/github/workflows/validate-pr-metadata.yml"
cp "$REPO_ROOT/.github/workflows/sync-confluence.yml" "$GLOBAL_ROOT/github/workflows/sync-confluence.yml"

chmod +x "$GLOBAL_ROOT/scripts/publish-confluence.sh"
chmod +x "$GLOBAL_ROOT/scripts/opencode-init-project.sh"
chmod +x "$GLOBAL_ROOT/scripts/install-global-opencode.sh"
chmod +x "$GLOBAL_ROOT/scripts/opencode-bootstrap.sh"
chmod +x "$GLOBAL_ROOT/scripts/rick-hunter-new-project.sh"
chmod +x "$REPO_ROOT/scripts/opencode-init-project.sh"
chmod +x "$REPO_ROOT/scripts/opencode-bootstrap.sh"
chmod +x "$REPO_ROOT/scripts/rick-hunter-new-project.sh"

cp "$REPO_ROOT/scripts/opencode-init-project.sh" "$BIN_DIR/opencode-init-project"
chmod +x "$BIN_DIR/opencode-init-project"
cp "$REPO_ROOT/scripts/opencode-bootstrap.sh" "$BIN_DIR/opencode-bootstrap"
chmod +x "$BIN_DIR/opencode-bootstrap"
cp "$REPO_ROOT/scripts/rick-hunter-new-project.sh" "$BIN_DIR/rick-hunter-new-project"
chmod +x "$BIN_DIR/rick-hunter-new-project"

cat > "$GLOBAL_ROOT/VERSION" <<EOF
v1
EOF

echo "Instalacion global completada."
echo "Pack: $GLOBAL_ROOT"
echo "Comando global: $BIN_DIR/opencode-init-project"
echo "Comando global: $BIN_DIR/opencode-bootstrap"
echo "Comando global: $BIN_DIR/rick-hunter-new-project"
echo "Uso recomendado: opencode-init-project /ruta/proyecto"
