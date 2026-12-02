# 12 — NEXUS: arquitetura da Fase 2 (protótipo)

Status: **aprovado e implementado (02/12/2026)** · Base: `04-nexus-design.md` · Decisões e números finais: `decisions/ADR-007-nexus-prototipo.md`

> Mudanças em relação à proposta, descobertas na implementação: padrões com **variáveis de categoria** (`$a`), escolha do resultado garantido **favorecendo combinações não descobertas**, marcos do Códice em 6/8/11 descobertas e carteira (`Wallet`) separada do estado do NEXUS. Ver ADR-007.

## 1. Objetivo da Fase 2
Um NEXUS **jogável e testado**: escolher frequência → girar → travar rolo → resolver combinação → receber recompensa → encher ressonância → registrar no Códice. Com probabilidades visíveis, simulação de 100 mil giros e salvamento. Sem modelo 3D final nem arte final (isso é Fase 6); com efeitos visuais suficientes para avaliar se é divertido.

## 2. Como um giro funciona
```
[Escolher frequência] → [Pagar 1 Energia] → [Travar 0 ou 1 rolo (custa 1 Cristal)]
        ↓
[Sortear os rolos não travados]  ← pesos da frequência × bônus da equipe (com teto)
        ↓
[Ressonância cheia?] ── sim → resultado GARANTIDO de nível Raro ou maior; zera o medidor
        ↓ não
[Avaliar combinações] → maior prioridade que casar
        ↓
[Recompensas] + [Códice: 1ª descoberta?] + [Ressonância sobe — mais quando o resultado é fraco]
        ↓
[Resultado] → animação, efeitos, painel de recompensa, save automático
```

## 3. Dados (conteúdo em `game/content/base/nexus/`, tudo via ContentRegistry)
| Definição | Campos principais |
|---|---|
| `NexusSymbolDef` | id, categoria (guerreiro, criatura, arma, artefato, cristal, energia, portal, poder), nível (comum, incomum, raro, lendário), glifo, nome e lore (chaves de tradução), **decifrado no início?** (pilar do mistério) |
| `NexusFrequencyDef` | id, nome, 3 faixas de rolo (lista de {símbolo, peso}), custo em energia, onde é encontrada (planeta/evento) |
| `NexusComboDef` | padrão de 3 posições (símbolo exato, categoria ou "qualquer"), prioridade, nível, recompensas, entrada do Códice, **pista** (para lendárias) |
| `NexusReward` | tipo (recurso, item, coordenada de planeta, evento narrativo, vínculo da equipe, ressonância tática, decifrar glifo), alvo (ID), quantidade |

Conteúdo inicial do protótipo: **1 frequência** ("Frequência Primordial"), **16 símbolos** (2 por categoria), **~12 combinações** (4 comuns, 4 incomuns, 3 raras, 1 lendária). Nomes e lore provisórios — a história real é escrita com o Franco depois.

## 4. Regras (domínio puro em `game/core/nexus/`)
| Classe | Faz |
|---|---|
| `NexusMachine` | Executa o giro completo (seção 2). Não conhece telas. |
| `NexusState` (SaveSection `"nexus"`) | Energia, cristais, medidor de ressonância, frequências liberadas, glifos decifrados, contagem de giros, **estado do gerador aleatório** |
| `NexusOdds` | Calcula as probabilidades **exatas** de cada combinação (enumera todas as combinações das faixas) — alimenta o painel "Leituras do NEXUS" |
| `NexusModifier` | Interface para bônus (ex.: cientista aumenta peso de Artefato). Fase 2 usa modificadores de teste; a equipe real conecta na Fase 3 |
| Códice | Fica no `ProfileData` (já existe): descobertas valem para todas as campanhas |

**Determinismo:** o estado do gerador aleatório é salvo; mesma seed + mesmas ações = mesmos resultados. Qualquer resultado relatado por um jogador pode ser reproduzido.

