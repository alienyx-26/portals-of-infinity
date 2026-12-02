# 07 — Arquitetura para expansões e conteúdo

Status: **aprovado (02/12/2026)** · ADR relacionado: `decisions/ADR-005-pacotes-de-conteudo.md`

## 1. Objetivo
Adicionar planetas, capítulos, personagens, criaturas, símbolos do NEXUS e equipamentos **sem alterar o código do jogo-base**. Isso sustenta o modelo de negócio aprovado: jogo premium + expansões.

## 2. Pacotes de conteúdo
Todo conteúdo pertence a um pacote. O jogo-base é só o primeiro pacote.

```
game/content/
├── base/                      # pacote "base" (jogo principal)
│   ├── pack.tres              # manifesto
│   ├── characters/
│   ├── creatures/
│   ├── planets/
│   ├── chapters/
│   ├── items/
│   ├── abilities/
│   └── nexus/{symbols,combos,frequencies}/
└── exp1/                      # expansão futura (mesma estrutura)
```

**Manifesto (`PackManifest`)**: `id`, `version`, `display_name`, `requires` (ex.: `base >= 1.0.0`), `load_order`, lista de capítulos e planetas de entrada, e o ID do DLC na Steam (quando houver).

## 3. Registro central
Autoload `ContentRegistry`:
1. Descobre os pacotes instalados (no jogo final, expansões chegam como arquivos `.pck` carregados com `ProjectSettings.load_resource_pack()`).
2. Valida dependências e versões.
3. Indexa todas as definições por ID com namespace (`base:char.aria`).
4. Responde consultas: `get_def(id)`, `list(kind, filter)`.

O código do jogo **nunca** faz `load("res://game/content/base/…")` direto, nem tem listas fixas de personagens ou planetas. Tudo passa pelo registro.

## 4. Pontos de extensão
| Expansão quer… | Como, sem tocar no código-base |
|---|---|
| Novo planeta | `PlanetDef` + cena em `scenes/planets/<id>/`; a rota no mapa estelar é dado |
| Novo capítulo | `ChapterDef` com condições de desbloqueio em dados (ex.: `requires_flag: "base:ch05_complete"`) |
| Novo personagem | `CharacterDef` + modelo `.glb` + habilidades |
| Novos símbolos/frequências do NEXUS | `NexusSymbolDef` e `NexusFrequencyDef` no pacote |
| Nova mecânica de habilidade | Habilidades montadas a partir de **efeitos reutilizáveis** (`Effect`: dano, cura, empurrar, escudo, status). Efeito realmente novo = código novo, revisado como mudança de arquitetura |

## 5. Regras de compatibilidade
- IDs publicados **nunca** são renomeados nem reutilizados. Para "remover", marca-se `deprecated` e cria-se ID novo.
- Uma expansão pode adicionar a definições do base (ex.: novo diálogo para um personagem do base), mas não sobrescrevê-las sem regra explícita de prioridade (`load_order`).
- Saves registram as versões dos pacotes usados (ver `06-salvamento.md`).

## 6. Validação automática
Script headless `tools/validate_content.gd`, rodado nos testes:
- IDs duplicados ou sem namespace
- Referências quebradas (capítulo aponta para planeta inexistente)
- Assets ausentes (modelo, ícone, chave de tradução)
- Dependências entre pacotes

## 7. O que isto **não** inclui agora
- Mods da comunidade (o desenho permite no futuro, mas exige revisão de segurança).
- Download de conteúdo de servidor próprio. Expansões chegam pela Steam.
