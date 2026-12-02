## Base de toda definição de conteúdo (personagem, planeta, item, símbolo do NEXUS…).
## O ID local (ex.: "char.aria") é único dentro do pacote; o ID completo leva o
## namespace do pacote (ex.: "base:char.aria") e é o que o jogo e os saves usam.
class_name ContentDef
extends Resource

## ID local: minúsculas, números, ponto, hífen e sublinhado. Ex.: "planet.velarion".
@export var id: String = ""

## Preenchido pelo ContentCatalog ao registrar. Não editar à mão.
var pack_id: String = ""


func full_id() -> String:
	return "%s:%s" % [pack_id, id]


## Tipo do conteúdo, usado em consultas ("character", "planet"…). Subclasses sobrescrevem.
func kind() -> String:
	return "generic"


## IDs completos de outras definições que esta referencia (para validação).
func get_references() -> PackedStringArray:
	return PackedStringArray()


## Validações próprias do tipo (chamadas pelo ContentCatalog.validate()).
func validate(_catalog: ContentCatalog) -> PackedStringArray:
	return PackedStringArray()
