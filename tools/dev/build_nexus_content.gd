## Gera os arquivos .tres do conteúdo do protótipo do NEXUS (Fase 2).
## Os .tres gerados são a fonte de verdade; este script só existe para recriar o
## conteúdo inicial de forma reproduzível. Uso:
##   godot --headless --path . -s res://tools/dev/build_nexus_content.gd
extends SceneTree

const ROOT: String = "res://game/content/base/nexus"
const C := NexusTypes.Category
const T := NexusTypes.Tier

# id, categoria, nível, glifo, decifrado no início?, peso na faixa
const SYMBOLS: Array = [
	["vanguard", C.WARRIOR, T.COMMON, "chevron", true, 12],
	["sentinel", C.WARRIOR, T.UNCOMMON, "square", true, 7],
	["drakel", C.CREATURE, T.COMMON, "fang", true, 11],
	["myrr", C.CREATURE, T.UNCOMMON, "spiral", true, 7],
	["lance", C.WEAPON, T.COMMON, "triangle", true, 11],
	["blade", C.WEAPON, T.UNCOMMON, "diamond", true, 7],
	["compass", C.ARTIFACT, T.UNCOMMON, "star", true, 6],
	["mask", C.ARTIFACT, T.RARE, "hexagon", false, 5],
	["shard", C.CRYSTAL, T.COMMON, "shard", true, 11],
	["core", C.CRYSTAL, T.RARE, "ring", false, 8],
	["spark", C.ENERGY, T.COMMON, "bolt", true, 11],
	["flux", C.ENERGY, T.UNCOMMON, "arc", true, 8],
	["gate", C.PORTAL, T.RARE, "circle", false, 8],
	["rift", C.PORTAL, T.RARE, "cross", false, 8],
	["eye", C.POWER, T.LEGENDARY, "eye", false, 5],
	["crown", C.POWER, T.LEGENDARY, "crown", false, 3],
]

static func _s(n: String) -> String:
	return "base:nexus.sym." + n

# id, padrão, prioridade, nível, recompensas, tem pista?
var COMBOS: Array = [
	["awakening", ["sym:" + _s("eye"), "any", "sym:" + _s("eye")], 100, T.LEGENDARY,
		[{"type": "coordinates", "target": "base:planet.hidden_01", "amount": 1},
		 {"type": "event", "target": "base:nexus_awakening", "amount": 1},
		 {"type": "decipher", "target": _s("crown"), "amount": 1}], true],
	["open_gate", ["cat:portal", "cat:portal", "any"], 80, T.RARE,
		[{"type": "coordinates", "target": "base:planet.velarion", "amount": 1},
		 {"type": "decipher", "target": _s("gate"), "amount": 1},
		 {"type": "decipher", "target": _s("rift"), "amount": 1}], false],
	["crystal_heart", ["sym:" + _s("core"), "sym:" + _s("core"), "any"], 75, T.RARE,
		[{"type": "crystal", "target": "", "amount": 3},
		 {"type": "decipher", "target": _s("core"), "amount": 1}], false],
	["war_council", ["cat:warrior", "cat:weapon", "cat:power"], 70, T.RARE,
		[{"type": "tactical_resonance", "target": "first_strike", "amount": 1},
		 {"type": "bond", "target": "crew_cohesion", "amount": 1}], false],
	["armed_vanguard", ["cat:warrior", "cat:weapon", "any"], 50, T.UNCOMMON,
		[{"type": "resource", "target": "alloy", "amount": 3}], false],
	["wild_bond", ["cat:creature", "cat:creature", "any"], 45, T.UNCOMMON,
		[{"type": "bond", "target": "beast_affinity", "amount": 1}], false],
	["energy_surge", ["cat:energy", "cat:energy", "cat:energy"], 42, T.UNCOMMON,
		[{"type": "crystal", "target": "", "amount": 1}], false],
	["relic_trace", ["cat:artifact", "any", "cat:artifact"], 40, T.UNCOMMON,
		[{"type": "item", "target": "relic_fragment", "amount": 1},
		 {"type": "decipher", "target": _s("mask"), "amount": 1}], false],
	["triad", ["$a", "$a", "$a"], 35, T.UNCOMMON,
		[{"type": "resource", "target": "alloy", "amount": 2},
		 {"type": "crystal", "target": "", "amount": 1}], false],
	["echo_left", ["$a", "$a", "any"], 20, T.COMMON,
		[{"type": "resource", "target": "scrap", "amount": 2}], false],
	["echo_right", ["any", "$a", "$a"], 19, T.COMMON,
		[{"type": "resource", "target": "scrap", "amount": 2}], false],
	["mirror", ["$a", "any", "$a"], 15, T.COMMON,
		[{"type": "resource", "target": "scrap", "amount": 1},
		 {"type": "resource", "target": "biosample", "amount": 1}], false],
]


