# CLAUDE.md — ALIENYX: BEYOND THE GATE

Guia de trabalho para o Claude Code neste repositório. Leia este arquivo inteiro antes de qualquer tarefa.

> Nome oficial do jogo: **ALIENYX: BEYOND THE GATE** (desde 02/12/2026; nome anterior: PORTAIS DO INFINITO). O título não é traduzido: é o mesmo em todos os idiomas. O repositório continua `portals-of-infinity` (nome interno). Ver `ADR-006`.

## Projeto em uma frase
Jogo independente de aventura cinematográfica (ficção científica + fantasia): uma expedição humana atravessa uma rede ancestral de portais, monta uma equipe colecionável, usa o NEXUS (máquina alienígena de rolos e símbolos), explora planetas e enfrenta combates estratégicos.

- Dono do produto: Franco Bilar (Feelink Studio / Bilar Services LLC)
- Idioma de trabalho: português do Brasil. Código, nomes de arquivos e identificadores em inglês.
- Status atual: `docs/STATUS.md` (fonte única da verdade sobre o que existe).
- Repositório: `github.com/alienyx-26/portals-of-infinity` (privado), pasta local `~/portals-of-infinity`. Identidade Git **local deste repositório**: e-mail `bubblytunesstories@gmail.com` (não alterar a configuração global, usada por outros projetos). Jogo multilíngue (pt-BR e en no início).
- Plataforma: PC/Mac via Steam. Modelo: premium + expansões. Estilo: estilizado cinematográfico. Câmera: terceira pessoa. Combate: **formato ainda não aprovado**.

## Stack aprovada (ver `docs/decisions/`)
- Engine: **Godot 4.7.2-stable** (`ADR-001`), edição padrão, sem .NET
- Blender: **4.5.17 LTS** (instalado via Homebrew em /Applications). Linha 4.5 é a última com suporte a Mac Intel; não atualizar para 5.x no iMac.
- Linguagem: GDScript com tipagem estática (`var hp: int`, `func f() -> void`)
- Renderer: definido por medição no iMac (`ADR-004`); qualidade por perfis Baixo/Médio/Alto/Ultra
- Testes: GUT 9.7.1 (versão para Godot 4.7.x), executados em modo headless + teste de fumaça (`tests/smoke`)
- Modelos 3D: glTF 2.0 binário (`.glb`) exportado do Blender
- Versionamento: git + Git LFS, repositório privado no GitHub

## Regras inegociáveis
1. **Trabalhe por etapas.** Uma etapa de cada vez, conforme `docs/05-roadmap.md`. Nunca tente construir o jogo inteiro.
2. **Autonomia com registro.** Desde 02/12/2026 o Franco deu autonomia completa para decisões técnicas e de design. Toda decisão relevante vira ADR em `docs/decisions/` e entra no STATUS. **Continuam exigindo o Franco:** gastos (assinaturas, ferramentas pagas, Steam), questões legais/marca/licenças, publicação pública, e a avaliação final de diversão nos protótipos.
3. **Honestidade de status.** Nunca declare algo pronto sem ter rodado. Use: `documentado`, `implementado`, `testado`, `pendente`. Atualize `docs/STATUS.md` ao final de cada tarefa.
4. **Nada pago sem alternativa gratuita.** Antes de propor ferramenta, plugin ou serviço pago, apresente a opção gratuita e a diferença real.
5. **Propriedade intelectual 100% original.** Nada que lembre obras existentes. Todo asset passa pelo procedimento de `docs/08-validacao-de-modelos-3d.md` e é registrado em `assets/PROVENANCE.md`. Modelos do plano gratuito do Tripo são apenas `placeholder` e nunca vão para build pública.
6. **NEXUS sem jogo de azar.** Ver `docs/04-nexus-design.md`. Proibido: vender giros, vender energia ou qualquer moeda que alimente o NEXUS, moeda premium, caixa de recompensa paga. Progressão sempre garantida.
7. **Desempenho é requisito.** Toda fase termina com medição no iMac (FPS médio, 1% low, RAM, carregamento) em `docs/perf/`.
8. **Nunca perder dados.** Saves com escrita atômica e backups (`docs/06-salvamento.md`). No Git: nunca `push --force`, `reset --hard` ou apagar histórico sem pedir.

