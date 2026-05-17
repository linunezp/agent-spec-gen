#!/usr/bin/env bash

set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Uso: $0 <titulo-pagina> <archivo-markdown>"
  exit 1
fi

TITLE="$1"
MARKDOWN_FILE="$2"

for var in CONFLUENCE_BASE_URL CONFLUENCE_SPACE_KEY CONFLUENCE_PARENT_PAGE_ID CONFLUENCE_USER_EMAIL CONFLUENCE_API_TOKEN; do
  if [[ -z "${!var:-}" ]]; then
    echo "Falta variable de entorno obligatoria: $var"
    exit 1
  fi
done

if [[ ! -f "$MARKDOWN_FILE" ]]; then
  echo "No existe el archivo: $MARKDOWN_FILE"
  exit 1
fi

if ! command -v pandoc >/dev/null 2>&1; then
  echo "pandoc es requerido para convertir Markdown a HTML."
  echo "Instala con: brew install pandoc"
  exit 1
fi

HTML_CONTENT="$(pandoc -f markdown -t html "$MARKDOWN_FILE")"

JSON_PAYLOAD="$(python3 - <<PY
import json
payload = {
  "type": "page",
  "title": "${TITLE}",
  "space": {"key": "${CONFLUENCE_SPACE_KEY}"},
  "ancestors": [{"id": int("${CONFLUENCE_PARENT_PAGE_ID}")}],
  "body": {
    "storage": {
      "value": """${HTML_CONTENT}""",
      "representation": "storage"
    }
  }
}
print(json.dumps(payload))
PY
)"

curl -sS -u "${CONFLUENCE_USER_EMAIL}:${CONFLUENCE_API_TOKEN}" \
  -H "Content-Type: application/json" \
  -X POST "${CONFLUENCE_BASE_URL}/wiki/rest/api/content" \
  -d "$JSON_PAYLOAD"

echo
echo "Publicacion enviada a Confluence: ${TITLE}"
