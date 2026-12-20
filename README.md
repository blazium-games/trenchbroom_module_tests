# trenchbroom_module_tests

<p align="center"><img src=".github/readme/card.png" width="100%" alt="TrenchBroom module tests for Blazium Engine"></p>

**TrenchBroom:** Quake-style level workflow: FGD entity definitions, .map, palette and WAD files, plus TrenchBroom and NetRadiant configs.

Main classes: `QuakeMapFile`, `BlaziumFGDFile`, `QuakeWadFile`.

## Watch it run

<a href="https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-trenchbroom-walkthrough.mp4"><img src=".github/readme/results.png" width="100%" alt="The TrenchBroom tests running on Blazium 0.9.83"></a>

Recorded on 2026-12-19 with the released Blazium 0.9.83 editor for Windows (Godot 4.8 line): **26 tests, 375 checks, none failing.** [Watch the walkthrough](https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-trenchbroom-walkthrough.mp4) (28 s). It shows the test files, the code of one test and the real run, with nothing typed by hand.

> **Known issue:** Every test passes on 0.9.83. The engine then crashes while shutting down, after the summary is printed, so the process exit code is not 0. That exit crash is being followed up.

Run the same tests yourself from this folder. The [Blazium CLI](https://blazium.app/download/cli) downloads the exact editor version and gives you its path, so you test on the same build as the recording:

```bash
blazium-cli install 0.9.83
"$(blazium-cli editors path 0.9.83)" --headless --editor --path . -s run_tests.gd
```

In PowerShell:

```powershell
blazium-cli install 0.9.83
& (blazium-cli editors path 0.9.83) --headless --editor --path . -s run_tests.gd
```

To try another build, install it by version number (`blazium-cli install <version>`) and pass that number to `editors path`. `blazium-cli editors` lists what you have installed.

`--editor` is needed because the module registers editor-only classes.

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
