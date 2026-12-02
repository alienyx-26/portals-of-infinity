extends GutTest

var _dir: String
var _store: SaveStore


func before_each() -> void:
	_dir = ProjectSettings.globalize_path("user://test_tmp/save_store_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_dir)
	_store = SaveStore.new()


func after_each() -> void:
	_remove_dir(_dir)


func _doc(value: int) -> Dictionary:
	return {"envelope": {"format_version": 1}, "sections": {"x": {"section_version": 1, "data": {"value": value}}}}


func _value(r: Dictionary) -> int:
	return int(r.data.sections.x.data.value)


func test_write_then_read_round_trip() -> void:
	var path: String = _dir.path_join("a.json")
	assert_eq(_store.write_atomic(path, _doc(1)), OK)
	var r: Dictionary = _store.read_with_fallback(path)
	assert_true(r.ok)
	assert_eq(r.source, "main")
	assert_eq(_value(r), 1)
	assert_false(FileAccess.file_exists(path + ".tmp"), "não deixa .tmp para trás")


func test_backups_rotate() -> void:
	var path: String = _dir.path_join("b.json")
	for v: int in [1, 2, 3]:
		_store.write_atomic(path, _doc(v))
	assert_eq(_value(_store.read_one(path)), 3)
	assert_eq(_value(_store.read_one(SaveStore.backup_path(path, 1))), 2)
	assert_eq(_value(_store.read_one(SaveStore.backup_path(path, 2))), 1)


func test_corrupted_main_recovers_from_backup() -> void:
	var path: String = _dir.path_join("c.json")
	_store.write_atomic(path, _doc(1))
	_store.write_atomic(path, _doc(2))
	_write_raw(path, "{ isso não é json")
	var r: Dictionary = _store.read_with_fallback(path)
	assert_true(r.ok)
	assert_eq(r.source, "bak1")
	assert_true(r.recovered)
	assert_eq(_value(r), 1)


func test_tampered_file_fails_checksum() -> void:
	var path: String = _dir.path_join("d.json")
	_store.write_atomic(path, _doc(5))
	var text: String = FileAccess.get_file_as_string(path).replace("5", "9")
	_write_raw(path, text)
	var r: Dictionary = _store.read_one(path)
	assert_false(r.ok)
	assert_string_contains(r.error, "checksum")


func test_truncated_main_and_bak1_fall_back_to_bak2() -> void:
	var path: String = _dir.path_join("e.json")
	for v: int in [1, 2, 3]:
		_store.write_atomic(path, _doc(v))
	_write_raw(path, "")
	_write_raw(SaveStore.backup_path(path, 1), "{\"envelope\":")
	var r: Dictionary = _store.read_with_fallback(path)
	assert_true(r.ok)
	assert_eq(r.source, "bak2")
	assert_eq(_value(r), 1)


func test_all_copies_broken_reports_failure() -> void:
	var path: String = _dir.path_join("f.json")
	_write_raw(path, "lixo")
	var r: Dictionary = _store.read_with_fallback(path)
	assert_false(r.ok)
	assert_eq(r.errors.size(), 3)


func test_failed_write_keeps_previous_save() -> void:
	var path: String = _dir.path_join("g.json")
	_store.write_atomic(path, _doc(1))
	# Um diretório com o nome do .tmp impede a gravação (simula disco cheio/sem permissão).
	DirAccess.make_dir_absolute(path + ".tmp")
	var err: Error = _store.write_atomic(path, _doc(2))
	assert_ne(err, OK, "a gravação deve falhar")
	var r: Dictionary = _store.read_with_fallback(path)
	assert_true(r.ok)
	assert_eq(r.source, "main")
	assert_eq(_value(r), 1, "o save anterior continua intacto")
	DirAccess.remove_absolute(path + ".tmp")


func _write_raw(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _remove_dir(path: String) -> void:
	var d := DirAccess.open(path)
	if d == null:
		return
	for f: String in d.get_files():
		d.remove(f)
	for sub: String in d.get_directories():
		_remove_dir(path.path_join(sub))
	DirAccess.remove_absolute(path)
