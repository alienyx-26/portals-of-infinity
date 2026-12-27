## A Vigília (protótipo, docs/15): acampamento da tripulação em volta do portal de monólitos,
## no Planalto dos Construtores. Andar em terceira pessoa, coletar materiais no mapa, construir
## e melhorar as 5 construções, usar o NEXUS e ler os diários. Formas provisórias (greybox).
extends Node3D

const BOOT_SCENE: String = "res://game/scenes/boot/boot.tscn"
const NEXUS_SCENE: String = "res://game/scenes/nexus/nexus_screen.tscn"
const SELF_SCENE: String = "res://game/scenes/dev/expedition_test.tscn"
const CAMP_CENTER := Vector3(0, 0, -9)

## Lugar fixo de cada construção (docs/15, regra 2): id -> [posição, tamanho, giro em graus]
const SLOTS: Dictionary = {
	"base:camp.sanctum": [Vector3(0, 0, -11.5), Vector2(3.0, 2.5), 0.0],
	"base:camp.hearth": [Vector3(-7.5, 0, -6.0), Vector2(4.5, 3.5), 35.0],
	"base:camp.forge": [Vector3(7.5, 0, -6.0), Vector2(4.0, 3.5), -35.0],
	"base:camp.scriptorium": [Vector3(-9.5, 0, -13.0), Vector2(3.5, 3.0), 70.0],
	"base:camp.spire": [Vector3(9.5, 0, -14.0), Vector2(2.5, 2.5), -70.0],
}
## Coletáveis do Planalto (cada um uma vez por campanha): [id, tipo, quantidade, posição, diário]
const PICKUPS: Array = [
	["plateau.bio1", "biosample", 1, Vector3(-18, 0, 2), ""],
	["plateau.bio2", "biosample", 1, Vector3(21, 0, -4), ""],
	["plateau.bio3", "biosample", 1, Vector3(-24, 0, -20), ""],
	["plateau.bio4", "biosample", 2, Vector3(16, 0, -30), ""],
	["plateau.bio5", "biosample", 1, Vector3(-6, 0, -34), ""],
	["plateau.bio6", "biosample", 2, Vector3(28, 0, -18), ""],
	["plateau.energy1", "energy", 3, Vector3(-12, 0, 10), ""],
	["plateau.energy2", "energy", 3, Vector3(12, 0, 12), ""],
	["plateau.energy3", "energy", 3, Vector3(-28, 0, -6), ""],
	["plateau.energy4", "energy", 3, Vector3(25, 0, -36), ""],
	["plateau.energy5", "energy", 3, Vector3(0, 0, -40), ""],
	["plateau.relic1", "relic_fragment", 1, Vector3(-30, 0, -32), ""],
	["plateau.relic2", "relic_fragment", 1, Vector3(32, 0, 4), ""],
	["plateau.diary1", "diary", 1, Vector3(-15, 0, -12), "DIARY_1897_1"],
	["plateau.diary2", "diary", 1, Vector3(19, 0, -22), "DIARY_1897_2"],
	["plateau.diary3", "diary", 1, Vector3(-3, 0, -28), "DIARY_1897_3"],
]

var player: PlayerController
var portal: MonolithPortal
var slots: Dictionary = {}          # building_id -> CampSlot
var _near_slot: CampSlot
var _near_altar: bool = false
var _hint: Label
var _prompt: Label
var _toast: Label
var _materials: Label
var _panel: CampPanel
var _traveling: bool = false


func _ready() -> void:
	InputActions.ensure()
	_build_environment()
	_build_ground()
	_build_ruins()

	portal = MonolithPortal.new()
	portal.position = Vector3(0, 0, -20)
	portal.traveler_entered.connect(_on_portal)
	add_child(portal)

	_build_altar()
	for id: String in SLOTS.keys():
		var slot := CampSlot.new()
		slot.building_id = id
		slot.position = SLOTS[id][0]
		slot.footprint = SLOTS[id][1]
		slot.rotation_degrees.y = SLOTS[id][2]
		slot.player_near.connect(_on_slot_near)
		add_child(slot)
		slots[id] = slot
	_spawn_pickups()

	player = PlayerController.new()
	player.position = Vector3(0, 0.1, 4)
	add_child(player)
	player.camera.make_current()

	_build_hud()
	refresh_camp()


func _build_environment() -> void:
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


## Pilares e blocos caídos para dar escala (semente fixa). Ficam longe do acampamento e do caminho.
func _build_ruins() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1914
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("#262838")
	m.roughness = 0.95
	for i: int in 34:
		var ang: float = rng.randf() * TAU
		var dist: float = rng.randf_range(16.0, 44.0)
		var pos := Vector3(cos(ang) * dist, 0, sin(ang) * dist - 10.0)
		if pos.distance_to(CAMP_CENTER) < 17.0 or (absf(pos.x) < 4.0 and pos.z > -8.0):
			continue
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


