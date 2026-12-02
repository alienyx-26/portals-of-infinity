#!/bin/bash
# Roda todos os testes automáticos (GUT) e a validação de conteúdo, sem abrir o editor.
# Uso (de dentro da pasta do projeto):  bash tools/run_tests.sh
# Para usar outro Godot: GODOT=/caminho/do/godot bash tools/run_tests.sh

set -u
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

if [ ! -x "$GODOT" ]; then
  echo "ERRO: Godot não encontrado em $GODOT"
  exit 1
fi

echo "== Importando recursos =="
"$GODOT" --headless --path "$PROJECT_DIR" --import > /dev/null 2>&1

echo "== Validando conteúdo =="
"$GODOT" --headless --path "$PROJECT_DIR" -s res://tools/validate_content.gd
content_status=$?

echo "== Testes automáticos (GUT) =="
"$GODOT" --headless --path "$PROJECT_DIR" -s res://addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json
tests_status=$?

echo "== Teste de fumaça (jogo ligado de verdade) =="
"$GODOT" --headless --path "$PROJECT_DIR" res://tests/smoke/smoke.tscn
smoke_status=$?

echo ""
if [ $content_status -eq 0 ] && [ $tests_status -eq 0 ] && [ $smoke_status -eq 0 ]; then
  echo "RESULTADO: TUDO OK"
  exit 0
else
  echo "RESULTADO: HÁ FALHAS (conteúdo=$content_status, testes=$tests_status, fumaça=$smoke_status)"
  exit 1
fi
