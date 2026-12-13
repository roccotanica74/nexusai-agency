#!/usr/bin/env bash
# Valida un modello GLB consegnato dallo Studio.
# Uso: tools/valida_modello.sh /percorso/modello.glb [cartella_output]
set -uo pipefail

MODEL="${1:-}"
OUT="${2:-/tmp/validazione}"

if [ -z "$MODEL" ] || [ ! -f "$MODEL" ]; then
  echo "Uso: $0 <modello.glb> [cartella_output]"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$OUT"

echo "== Validazione: $MODEL =="
blender -b -P "$SCRIPT_DIR/validate_glb.py" -- "$MODEL" "$OUT" 2>&1 | grep -E "REPORT_JSON|Error" | tail -5

echo "== Render di controllo in $OUT =="
ls -1 "$OUT" 2>/dev/null
