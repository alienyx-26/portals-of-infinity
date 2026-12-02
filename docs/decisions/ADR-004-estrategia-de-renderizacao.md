# ADR-004 — Estratégia de renderização

- Data: 02/12/2026
- Estado: **Aceito** (Franco, 02/12/2026) — o renderer do iMac será decidido por teste, não presumido

## Contexto
No Mac, o driver Metal nativo do Godot é exclusivo de Apple Silicon. No iMac Intel com Radeon Pro 560X, Forward+ e Mobile rodam via MoltenVK; o Forward+ não é garantido em Macs Intel desde a 4.5; o Compatibility usa OpenGL.

## Decisão
1. Executar o **teste de renderer** (Compatibility, Mobile, Forward+) na primeira etapa técnica da Fase 1, com critérios objetivos (`docs/10-renderizacao-e-qualidade.md`).
2. Registrar aqui o vencedor como renderer do perfil **Médio** (mínimo oficial do jogo).
3. Qualidade definida por **perfis em dados** (Baixo, Médio, Alto, Ultra), com renderer escolhido na inicialização.
4. Assets e iluminação preparados para o perfil Alto (Forward+) desde já, sem depender dele para jogabilidade.

## Resultado do teste (02/12/2026, iMac Radeon Pro 560X, Godot 4.7.2, 1080p)

| Renderer | Abriu | Artefatos | FPS médio | 1% low | VRAM | Veredito |
|---|---|---|---|---|---|---|
| Compatibility | ✅ | nenhum (imagem lavada) | 111,1 | 96,0 | 52 MB | Passa — perfil **Baixo** |
| Mobile | ✅ | nenhum | **123,3** | **110,5** | 149 MB | Passa — **perfil Médio (iMac)** |
| Forward+ | ✅ | nenhum | 75,6 | 65,5 | 217 MB | Passa — perfil **Alto** |

Detalhes e observações: `docs/perf/renderer-probe-imac.md`.

**Decisão aceita (Franco, 02/12/2026):** Médio = Mobile (padrão do projeto e mínimo oficial); Alto = Forward+; Baixo = Compatibility.
Abertura: cache frio Mobile 10 s / Forward+ 32 s; **cache quente Mobile 1,0 s / Forward+ 0,85 s** — custo só na primeira execução (pré-compilação de shaders prevista para a Fase 8).
