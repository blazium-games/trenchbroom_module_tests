# trenchbroom_module_tests

Autowork test suite for the Blazium `trenchbroom` module.

## Supported Engine Branches

- `blazium-dev` (Blazium 4.3)
- `blazium_4.8` (Blazium 4.8)

## Running Locally

```bash
blazium --headless --editor --path . -s run_tests.gd
```

With JUnit output:

```bash
blazium --headless --editor --path . -s run_tests.gd --aw-junit=results/junit.xml
```

## Fixtures

- `tests/fixtures/valid_valve220.map`: Minimal valid Valve 220 brush map (`worldspawn` 6-face brush + `info_player_start` point entity).
- `tests/fixtures/malformed.map`: Intentionally malformed `.map` file for error-handling verification.
- `tests/fixtures/test_palette.pal`: 768-byte binary Quake palette fixture (256 RGB triplets).

## Test Coverage

| Test File | Classes Covered | Scope |
|-----------|-----------------|-------|
| `tests/test_trenchbroom_classes.gd` | All 18 runtime classes + 5 editor classes (`ResourceImporterQuakeMap`, `ResourceImporterQuakePalette`, `ResourceImporterQuakeWad`, `ResourceImporterQuakeWal`, `TrenchbroomEditorPlugin`) | `ClassDB` registration, inheritance, instantiability, enum/bitfield constants, registered `blazium/trenchbroom/*` project settings |
| `tests/test_trenchbroom_map.gd` | `TrenchbroomMap` | Default properties, signals, tool callables, `verify()` (empty/missing/valid/global precedence), `parse_map_data()` on valid & malformed `.map` fixtures, end-to-end `build()` geometry/entity assembly, `clear_children()`, failure signals |
| `tests/test_trenchbroom_fgd.gd` | `BlaziumFGDFile`, `BlaziumFGDBaseClass`, `BlaziumFGDEntityClass`, `BlaziumFGDPointClass`, `BlaziumFGDPointClassDisplayDescriptor`, `BlaziumFGDModelPointClass`, `BlaziumFGDSolidClass` | All property types & `build_def_text()` output, base class inheritance merging, display descriptors (`model`/`studio`), `blazium_internal` exclusion, duplicate classname detection, `do_export_file()` & `export_fgd()` |
| `tests/test_trenchbroom_configs_and_defaults.gd` | `TrenchbroomMapSettings`, `TrenchbroomDefaults`, `TrenchbroomGameConfig`, `TrenchbroomLocalConfig`, `TrenchbroomTag`, `NetRadiantCustomGamePackConfig`, `NetRadiantCustomShader` | Scale factor math & texture normalization, default factories & path resolution, tag match keys, `TrenchbroomLocalConfig` JSON round-trip, `TrenchbroomGameConfig` v4/v8/v9 text & export, `NetRadiantCustomGamePackConfig` export |
| `tests/test_trenchbroom_resources_and_editor.gd` | `QuakeMapFile`, `QuakePaletteFile`, `QuakeWadFile`, `ResourceImporterQuakeMap`, `ResourceImporterQuakePalette`, `ResourceImporterQuakeWad`, `ResourceImporterQuakeWal`, `TrenchbroomEditorPlugin` | Map/palette/WAD resource storage with real `.map` and `.pal` fixtures, editor importer instantiation, `TrenchbroomEditorPlugin` lifecycle & build progress callbacks |
