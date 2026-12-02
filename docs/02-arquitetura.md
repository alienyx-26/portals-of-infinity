# 02 — Arquitetura técnica

Status: **aprovada (02/12/2026)** — detalhes de salvamento, expansões e renderização em 06, 07 e 10

## 1. Princípios
1. **Domínio puro, apresentação separada.** A lógica (NEXUS, combate, progressão, economia) não sabe que existe tela. Isso permite testar sem a engine aberta e trocar a interface sem quebrar regras.
2. **Orientado a dados.** Conteúdo novo = arquivo `.tres` novo, não código novo.
3. **Módulos com fronteiras claras.** Cada módulo expõe uma API pequena e conversa com os outros por sinais do `EventBus`.
4. **Determinismo.** Toda aleatoriedade passa por um `RandomNumberGenerator` com seed injetável.
5. **Crescer só quando necessário.** A arquitetura acompanha as fases; nada de sistemas "para o futuro".

## 2. Camadas

```
┌──────────────────────────────────────────────┐
│  APRESENTAÇÃO  (game/scenes, game/ui)        │  cenas, câmeras, animação, VFX, áudio
├──────────────────────────────────────────────┤
│  CONTROLADORES (game/scenes/**/controller)   │  traduz input → comandos do domínio
├──────────────────────────────────────────────┤
│  DOMÍNIO       (game/core)                   │  regras puras, RefCounted, 100% testável
├──────────────────────────────────────────────┤
│  CONTEÚDO      (game/content/<pacote>)       │  Resources .tres por pacote (base, expansões)
├──────────────────────────────────────────────┤
│  SERVIÇOS      (game/autoload)               │  EventBus, GameState, Save, Content, Router…
└──────────────────────────────────────────────┘
```

## 3. Módulos do domínio (`game/core/`)
| Módulo | Responsabilidade | Fase |
|---|---|---|
| `nexus/` | Rolos, símbolos, combinações, energia, resultados, garantias de progresso | 2 |
| `crew/` | Personagens, atributos, personalidade, habilidades, níveis, vínculos | 3 |
| `inventory/` | Artefatos, cristais, equipamentos, recursos | 3 |
| `exploration/` | Planetas, regiões, pontos de interesse, descobertas | 4 |
| `combat/` | Turnos, ações, efeitos, IA inimiga | 5 |
| `campaign/` | Capítulos, missões, flags de narrativa, desbloqueios | 6 |
| `economy/` | Fontes e sumidouros de recursos, balanceamento | 2+ |

## 4. Serviços (autoloads)
- `EventBus` — apenas declarações de sinais globais (ex.: `nexus_result_resolved`, `member_recruited`).
- `GameState` — estado da campanha em memória; dono único dos dados salvos.
- `SaveService` — salva/carrega JSON versionado em `user://saves/`, com migração entre versões.
- `SceneRouter` — troca de cenas com tela de carregamento e transição de portal.
- `Settings` — qualidade gráfica (perfis), áudio, idioma, acessibilidade.
- `ContentRegistry` — descobre pacotes de conteúdo e resolve IDs (ver `07-expansoes-e-conteudo.md`).

## 5. Modelo de dados (exemplos de Resources)
- `CharacterDef` — id, nome (chave de tradução), raça/origem, atributos base, personalidade, habilidades, raridade narrativa, modelo 3D.
- `NexusSymbolDef` — id, categoria (guerreiro, criatura, arma, artefato, cristal, energia, portal, poder), peso, ícone, efeito.
- `NexusComboDef` — padrão de símbolos → recompensa/evento.
- `PlanetDef` — bioma, paleta de iluminação, regiões, criaturas, civilização.
- `AbilityDef`, `ItemDef`, `EnemyDef`, `ChapterDef`.

## 6. Salvamento
Resumo: JSON versionado por seção, IDs estáveis com namespace, escrita atômica com backups rotativos, perfil separado da campanha, migrações testadas com saves congelados. Documento completo: `06-salvamento.md`.

## 7. Qualidade e testes
- **Unitários (GUT):** todo `game/core/` — regras do NEXUS, cálculos de combate, migração de save.
- **Simulação:** script headless que roda 100 mil giros do NEXUS e valida economia e garantias.
- **Desempenho:** cena de benchmark por fase; metas iniciais no iMac Intel (perfil Médio, 1080p interno — ver `10-renderizacao-e-qualidade.md`): 30+ FPS em exploração, 60 FPS em menus/NEXUS, carregamento de planeta < 10 s.

## 8. Plataformas
- **Primeiro alvo (aprovado):** PC/Mac via Steam.
- **Depois:** consoles (exige parceiro de porting para Godot) e mobile (Godot exporta nativamente).
- **Modelo de negócio (aprovado):** premium (compra única) + expansões com conteúdo fixo. Ver `ADR-002`.

## 9. Localização (jogo multilíngue — decisão do Franco, 02/12/2026)
- O jogo será **multilíngue**. Idiomas iniciais: `pt_BR` e `en`; a arquitetura aceita qualquer idioma novo sem mudar código (basta adicionar uma coluna/arquivo de tradução).
- Candidatos naturais para depois: espanhol, francês, alemão, italiano, japonês, chinês simplificado, coreano (definir com base no público da Steam).
- Todas as strings em `game/localization/` com chaves (`NEXUS_SPIN`); nenhum texto visível escrito no código.
- Fontes com suporte a acentos desde já e com fallback para alfabetos não latinos (CJK) planejado.
- Interface desenhada com folga de ~30% no tamanho dos textos (alemão e francês são mais longos que português e inglês).
- Nomes próprios do universo (planetas, personagens) são definidos uma vez e checados em cada idioma para evitar significados indesejados.
