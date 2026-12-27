# STATUS — fonte única da verdade

Jogo: **ALIENYX: BEYOND THE GATE** (antes: PORTAIS DO INFINITO — renomeado em 02/12/2026, ADR-006)

Legenda: ✅ testado · 🟡 implementado (não testado) · 📄 documentado · ⏳ pendente

Atualizado em: 02/12/2026 — **Fase 0 aprovada**; **Fase 1 concluída**; **Fase 2 (NEXUS) implementada e testada fora do iMac** — falta teste no iMac e o Franco jogar

## Fase 0 — Fundação
| Item | Estado |
|---|---|
| Godot 4 + GDScript tipado + camadas + GLB + Git/LFS + fases | ✅ aprovado |
| Plataforma Steam, premium + expansões, estilizado, terceira pessoa | ✅ aprovado (ADR-002) |
| Arquitetura de salvamento | ✅ aprovado |
| Arquitetura de expansões/conteúdo | ✅ aprovado |
| Validação técnica e de licença de modelos 3D | ✅ aprovado |
| Backup e proteção | ✅ aprovado |
| Versão do Godot e estratégia de renderer | ✅ aprovado — Godot 4.7.2; renderer definido pelo teste da etapa 1.2 |
| NEXUS: cinco pilares | ✅ aprovado (doc 04) |
| Proposta de combate | 📄 em avaliação (doc 11) — **não aprovado** |
| Liberar ≥ 30 GB no disco | ✅ concluído em 02/12/2026 — 73 GB livres (removidos: caches npm/pnpm, vm_bundles do Claude, Antigravity e ~/.gemini, iMovie, Docker, XAMPP, Adobe CC, Epic, Discord, Filmora) |

## Fase 1 — Esqueleto técnico
| Etapa | Estado |
|---|---|
| 1.1 Instalar Godot 4.7.2 + Git LFS + repositório | ✅ concluído em 02/12/2026 — Godot 4.7.2, Git 2.50.1, Git LFS 3.8.1 (checksum verificado); repositório privado `alienyx-26/portals-of-infinity` com primeiro push (commit `d9001fc`); identidade Git local `bubblytunesstories@gmail.com` |
| 1.2 Teste de renderer | ✅ concluído em 02/12/2026 — os 3 renderers passaram no iMac; **aceito: Médio = Mobile (123 FPS), Alto = Forward+ (76), Baixo = Compatibility (111)**; abertura ~1 s com cache (commit `96e0919`) |
| 1.3 Estrutura + autoloads + GUT | ✅ testado no iMac em 02/12/2026: `bash tools/run_tests.sh` → TUDO OK; editor abriu (Vulkan Mobile, Radeon Pro 560X) |
| 1.4 ContentRegistry | ✅ testado no iMac: `ContentCatalog`, `ContentLoader`, manifesto `base`, `tools/validate_content.gd`; 7 testes |
| 1.5 SaveService | ✅ testado no iMac: envelope + checksum, escrita atômica, 2 backups, perfil, migrações, quarentena, seções órfãs, save congelado; 18 testes |
| 1.6 SceneRouter + perfis + localização | ✅ testado no iMac: transição de portal, 4 perfis (ADR-004), pt-BR/en, menu provisório; fumaça 22/22. Troca automática de renderer fica para a Fase 8 |
| 1.7 Backup ativo (GitHub + Google Drive) | ✅ concluído em 02/12/2026: scripts no commit `01372af`; primeiro backup, teste de restauração e envio ao Google Drive (`PortaisDoInfinito/backups/2026-12-02`) feitos pelo Franco |

## Fase 2 — Protótipo do NEXUS
| Etapa | Estado |
|---|---|
| 2.1 Dados + conteúdo (16 símbolos, 12 combinações, 1 frequência, textos pt-BR/en) | 🟡 implementado e testado fora do iMac |
| 2.2 NexusMachine (giro, trava, ressonância, carga lendária, bônus com teto) | 🟡 implementado e testado fora do iMac |
| 2.3 NexusOdds + simulação de 100 mil giros | 🟡 todas as garantias cumpridas (`docs/perf/nexus-sim-primordial.md`) |
| 2.4 NexusState + Wallet no save + Códice no perfil + marcos | 🟡 implementado e testado fora do iMac |
| 2.5 Tela do NEXUS (rolos animados, trava, anel de ressonância, Códice, Leituras) | 🟡 implementado; conferido por capturas de tela |
| 2.6 Integração no menu + fumaça | 🟡 fumaça 28/28 fora do iMac; **falta: rodar no iMac, medir FPS e o Franco jogar** |