## O NEXUS, meio enterrado no centro do acampamento: pedestal com três rodas de pedra.
func _build_altar() -> void:
	var altar := Node3D.new()
	altar.position = Vector3(0, 0, -8.5)
	add_child(altar)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("#2A2C3A")
	stone.roughness = 0.9
	var base := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(2.6, 0.8, 1.2)
	base.mesh = bm
	base.material_override = stone
	base.position.y = 0.4
	altar.add_child(base)
	var glyph := StandardMaterial3D.new()
	glyph.albedo_color = AlienyxTheme.MYSTIC_VIOLET
	glyph.emission_enabled = true
	glyph.emission = AlienyxTheme.MYSTIC_VIOLET
	glyph.emission_energy_multiplier = 1.6
	for i: int in 3:
		var wheel := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.42
		cm.bottom_radius = 0.42
		cm.height = 0.22
		wheel.mesh = cm
		wheel.material_override = stone
		wheel.rotation_degrees.x = 90.0
		wheel.position = Vector3((i - 1) * 0.8, 1.25, 0)
		altar.add_child(wheel)
		var rim := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.36
		tm.outer_radius = 0.44
		rim.mesh = tm
		rim.material_override = glyph
		rim.rotation_degrees.x = 90.0
		rim.position = Vector3((i - 1) * 0.8, 1.25, 0.12)
		altar.add_child(rim)
	var light := OmniLight3D.new()
	light.light_color = AlienyxTheme.MYSTIC_VIOLET
	light.light_energy = 1.5
	light.omni_range = 5.0
	light.position = Vector3(0, 1.6, 1.0)
	altar.add_child(light)
	var area := Area3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.5, 3.0, 4.0)
	shape.shape = box
	shape.position.y = 1.5
	area.add_child(shape)
	area.body_entered.connect(func(b: Node3D) -> void:
		if b is PlayerController:
			_near_altar = true
			_update_prompt())
	area.body_exited.connect(func(b: Node3D) -> void:
		if b is PlayerController:
			_near_altar = false
			_update_prompt())
	altar.add_child(area)
	var label := Label3D.new()
	label.text = "NEXUS"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font = AlienyxTheme.title_font(800)
	label.font_size = 72
	label.pixel_size = 0.006
	label.modulate = AlienyxTheme.VIOLET_LIGHT
	label.outline_size = 12
	label.outline_modulate = AlienyxTheme.OBSIDIAN
	label.position.y = 2.3
	label.visibility_range_end = 9.0
	label.visibility_range_end_margin = 2.0
	label.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	altar.add_child(label)


func _spawn_pickups() -> void:
	for p: Array in PICKUPS:
		if GameState.camp.collected.has(p[0]):
			continue
		var pk := CampPickup.new()
		pk.pickup_id = p[0]
		pk.kind = p[1]
		pk.amount = p[2]
		pk.position = p[3]
		pk.diary_key = p[4]
		pk.picked.connect(_on_pickup)
		add_child(pk)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.theme = AlienyxTheme.get_theme()   # CanvasLayer interrompe a herança do tema
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var box := VBoxContainer.new()
	box.position = Vector2(32, 28)
	box.add_theme_constant_override("separation", 8)
	root.add_child(box)
	var title := Label.new()
	title.text = tr("CAMP_TITLE")
	title.add_theme_font_override("font", AlienyxTheme.title_font(700))
	title.add_theme_font_size_override("font_size", 30)
	box.add_child(title)
	_hint = Label.new()
	_hint.text = tr("EXPEDITION_CONTROLS")
	_hint.add_theme_font_size_override("font_size", 17)
	_hint.add_theme_color_override("font_color", AlienyxTheme.TEXT_DIM)
	box.add_child(_hint)
	_materials = Label.new()
	_materials.add_theme_font_size_override("font_size", 19)
	_materials.add_theme_color_override("font_color", AlienyxTheme.OLD_GOLD)
	box.add_child(_materials)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var back := Button.new()
	back.text = tr("MENU_BACK")
	back.custom_minimum_size = Vector2(160, 44)
	back.pressed.connect(_go_back)
	row.add_child(back)
	var diaries := Button.new()
	diaries.text = tr("CAMP_DIARIES")
	diaries.custom_minimum_size = Vector2(160, 44)
	diaries.pressed.connect(func() -> void:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_panel.open_diaries())
	row.add_child(diaries)
	var dev := Button.new()
	dev.text = tr("CAMP_DEV_MATERIALS")
	dev.custom_minimum_size = Vector2(220, 44)
	dev.pressed.connect(_dev_materials)
	row.add_child(dev)

	_prompt = Label.new()
	_prompt.add_theme_font_size_override("font_size", 24)
	_prompt.add_theme_color_override("font_color", AlienyxTheme.ANCIENT_LIGHT)
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.position = Vector2(-300, -120)
	_prompt.size = Vector2(600, 40)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_prompt)
	_toast = Label.new()
	_toast.add_theme_font_size_override("font_size", 22)
	_toast.add_theme_color_override("font_color", AlienyxTheme.GOLD_LIGHT)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_toast.position = Vector2(-400, 90)
	_toast.size = Vector2(800, 40)
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(_toast)

	_panel = CampPanel.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_panel.position = Vector2(-620, -260)
	_panel.built.connect(_on_built)
	root.add_child(_panel)
	_update_prompt()


