## Carteira da campanha: energia (só vem de jogar), cristais e recursos.
## Não existe moeda premium (docs/04, regra 2).
class_name Wallet
extends SaveSection

var energy: int = 0
var crystals: int = 0
var resources: Dictionary = {}   # "scrap" -> 3, "item:relic_fragment" -> 1 ...


func section_key() -> String:
	return "wallet"


func serialize() -> Dictionary:
	return {"energy": energy, "crystals": crystals, "resources": resources.duplicate()}


func deserialize(data: Dictionary) -> void:
	energy = int(data.get("energy", 0))
	crystals = int(data.get("crystals", 0))
	resources = {}
	var raw: Dictionary = data.get("resources", {})
	for k: String in raw.keys():
		resources[k] = int(raw[k])


func reset() -> void:
	energy = 0
	crystals = 0
	resources = {}


func add_resource(key: String, amount: int) -> void:
	resources[key] = int(resources.get(key, 0)) + amount


func get_resource(key: String) -> int:
	return int(resources.get(key, 0))
