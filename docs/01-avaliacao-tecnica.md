# 01 — Avaliação técnica: máquina e engine

Data: 02/12/2026 · Status: **aprovado (02/12/2026)**

## 1. Máquina disponível

Confirmado pelo Franco em 02/12/2026:

| Item | Valor | Impacto |
|---|---|---|
| Modelo | iMac19,2 (21,5" Retina 4K, 2019) | — |
| CPU | Intel Core i5 6 núcleos, 3 GHz | Adequada para Godot; lenta para compilar C++ do UE5 |
| Memória | **8 GB** | Limite sério: UE5 + Blender ficam instáveis; Godot e Blender funcionam, um de cada vez |
| GPU | AMD Radeon Pro 560X, 4 GB VRAM dedicada, Metal 2 | Placa dedicada de entrada (~2017) — melhor que integrada, mas modesta |
| Tela | Retina 4096×2304 | Renderizar o jogo em 1080p com escala; 4K nativo é inviável |
| macOS | Sequoia 15.7.9 | Atende o mínimo do UE 5.6–5.8 |
| Disco livre | ~218 MB → **73 GB após limpeza (02/12/2026)** | Bloqueador resolvido; manter acima de 20 GB livres |

- Plano de comprar um Mac novo (provavelmente Apple Silicon)

**Pré-requisito da Fase 1:** liberar pelo menos **30 GB** (Godot ~150 MB, Blender ~1 GB, Git LFS, assets, cache de importação e folga para swap).

## 2. Unreal Engine 5 no iMac Intel

| Critério | Situação |
|---|---|
| Sistema mínimo | UE 5.6–5.7 exige macOS Sonoma 14; UE 5.8 exige Sonoma 14.5. O iMac roda Sequoia 15.7.9, então **atende**. |
| Memória | 8 GB é muito pouco para o editor do UE5 com um projeto 3D cinematográfico |
| Processador recomendado pela Epic | Apple Silicon M3 |
| Nanite e Virtual Shadow Maps no Mac | Somente Apple Silicon M2+ (beta) — **indisponível no Intel** |
| Lumen (software) | Suportado em Intel/AMD, mas pesado demais para a Radeon Pro 560X |
| Disco | Editor + projeto + cache: dezenas de GB (inviável com o disco atual) |
| Compilação C++ | Lenta em Intel; exige Xcode completo |
| Trabalho com Claude Code | Blueprints e `.uasset` são **binários**: o Claude Code não consegue ler nem editar. Só C++ é editável como texto. |
| Custo | Gratuito; royalty de 5% sobre receita bruta acima de US$ 1 milhão por produto |

**Conclusão:** no iMac Intel, o UE5 roda (se o macOS for compatível), mas sem os recursos que justificam escolhê-lo (Nanite, Lumen em qualidade), com espaço em disco insuficiente e com metade do projeto invisível para o Claude Code.

## 3. Godot 4 no iMac Intel

| Critério | Situação |
|---|---|
| Suporte a Mac | Binários nativos para Intel (x86_64) e Apple Silicon |
| Tamanho | Editor com ~150 MB, sem instalador |
| Renderização no Intel | O renderer Forward+ **não é mais garantido em Macs Intel** desde a 4.5; usar **Mobile** ou **Compatibility**. O renderer Mobile ainda tem iluminação 3D, sombras, PBR, glow e névoa. |
| Recursos cinematográficos | SDFGI/VoxelGI, volumetric fog, AnimationTree, Cinematic camera via AnimationPlayer — suficientes para um visual estilizado de alta qualidade, não para fotorrealismo AAA |
| Trabalho com Claude Code | **Tudo é texto**: `.gd`, `.tscn`, `.tres`. O Claude Code lê, edita e revisa cenas e dados. |
| Custo | Licença MIT, sem royalties |
| Exportação | macOS, Windows, Linux, iOS, Android, Web (GDScript) |

## 4. Comparação direta para este projeto

| Fator | Peso | UE5 | Godot |
|---|---|---|---|
| Roda bem no iMac Intel atual | Alto | Fraco | Bom |
| Cabe no disco | Alto | Fraco | Ótimo |
| Claude Code consegue trabalhar no projeto inteiro | Alto | Fraco | Ótimo |
| Curva de aprendizado para dev solo | Médio | Difícil | Moderada |
| Teto visual | Médio | Excelente | Bom (estilizado) |
| Custos e royalties | Médio | Royalty acima de US$ 1M | Nenhum |
| Mobile no futuro | Baixo | Pesado | Bom |

## 5. Recomendação

**Godot 4 (estável mais recente), GDScript tipado, renderer Mobile no desenvolvimento.**

E o Mac novo? Com Apple Silicon o UE5 passa a ser viável, mas os argumentos mais fortes continuam valendo: projeto inteiro em texto para o Claude Code, tamanho, simplicidade para um estúdio de uma pessoa, zero royalties. Trocar de engine depois custa meses, por isso a decisão deve ser tomada agora pensando nos dois computadores.

### Como alcançar o "visual cinematográfico" no Godot
- **Direção de arte estilizada** (no estilo de animação 3D de cinema, não fotorrealista): esconde as limitações da engine e dos modelos gerados por IA, e envelhece melhor.
- Iluminação planejada por planeta (paleta e atmosfera própria), pós-processamento (glow, tonemap ACES, névoa volumétrica no perfil Alto).
- Câmeras cinematográficas e cutscenes in-engine com AnimationPlayer.
- Perfis de qualidade: **Baixo** (Compatibility), **Médio** (Mobile, padrão no iMac), **Alto** (Forward+ em Apple Silicon/PCs).

## 6. Riscos e mitigação
| Risco | Mitigação |
|---|---|
| Visual abaixo do esperado | Fatia vertical (Fase 6) valida o visual antes da produção em massa |
| Modelos de IA com topologia ruim | Pipeline no Blender com orçamento de polígonos (`docs/03-pipeline-de-assets.md`) |
| Disco cheio | Git LFS, assets brutos fora do repositório, limpeza de `.godot/` |
| Godot mudar API entre versões | Fixar versão no ADR-001; atualizar só entre fases |
