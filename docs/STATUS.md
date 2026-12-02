# STATUS — fonte única da verdade

Legenda: ✅ testado · 🟡 implementado (não testado) · 📄 documentado · ⏳ pendente

Atualizado em: 02/12/2026 — **Fase 0 aprovada**; Fase 1 em andamento (1.1 a 1.6 concluídas; falta 1.7 — backup no Google Drive)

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
| 1.7 Backup ativo (GitHub + Google Drive) | 🟡 scripts prontos e testados fora do iMac (`tools/backup_monthly.sh`, `tools/restore_test.sh`); falta: criar pasta no Drive, primeiro backup + restauração no iMac |

## Código
Fundação técnica da Fase 1 escrita (sem nenhuma mecânica de jogo ainda):
- `game/autoload/`: EventBus, Settings, ContentRegistry, SaveService, GameState, SceneRouter
- `game/core/`: save (SaveSection, SaveStore, SaveCodec, SaveMigrator, Quarantine, ProfileData), content (ContentDef, PackManifest, ContentCatalog, ContentLoader), quality (QualityProfile), campaign (CampaignState), util (Semver)
- `game/scenes/`: menu provisório (`boot`) e cena de teste de portal (`dev/portal_test`)
- Testes: 33 unitários (GUT) + 22 verificações de fumaça + validação de conteúdo — **todos passando no iMac (Godot 4.7.2) em 02/12/2026**. Rodar no iMac: `bash tools/run_tests.sh`

Ferramentas instaladas no iMac: Godot 4.7.2, Git LFS 3.8.1. Incluído no projeto: GUT 9.7.1 (MIT) em `addons/gut`.

## Pendências de configuração
- Definir orçamento de Git LFS em US$ 0 no GitHub (Settings → Billing → Budgets)
- Confirmar 2FA na conta alienyx-26
- Token do GitHub sem data de expiração: considerar trocar por validade de 1 ano
