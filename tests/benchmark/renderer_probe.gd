## Cena de benchmark padronizada para escolher o renderer do iMac (etapa 1.2).
## Monta tudo por código (sem assets externos): terreno, 20 props, personagem
## animado simples, 3 luzes com sombra, névoa, glow, partículas e UI.
## Mede FPS, 1% low, travamentos e memória; tira prints; grava JSON e sai sozinha.
##
## Uso (argumentos depois de "--"):
##   godot --path . res://tests/benchmark/renderer_probe.tscn -- --label=mobile --duration=180 --out=/caminho/pasta
extends Node3D

const WARMUP_SECONDS: float = 5.0
const HITCH_MS: float = 100.0
const SCREENSHOT_TIMES: Array[float] = [10.0, 90.0, 170.0]
const PROP_COUNT: int = 20
const PARTICLE_COUNT: int = 3000

var _label: String = "unknown"
var _duration: float = 180.0
var _out_dir: String = ""

var _elapsed: float = 0.0
var _first_frame_ms: int = -1
var _frame_times_ms: PackedFloat32Array = PackedFloat32Array()
var _peak_static_mem: float = 0.0
var _peak_video_mem: float = 0.0
var _peak_draw_calls: float = 0.0
var _screenshots_taken: Array[String] = []
var _finished: bool = false

var _camera: Camera3D
var _character: Node3D
var _fps_label: Label
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	# Mede o desempenho real: sem VSync (o projeto usa VSync ligado por padrão).
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_rng.seed = 20261202  # cena idêntica em todos os testes
	_parse_args()
	_build_environment()
	_build_terrain()
	_build_props()
	_build_character()
	_build_lights()
	_build_particles()
	_build_camera()
	_build_ui()
	print("[probe] start label=%s duration=%.0f" % [_label, _duration])


func _parse_args() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--label="):
			_label = arg.get_slice("=", 1)
		elif arg.begins_with("--duration="):
			_duration = float(arg.get_slice("=", 1))
		elif arg.begins_with("--out="):
			_out_dir = arg.get_slice("=", 1)
	if _out_dir == "":
		_out_dir = ProjectSettings.globalize_path("user://renderer_probe")


func _is_compatibility() -> bool:
	return RenderingServer.get_rendering_device() == null


# ---------------------------------------------------------------- cena

func _build_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.22, 0.45)
	sky_mat.sky_horizon_color = Color(0.75, 0.55, 0.65)
	sky_mat.ground_horizon_color = Color(0.4, 0.3, 0.35)
	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.fog_enabled = true
	env.fog_density = 0.008
	env.fog_light_color = Color(0.6, 0.5, 0.7)
	if not _is_compatibility():
		env.ssao_enabled = true

	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)


func _build_terrain() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(200, 200)
	plane.subdivide_width = 100
	plane.subdivide_depth = 100
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.27, 0.38)
	mat.roughness = 0.9
	plane.material = mat
	var ground := MeshInstance3D.new()
	ground.mesh = plane
	add_child(ground)


func _build_props() -> void:
	var meshes: Array[Mesh] = [BoxMesh.new(), CylinderMesh.new(), SphereMesh.new(), PrismMesh.new()]
	for i: int in PROP_COUNT:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color.from_hsv(_rng.randf(), 0.5, 0.8)
		mat.metallic = _rng.randf_range(0.0, 0.8)
		mat.roughness = _rng.randf_range(0.2, 0.9)
		if i % 5 == 0:
			mat.emission_enabled = true  # "cristais" que acionam o glow
			mat.emission = Color(0.3, 0.8, 1.0)
			mat.emission_energy_multiplier = 3.0
		var mi := MeshInstance3D.new()
		mi.mesh = meshes[i % meshes.size()]
		mi.material_override = mat
		var s: float = _rng.randf_range(1.0, 4.0)
		mi.scale = Vector3(s, s * _rng.randf_range(0.8, 3.0), s)
		var angle: float = TAU * float(i) / float(PROP_COUNT)
		var radius: float = _rng.randf_range(8.0, 30.0)
		mi.position = Vector3(cos(angle) * radius, mi.scale.y * 0.5, sin(angle) * radius)
		add_child(mi)


func _build_character() -> void:
	# Personagem simplificado (cápsula + cabeça + braços) animado por código.
	# O teste de animação com esqueleto real fica para a Fase 3 (primeiro modelo do pipeline).
	_character = Node3D.new()
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.9, 0.6, 0.3)
	var body := MeshInstance3D.new()
	body.mesh = CapsuleMesh.new()
	body.material_override = body_mat
	body.position.y = 1.0
	_character.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.3
	head_mesh.height = 0.6
	head.mesh = head_mesh
	head.material_override = body_mat
	head.position.y = 2.25
	_character.add_child(head)
	add_child(_character)


func _build_lights() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)
	var colors: Array[Color] = [Color(1.0, 0.4, 0.3), Color(0.3, 0.6, 1.0)]
	for i: int in colors.size():
		var omni := OmniLight3D.new()
		omni.light_color = colors[i]
		omni.light_energy = 3.0
		omni.omni_range = 15.0
		omni.shadow_enabled = true
		omni.position = Vector3(-8.0 + 16.0 * i, 4.0, 4.0)
		add_child(omni)


