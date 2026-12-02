## Portal dos construtores: três monólitos flutuantes presos por feixes de luz e um véu de
## energia no meio (forma oficial aprovada em 02/12/2026; ver docs/narrativa/fios-em-aberto.md).
## Greybox: as formas e o comportamento são finais; os modelos/texturas finais entram depois.
class_name MonolithPortal
extends Node3D

signal traveler_entered(body: Node3D)

const VEIL_SHADER: Shader = preload("res://game/shaders/portal_veil.gdshader")

@export var gate_width: float = 3.2
@export var gate_height: float = 5.0
@export var awake: bool = true

var _stones: Array[Node3D] = []
var _base_y: Array[float] = []
var _veil_mat: ShaderMaterial
var _t: float = 0.0


func _ready() -> void:
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color("#2A2C3A")
	stone_mat.roughness = 0.9
	var inlay_mat := StandardMaterial3D.new()
	inlay_mat.albedo_color = AlienyxTheme.OLD_GOLD
	inlay_mat.metallic = 0.9
	inlay_mat.roughness = 0.35
	inlay_mat.emission_enabled = true
	inlay_mat.emission = AlienyxTheme.OLD_GOLD
	inlay_mat.emission_energy_multiplier = 0.6

	# Duas pedras laterais inclinadas e uma pedra-lintel em cima (triângulo quebrado)
	var w: float = gate_width
	var h: float = gate_height
	_add_stone(Vector3(-w * 0.75, h * 0.48, 0), Vector3(1.3, h * 0.82, 0.9), Vector3(0, 8, 9), stone_mat, inlay_mat)
	_add_stone(Vector3(w * 0.75, h * 0.5, 0.15), Vector3(1.2, h * 0.78, 0.9), Vector3(0, -6, -8), stone_mat, inlay_mat)
	_add_stone(Vector3(0.1, h * 1.08, -0.1), Vector3(w * 1.05, 1.1, 0.95), Vector3(0, 3, -4), stone_mat, inlay_mat)

	# Véu
	var veil := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(w * 1.05, h * 0.95)
	veil.mesh = quad
	veil.position = Vector3(0, h * 0.5, 0)
	_veil_mat = ShaderMaterial.new()
	_veil_mat.shader = VEIL_SHADER
	veil.material_override = _veil_mat
	veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(veil)

	# Luz do véu
	var light := OmniLight3D.new()
	light.light_color = AlienyxTheme.MYSTIC_VIOLET
	light.light_energy = 2.5
	light.omni_range = 9.0
	light.position = Vector3(0, h * 0.5, 0.8)
	add_child(light)

	# Feixes do chão até as pedras (sustentação de luz)
	for s: Node3D in _stones:
		if absf(s.position.x) > 0.5:   # a pedra de cima flutua sem feixe, para não cortar o véu
			_add_beam(s, inlay_mat)

	# Gatilho de travessia
	var area := Area3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(w * 0.9, h * 0.8, 0.8)
	shape.shape = box
	shape.position = Vector3(0, h * 0.4, 0)
	area.add_child(shape)
	area.body_entered.connect(func(b: Node3D) -> void:
		if awake and b is CharacterBody3D:
			traveler_entered.emit(b))
	add_child(area)
	set_awake(awake)


func _add_stone(pos: Vector3, size: Vector3, rot_deg: Vector3, mat: Material, inlay: Material) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees = rot_deg
	add_child(root)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	root.add_child(mi)
	# Inscrições douradas: faixas finas na face da frente (os glifos de verdade entram como textura)
	var vertical: bool = size.y > size.x
	for i: int in 3:
		var strip := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.06, size.y * 0.7, 0.02) if vertical else Vector3(size.x * 0.7, 0.06, 0.02)
		strip.mesh = sm
		strip.material_override = inlay
		var off: float = (float(i) - 1.0) * (size.x * 0.25 if vertical else size.y * 0.25)
		strip.position = Vector3(off, 0, size.z * 0.5 + 0.01) if vertical else Vector3(0, off, size.z * 0.5 + 0.01)
		root.add_child(strip)
	_stones.append(root)
	_base_y.append(pos.y)


func _add_beam(stone: Node3D, mat: Material) -> void:
	var beam := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.025
	cm.bottom_radius = 0.025
	var a := Vector3(stone.position.x * 1.3, 0.0, 0.6)
	var b := stone.position
	cm.height = a.distance_to(b)
	beam.mesh = cm
	var bm := StandardMaterial3D.new()
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bm.albedo_color = Color(AlienyxTheme.ANCIENT_LIGHT, 0.7)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam.material_override = bm
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(beam)
	beam.position = (a + b) * 0.5
	var up := (b - a).normalized()
	beam.basis = Basis(up.cross(Vector3.FORWARD).normalized(), up, up.cross(Vector3.FORWARD).normalized().cross(up)).orthonormalized()


func set_awake(v: bool) -> void:
	awake = v
	if _veil_mat != null:
		_veil_mat.set_shader_parameter("awaken", 1.0 if v else 0.0)


func _process(delta: float) -> void:
	_t += delta
	for i: int in _stones.size():
		_stones[i].position.y = _base_y[i] + sin(_t * 0.8 + i * 2.1) * 0.12
