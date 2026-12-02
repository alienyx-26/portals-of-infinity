# STATUS — fonte única da verdade

Legenda: ✅ testado · 🟡 implementado (não testado) · 📄 documentado · ⏳ pendente

Atualizado em: 02/12/2026 — **Fase 0 aprovada**; Fase 1 em andamento (etapa 1.1 concluída)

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
| 1.2 Teste de renderer | ⏳ próxima |
| 1.3 Estrutura + autoloads + GUT | ⏳ |
| 1.4 ContentRegistry | ⏳ |
| 1.5 SaveService | ⏳ |
| 1.6 SceneRouter + perfis + localização | ⏳ |
| 1.7 Backup ativo (GitHub + Google Drive) | ⏳ |

## Código
Nenhum código do jogo foi escrito. Nenhum projeto Godot foi criado. Ferramentas instaladas: Godot 4.7.2, Git LFS 3.8.1 (02/12/2026).

## Pendências de configuração
- Definir orçamento de Git LFS em US$ 0 no GitHub (Settings → Billing → Budgets)
- Confirmar 2FA na conta alienyx-26
- Token do GitHub sem data de expiração: considerar trocar por validade de 1 ano
- Criar pasta `PortaisDoInfinito/` no Google Drive (etapa 1.7)
