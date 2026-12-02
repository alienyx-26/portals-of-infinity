## Um símbolo dos rolos do NEXUS. Ver docs/12, seção 3.
class_name NexusSymbolDef
extends ContentDef

@export var category: NexusTypes.Category = NexusTypes.Category.WARRIOR
@export var tier: NexusTypes.Tier = NexusTypes.Tier.COMMON
## Forma geométrica usada pelo desenho provisório (GlyphDrawer).
@export var glyph: String = "circle"
const GLYPHS: PackedStringArray = ["circle", "triangle", "diamond", "square", "hexagon", "star", "cross", "ring", "chevron", "eye", "crown", "spiral", "bolt", "shard", "fang", "arc"]
@export var name_key: String = ""
@export var lore_key: String = ""
## Pilar do mistério: símbolos não decifrados aparecem como glifo apagado ("?").
@export var deciphered_by_default: bool = true


func kind() -> String:
	return "nexus_symbol"


func validate(_catalog: ContentCatalog) -> PackedStringArray:
	var e: PackedStringArray = PackedStringArray()
	if name_key == "" or lore_key == "":
		e.append("falta name_key ou lore_key")
	if not GLYPHS.has(glyph):
		e.append("glifo desconhecido: '%s'" % glyph)
	return e
