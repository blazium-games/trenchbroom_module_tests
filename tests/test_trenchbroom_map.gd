extends AutoworkTest

const VALID_MAP_PATH := "res://tests/fixtures/valid_valve220.map"
const MALFORMED_MAP_PATH := "res://tests/fixtures/malformed.map"
const MISSING_MAP_PATH := "res://tests/fixtures/does_not_exist.map"

var _map: TrenchbroomMap


func _before_each() -> void:
	note_orphan_baseline()
	_map = TrenchbroomMap.new()
	add_child_autofree(_map)


func _after_each() -> void:
	if is_instance_valid(_map):
		_map.clear_children()
	_map = null
	free_all()
	assert_no_new_orphans("No orphan instances should remain after TrenchbroomMap test")


func _make_test_settings() -> TrenchbroomMapSettings:
	var settings: TrenchbroomMapSettings = TrenchbroomDefaults.create_default_map_settings()
	settings.save_generated_materials = false
	return settings


func test_default_properties_signals_and_callables() -> void:
	assert_eq(_map.get_local_map_file(), "")
	assert_eq(_map.get_global_map_file(), "")
	assert_null(_map.get_map_settings())
	assert_eq(_map.get_build_flags(), 0)
	assert_almost_eq(_map.get_hyperplane_size(), 512.0, 0.001)

	_map.set_local_map_file(VALID_MAP_PATH)
	assert_eq(_map.local_map_file, VALID_MAP_PATH)

	_map.set_global_map_file(MALFORMED_MAP_PATH)
	assert_eq(_map.global_map_file, MALFORMED_MAP_PATH)

	_map.set_build_flags(TrenchbroomMap.DISABLE_SMOOTHING | TrenchbroomMap.INCLUDE_CORDON_VOLUMES)
	assert_eq(_map.build_flags, TrenchbroomMap.DISABLE_SMOOTHING | TrenchbroomMap.INCLUDE_CORDON_VOLUMES)

	_map.set_hyperplane_size(1024.0)
	assert_almost_eq(_map.hyperplane_size, 1024.0, 0.001)

	assert_has_signal(_map, "build_failed")
	assert_has_signal(_map, "build_complete")
	assert_has_signal(_map, "build_progress")

	var build_cb: Callable = _map._get_build_func()
	var clear_cb: Callable = _map._get_clear_func()
	assert_true(build_cb.is_valid(), "_get_build_func() should return a valid Callable")
	assert_true(clear_cb.is_valid(), "_get_clear_func() should return a valid Callable")


func test_verify_empty_missing_and_valid_paths() -> void:
	assert_eq(_map.verify(), ERR_INVALID_PARAMETER, "Empty map file should return ERR_INVALID_PARAMETER")

	_map.set_local_map_file(MISSING_MAP_PATH)
	assert_eq(_map.verify(), ERR_DOES_NOT_EXIST, "Nonexistent map file should return ERR_DOES_NOT_EXIST")

	_map.set_local_map_file(VALID_MAP_PATH)
	assert_eq(_map.verify(), OK, "Existing fixture map should verify OK")

	# global_map_file takes precedence over local_map_file
	_map.set_global_map_file(MISSING_MAP_PATH)
	assert_eq(_map.verify(), ERR_DOES_NOT_EXIST, "global_map_file should take precedence over local_map_file")

	_map.set_global_map_file(VALID_MAP_PATH)
	_map.set_local_map_file(MISSING_MAP_PATH)
	assert_eq(_map.verify(), OK, "Valid global_map_file should override invalid local_map_file")


func test_parse_map_data_valid_valve220_fixture() -> void:
	_map.set_map_settings(_make_test_settings())
	var parsed: Dictionary = _map.parse_map_data(VALID_MAP_PATH)

	assert_has(parsed, "entities", "parse_map_data should return 'entities' key")
	assert_has(parsed, "groups", "parse_map_data should return 'groups' key")

	var entities: Array = parsed["entities"]
	assert_eq(entities.size(), 2, "valid_valve220.map should contain 2 entities")

	var worldspawn: Dictionary = entities[0]
	assert_eq(worldspawn["properties"]["classname"], "worldspawn")
	assert_eq(worldspawn["brush_count"], 1, "worldspawn should have 1 cube brush")
	assert_eq(worldspawn["patch_count"], 0)
	assert_false(worldspawn["has_displacement"])

	var player_start: Dictionary = entities[1]
	assert_eq(player_start["properties"]["classname"], "info_player_start")
	assert_eq(player_start["brush_count"], 0, "Point entity should have 0 brushes")


func test_parse_map_data_malformed_fixture_returns_empty_entities() -> void:
	_map.set_map_settings(_make_test_settings())
	var parsed: Dictionary = _map.parse_map_data(MALFORMED_MAP_PATH)
	assert_has(parsed, "entities")
	var entities: Array = parsed["entities"]
	assert_eq(entities.size(), 0, "Malformed map should produce 0 entities")


func test_build_valid_valve220_map_and_clear_children() -> void:
	_map.set_map_settings(_make_test_settings())
	_map.set_local_map_file(VALID_MAP_PATH)

	watch_signals(_map)
	_map.build()

	assert_signal_emit_count(_map, "build_complete", 1, "Valid map build should emit build_complete once")
	assert_signal_not_emitted(_map, "build_failed", "Valid map build should not emit build_failed")
	assert_gt(get_signal_emit_count(_map, "build_progress"), 0, "build_progress should be emitted during build")

	var last_progress_params: Array = get_signal_parameters(_map, "build_progress", -1)
	assert_almost_eq(float(last_progress_params[1]), 1.0, 0.001, "Final build_progress should reach 1.0")

	assert_gt(_map.get_child_count(), 0, "Built map should assemble child entity nodes")

	_map.clear_children()
	assert_eq(_map.get_child_count(), 0, "clear_children() should remove all assembled children")


func test_build_fails_on_malformed_and_missing_maps() -> void:
	_map.set_map_settings(_make_test_settings())

	watch_signals(_map)
	_map.set_local_map_file(MALFORMED_MAP_PATH)
	_map.build()
	assert_signal_emit_count(_map, "build_failed", 1, "Malformed map should emit build_failed")
	assert_signal_not_emitted(_map, "build_complete", "Malformed map should not emit build_complete")

	_map.set_local_map_file(MISSING_MAP_PATH)
	_map.build()
	assert_signal_emit_count(_map, "build_failed", 2, "Missing map should emit build_failed again")
	assert_signal_not_emitted(_map, "build_complete")
