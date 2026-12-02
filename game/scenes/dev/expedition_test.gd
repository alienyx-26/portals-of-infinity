## Teste de expedição (preparação da Fase 3): andar em terceira pessoa por um planalto de
## ruínas até o portal de monólitos. O marcador vira o explorador quando o modelo chegar.
extends Node3D

const BOOT_SCENE: String = "res://game/scenes/boot/boot.tscn"
const NEXUS_SCENE: String = "res://game/scenes/nexus/nexus_screen.tscn"

var player: PlayerController
var portal: MonolithPortal
var _hint: Label
var _traveling: bool = false


func _ready() -> void:
	InputActions.ensure()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = AlienyxTheme.OBSIDIAN
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = AlienyxTheme.DEEP_COSMOS
	env.ambient_light_energy = 1.2
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_light_color = AlienyxTheme.DEEP_COSMOS
	env.fog_density = 0.012
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	Settings.current_profile().apply_to_environment(env)

	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-35, -30, 0)
	moon.light_color = AlienyxTheme.ANCIENT_LIGHT
	moon.light_energy = 0.7
	moon.shadow_enabled = true
	add_child(moon)

	_build_ground()
	_build_ruins()

	portal = MonolithPortal.new()
	portal.position = Vector3(0, 0, -18)
	portal.traveler_entered.connect(_on_portal)
	add_child(portal)

	player = PlayerController.new()
	player.position = Vector3(0, 0.1, 4)
	add_child(player)
	player.camera.make_current()

	_build_hud()


func _build_ground() -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(120, 1, 120)
	col.shape = shape
	col.position.y = -0.5
	body.add_child(col)
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(120, 120)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#1B1D2B")
	m.roughness = 1.0
	pm.material = m
	mi.mesh = pm
	body.add_child(mi)
	add_child(body)


## Pilares e blocos caídos para dar escala (semente fixa: o cenário é sempre o mesmo).
func _build_ruins() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1914
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#262838")
	m.roughness = 0.95
	for i: int in 26:
		var ang: float = rng.randf() * TAU
		var dist: float = rng.randf_range(9.0, 40.0)
		var pos := Vector3(cos(ang) * dist, 0, sin(ang) * dist - 10.0)
		if absf(pos.x) < 4.0 and pos.z > -24.0 and pos.z < 8.0:
			continue   # deixa o caminho até o portal livre
		var tall: bool = rng.randf() < 0.6
		var size := Vector3(rng.randf_range(0.8, 2.2), rng.randf_range(3.0, 11.0) if tall else rng.randf_range(0.6, 1.6), rng.randf_range(0.8, 2.2))
		var body := StaticBody3D.new()
		body.position = pos + Vector3(0, size.y * 0.5, 0)
		body.rotation_degrees = Vector3(rng.randf_range(-4, 4), rng.randf() * 90.0, rng.randf_range(-4, 4))
		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		col.shape = bs
		body.add_child(col)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		mi.mesh = bm
		mi.material_override = m
		body.add_child(mi)
		add_child(body)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var box := VBoxContainer.new()
	box.theme = AlienyxTheme.get_theme()
	box.position = Vector2(32, 28)
	box.add_theme_constant_override("separation", 8)
	layer.add_child(box)
	var title := Label.new()
	title.text = tr("EXPEDITION_TITLE")
	title.add_theme_font_override("font", AlienyxTheme.title_font(700))
	title.add_theme_font_size_override("font_size", 30)
	box.add_child(title)
	_hint = Label.new()
	_hint.text = tr("EXPEDITION_CONTROLS")
	_hint.add_theme_font_size_override("font_size", 18)
	_hint.add_theme_color_override("font_color", AlienyxTheme.TEXT_DIM)
	box.add_child(_hint)
	var back := Button.new()
	back.text = tr("MENU_BACK")
	back.custom_minimum_size = Vector2(180, 46)
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.pressed.connect(_go_back)
	box.add_child(back)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.PAUSE):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			_go_back()


func _on_portal(_body: Node3D) -> void:
	if _traveling:
		return
	_traveling = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	SceneRouter.change_to(NEXUS_SCENE)


func _go_back() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	SceneRouter.change_to(BOOT_SCENE)
