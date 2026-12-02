#!/bin/bash
# Cópia de segurança mensal independente do GitHub (docs/09, "Nuvem B").
# Gera, fora do repositório, em ~/PortalsBackups/AAAA-MM-DD/:
#   - portals-of-infinity.bundle : repositório Git completo (todos os commits, branches e etiquetas)
#   - assets.zip                 : arquivos grandes reais (o bundle guarda só ponteiros do Git LFS)
#   - LEIA-ME.txt                : como restaurar
# Depois abre a pasta no Finder para você arrastar para o Google Drive.
#
# Uso (de dentro da pasta do projeto):  bash tools/backup_monthly.sh

set -eu
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
STAMP="$(date +%Y-%m-%d)"
OUT_DIR="$HOME/PortalsBackups/$STAMP"

cd "$PROJECT_DIR"

if [ -n "$(git status --porcelain)" ]; then
  echo "AVISO: há mudanças sem commit. Elas NÃO entram no backup."
  echo "       Faça commit antes, se quiser incluí-las."
  echo ""
fi

mkdir -p "$OUT_DIR"

echo "== Gerando cópia completa do repositório =="
git bundle create "$OUT_DIR/portals-of-infinity.bundle" --all
git bundle verify "$OUT_DIR/portals-of-infinity.bundle" > /dev/null
echo "   OK (verificado)"

echo "== Copiando arquivos grandes (Git LFS) =="
LFS_FILES="$(git lfs ls-files --name-only)"
if [ -n "$LFS_FILES" ]; then
  echo "$LFS_FILES" | zip -q "$OUT_DIR/assets.zip" -@
  echo "   OK ($(echo "$LFS_FILES" | wc -l | tr -d ' ') arquivos)"
else
  echo "   Nenhum arquivo no LFS ainda."
fi

cat > "$OUT_DIR/LEIA-ME.txt" <<TXT
ALIENYX: BEYOND THE GATE — backup de $STAMP
Commit atual: $(git rev-parse --short HEAD) — $(git log -1 --pretty=%s)

Como restaurar (um comando por vez, numa pasta vazia):
  GIT_LFS_SKIP_SMUDGE=1 git clone portals-of-infinity.bundle portals-of-infinity
  cd portals-of-infinity
  unzip -o ../assets.zip
Depois: bash tools/run_tests.sh  (deve terminar com RESULTADO: TUDO OK)
TXT

echo ""
echo "== Pronto: $OUT_DIR =="
ls -lh "$OUT_DIR"
echo ""
echo "Próximo passo: rode  bash tools/restore_test.sh  e depois arraste a pasta $STAMP"
echo "para a pasta do jogo no Google Drive (PortaisDoInfinito/backups) (drive.google.com)."
if command -v open > /dev/null; then
  open "$HOME/PortalsBackups"
fi
