## Resultado de um giro: tudo que a tela precisa para animar e explicar o que aconteceu.
class_name NexusSpinResult
extends RefCounted

var ok: bool = false
var error: String = ""                       # "locked_frequency", "no_energy", "cannot_lock", "unknown_frequency"
var frequency_id: String = ""
var reels: PackedStringArray = PackedStringArray()   # 3 IDs de símbolo
var combo_id: String = ""                    # "" = nenhuma combinação
var tier: int = NexusTypes.Tier.NONE
var rewards: Array[Dictionary] = []
var forced: bool = false                     # resultado garantido (ressonância ou carga lendária)
var forced_reason: String = ""               # "resonance" | "legendary_charge"
var lock_index: int = -1
var lock_refunded: bool = false              # trava devolvida quando incompatível com a garantia
var resonance_before: int = 0
var resonance_after: int = 0
var first_in_campaign: bool = false
var first_in_codex: bool = false             # primeira vez em todo o perfil do jogador
var milestones_reached: Array[Dictionary] = []


static func failure(code: String, freq_id: String) -> NexusSpinResult:
	var r := NexusSpinResult.new()
	r.ok = false
	r.error = code
	r.frequency_id = freq_id
	return r
