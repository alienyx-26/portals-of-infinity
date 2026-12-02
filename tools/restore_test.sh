#!/bin/bash
# Teste de restauração (docs/09): pega o backup mais recente de ~/PortalsBackups,
# restaura numa pasta temporária e roda todos os testes. Backup que nunca foi
# restaurado não é backup confiável.
#
# Uso (de dentro da pasta do projeto):  bash tools/restore_test.sh

set -u
LATEST="$(ls -1d "$HOME"/PortalsBackups/*/ 2>/dev/null | sort | tail -1)"
if [ -z "$LATEST" ]; then
  echo "ERRO: nenhum backup em ~/PortalsBackups. Rode antes: bash tools/backup_monthly.sh"
  exit 1
fi
TMP="$(mktemp -d)/restore"
echo "== Restaurando $LATEST em $TMP =="
GIT_LFS_SKIP_SMUDGE=1 git clone -q "$LATEST/portals-of-infinity.bundle" "$TMP" || { echo "FALHOU: clone do bundle"; exit 1; }
if [ -f "$LATEST/assets.zip" ]; then
  (cd "$TMP" && unzip -oq "$LATEST/assets.zip") || { echo "FALHOU: assets.zip"; exit 1; }
fi
echo "   Commit restaurado: $(git -C "$TMP" log -1 --oneline)"
echo "   Etiquetas: $(git -C "$TMP" tag | tr '\n' ' ')"
echo ""
echo "== Rodando os testes na cópia restaurada =="
bash "$TMP/tools/run_tests.sh" > "$TMP/../restore_test.log" 2>&1
status=$?
tail -1 "$TMP/../restore_test.log"
rm -rf "$(dirname "$TMP")"
if [ $status -eq 0 ]; then
  echo "RESTAURAÇÃO: OK — o backup funciona"
else
  echo "RESTAURAÇÃO: FALHOU — me mostre a mensagem acima"
fi
exit $status
