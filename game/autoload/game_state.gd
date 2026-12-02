## Estado da campanha em memória. Dono dos módulos com estado salvo.
## Os módulos de domínio vivem em game/core; aqui só ficam as instâncias da sessão atual.
extends Node

var campaign: CampaignState = CampaignState.new()
var profile: ProfileData = ProfileData.new()

var _playtime_accum: float = 0.0
var counting_playtime: bool = false


func _ready() -> void:
	SaveService.register_section(campaign)
	SaveService.set_profile(profile)


func _process(delta: float) -> void:
	if not counting_playtime:
		return
	_playtime_accum += delta
	if _playtime_accum >= 1.0:
		var whole: int = int(_playtime_accum)
		campaign.playtime_seconds += whole
		_playtime_accum -= whole


func new_campaign() -> void:
	SaveService.reset_sections()
	_playtime_accum = 0.0
