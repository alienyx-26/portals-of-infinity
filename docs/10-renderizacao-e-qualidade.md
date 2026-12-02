# 10 — Versão do Godot, renderer no iMac e escalabilidade visual

Status: **aprovado (02/12/2026)** · ADRs: `ADR-001-engine.md`, `ADR-004-estrategia-de-renderizacao.md`

## 1. Versão do Godot
- Versão escolhida: **Godot 4.7.2-stable** (estável mais recente em 02/12/2026). O Godot 4.8 está em desenvolvimento.
- **Regra de fixação:**
  1. No dia da instalação, conferir em godotengine.org/download o **patch mais recente da série 4.7** e anotar a versão exata (ex.: `4.7.2-stable`) no ADR-001.
  2. Baixar a versão **padrão (GDScript), não a .NET**.
  3. Registrar a versão também em `project.godot` (campo `config/features`) e no README.
  4. Atualizações: patches da mesma série (4.7.x) podem ser aplicados entre etapas, após commit + tag. Troca de série (4.8) só entre fases, só depois do primeiro patch `.1` da nova série, com aprovação.

## 2. O que sabemos sobre o renderer no iMac (sem presumir)
Fatos documentados:
- O Godot tem um driver **Metal nativo apenas para Apple Silicon**. Em Mac Intel, os renderers **Forward+** e **Mobile** funcionam por **MoltenVK** (Vulkan traduzido para Metal), indicado pela própria documentação como alternativa para quando não há Metal nativo, como em macOS x86.
- Desde a 4.5, o Godot **não garante mais o Forward+ em Macs Intel** e recomenda Mobile ou Compatibility.
- O renderer **Compatibility** usa OpenGL e é o mais amplo em compatibilidade, com menos recursos.
- Seu iMac: Radeon Pro 560X (4 GB, Metal 2), macOS 15.7.9, 8 GB de RAM.

O que **não** sabemos: se o Mobile via MoltenVK roda **estável e rápido** nessa placa AMD específica. Isso só se descobre testando.

## 3. Teste de renderer (primeira tarefa técnica da Fase 1)
Cena de benchmark padronizada (`tests/benchmark/renderer_probe.tscn`): terreno, 1 personagem animado, 20 props, 3 luzes com sombra, névoa, glow, partículas, UI sobreposta. Executada em 1080p, 3 minutos cada.

| # | Renderer | Driver no iMac | Comando de teste |
|---|---|---|---|
| A | Compatibility | OpenGL | `--rendering-method gl_compatibility` |
| B | Mobile | Vulkan via MoltenVK | `--rendering-method mobile` |
| C | Forward+ | Vulkan via MoltenVK | `--rendering-method forward_plus` |

Medições por combinação: abre sem erro? artefatos visuais? FPS médio e mínimo (1% low)? memória de vídeo e RAM? tempo de compilação de shaders na primeira execução? travamentos em 3 minutos? Resultados em `docs/perf/renderer-probe-imac.md`.

**Critério de escolha para o iMac** (o melhor que passar em tudo):
1. Zero travamentos e zero artefatos.
2. ≥ 30 FPS médios e ≥ 24 no 1% low na cena de benchmark.
3. Editor utilizável (sem travar ao abrir cenas 3D).

**Se nenhum passar:** reduzir a cena (sombras, névoa, resolução 900p) e repetir; se ainda falhar, o desenvolvimento 3D pesado espera o Mac novo, e o iMac segue com sistemas, UI e NEXUS (que não exigem 3D pesado).

## 4. Escalabilidade visual (para o Mac novo e PCs)
Princípio: **construir para o Médio, preparar para o Alto.**

| Perfil | Renderer | Uso |
|---|---|---|
| Baixo | Compatibility | Máquinas fracas, fallback |
| Médio | Definido pelo teste (provável Mobile) | iMac atual, mínimo oficial do jogo |
| Alto | Forward+ | Apple Silicon e PCs com GPU dedicada moderna |
| Ultra | Forward+ com SDFGI/volumétricos máximos | Máquinas fortes, trailers e capturas |

Como garantir a melhoria futura sem retrabalho:
1. **Perfis como dados** (`QualityProfile` Resource): resolução de renderização, sombras, SSAO/SSIL, SDFGI, névoa volumétrica, LOD, qualidade de textura. Mudar a qualidade = trocar o perfil, não editar cenas.
2. **Renderer escolhido na inicialização** (argumento de linha de comando / configuração por recurso de plataforma), não fixado nas cenas.
3. **Assets com mestres em alta**: texturas originais em 4K guardadas fora do repositório; exportadas em 2K hoje, reexportadas em 4K depois.
4. **Iluminação em camadas**: cada planeta tem uma iluminação-base que funciona em todos os perfis, e camadas extras (GI, volumétricos, AreaLight3D da 4.7) que só ligam no Alto/Ultra.
5. **Shaders com variantes**: cada shader próprio testado em Mobile e Forward+.
6. **Nada essencial à jogabilidade depende de efeito exclusivo do Alto** (ex.: uma pista visual que só aparece com GI).

Quando o Mac novo chegar: rodar o mesmo teste de renderer, ativar o perfil Alto, comparar capturas lado a lado e ajustar — sem migração de projeto.

## 5. Resolução
Tela do iMac é 4K Retina. O jogo renderiza em resolução interna menor (1080p no Médio) com escala para a tela, usando o *scaling* 3D do Godot. A interface é desenhada em 1920×1080 e escala com nitidez.
