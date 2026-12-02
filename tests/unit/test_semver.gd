extends GutTest


func test_compare_orders_versions() -> void:
	assert_eq(Semver.compare("1.0.0", "1.0.0"), 0)
	assert_eq(Semver.compare("1.2.0", "1.10.0"), -1, "compara números, não texto")
	assert_eq(Semver.compare("2.0.0", "1.9.9"), 1)
	assert_eq(Semver.compare("1.0", "1.0.0"), 0, "partes ausentes valem zero")


func test_is_valid() -> void:
	assert_true(Semver.is_valid("0.1.0"))
	assert_false(Semver.is_valid("1.0"))
	assert_false(Semver.is_valid("1.x.0"))
	assert_false(Semver.is_valid("1.0.-1"))
