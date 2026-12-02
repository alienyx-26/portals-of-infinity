# 09 — Rotina de backup e proteção do projeto

Status: **aprovado (02/12/2026)** — versão em nuvem, sem disco externo

## 1. Regra 3-2-1 — versão 100% em nuvem (aprovada em 02/12/2026)
**3 cópias, em 2 provedores diferentes, fora do iMac.** Sem disco externo por enquanto.

| Cópia | Onde | O que guarda | Frequência | Custo |
|---|---|---|---|---|
| 1. Trabalho | iMac (`~/portals-of-infinity`) | Repositório completo | contínuo | — |
| 2. Nuvem A | **GitHub, repositório privado** `alienyx-26/portals-of-infinity` | Código, cenas, dados, docs + assets finais via Git LFS | a cada sessão (`git push`) | Gratuito até 10 GiB de LFS e 10 GiB/mês de download |
| 3. Nuvem B | **Google Drive** (pasta `PortaisDoInfinito/`) | Arquivos brutos fora do repositório (`.blend`, texturas-mestre, conceitos, provas de licença) **+ cópia mensal independente do repositório** (`git bundle` + zip dos assets) | brutos: sempre que mudam · cópia do repo: mensal e ao fim de cada fase | Gratuito até a cota da conta |

Por que dois provedores: se a conta do GitHub tiver problema, o Google Drive tem uma cópia completa do repositório, e vice-versa.

**Limite conhecido:** sem Time Machine, configurações do Mac e programas instalados não ficam protegidos — só o projeto. Para o jogo isso basta. Quando houver disco externo (ou no Mac novo), adicionar Time Machine como camada extra.

## 2. Configurações de segurança (uma vez)
- Repositório GitHub **privado**, com autenticação de dois fatores na conta.
- Orçamento de Git LFS em **US$ 0**: se a cota estourar, o GitHub bloqueia o LFS até o mês seguinte em vez de cobrar. Monitorar uso em Settings → Billing.
- Branch `main` protegida contra `force push` e exclusão.
- `git config lfs.locksverify false` neste repositório: o token de acesso fino não tem permissão para a API de travas do LFS, e travas não são usadas (projeto de uma pessoa).
- `.gitignore` exclui `.godot/` (cache), builds e arquivos do sistema.
- Nenhuma chave, senha ou token no repositório (futuras chaves da Steam ficam fora, em arquivo ignorado).

## 3. Rotina
| Quando | O quê |
|---|---|
| Ao fim de cada sessão de trabalho | `git commit` + `git push` (o Claude Code lembra no fim da tarefa) |
| Ao fim de cada etapa | Tag de versão (`fase1-etapa3`) |
| Ao fim de cada fase | Tag `fase-N-concluida` + export de build de teste guardado fora do repositório |
| Semanal | Conferir uso do LFS no GitHub e sincronização do Google Drive |
| Mensal | `bash tools/backup_monthly.sh` (gera `~/PortalsBackups/AAAA-MM-DD/` com bundle Git + zip dos arquivos LFS) → `bash tools/restore_test.sh` → arrastar a pasta para `PortaisDoInfinito/backups` no Google Drive (site drive.google.com) |
| Mensal | **Teste de restauração**: `bash tools/restore_test.sh` restaura o backup mais recente numa pasta temporária e roda todos os testes. Backup que nunca foi restaurado não é backup confiável |

## 4. Proteção contra perda por erro
- Trabalho novo sempre em branch (`feature/nexus-ui`), mesclado na `main` só com testes passando.
- O Claude Code **nunca** executa `git push --force`, `git reset --hard` ou apaga histórico sem pedir.
- Antes de atualizar a versão do Godot: commit + tag `pre-godot-<versao>`.

## 5. Proteção da propriedade intelectual
- Registro de origem de cada asset (`assets/PROVENANCE.md`) e provas de licença na pasta em nuvem.
- Documentos de narrativa e design versionados no Git (o histórico serve como prova de autoria com data).
- Avaliar registro de marca "ALIENYX: BEYOND THE GATE" (e da marca ALIENYX isolada) antes do anúncio público — ver ADR-006 (busca de anterioridade e jurisdições a decidir).

## 6. Disco do iMac (pré-requisito)
Com o disco 99% cheio, nenhuma rotina acima funciona. Meta: **≥ 30 GB livres** antes da Fase 1, e manter acima de 20 GB durante o desenvolvimento.

## 7. Restauração manual (se o iMac ou o GitHub falharem)
Numa pasta vazia, com a pasta do backup baixada do Google Drive:
1. `GIT_LFS_SKIP_SMUDGE=1 git clone portals-of-infinity.bundle portals-of-infinity`
2. `cd portals-of-infinity`
3. `unzip -o ../assets.zip`
4. `bash tools/run_tests.sh` → deve terminar com `RESULTADO: TUDO OK`

`GIT_LFS_SKIP_SMUDGE=1` é necessário: sem ele, o Git LFS tentaria baixar os arquivos grandes de um servidor que não existe e o clone falharia; os arquivos reais vêm do `assets.zip`.