## 5. Garantias (pilar "progressão garantida") — valores iniciais, ajustáveis por dados
| Regra | Valor proposto |
|---|---|
| Custo do giro | 1 Energia |
| Energia por missão (referência p/ simulação) | 3 a 6 |
| Medidor de ressonância | enche em **no máximo 10 giros**; resultado fraco enche mais rápido |
| Garantia | ao encher: resultado **Raro ou melhor** |
| Lendárias | também alcançáveis por **recompensas fixas do Códice** (completar páginas) — nunca só por sorte |
| Bônus da equipe | multiplicador de peso com **teto** (ex.: no máximo ×1,5) para não quebrar a economia |

## 6. Tela do NEXUS (protótipo, `game/scenes/nexus/`)
- 3 rolos verticais com **glifos placeholder originais** (formas geométricas desenhadas por código — sem IA, sem risco de IP)
- Giro com parada escalonada dos rolos e desaceleração; brilho e partículas na vitória; transição de portal na entrada
- Botões de trava por rolo, medidor de ressonância em anel, contadores de energia e cristais, seletor de frequência
- Painéis: resultado/recompensa, **Códice**, **Leituras do NEXUS** (probabilidades)
- Botão de desenvolvedor "+10 energia" só em builds de teste
- Entrada pelo menu provisório (botão "NEXUS")

## 7. Testes e validação
- **Unitários:** pesos, avaliação de combinações e prioridade, trava, custo, garantia da ressonância, teto dos bônus, Códice, save ida-e-volta, determinismo (mesma seed → mesmos giros)
- **Simulação (`tools/simulate_nexus.gd`):** 100 mil giros por frequência, com relatório:
  - frequência observada × probabilidade calculada (diferença dentro da margem estatística)
  - maior sequência sem Raro (**deve ser ≤ 10**)
  - giros médios até a 1ª lendária; nenhum nível inalcançável
  - fluxo de economia (energia gasta × ganha)
- **Fumaça:** abrir a tela, girar, travar, receber recompensa, salvar e carregar
- **Desempenho no iMac:** 60 FPS na tela do NEXUS (perfil Médio)

## 8. Etapas da Fase 2
| Etapa | Entrega |
|---|---|
| 2.1 | Definições de dados + conteúdo do protótipo + validação |
| 2.2 | `NexusMachine`: giro, pesos, trava, ressonância, modificadores + testes |
| 2.3 | `NexusOdds` + simulação de 100 mil giros + relatório em `docs/perf/` |
| 2.4 | `NexusState` no save + Códice no perfil + glifos decifrados |
| 2.5 | Tela do NEXUS com animação e efeitos |
| 2.6 | Integração no menu, medição no iMac, documentação |

## 9. Checagem ética/legal (doc 04)
| Regra | Como a arquitetura cumpre |
|---|---|
| Energia só vem de jogar | Nenhuma loja, nenhuma moeda comprável no código; `NexusReward` não tem tipo "compra" |
| Sem moeda premium | Não existe no modelo de dados |
| Habilidade e escolha | Frequência escolhida, trava de rolo, bônus da equipe |
| Garantias visíveis | Medidor de ressonância na tela + recompensas fixas do Códice |
| Probabilidades consultáveis | `NexusOdds` calcula exato; painel na tela |
| Personagens de história fora da sorte | `NexusReward` de vínculo/encontro nunca destrava personagem principal |
| Sem pressão artificial | Sem cronômetro, sem oferta, sem "último giro" |

## 10. Fora do escopo da Fase 2
Máquina 3D, arte final dos glifos, áudio final, equipe/inventário reais (só interfaces), mais frequências, balanceamento final.

## 11. Decisões
Tomadas em 02/12/2026 com a autonomia concedida pelo Franco: 3 rolos, garantia a cada 10 giros, glifos geométricos, nomes provisórios. Detalhes no ADR-007.
