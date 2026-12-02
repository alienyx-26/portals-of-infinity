#!/bin/bash
# Etapa 1.2 — Teste de renderer no iMac.
# Roda a cena de benchmark nos 3 modos de renderização, um após o outro,
# e grava os resultados (JSON, logs e prints) em docs/perf/renderer-probe/.
#
# Uso (de dentro da pasta do projeto):  bash tools/run_renderer_probe.sh
# Duração por teste em segundos (opcional, padrão 180): bash tools/run_renderer_probe.sh 60

set -u
GODOT="/Applications/Godot.app/Contents/MacOS/Godot"
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="$PROJECT_DIR/docs/perf/renderer-probe"
DURATION="${1:-180}"

if [ ! -x "$GODOT" ]; then
  echo "ERRO: Godot não encontrado em $GODOT"
  exit 1
fi

mkdir -p "$OUT_DIR"
rm -f "$OUT_DIR"/*.json "$OUT_DIR"/*.log "$OUT_DIR"/*.png

echo "== Preparando o projeto (na primeira vez pode levar 1-2 minutos) =="
"$GODOT" --headless --path "$PROJECT_DIR" --import > "$OUT_DIR/import.log" 2>&1

run_case() {
  local label="$1" method="$2" driver="$3"
  echo ""
  echo "== Teste: $label ($method / $driver) — $DURATION segundos =="
  local start
  start=$(date +%s)
  "$GODOT" --path "$PROJECT_DIR" \
    --rendering-method "$method" --rendering-driver "$driver" \
    res://tests/benchmark/renderer_probe.tscn \
    -- --label="$label" --duration="$DURATION" --out="$OUT_DIR" \
    > "$OUT_DIR/$label.log" 2>&1 &
  local pid=$!
  local limit=$((DURATION + 120))
  while kill -0 "$pid" 2>/dev/null; do
    sleep 2
    if [ $(( $(date +%s) - start )) -gt "$limit" ]; then
      echo "   Travou ou passou do tempo limite — encerrando."
      kill -9 "$pid" 2>/dev/null
      echo "{\"label\":\"$label\",\"completed\":false,\"reason\":\"timeout\"}" > "$OUT_DIR/$label.json"
      break
    fi
  done
  wait "$pid" 2>/dev/null
  local code=$?
  if [ -f "$OUT_DIR/$label.json" ] && grep -q '"completed": true' "$OUT_DIR/$label.json"; then
    echo "   OK"
  elif [ ! -f "$OUT_DIR/$label.json" ]; then
    echo "{\"label\":\"$label\",\"completed\":false,\"reason\":\"exit_code_$code\"}" > "$OUT_DIR/$label.json"
    echo "   FALHOU (código $code) — veja $label.log"
  fi
}

run_case compatibility gl_compatibility opengl3
run_case mobile        mobile           vulkan
run_case forward_plus  forward_plus     vulkan

echo ""
echo "== Fim. Resultados em docs/perf/renderer-probe/ =="
ls -1 "$OUT_DIR"
