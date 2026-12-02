## Cena de teste da transição de portal (Fase 1). Mostra um "outro mundo" simples
## e um botão para voltar. Fica em scenes/dev e não entra no jogo final.
extends Node3D

const BOOT_SCENE: String = "res://game/scenes/boot/boot.tscn"

var _env: Environment
var _back: Button
var _title: Label
var _crystal: MeshInstance3D


func _ready() -> void:
	_env = Environment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = AlienyxTheme.OBSIDIAN
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.fog_enabled = true
	_env.fog_density = 0.006
	_env.fog_light_color = AlienyxTheme.DEEP_COSMOS
	var we := WorldEnvironment.new()
	we.environment = _env
	add_child(we)
	Settings.current_profile().apply_to_environment(_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 20, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 40)
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color("#1E2036")
	plane.material = ground_mat
	ground.mesh = plane
	add_child(ground)

	_crystal = MeshInstance3D.new()
	var prism := PrismMesh.new()
	prism.size = Vector3(1.5, 3.0, 1.5)
	_crystal.mesh = prism
	var mat := StandardMaterial3D.new()
	mat.albedo_color = AlienyxTheme.ANCIENT_LIGHT
	mat.emission_enabled = true
	mat.emission = AlienyxTheme.MYSTIC_VIOLET
	mat.emission_energy_multiplier = 2.5
	_crystal.material_override = mat
	_crystal.position = Vector3(0, 1.6, 0)
	add_child(_crystal)

	var cam := Camera3D.new()
	cam.position = Vector3(0, 3, 8)
	add_child(cam)
	cam.look_at(Vector3(0, 1.5, 0))

	var layer := CanvasLayer.new()
	add_child(layer)
	var box := VBoxContainer.new()
	box.theme = AlienyxTheme.get_theme()   # CanvasLayer interrompe a herança do tema
	box.position = Vector2(40, 40)
	layer.add_child(box)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 36)
	box.add_child(_title)
	_back = Button.new()
	_back.custom_minimum_size = Vector2(220, 48)
	_back.pressed.connect(func() -> void: SceneRouter.change_to(BOOT_SCENE))
	box.add_child(_back)
	_title.text = tr("PORTAL_TEST_TITLE")
	_back.text = tr("MENU_BACK")


func _process(delta: float) -> void:
	_crystal.rotate_y(delta * 0.8)
