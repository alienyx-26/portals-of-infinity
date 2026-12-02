# ADR-003 — Formato e estratégia de salvamento

- Data: 02/12/2026
- Estado: **Aceito** (Franco, 02/12/2026)

## Decisão
- JSON com envelope (versão de formato, versão do jogo, pacotes de conteúdo, checksum) e seções versionadas por módulo.
- Perfil do jogador (conquistas, Códice do NEXUS) separado das campanhas.
- Escrita atômica (`.tmp` → verificação → rename) com 2 backups rotativos.
- IDs estáveis com namespace de pacote; o save guarda estado, não definições.
- Migrações encadeadas com saves congelados como testes.

## Alternativas consideradas
- **Binário do Godot (`var_to_bytes` / `.res`)**: menor e mais rápido, mas ilegível, difícil de depurar e frágil entre versões da engine.
- **SQLite**: robusto, mas exige plugin nativo e é exagerado para um jogo single-player.

## Consequências
- (+) Saves legíveis e depuráveis; o Claude Code consegue inspecionar um save de jogador com problema.
- (+) Compatível com Steam Cloud sem mudanças.
- (−) Arquivos maiores que binário (irrelevante na escala do jogo).
- (−) Exige conversão explícita de tipos ao ler (JSON do Godot lê inteiros como `float`).

Detalhes: `docs/06-salvamento.md`.
