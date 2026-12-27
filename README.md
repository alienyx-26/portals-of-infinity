# ALIENYX: BEYOND THE GATE

Jogo independente de aventura cinematográfica — ficção científica, fantasia e exploração através de uma rede ancestral de portais.

*Nome anterior do projeto: PORTAIS DO INFINITO (até 02/12/2026).*

Feelink Studio · Bilar Services LLC · Todos os direitos reservados.

Repositório: `github.com/alienyx-26/portals-of-infinity` (privado)

## Documentação
| Documento | Conteúdo |
|---|---|
| [CLAUDE.md](CLAUDE.md) | Regras de trabalho para o Claude Code |
| [docs/00-visao-geral.md](docs/00-visao-geral.md) | Visão do produto e pilares |
| [docs/01-avaliacao-tecnica.md](docs/01-avaliacao-tecnica.md) | Máquina, Unreal Engine 5 × Godot |
| [docs/02-arquitetura.md](docs/02-arquitetura.md) | Arquitetura técnica |
| [docs/03-pipeline-de-assets.md](docs/03-pipeline-de-assets.md) | IA → Blender → Godot |
| [docs/04-nexus-design.md](docs/04-nexus-design.md) | NEXUS e limites éticos/legais |
| [docs/05-roadmap.md](docs/05-roadmap.md) | Fases de desenvolvimento |
| [docs/06-salvamento.md](docs/06-salvamento.md) | Arquitetura de salvamento |
| [docs/07-expansoes-e-conteudo.md](docs/07-expansoes-e-conteudo.md) | Pacotes de conteúdo e expansões |
| [docs/08-validacao-de-modelos-3d.md](docs/08-validacao-de-modelos-3d.md) | Validação técnica e de licença de modelos |
| [docs/09-backup-e-protecao.md](docs/09-backup-e-protecao.md) | Backup e proteção do projeto |
| [docs/10-renderizacao-e-qualidade.md](docs/10-renderizacao-e-qualidade.md) | Versão do Godot, renderer e perfis de qualidade |
| [docs/11-proposta-de-combate.md](docs/11-proposta-de-combate.md) | Proposta de combate tático (em avaliação) |
| [docs/12-nexus-arquitetura.md](docs/12-nexus-arquitetura.md) | NEXUS: arquitetura da Fase 2 (implementada) |
| [docs/13-identidade-visual.md](docs/13-identidade-visual.md) | Guia de identidade visual v1.0 + notas técnicas de adoção |
| [docs/14-universo-compartilhado.md](docs/14-universo-compartilhado.md) | Universo compartilhado com o PROJECT ANTARCTICA + ideias propostas para o ALIENYX |
| [docs/STATUS.md](docs/STATUS.md) | O que está implementado, testado e pendente |
| [docs/decisions/](docs/decisions/) | Registros de decisão (ADR), incluindo o nome do jogo (ADR-006) |

## Estrutura de pastas (proposta)
```
portals-of-infinity/
├── CLAUDE.md
├── README.md
├── project.godot
├── .gitignore / .gitattributes     # Git LFS para .glb, .png, .wav, .ogg
├── .gutconfig.json                 # configuração dos testes automáticos
├── addons/gut/                     # GUT 9.7.1 (testes automáticos, licença MIT)
├── assets/                         # arte FINAL importada (Git LFS)
│   ├── PROVENANCE.md               # origem e licença de cada asset
│   ├── models/{characters,creatures,props,environments}/<id>/
│   ├── textures/
│   ├── audio/{music,sfx,voice}/
│   ├── fonts/
│   └── vfx/
├── game/
│   ├── autoload/                   # EventBus, GameState, SaveService, ContentRegistry, SceneRouter, Settings
│   ├── core/                       # DOMÍNIO puro e testável
│   │   ├── save/                   # SaveSection, SaveStore, SaveCodec, SaveMigrator, Quarantine, ProfileData
│   │   ├── campaign/               # CampaignState
│   │   ├── economy/                # Wallet (energia, cristais, recursos)
│   │   ├── nexus/                  # NexusMachine, NexusOdds, NexusState, defs
│   │   ├── util/                   # Semver
│   │   ├── content/                # ContentRegistry, PackManifest
│   │   ├── quality/                # QualityProfile
│   │   ├── nexus/
│   │   ├── crew/
│   │   ├── inventory/
│   │   ├── exploration/
│   │   ├── combat/
│   │   ├── campaign/
│   │   └── economy/
│   ├── content/                    # pacotes de conteúdo (.tres)
│   │   └── base/                   # jogo principal; expansões: exp1/, exp2/…
│   │       ├── pack.tres           # manifesto do pacote
│   │       ├── characters/
│   │       ├── creatures/
│   │       ├── planets/
│   │       ├── chapters/
│   │       ├── items/
│   │       ├── abilities/
│   │       └── nexus/{symbols,combos,frequencies}/
│   ├── scenes/                     # APRESENTAÇÃO
│   │   ├── boot/
│   │   ├── ship/                   # nave e gestão da equipe
│   │   ├── nexus/
│   │   ├── planets/<planet_id>/
│   │   ├── combat/
│   │   └── cinematics/
│   ├── config/quality/             # perfis de qualidade low/medium/high/ultra (.tres)
│   ├── config/nexus_rules.tres     # números do NEXUS (ressonância, trava, bônus)
│   ├── ui/{components,screens,theme}/
│   ├── shaders/                    # ex.: portal_transition.gdshader
│   └── localization/               # pt_BR, en
├── tests/
│   ├── unit/                       # espelha game/core
│   ├── fixtures/saves/             # saves congelados de cada versão
│   ├── smoke/                      # teste de fumaça: liga o jogo e percorre o fluxo
│   ├── simulation/                 # ex.: 100 mil giros do NEXUS
│   └── benchmark/                  # cenas de medição de desempenho
├── tools/                          # run_tests.sh, simulate_nexus.gd, validate_content.gd, backup…
└── docs/
    ├── decisions/                  # ADR-001, ADR-002…
    ├── narrativa/                  # lore, personagens, capítulos (em construção)
    ├── perf/                       # medições por fase
    ├── CREDITOS.md                 # atribuições exigidas por licenças
    └── *.md
```

Fora do repositório (pasta em nuvem): `.blend` de trabalho, texturas-mestre 4K, conceitos e imagens de entrada, exportações brutas da IA e provas de licença.
