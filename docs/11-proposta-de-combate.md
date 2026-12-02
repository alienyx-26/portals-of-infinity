# 11 — Proposta de combate tático (para avaliação)

Status: **em avaliação — NÃO aprovado.** Decisão necessária antes da Fase 5.

## 1. Requisitos dados pelo Franco
- Tático, com **movimentação** e **habilidades especiais**.
- Deve combinar com a fantasia de filme de aventura e com uma equipe colecionável com personalidades.

## 2. Três formatos possíveis
| | A — Turnos em grade | B — Turnos com movimento livre | C — Tempo real com pausa tática |
|---|---|---|---|
| Como funciona | Mapa dividido em quadrados; cada personagem move N casas e age | Cada personagem tem um raio de movimento livre (círculo) e age no seu turno | Todos agem ao mesmo tempo; o jogador pausa para dar ordens |
| Leitura tática | Excelente (alcance e cobertura óbvios) | Muito boa | Média (mais caótico) |
| Sensação "cinematográfica" | Boa, com câmera de ação nas habilidades | **Muito boa** (combate no próprio cenário) | Muito boa |
| Custo de desenvolvimento | **Menor** | Médio | Maior (IA em tempo real, sincronização de animação) |
| Desempenho no iMac | Ótimo | Ótimo | Mais exigente |
| Risco | Pode parecer "tabuleiro" | Precisa de boa UI de alcance | Difícil de equilibrar e de ler |

**Recomendação: B — Turnos com movimento livre.** Une a clareza do turno com o combate acontecendo no próprio planeta, sem "tabuleiro" visível. A pode ser o plano de segurança se o protótipo de B mostrar problemas de leitura.

## 3. Proposta detalhada (formato B)
**Entrada no combate:** o combate acontece no mesmo cenário da exploração, sem tela de carregamento. Ao ser detectado (ou ao atacar primeiro, ganhando vantagem de iniciativa), a câmera se afasta e a área de combate é delimitada.

**Equipe:** 3 a 4 membros em campo; o restante fica na nave e pode dar suporte remoto limitado.

**Linha do tempo de iniciativa:** barra visível com a ordem de todos os turnos, aliados e inimigos. Algumas habilidades atrasam ou adiantam turnos.

**Turno de cada personagem — 2 pontos de ação:**
- Mover (raio definido pelo atributo Agilidade) = 1 ponto
- Atacar / usar habilidade = 1 ou 2 pontos
- Defender, recarregar, interagir com o cenário = 1 ponto

**Terreno importa:** cobertura (meia/total), elevação (bônus de alcance), e **elementos do planeta** — cristais que explodem, plantas que prendem, gêiseres que empurram. Cada planeta muda a tática.

**Habilidades especiais:**
- 2 a 3 por personagem, ligadas à personalidade e à história (ex.: uma piloto impulsiva tem habilidades de investida).
- Recarga por turnos, não por sorte.
- **Sincronias:** quando dois membros com vínculo alto estão próximos, desbloqueiam uma habilidade combinada com cena cinematográfica curta. Liga o combate ao sistema de equipe.

**Ligação com o NEXUS (sem sorte no combate):** antes de uma missão, uma combinação do NEXUS pode conceder uma **Ressonância Tática** escolhida pelo jogador (ex.: "primeiro turno garantido", "escudo inicial"). Dentro do combate, o resultado de cada ação é **previsível**: chance de acerto mostrada antes de agir, sem dados ocultos.

**Fim do combate:** vitória, retirada (permitida, com custo) ou derrota (volta ao último ponto seguro, sem perder progresso permanente).

**Inimigos:** arquétipos reutilizáveis (atacante, artilheiro, protetor, invocador, chefe) com comportamento em dados; criaturas de cada planeta reaproveitam arquétipos com visuais e habilidades próprias.

## 4. Arquitetura (resumo)
- `game/core/combat/`: estado do combate, regras, cálculo de ações e IA — **puro e testável**, sem cena.
- Ações e habilidades montadas a partir de `Effect` reutilizáveis (ver `07-expansoes-e-conteudo.md`).
- Cena de combate só apresenta: câmera, indicadores de alcance, animações, VFX.
- IA inimiga por pontuação de ações (*utility AI*) — simples, previsível, fácil de ajustar por dados.

## 5. Como decidir sem arriscar
Antes da Fase 5, um **protótipo de 1 semana**: cinza, sem arte final, 3 aliados × 4 inimigos, 1 mapa. Franco joga e decide entre B e A (ou ajustes). Só então a Fase 5 começa.

## 6. Decisões que precisamos de você
1. Formato preferido para o protótipo: B (recomendado), A ou C?
2. Tamanho da equipe em campo: 3 ou 4?
3. Permitir retirada do combate?
