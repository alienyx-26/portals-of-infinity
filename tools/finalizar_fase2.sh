#!/bin/bash
# Finaliza a Fase 2: roda os testes e, só se tudo passar, faz commit, tag e envia ao GitHub.
# Uso (de dentro da pasta do projeto):  bash tools/finalizar_fase2.sh
set -u
cd "$(dirname "$0")/.." || exit 1

echo "===== 1/3 Testes ====="
if ! bash tools/run_tests.sh; then
  echo ""
  echo "PAREI: os testes falharam. Nada foi commitado. Copie a saída acima e mande para o Claude."
  exit 1
fi

echo ""
echo "===== 2/3 Commit ====="
git add -A
git commit -q -F - << 'MSG'
Fase 2: prototipo do NEXUS, identidade visual e fio narrativo 01

- NEXUS: 16 simbolos, 12 combinacoes, frequencia primordial, garantia de raro,
  medidor de ressonancia, travas, codex com marcos (ADR-007, doc 12)
- 51 testes unitarios + 28 checagens de fumaca; simulador de 300 campanhas
- Guia de identidade visual v1.0 com notas de adocao (doc 13)
- Fio narrativo 01: o simbolo ALIENYX dentro do universo

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: https://claude.ai/code/session_011RHAXXXExCfamWDqm5cr6K
MSG
git tag -a fase2-nexus-prototipo -m "Fase 2: prototipo do NEXUS" 2>/dev/null || echo "(tag ja existia)"
git log --oneline -1

echo ""
echo "===== 3/3 Envio ao GitHub ====="
if git push origin HEAD && git push origin fase2-nexus-prototipo; then
  echo ""
  echo "PRONTO: Fase 2 salva no GitHub."
else
  echo ""
  echo "O envio falhou. O commit está salvo no Mac; mande a saída acima para o Claude."
  exit 1
fi
