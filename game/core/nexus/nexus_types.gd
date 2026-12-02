## Enums e constantes compartilhados do NEXUS.
class_name NexusTypes
extends RefCounted

enum Category { WARRIOR, CREATURE, WEAPON, ARTIFACT, CRYSTAL, ENERGY, PORTAL, POWER }
enum Tier { NONE = -1, COMMON = 0, UNCOMMON = 1, RARE = 2, LEGENDARY = 3 }

const CATEGORY_NAMES: PackedStringArray = ["warrior", "creature", "weapon", "artifact", "crystal", "energy", "portal", "power"]
const TIER_NAMES: PackedStringArray = ["common", "uncommon", "rare", "legendary"]
const REEL_COUNT: int = 3

## Tipos de recompensa permitidos. NÃO existe tipo de compra, e o NEXUS nunca devolve
## energia (a energia só vem de jogar — docs/04, regra 1).
const REWARD_TYPES: PackedStringArray = ["resource", "item", "crystal", "coordinates", "event", "bond", "tactical_resonance", "decipher"]
## Marcos do Códice também podem dar "carga lendária" (próximo giro garantido lendário).
const MILESTONE_REWARD_TYPES: PackedStringArray = ["resource", "item", "crystal", "coordinates", "event", "bond", "tactical_resonance", "decipher", "legendary_charge"]


static func category_from_name(n: String) -> int:
	return CATEGORY_NAMES.find(n)


static func tier_name(t: int) -> String:
	return TIER_NAMES[t] if t >= 0 and t < TIER_NAMES.size() else "none"
