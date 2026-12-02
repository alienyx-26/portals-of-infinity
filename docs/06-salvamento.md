# 06 — Arquitetura de salvamento

Status: **aprovado (02/12/2026)** · ADR relacionado: `decisions/ADR-003-formato-de-save.md`

Implementação (etapa 1.5): `game/core/save/` + autoload `SaveService`. Detalhe técnico descoberto: o leitor de JSON do Godot transforma inteiros em float, por isso o checksum é calculado sobre o documento normalizado (texto → JSON → texto) e cada `deserialize()` converte tipos com `int()`/`str()`.

## 1. Objetivos
1. Salvar com segurança campanha, personagens, inventário, equipamentos, progresso, NEXUS e conquistas.
2. **Nunca perder o progresso do jogador**: queda de energia, travamento ou disco cheio não podem corromper o save.
3. **Sobreviver a atualizações e expansões**: um save da versão 1.0 abre na versão 2.5 com três expansões instaladas.
4. Tolerar conteúdo ausente: se o jogador desinstalar uma expansão, o save continua abrindo.
5. Ser testável automaticamente.

## 2. Dois arquivos, dois escopos
| Arquivo | Escopo | Conteúdo |
|---|---|---|
| `user://profile.json` | **Perfil do jogador** (vale para todas as campanhas) | Conquistas, códice do NEXUS (combinações já descobertas), estatísticas globais, expansões já vistas |
| `user://saves/slot_<n>/campaign.json` | **Uma campanha** | Capítulo, missões, flags de narrativa, equipe, inventário, equipamentos, estado do NEXUS, planetas visitados |
| `user://settings.cfg` | Configurações | Gráficos, áudio, idioma, controles (formato `ConfigFile` nativo do Godot) |

Conquistas ficam no perfil para que não se percam ao começar uma campanha nova, e depois sincronizam com a Steam por um adaptador.

## 3. Estrutura do arquivo de campanha
```json
{
  "envelope": {
    "format_version": 1,
    "game_version": "0.1.0",
    "content_packs": { "base": "1.0.0" },
    "created_at": "2026-12-02T10:00:00Z",
    "saved_at": "2026-12-02T11:30:00Z",
    "playtime_seconds": 5400,
    "checksum_sha256": "…"
  },
  "summary": { "chapter_id": "base:chapter.01", "location_id": "base:planet.velarion", "crew_leader_id": "base:char.example" },
  "sections": {
    "campaign":   { "section_version": 1, "data": { } },
    "crew":       { "section_version": 1, "data": { } },
    "inventory":  { "section_version": 1, "data": { } },
    "equipment":  { "section_version": 1, "data": { } },
    "nexus":      { "section_version": 1, "data": { } },
    "exploration":{ "section_version": 1, "data": { } }
  }
}
```
- `summary` alimenta a tela de "Carregar jogo" sem ler o arquivo inteiro.
- Cada seção tem **versão própria**: mudar o inventário não obriga a migrar o combate.

## 4. Regras de dados
1. **IDs estáveis em texto, com namespace do pacote**: `base:char.aria`, `exp1:planet.korrath`. Nunca índices de array, nunca caminhos de arquivo `res://`.
2. **O save guarda estado, não definição.** Um personagem salvo guarda `{id, level, xp, equipment_ids, bond_levels}`; atributos base vêm do `CharacterDef`. Assim, rebalancear o jogo não exige migrar saves.
3. **Instâncias únicas** (ex.: uma arma com melhorias) recebem `instance_id` próprio (UUID) além do `def_id`.
4. **Tipos explícitos na leitura.** O JSON do Godot transforma inteiros em `float`; cada `deserialize()` converte com `int()` e valida faixas.
5. **Conteúdo ausente vai para "quarentena"**: itens/personagens de uma expansão desinstalada são preservados no save (não apagados), escondidos do jogo e restaurados se a expansão voltar.

## 5. Contrato dos módulos
Cada módulo do domínio que tem estado implementa:
```gdscript
class_name SaveSection
func section_key() -> String          # ex.: "inventory"
func section_version() -> int
func serialize() -> Dictionary
func deserialize(data: Dictionary, version: int) -> void   # chama migrações se version < atual
```
O `SaveService` só orquestra: não conhece as regras de nenhum módulo.

## 6. Escrita segura (atômica)
1. Serializar tudo em memória e validar.
2. Gravar em `campaign.json.tmp`.
3. Reabrir o `.tmp` e verificar o checksum.
4. Rotacionar backups: `campaign.bak2` ← `bak1` ← arquivo atual.
5. Renomear `.tmp` → `campaign.json` (operação atômica no sistema de arquivos).

Ao carregar: se o principal estiver corrompido (checksum inválido ou JSON quebrado), tentar `bak1`, depois `bak2`, e avisar o jogador. O checksum detecta corrupção; **não** é antitrapaça (jogo single-player).

## 7. Quando salvar
- **Automático**: fim de missão, após usar o NEXUS, ao entrar/sair de um planeta, a cada 10 min em exploração (nunca durante combate ou cutscene).
- **Manual**: na nave, em 5 slots + 1 slot automático.
- **Perfil**: imediatamente ao desbloquear conquista ou descobrir combinação nova.

## 8. Migrações
- Arquivo `game/core/save/migrations/<secao>_v<N>_to_v<N+1>.gd`, uma função pura por passo.
- Migrações encadeadas: v1→v2→v3. Nunca pular.
- **Saves de exemplo de cada versão publicada ficam congelados em `tests/fixtures/saves/`** e são carregados nos testes para sempre.

## 9. Testes obrigatórios
| Teste | O que garante |
|---|---|
| Ida e volta | `deserialize(serialize(x)) == x` para cada seção |
| Migração | Todos os fixtures antigos carregam na versão atual |
| Corrupção | Arquivo truncado ou checksum errado → recupera do backup |
| Conteúdo ausente | Save com ID de expansão inexistente → quarentena, sem erro |
| Disco cheio / falha de escrita | Save anterior permanece intacto |

## 10. Futuro (fora da Fase 1)
- Steam Cloud: basta apontar para a pasta `user://saves/` (sem mudança de formato).
- Conquistas da Steam: adaptador `AchievementsBackend` com implementação local e implementação Steam (plugin gratuito GodotSteam, a avaliar).
