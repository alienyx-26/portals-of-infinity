# ADR-005 — Pacotes de conteúdo para expansões

- Data: 02/12/2026
- Estado: **Aceito** (Franco, 02/12/2026)

## Decisão
- Todo conteúdo pertence a um pacote (`base`, `exp1`…) em `game/content/<pacote>/` com manifesto.
- Autoload `ContentRegistry` resolve IDs com namespace (`base:char.aria`); o código nunca carrega conteúdo por caminho fixo nem mantém listas fixas.
- Expansões são distribuídas como `.pck` carregados em tempo de execução.
- IDs publicados são permanentes.
- Validação automática de conteúdo nos testes.

## Consequências
- (+) Planetas, capítulos e personagens novos sem mudar código-base.
- (+) Saves sobrevivem à instalação/remoção de expansões.
- (−) Pequeno custo inicial na Fase 1 (registro + validador), muito menor que refatorar depois.

Detalhes: `docs/07-expansoes-e-conteudo.md`.
