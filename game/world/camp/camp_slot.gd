## Lugar fixo de uma construção na Vigília. Monta a forma do nível atual (greybox provisório,
## identificado como tal) e avisa quando o jogador está perto para interagir.
## Nível 0 = terreno marcado · 1 = lona e caixas · 2 = módulo montado · 3 = módulo com cristal dos Construtores.
class_name CampSlot
extends Node3D

signal player_near(slot: CampSlot, near: bool)

@export var building_id: String = ""
@export var footprint: Vector2 = Vector2(4.0, 3.5)

var level: int = -1
var _visual: Node3D
var _label: Label3D


func _ready() -> void:
	var area := Area3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(footprint.x + 3.0, 3.0, footprint.y + 3.0)
	shape.shape = box
	shape.position.y = 1.5
	area.add_child(shape)
	area.body_entered.connect(func(b: Node3D) -> void:
		if b is PlayerController:
			player_near.emit(self, true))
	area.body_exited.connect(func(b: Node3D) -> void:
		if b is PlayerController:
			player_near.emit(self, false))
	add_child(area)
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font = AlienyxTheme.title_font(700)
	_label.font_size = 56
	_label.pixel_size = 0.006
	_label.outline_size = 12
	_label.modulate = AlienyxTheme.ANCIENT_LIGHT
	_label.outline_modulate = AlienyxTheme.OBSIDIAN
	# Só aparece de perto: de longe, os nomes se sobrepõem e poluem a vista.
	_label.visibility_range_end = 11.0
	_label.visibility_range_end_margin = 2.0
	_label.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_child(_label)


## Reconstrói o visual para o nível pedido (só quando muda).
func show_level(new_level: int, title: String) -> void:
	_label.text = "%s\n%s" % [title.to_upper(), tr("CAMP_TAG_EMPTY") if new_level == 0 else tr("CAMP_TAG_LEVEL") % new_level]
	_label.position.y = 2.2 + new_level * 1.1
	if new_level == level:
		return
	level = new_level
	if _visual != null:
		_visual.queue_free()
	_visual = Node3D.new()
	add_child(_visual)
	var w: float = footprint.x
	var d: float = footprint.y
	match level:
		0:
			for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				_box(Vector3(c.x * w * 0.5, 0.35, c.y * d * 0.5), Vector3(0.12, 0.7, 0.12), _mat(AlienyxTheme.OLD_GOLD, 0.0))
			_box(Vector3(0, 0.02, 0), Vector3(w, 0.04, d), _mat(Color(AlienyxTheme.ANCIENT_LIGHT, 0.18), 0.0, true))
		1:
			_tent(w * 0.8, d * 0.8, 1.6)
			_box(Vector3(w * 0.45, 0.3, d * 0.3), Vector3(0.6, 0.6, 0.6), _mat(Color("#4A3F33"), 0.0))
			_box(Vector3(w * 0.4, 0.25, -d * 0.35), Vector3(0.5, 0.5, 0.5), _mat(Color("#4A3F33"), 0.0))
		2, 3:
			_box(Vector3(0, 1.1, 0), Vector3(w, 2.2, d), _mat(Color("#3A3F5C"), 0.0))
			_box(Vector3(0, 2.3, 0), Vector3(w + 0.3, 0.2, d + 0.3), _mat(AlienyxTheme.OLD_GOLD, 0.3))
			_box(Vector3(0, 1.0, d * 0.5 + 0.02), Vector3(1.0, 1.8, 0.05), _mat(AlienyxTheme.DEEP_COSMOS, 0.0))
			var lamp := OmniLight3D.new()
			lamp.light_color = AlienyxTheme.ANCIENT_LIGHT
			lamp.light_energy = 1.4
			lamp.omni_range = 6.0
			lamp.position = Vector3(0, 2.6, d * 0.6)
			_visual.add_child(lamp)
			if level == 3:
				_box(Vector3(w * 0.5 + 0.6, 1.8, 0), Vector3(0.5, 3.6, 0.5), _mat(AlienyxTheme.MYSTIC_VIOLET, 2.2))
				var glow := OmniLight3D.new()
				glow.light_color = AlienyxTheme.MYSTIC_VIOLET
				glow.light_energy = 2.0
				glow.omni_range = 7.0
				glow.position = Vector3(w * 0.5 + 0.6, 2.5, 0)
				_visual.add_child(glow)


func _box(pos: Vector3, size: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	_visual.add_child(mi)


func _tent(w: float, d: float, h: float) -> void:
	var mi := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(w, h, d)
	mi.mesh = pm
	mi.material_override = _mat(Color("#5B5F7A"), 0.0)
	mi.position = Vector3(0, h * 0.5, 0)
	_visual.add_child(mi)


func _mat(c: Color, emission: float, transparent: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.8
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emission
	if transparent:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m
