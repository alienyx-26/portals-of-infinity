## Estado da campanha em memória. Dono dos módulos com estado salvo.
## Os módulos de domínio vivem em game/core; aqui só ficam as instâncias da sessão atual.
extends Node

const NEXUS_RULES_PATH: String = "res://game/config/nexus_rules.tres"
const FIRST_FREQUENCY: String = "base:nexus.freq.primordial"
## Recursos iniciais do protótipo (Fase 2). A energia real virá de missões e exploração.
const START_ENERGY: int = 10
const START_CRYSTALS: int = 2

var campaign: CampaignState = CampaignState.new()
var wallet: Wallet = Wallet.new()
var nexus: NexusState = NexusState.new()
var camp: CampState = CampState.new()
var profile: ProfileData = ProfileData.new()
var nexus_rules: NexusRules
## Cena para onde as telas voltam (ex.: o NEXUS volta para a Vigília se foi aberto de lá).
var return_scene: String = ""

var _playtime_accum: float = 0.0
var counting_playtime: bool = false


func _ready() -> void:
	nexus_rules = load(NEXUS_RULES_PATH) as NexusRules
	SaveService.register_section(campaign)
	SaveService.register_section(wallet)
	SaveService.register_section(nexus)
	SaveService.register_section(camp)
	SaveService.set_profile(profile)
	new_campaign()


func _process(delta: float) -> void:
	if not counting_playtime:
		return
	_playtime_accum += delta
	if _playtime_accum >= 1.0:
		var whole: int = int(_playtime_accum)
		campaign.playtime_seconds += whole
		_playtime_accum -= whole


func new_campaign(seed_value: int = -1) -> void:
	SaveService.reset_sections()
	_playtime_accum = 0.0
	if seed_value < 0:
		seed_value = int(Time.get_unix_time_from_system() * 1000.0) % 2147483647
	nexus.start(seed_value, FIRST_FREQUENCY)
	wallet.energy = START_ENERGY
	wallet.crystals = START_CRYSTALS


## Cria a máquina do NEXUS ligada ao estado atual da campanha.
func nexus_machine() -> NexusMachine:
	return NexusMachine.new(ContentRegistry.catalog, nexus_rules, nexus, wallet, campaign, profile)
