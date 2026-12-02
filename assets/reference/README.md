# Biblioteca visual de referência — ALIENYX: Beyond the Gate

Referência **interna**. Esta pasta tem `.gdignore`: o Godot não importa nada daqui e nada daqui entra no jogo exportado.
Fonte da verdade de cores, fontes e regras: `docs/13-identidade-visual.md`.

## Pastas
| Pasta | Conteúdo |
|---|---|
| `_inbox/` | Imagens recém-geradas, ainda não revisadas. Claude revisa e move. |
| `00-paleta-materiais/` | Prancha da paleta e amostras de materiais |
| `01-tipografia/` | Orbitron + Inter em uso real |
| `02-glifos/` | Escrita dos construtores (Fio 01) |
| `03-formas/` | Silhuetas de portais, ruínas, arquitetura |
| `04-personagens/` | Fichas de estilo da tripulação e criaturas (alvo para o Tripo) |
| `05-clima/` | Imagens de atmosfera: luz, escala, emoção |
| `_descartados/` | Imagens recusadas (guardadas só para registro; não usar) |
| `_tools/` | Scripts que geram as pranchas (Python + Pillow) |

## Regras
1. **Nada de imagens de outros jogos, filmes ou artistas aqui.** Inspirações externas só como link em texto (`inspiracoes.md`), nunca copiadas e nunca usadas para gerar arte.
2. **Toda imagem tem origem registrada** na tabela abaixo: ferramenta, data, prompt ou autor, status.
3. Se uma imagem gerada lembrar um portal em anel ou elementos reconhecíveis de outra franquia, ela é **descartada**.
4. Status possíveis: `referência` (só clima/estilo) · `aprovado` (alvo oficial) · `descartado`.

## Registro de origem
| Arquivo | Ferramenta | Data | Origem | Status |
|---|---|---|---|---|
| 00-paleta-materiais/00-paleta.png | Script `_tools/boards.py` | 2026-12-02 | Claude, a partir do guia v1.0 | aprovado |
| 01-tipografia/01-tipografia.png | Script `_tools/boards.py` | 2026-12-02 | Claude; fontes Orbitron e Inter (SIL OFL) | aprovado |
| 02-glifos/02-glifos.png | Script `_tools/glyphs.py` | 2026-12-02 | Claude, design original | aprovado (Franco, 02/12/2026) |
| 02-glifos/02b-inscricao.png | Script `_tools/glyphs.py` | 2026-12-02 | Claude, design original | aprovado (Franco, 02/12/2026) |
| 00-paleta-materiais/materiais-v1.jpg | Gemini | 2026-12-02 | Franco, prompt 3 | aprovado |
| 04-personagens/explorador-v1.jpg | Gemini | 2026-12-02 | Franco, prompt 4 | aprovado — alvo do 1º personagem no Tripo |
| 04-personagens/criatura-guardia-v1.jpg | Gemini | 2026-12-02 | Franco, prompt 5 | aprovado |
| 03-formas/portal-monolitos-v1.jpg | Gemini | 2026-12-02 | Franco, prompt 2 | aprovado — forma oficial do portal; trocar inscrições pelos glifos próprios |
| 05-clima/ruinas-v1.png | ChatGPT | 2026-12-02 | Franco, prompt 1 | referência só de clima (luz, névoa, escala); portal circular e glifos em círculo NÃO valem |
| _descartados/logo-anel-v1.png | ChatGPT | 2026-12-02 | Franco | descartado — anel com inscrições e peça em V no topo (risco de semelhança) e neon saturado |
