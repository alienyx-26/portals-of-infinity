## Manifesto de um pacote de conteúdo (jogo-base ou expansão). Ver docs/07.
class_name PackManifest
extends Resource

@export var id: String = ""
@export var version: String = "0.1.0"
@export var display_name_key: String = ""
## Dependências: { "base": "1.0.0" } = exige pacote "base" com versão >= 1.0.0.
@export var requires: Dictionary = {}
## Ordem de carga: menor carrega primeiro. O jogo-base é 0.
@export var load_order: int = 0
## ID do DLC na Steam (0 = jogo-base / sem DLC).
@export var steam_dlc_id: int = 0
