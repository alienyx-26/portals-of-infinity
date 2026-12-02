## Estado do NEXUS na campanha (seção de save "nexus").
## O estado do gerador aleatório é salvo como texto: o JSON perderia precisão num inteiro de 64 bits.
class_name NexusState
extends SaveSection

var resonance: int = 0
var spins: int = 0
var unlocked_frequencies: PackedStringArray = PackedStringArray()
var deciphered: PackedStringArray = PackedStringArray()         # símbolos decifrados (além dos padrão)
var discovered_combos: PackedStringArray = PackedStringArray()  # combinações vistas nesta campanha
var claimed_milestones: PackedStringArray = PackedStringArray() # "<freq_id>#<required>"
var legendary_charges: int = 0
var last_reels: Dictionary = {}       # freq_id -> [sym, sym, sym] do último giro (para a trava)
var rng_seed: String = "0"
var rng_state: String = "0"


func section_key() -> String:
	return "nexus"


func serialize() -> Dictionary:
	var last: Dictionary = {}
	for k: String in last_reels.keys():
		last[k] = Array(last_reels[k])
	return {
		"resonance": resonance, "spins": spins,
		"unlocked_frequencies": Array(unlocked_frequencies),
		"deciphered": Array(deciphered),
		"discovered_combos": Array(discovered_combos),
		"claimed_milestones": Array(claimed_milestones),
		"legendary_charges": legendary_charges,
		"last_reels": last,
		"rng_seed": rng_seed, "rng_state": rng_state,
	}


func deserialize(data: Dictionary) -> void:
	resonance = int(data.get("resonance", 0))
	spins = int(data.get("spins", 0))
	unlocked_frequencies = PackedStringArray(data.get("unlocked_frequencies", []))
	deciphered = PackedStringArray(data.get("deciphered", []))
	discovered_combos = PackedStringArray(data.get("discovered_combos", []))
	claimed_milestones = PackedStringArray(data.get("claimed_milestones", []))
	legendary_charges = int(data.get("legendary_charges", 0))
	last_reels = {}
	var raw: Dictionary = data.get("last_reels", {})
	for k: String in raw.keys():
		last_reels[k] = PackedStringArray(raw[k])
	rng_seed = str(data.get("rng_seed", "0"))
	rng_state = str(data.get("rng_state", "0"))


func reset() -> void:
	resonance = 0
	spins = 0
	unlocked_frequencies = PackedStringArray()
	deciphered = PackedStringArray()
	discovered_combos = PackedStringArray()
	claimed_milestones = PackedStringArray()
	legendary_charges = 0
	last_reels = {}
	rng_seed = "0"
	rng_state = "0"


## Começa uma campanha nova do NEXUS com a seed dada (determinismo).
func start(seed_value: int, first_frequency: String) -> void:
	reset()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	rng_seed = str(seed_value)
	rng_state = str(rng.state)
	unlocked_frequencies.append(first_frequency)


func is_deciphered(sym: NexusSymbolDef) -> bool:
	return sym.deciphered_by_default or deciphered.has(sym.full_id())
