## Coletável do mapa (amostra biológica, fragmento de energia, relíquia, página de diário).
## Cada um tem um ID fixo e só pode ser pego uma vez por campanha (CampState.collected).
class_name CampPickup
extends Area3D

signal picked(pickup: CampPickup)

## "biosample" | "energy" | "relic_fragment" | "diary"
@export var kind: String = "biosample"
@export var pickup_id: String = ""
@export var amount: int = 1
## Para diários: chave da página (DIARY_1897_1 ...)
@export var diary_key: String = ""

var _mesh: MeshInstance3D
var _t: float = 0.0


func _ready() -> void:
	var shape := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 1.0
	shape.shape = sp
	shape.position.y = 0.6
	add_child(shape)
	_mesh = MeshInstance3D.new()
	var m := StandardMaterial3D.new()
	m.emission_enabled = true
	m.emission_energy_multiplier = 1.8
	match kind:
		"biosample":
			var s := SphereMesh.new()
			s.radius = 0.25
			s.height = 0.5
			_mesh.mesh = s
			m.albedo_color = Color("#93C4A4")
		"energy":
			var p := PrismMesh.new()
			p.size = Vector3(0.35, 0.6, 0.35)
			_mesh.mesh = p
			m.albedo_color = AlienyxTheme.ANCIENT_LIGHT
		"relic_fragment":
			var b := BoxMesh.new()
			b.size = Vector3(0.35, 0.2, 0.35)
			_mesh.mesh = b
			m.albedo_color = AlienyxTheme.OLD_GOLD
		"diary":
			var q := BoxMesh.new()
			q.size = Vector3(0.4, 0.05, 0.55)
			_mesh.mesh = q
			m.albedo_color = Color("#E8DCC0")
			m.emission_energy_multiplier = 0.6
	m.emission = m.albedo_color
	_mesh.material_override = m
	_mesh.position.y = 0.6
	add_child(_mesh)
	var light := OmniLight3D.new()
	light.light_color = m.albedo_color
	light.light_energy = 0.8
	light.omni_range = 3.0
	light.position.y = 0.8
	add_child(light)
	body_entered.connect(func(b: Node3D) -> void:
		if b is PlayerController:
			picked.emit(self))


func _process(delta: float) -> void:
	_t += delta
	_mesh.position.y = 0.6 + sin(_t * 2.0) * 0.08
	_mesh.rotation.y += delta * 0.8