func _build_particles() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(0.08, 0.08)
	var pmat := StandardMaterial3D.new()
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	pmat.albedo_color = Color(0.6, 0.9, 1.0)
	pmat.emission_enabled = true
	pmat.emission = Color(0.6, 0.9, 1.0)
	quad.material = pmat

	if _is_compatibility():
		var cpu := CPUParticles3D.new()
		cpu.amount = PARTICLE_COUNT
		cpu.lifetime = 4.0
		cpu.mesh = quad
		cpu.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		cpu.emission_box_extents = Vector3(15, 1, 15)
		cpu.direction = Vector3.UP
		cpu.initial_velocity_min = 0.5
		cpu.initial_velocity_max = 2.0
		cpu.gravity = Vector3(0, 0.2, 0)
		add_child(cpu)
	else:
		var proc := ParticleProcessMaterial.new()
		proc.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		proc.emission_box_extents = Vector3(15, 1, 15)
		proc.direction = Vector3.UP
		proc.initial_velocity_min = 0.5
		proc.initial_velocity_max = 2.0
		proc.gravity = Vector3(0, 0.2, 0)
		var gpu := GPUParticles3D.new()
		gpu.amount = PARTICLE_COUNT
		gpu.lifetime = 4.0
		gpu.process_material = proc
		gpu.draw_pass_1 = quad
		gpu.visibility_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 20, 40))
		add_child(gpu)


func _build_camera() -> void:
	_camera = Camera3D.new()
	_camera.fov = 65.0
	add_child(_camera)


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(24, 24)
	layer.add_child(panel)
	_fps_label = Label.new()
	_fps_label.add_theme_font_size_override("font_size", 22)
	panel.add_child(_fps_label)
	# Painéis extras para simular a HUD do jogo
	for i: int in 6:
		var p := Panel.new()
		p.position = Vector2(24 + i * 150, 960)
		p.size = Vector2(130, 90)
		layer.add_child(p)


# ---------------------------------------------------------------- loop

func _process(delta: float) -> void:
	if _finished:
		return
	if _first_frame_ms < 0:
		_first_frame_ms = Time.get_ticks_msec()

	_elapsed += delta
	_animate(_elapsed)

	if _elapsed > WARMUP_SECONDS:
		_frame_times_ms.append(delta * 1000.0)
		_peak_static_mem = maxf(_peak_static_mem, Performance.get_monitor(Performance.MEMORY_STATIC))
		_peak_video_mem = maxf(_peak_video_mem, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))
		_peak_draw_calls = maxf(_peak_draw_calls, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

	for t: float in SCREENSHOT_TIMES:
		var shot_name: String = "%s_%03ds.png" % [_label, int(t)]
		if _elapsed >= t and not _screenshots_taken.has(shot_name):
			_screenshots_taken.append(shot_name)
			_take_screenshot(shot_name)

	_fps_label.text = "%s | %d FPS | %.0fs / %.0fs" % [_label, Engine.get_frames_per_second(), _elapsed, _duration]

	if _elapsed >= _duration:
		_finished = true
		_write_report()
		get_tree().quit()


func _animate(t: float) -> void:
	# Personagem andando em círculo com leve balanço
	_character.position = Vector3(cos(t * 0.5) * 6.0, absf(sin(t * 4.0)) * 0.15, sin(t * 0.5) * 6.0)
	_character.rotation.y = -t * 0.5
	# Câmera orbitando a cena
	_camera.position = Vector3(cos(t * 0.15) * 22.0, 9.0, sin(t * 0.15) * 22.0)
	_camera.look_at(Vector3(0, 1.5, 0))


func _take_screenshot(file_name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var err: Error = img.save_png(_out_dir.path_join(file_name))
	if err != OK:
		push_warning("[probe] screenshot falhou: %s" % error_string(err))


# ---------------------------------------------------------------- relatório

func _write_report() -> void:
	var sorted: PackedFloat32Array = _frame_times_ms.duplicate()
	sorted.sort()
	var n: int = sorted.size()
	var total_ms: float = 0.0
	var hitches: int = 0
	for ft: float in sorted:
		total_ms += ft
		if ft > HITCH_MS:
			hitches += 1
	var avg_ms: float = total_ms / maxf(1.0, float(n))
	var p99_ms: float = sorted[int(clampi(int(n * 0.99), 0, n - 1))] if n > 0 else 0.0
	var worst_ms: float = sorted[n - 1] if n > 0 else 0.0

	var report: Dictionary = {
		"label": _label,
		"godot_version": Engine.get_version_info().get("string", ""),
		"rendering_method": _safe_call("get_current_rendering_method"),
		"rendering_driver": _safe_call("get_current_rendering_driver_name"),
		"adapter": RenderingServer.get_video_adapter_name(),
		"adapter_vendor": RenderingServer.get_video_adapter_vendor(),
		"adapter_api": RenderingServer.get_video_adapter_api_version(),
		"resolution": "%dx%d" % [get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y],
		"duration_s": _duration,
		"first_frame_ms_since_start": _first_frame_ms,
		"frames_measured": n,
		"avg_fps": snappedf(1000.0 / maxf(avg_ms, 0.001), 0.1),
		"low_1pct_fps": snappedf(1000.0 / maxf(p99_ms, 0.001), 0.1),
		"worst_frame_ms": snappedf(worst_ms, 0.1),
		"hitches_over_100ms": hitches,
		"peak_static_mem_mb": snappedf(_peak_static_mem / 1048576.0, 0.1),
		"peak_video_mem_mb": snappedf(_peak_video_mem / 1048576.0, 0.1),
		"peak_draw_calls": int(_peak_draw_calls),
		"screenshots": _screenshots_taken,
		"completed": true,
	}
	DirAccess.make_dir_recursive_absolute(_out_dir)
	var path: String = _out_dir.path_join("%s.json" % _label)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("[probe] não foi possível gravar %s" % path)
		return
	f.store_string(JSON.stringify(report, "  "))
	f.close()
	print("[probe] done label=%s avg_fps=%s low1=%s -> %s" % [_label, report.avg_fps, report.low_1pct_fps, path])


func _safe_call(method: String) -> String:
	if RenderingServer.has_method(method):
		return str(RenderingServer.call(method))
	return "n/a"
