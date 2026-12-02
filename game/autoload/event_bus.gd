## Sinais globais do jogo. Somente declarações: nenhuma lógica aqui.
## Regra: sinais de baixo para cima; quem emite não sabe quem escuta.
extends Node

# Cenas
signal scene_change_started(target_path: String)
signal scene_changed(target_path: String)

# Configurações
signal locale_changed(locale: String)
signal quality_changed(profile_id: String)
signal renderer_restart_required(renderer: String)

# Conteúdo
signal content_ready(pack_count: int, def_count: int)
signal content_errors(errors: PackedStringArray)

# Salvamento
signal save_completed(slot: int)
signal save_failed(slot: int, reason: String)
signal load_completed(slot: int, source: String)
signal load_failed(slot: int, reason: String)
signal profile_saved
