extends GutTest
## Movimento relativo à câmera (função pura) e ações de controle registradas.


func test_wish_direction_follows_camera_yaw() -> void:
	var fwd: Vector3 = PlayerController.wish_direction(Vector2(0, -1), 0.0)
	assert_almost_eq(fwd.z, -1.0, 0.001, "frente = -Z com câmera sem giro")
	var turned: Vector3 = PlayerController.wish_direction(Vector2(0, -1), PI / 2.0)
	assert_almost_eq(turned.x, -1.0, 0.001, "câmera girada 90° muda a frente para -X")
	assert_eq(PlayerController.wish_direction(Vector2.ZERO, 1.0), Vector3.ZERO, "sem entrada, sem movimento")


func test_diagonal_is_not_faster() -> void:
	var d: Vector3 = PlayerController.wish_direction(Vector2(1, -1), 0.0)
	assert_almost_eq(d.length(), 1.0, 0.001)


func test_input_actions_registered() -> void:
	InputActions.ensure()
	for a: StringName in InputActions.all():
		assert_true(InputMap.has_action(a), "ação %s existe" % a)
		assert_gt(InputMap.action_get_events(a).size(), 0, "ação %s tem teclas" % a)