Testes: 51 unitários (17 do NEXUS) + 28 verificações de fumaça + validação de 29 itens de conteúdo — todos passando no Godot 4.7.2 (Linux).

## Código
Fundação técnica da Fase 1 escrita (sem nenhuma mecânica de jogo ainda):
- `game/autoload/`: EventBus, Settings, ContentRegistry, SaveService, GameState, SceneRouter
- `game/core/`: save (SaveSection, SaveStore, SaveCodec, SaveMigrator, Quarantine, ProfileData), content (ContentDef, PackManifest, ContentCatalog, ContentLoader), quality (QualityProfile), campaign (CampaignState), util (Semver)
- `game/scenes/`: menu provisório (`boot`) e cena de teste de portal (`dev/portal_test`)
- Testes: 33 unitários (GUT) + 22 verificações de fumaça + validação de conteúdo — **todos passando no iMac (Godot 4.7.2) em 02/12/2026**. Rodar no iMac: `bash tools/run_tests.sh`

Ferramentas instaladas no iMac: Godot 4.7.2, Git LFS 3.8.1. Incluído no projeto: GUT 9.7.1 (MIT) em `addons/gut`.

## Tarefas anotadas para fases futuras
- Arte-chave/logotipo ALIENYX (`assets/ui/key_art/alienyx_key_art_v1.jpg`, feita no ChatGPT): licença OK pelos termos da OpenAI; continua **placeholder** até redesenhar o anel do portal (semelhança com franquia conhecida) e decidir sobre refinamento por designer. Declarar conteúdo gerado por IA na Steam
- Texto nítido em tela Retina: hoje `allow_hidpi=false` (texto levemente desfocado no iMac 4K). Na fase de interface: HiDPI ligado + 3D renderizado em escala menor (Fase 6/8)
- Troca automática de renderer ao mudar o perfil de qualidade (Fase 8)
- Pré-compilação de shaders na primeira abertura (Fase 8)
- Formato de combate: protótipo antes da Fase 5 (doc 11)
- NEXUS: arte final dos glifos e máquina 3D (Fase 6); revisão dos nomes/lore provisórios com o Franco; mais frequências encontradas nos planetas (Fase 4+)

## Pendências de configuração
- Definir orçamento de Git LFS em US$ 0 no GitHub (Settings → Billing → Budgets)
- Confirmar 2FA na conta alienyx-26
- Token do GitHub sem data de expiração: considerar trocar por validade de 1 ano

## 02/12/2026 — Primeiro teste de diversão do NEXUS (Franco, no iMac)
- Vontade de continuar girando: **sim** ("dá vontade de ficar jogando").
- Ritmo da animação: **excelente**.
- Clareza das recompensas: **confusa** → corrigido no mesmo dia:
  - cada prêmio vira uma linha com "o que ganhou" + "o que isso faz / quanto tem agora";
  - giro sem prêmio mostra quanto a ressonância subiu e o que acontece em 100%;
  - suspense curto antes de revelar Raro/Lendário; cristais "entram" no contador;
  - novo painel **Recursos**; botão de trava diz "Travar · 1 cristal".
- Visual: paleta e fontes oficiais (doc 13) aplicadas em todas as telas; texto nítido em Retina (HiDPI ligado, 3D limitado a ~1920 px de largura).
- Decisões do Franco (02/12/2026): glifos e "O Sinal" aprovados; **logo atual mantido no menu** (provisório até o redesenho, ver N2 do doc 13); imagens PNG da biblioteca confirmadas como geradas no ChatGPT.

## 27/12/2026 — A Vigília (base que evolui), protótipo greybox
- Universo compartilhado com o PROJECT ANTARCTICA registrado (doc 14); foco no ALIENYX.
- Ideias aprovadas: inteligência que observa, diários, base que evolui, capítulos.
- Vigília implementada em greybox (doc 15, seção 8). 64 testes unitários + fumaça OK no ambiente de desenvolvimento; falta rodar no iMac.