## Arquitetura (resumo)
- **Domínio separado da apresentação.** Regras (NEXUS, combate, progressão, inventário, economia) em `game/core/` como classes GDScript puras (`RefCounted`), sem depender de cenas. Testáveis sem abrir a engine.
- **Conteúdo em pacotes.** Definições (`.tres`) em `game/content/<pacote>/` (`base`, futuras expansões). Todo acesso via `ContentRegistry` com IDs de namespace (`base:char.aria`). Proibido carregar conteúdo por caminho fixo ou manter listas fixas no código. Ver `docs/07-expansoes-e-conteudo.md`.
- **Autoloads mínimos:** `EventBus`, `GameState`, `SaveService`, `ContentRegistry`, `SceneRouter`, `Settings`. Nada de regra de jogo em autoload.
- **Salvamento:** cada módulo com estado implementa `SaveSection` (`serialize`/`deserialize` com versão). O save guarda estado, não definições. IDs publicados são permanentes.
- **Comunicação:** sinais de baixo para cima, chamadas diretas de cima para baixo. Usar `@export` e `%UniqueName`, não caminhos longos de `get_node()`.
- **Aleatoriedade sempre semeada** (`RandomNumberGenerator` com seed injetável).
- **Qualidade visual em perfis** (`QualityProfile`). Nada essencial à jogabilidade pode depender de efeito exclusivo do perfil Alto.
- **Textos do jogador** sempre por chave de tradução (`tr("NEXUS_SPIN")`), arquivos em `game/localization/`. Jogo multilíngue: nunca assumir um idioma fixo; deixar folga de ~30% no tamanho dos textos da UI.

## Convenções de código
- Arquivos e pastas: `snake_case`. Classes: `PascalCase` com `class_name`. Constantes: `UPPER_SNAKE_CASE`.
- Uma classe por arquivo. Funções curtas; arquivos acima de ~300 linhas devem ser divididos.
- Sinais no passado: `spin_finished`, `member_recruited`.
- Comentários explicam o porquê, não o quê.
- Todo sistema em `game/core/` tem teste em `tests/unit/`. Toda migração de save tem fixture em `tests/fixtures/saves/`.

## Comandos úteis (entregar ao Franco um por vez — o zsh junta colagens de várias linhas)
- Abrir o editor: `godot --editor --path .`
- **Rodar tudo (conteúdo + testes + fumaça):** `bash tools/run_tests.sh` — deve terminar com `RESULTADO: TUDO OK`
- Só os testes unitários: `godot --headless --path . -s res://addons/gut/gut_cmdln.gd -gconfig=res://.gutconfig.json`
- Só validar conteúdo: `godot --headless --path . -s res://tools/validate_content.gd`
- Simular o NEXUS (100 mil giros, relatório em docs/perf): `godot --headless --path . -s res://tools/simulate_nexus.gd -- --spins=100000 --campaigns=300 --out=docs/perf/nexus-sim-primordial.md`
- Recriar o conteúdo inicial do NEXUS: `godot --headless --path . -s res://tools/dev/build_nexus_content.gd` (sobrescreve os .tres de `game/content/base/nexus`)
- Importar assets sem abrir o editor: `godot --headless --import`
- Testar um renderer: `godot --path . --rendering-method mobile` (ou `gl_compatibility`, `forward_plus`)

## Ambiente do Franco
- iMac 2019: Core i5 6 núcleos, **8 GB de RAM**, Radeon Pro 560X 4 GB, macOS 15.7.9, tela 4K. Disco com espaço crítico.
- Evitar Godot e Blender abertos ao mesmo tempo. Avisar o tamanho de qualquer download antes.
- Terminal zsh: comandos **um de cada vez**, nunca em bloco.
- Prefere orientação passo a passo e arquivos completos em vez de trechos parciais.
- Mac novo planejado: tudo deve funcionar nos dois.

## Definição de "etapa concluída"
- [ ] Objetivo atingido e demonstrável
- [ ] `bash tools/run_tests.sh` termina com `RESULTADO: TUDO OK`
- [ ] Medição de desempenho registrada (quando aplicável)
- [ ] `docs/STATUS.md` atualizado
- [ ] Decisões novas registradas como ADR
- [ ] Commit + push (e tag ao fim da etapa)

## O que NÃO fazer
- Não criar sistemas "para o futuro" além do previsto na fase atual.
- Não adicionar plugins sem aprovação.
- Não commitar `.godot/`, builds, `.blend` de trabalho ou segredos.
- Não inventar lore final: a narrativa é construída em conjunto em `docs/narrativa/`.
- Não implementar combate antes do protótipo de combate (Fase 4.5) ser jogado pelo Franco.
- Não alterar números do NEXUS sem rodar a simulação e atualizar o ADR-007.

## Mapa da documentação
00 visão · 01 avaliação técnica · 02 arquitetura · 03 pipeline de assets · 04 NEXUS (ética e pilares) · 05 roadmap · 06 salvamento · 07 expansões · 08 validação de modelos · 09 backup · 10 renderização e qualidade · 11 proposta de combate · 12 NEXUS (arquitetura) · 13 identidade visual (paleta, fontes, regras) · `decisions/` ADRs · `STATUS.md`