## Atualiza as formas das construções e a linha de materiais.
func refresh_camp() -> void:
	for id: String in slots.keys():
		var def: CampBuildingDef = ContentRegistry.get_def(id) as CampBuildingDef
		(slots[id] as CampSlot).show_level(GameState.camp.level_of(id), tr(def.name_key) if def else id)
	if _materials != null:
		var w: Wallet = GameState.wallet
		_materials.text = tr("CAMP_MATERIALS") % [w.energy, w.crystals, w.get_resource("scrap"), w.get_resource("alloy"),
			w.get_resource("biosample"), w.get_resource("item:relic_fragment")]


func _on_slot_near(slot: CampSlot, near: bool) -> void:
	if near:
		_near_slot = slot
	elif _near_slot == slot:
		_near_slot = null
	_update_prompt()


func _update_prompt() -> void:
	if _prompt == null:
		return
	if _near_altar:
		_prompt.text = tr("CAMP_PROMPT_NEXUS")
	elif _near_slot != null:
		var def: CampBuildingDef = ContentRegistry.get_def(_near_slot.building_id) as CampBuildingDef
		_prompt.text = tr("CAMP_PROMPT_BUILDING") % (tr(def.name_key) if def else "")
	else:
		_prompt.text = ""


func _on_pickup(pk: CampPickup) -> void:
	var camp: CampState = GameState.camp
	if camp.collected.has(pk.pickup_id):
		return
	camp.collected.append(pk.pickup_id)
	match pk.kind:
		"energy":
			GameState.wallet.energy += pk.amount
			_show_toast(tr("CAMP_GOT_ENERGY") % pk.amount)
		"biosample":
			GameState.wallet.add_resource("biosample", pk.amount)
			_show_toast(tr("CAMP_GOT_BIOSAMPLE") % pk.amount)
		"relic_fragment":
			GameState.wallet.add_resource("item:relic_fragment", pk.amount)
			_show_toast(tr("CAMP_GOT_RELIC"))
		"diary":
			camp.diaries_found.append(pk.diary_key)
			_show_toast(tr("CAMP_GOT_DIARY_READ") if CampService.can_read_diaries(camp) else tr("CAMP_GOT_DIARY_LOCKED"))
	pk.queue_free()
	SaveService.save_campaign(SaveService.AUTOSAVE_SLOT)
	refresh_camp()


func _on_built(building_id: String, level: int) -> void:
	var def: CampBuildingDef = ContentRegistry.get_def(building_id) as CampBuildingDef
	_show_toast(tr("CAMP_BUILT") % [tr(def.name_key), level])
	# A máquina responde quando algo é construído (ideia 1). Não muda as chances do NEXUS.
	if CampService.nexus_speaks(GameState.camp):
		_show_toast("%s\n“%s”" % [_toast.text, tr("NEXUS_VOICE_BUILD_%d" % (1 + level % 3))])
	refresh_camp()


func _show_toast(text: String) -> void:
	_toast.text = text
	_toast.modulate.a = 1.0
	var tw: Tween = create_tween()
	tw.tween_interval(3.5)
	tw.tween_property(_toast, "modulate:a", 0.0, 0.8)


## Botão de teste do protótipo: as missões ainda não existem, então dá materiais para testar.
func _dev_materials() -> void:
	var w: Wallet = GameState.wallet
	w.energy += 10
	w.crystals += 3
	w.add_resource("scrap", 10)
	w.add_resource("alloy", 6)
	w.add_resource("biosample", 2)
	w.add_resource("item:relic_fragment", 1)
	_show_toast(tr("CAMP_DEV_GIVEN"))
	refresh_camp()
	_panel.refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.INTERACT):
		if _near_altar:
			_open_nexus()
		elif _near_slot != null:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			_panel.open_building(ContentRegistry.get_def(_near_slot.building_id) as CampBuildingDef)
	elif event.is_action_pressed(InputActions.PAUSE):
		if _panel.visible:
			_panel.visible = false
		elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			_go_back()


func _open_nexus() -> void:
	if _traveling:
		return
	_traveling = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameState.return_scene = SELF_SCENE
	SceneRouter.change_to(NEXUS_SCENE)


func _on_portal(_body: Node3D) -> void:
	if _traveling:
		return
	var spire: int = GameState.camp.level_of(CampService.SPIRE)
	_show_toast(tr("CAMP_PORTAL_SLEEPING") if spire == 0 else tr("CAMP_PORTAL_STIRRING"))


func _go_back() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	GameState.return_scene = ""
	SceneRouter.change_to(BOOT_SCENE)