func _init() -> void:
	for sub: String in ["symbols", "combos", "frequencies"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ROOT.path_join(sub)))
	var reel: Dictionary = {}
	for row: Array in SYMBOLS:
		var s := NexusSymbolDef.new()
		s.id = "nexus.sym." + row[0]
		s.category = row[1]
		s.tier = row[2]
		s.glyph = row[3]
		s.deciphered_by_default = row[4]
		s.name_key = "NEXUS_SYM_%s" % str(row[0]).to_upper()
		s.lore_key = "NEXUS_SYM_%s_LORE" % str(row[0]).to_upper()
		_save(s, ROOT.path_join("symbols/%s.tres" % row[0]))
		reel[_s(row[0])] = row[5]
	var combo_ids: PackedStringArray = PackedStringArray()
	for row: Array in COMBOS:
		var c := NexusComboDef.new()
		c.id = "nexus.combo." + row[0]
		c.pattern = PackedStringArray(row[1])
		c.priority = row[2]
		c.tier = row[3]
		var rewards: Array[Dictionary] = []
		for r: Dictionary in row[4]:
			rewards.append(r)
		c.rewards = rewards
		c.name_key = "NEXUS_COMBO_%s" % str(row[0]).to_upper()
		c.lore_key = "NEXUS_COMBO_%s_LORE" % str(row[0]).to_upper()
		if row[5]:
			c.hint_key = "NEXUS_COMBO_%s_HINT" % str(row[0]).to_upper()
		_save(c, ROOT.path_join("combos/%s.tres" % row[0]))
		combo_ids.append("base:" + c.id)
	var f := NexusFrequencyDef.new()
	f.id = "nexus.freq.primordial"
	f.name_key = "NEXUS_FREQ_PRIMORDIAL"
	f.lore_key = "NEXUS_FREQ_PRIMORDIAL_LORE"
	f.energy_cost = 1
	var reels: Array[Dictionary] = [reel.duplicate(), reel.duplicate(), reel.duplicate()]
	f.reels = reels
	f.combos = combo_ids
	var milestones: Array[Dictionary] = [
		{"required": 6, "rewards": [{"type": "decipher", "target": _s("eye"), "amount": 1}]},
		{"required": 8, "rewards": [{"type": "legendary_charge", "target": "", "amount": 1}]},
		{"required": 11, "rewards": [{"type": "legendary_charge", "target": "", "amount": 1},
			{"type": "crystal", "target": "", "amount": 5}]},
	]
	f.codex_milestones = milestones
	_save(f, ROOT.path_join("frequencies/primordial.tres"))

	var rules := NexusRules.new()
	_save(rules, "res://game/config/nexus_rules.tres")
	print("[build_nexus_content] OK: %d símbolos, %d combinações, 1 frequência" % [SYMBOLS.size(), COMBOS.size()])
	quit(0)


func _save(res: Resource, path: String) -> void:
	var err: Error = ResourceSaver.save(res, path)
	if err != OK:
		push_error("falha ao salvar %s: %s" % [path, error_string(err)])
