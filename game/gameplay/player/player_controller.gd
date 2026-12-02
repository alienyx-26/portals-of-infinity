## Personagem em terceira pessoa (Fase 3). Movimento relativo à câmera, corrida, pulo,
## câmera orbital com mouse/controle. O visual é um marcador provisório até o modelo
## do explorador (Tripo → Blender → Mixamo) chegar: basta preencher `model_scene`.
class_name PlayerController
extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var sprint_speed: float = 7.0
@export var acceleration: float = 14.0
@export var jump_velocity: float = 5.2
@export var turn_speed: float = 10.0
@export var mouse_sensitivity: float = 0.0035
@export var pad_look_speed: float = 2.6
@export var camera_distance: float = 4.5
@export var model_scene: PackedScene   # modelo final do explorador (opcional)

var camera: Camera3D
var _pivot: Node3D
var _spring: SpringArm3D
var _visual: Node3D
var _gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))


func _ready() -> void:
	InputActions.ensure()
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)

	_visual = Node3D.new()
	add_child(_visual)
	if model_scene != null:
		_visual.add_child(model_scene.instantiate())
	else:
		_build_placeholder()

	_pivot = Node3D.new()
	_pivot.position.y = 1.5
	_pivot.top_level = true   # a câmera não gira junto com o corpo
	add_child(_pivot)
	_spring = SpringArm3D.new()
	_spring.spring_length = camera_distance
	_spring.margin = 0.2
	_spring.add_excluded_object(get_rid())
	_pivot.add_child(_spring)
	camera = Camera3D.new()
	camera.fov = 65.0
	_spring.add_child(camera)
	_pivot.rotation.x = deg_to_rad(-15.0)


## Marcador provisório: corpo com as cores do explorador e um visor que mostra a frente.
func _build_placeholder() -> void:
	var body := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.33
	cm.height = 1.75
	body.mesh = cm
	body.position.y = 0.88
	var m := StandardMaterial3D.new()
	m.albedo_color = AlienyxTheme.DEEP_COSMOS.lightened(0.15)
	m.roughness = 0.7
	body.material_override = m
	_visual.add_child(body)
	var plate := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.5, 0.35, 0.12)
	plate.mesh = bm
	plate.position = Vector3(0, 1.15, -0.28)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = AlienyxTheme.OLD_GOLD
	gm.metallic = 0.8
	gm.roughness = 0.35
	plate.material_override = gm
	_visual.add_child(plate)
	var visor := MeshInstance3D.new()
	var vm := BoxMesh.new()
	vm.size = Vector3(0.36, 0.1, 0.08)
	visor.mesh = vm
	visor.position = Vector3(0, 1.58, -0.3)
	var em := StandardMaterial3D.new()
	em.albedo_color = AlienyxTheme.ANCIENT_LIGHT
	em.emission_enabled = true
	em.emission = AlienyxTheme.ANCIENT_LIGHT
	em.emission_energy_multiplier = 2.0
	visor.material_override = em
	_visual.add_child(visor)


## Direção de movimento no mundo a partir do analógico/teclado e do giro da câmera.
## Função pura para poder ser testada sem física.
static func wish_direction(input: Vector2, camera_yaw: float) -> Vector3:
	if input.length() < 0.01:
		return Vector3.ZERO
	var v := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, camera_yaw)
	return v.normalized() * minf(input.length(), 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_orbit(-event.relative.x * mouse_sensitivity, -event.relative.y * mouse_sensitivity)


func _orbit(yaw: float, pitch: float) -> void:
	_pivot.rotation.y += yaw
	_pivot.rotation.x = clampf(_pivot.rotation.x + pitch, deg_to_rad(-60.0), deg_to_rad(25.0))


func _physics_process(delta: float) -> void:
	var look := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if look.length() > 0.15:
		_orbit(-look.x * pad_look_speed * delta, -look.y * pad_look_speed * delta)

	var input := Input.get_vector(InputActions.MOVE_LEFT, InputActions.MOVE_RIGHT, InputActions.MOVE_FORWARD, InputActions.MOVE_BACK)
	var dir: Vector3 = wish_direction(input, _pivot.rotation.y)
	var speed: float = sprint_speed if Input.is_action_pressed(InputActions.SPRINT) else walk_speed
	var target := dir * speed
	velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
	if is_on_floor():
		if Input.is_action_just_pressed(InputActions.JUMP):
			velocity.y = jump_velocity
	else:
		velocity.y -= _gravity * delta
	move_and_slide()

	if dir.length() > 0.05:
		var target_yaw: float = atan2(-dir.x, -dir.z)
		_visual.rotation.y = lerp_angle(_visual.rotation.y, target_yaw, minf(1.0, turn_speed * delta))
	_pivot.global_position = global_position + Vector3(0, 1.5, 0)


## Velocidade horizontal atual (para animações futuras: parado / andando / correndo).
func ground_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()
