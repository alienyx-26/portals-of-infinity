# Teste de renderer — iMac (etapa 1.2)

- Data: 02/12/2026
- Máquina: iMac19,2 · Core i5 6 núcleos 3 GHz · 8 GB RAM · AMD Radeon Pro 560X 4 GB · macOS 15.7.9
- Godot: 4.7.2-stable (official)
- Cena: `tests/benchmark/renderer_probe.tscn` (terreno, 20 props com 4 emissivos, personagem simples animado, 1 luz direcional + 2 omni com sombra, névoa, glow, 3.000 partículas, HUD). Câmera orbitando. VSync desligado.
- Resolução efetiva: 1920×1012 (janela 1080p menos barra de título), HiDPI desligado
- Duração: 180 s por renderer, 5 s de aquecimento descartados
- Script: `tools/run_renderer_probe.sh` · Dados brutos: `docs/perf/renderer-probe/`

## Resultados

| Renderer | Driver | Completou | FPS médio | 1% low | Pior frame | Picos > 100 ms | VRAM | Draw calls | 1ª imagem (cache frio) | Falhas visuais |
|---|---|---|---|---|---|---|---|---|---|---|
| Compatibility | OpenGL 4.1 | ✅ | 111,1 | 96,0 | 148 ms | 3* | 52 MB | 170 | 1,2 s | nenhuma (imagem mais lavada/estourada) |
| **Mobile** | Vulkan 1.2 via MoltenVK | ✅ | **123,3** | **110,5** | 146 ms | 3* | 149 MB | 53 | 10,3 s | nenhuma |
| Forward+ | Vulkan 1.2 via MoltenVK | ✅ | 75,6 | 65,5 | 142 ms | 3* | 217 MB | 149 | 31,6 s | nenhuma (SSAO ativo) |

\* Os 3 picos de cada teste coincidem com os 3 prints automáticos (aos 10, 90 e 170 s): capturar a tela força a GPU a esperar. **Não são travamentos do renderer.**

## Avaliação pelos critérios do ADR-004
| Critério | Compatibility | Mobile | Forward+ |
|---|---|---|---|
| Zero travamentos e zero artefatos | ✅ | ✅ | ✅ |
| ≥ 30 FPS médios e ≥ 24 no 1% low | ✅ | ✅ | ✅ |
| Editor utilizável | a verificar na etapa 1.3 | a verificar na etapa 1.3 | a verificar na etapa 1.3 |

## Observações
1. **Folga de desempenho:** esta cena é leve comparada a um planeta real (personagens com esqueleto, texturas 2K, mais geometria). O Mobile tem ~4× a meta de FPS; o Forward+ ~2,5×. A folga do Mobile é a que sobra para o jogo real.
2. **Forward+ funciona neste iMac**, apesar de o Godot não garantir isso em Macs Intel. Bom sinal: dá para testar o perfil Alto aqui mesmo, sem esperar o Mac novo.
3. **Tempo até a primeira imagem** (compilação de shaders) foi alto na primeira execução: Mobile 10,3 s, Forward+ 31,6 s. O MoltenVK registrou `Error writing pipeline cache data`. **Reteste com cache quente (20 s, mesma data):** Mobile **1,0 s** (115,8 FPS, 1% low 102,9) e Forward+ **0,85 s** (73,3 FPS, 1% low 72,0), sem o erro do MoltenVK. Conclusão: o cache de shaders do Godot persiste; o custo é só na primeira abertura. **Ação futura (Fase 8):** tela de carregamento com pré-compilação de shaders na primeira execução do jogo, para o jogador não ver uma janela parada por 10–30 s. Dados: `docs/perf/renderer-probe/cache-quente/`.
4. **Qualidade visual:** Mobile e Forward+ ficaram muito parecidos; o Forward+ acrescenta SSAO (sombreamento de contato). O Compatibility saiu com cores lavadas e glow estourado — utilizável só como perfil Baixo.

## Decisão proposta
- **Perfil Médio (mínimo oficial, iMac): Mobile.**
- **Perfil Alto: Forward+** — validado também neste iMac.
- **Perfil Baixo / fallback: Compatibility.**
