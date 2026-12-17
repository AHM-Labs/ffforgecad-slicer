# Third-Party Notices & Combined Work Attribution

The native `libcuraengine_cli.so` binary built by this repository and bundled as an isolated subprocess in **FFForgeCAD** combines:

- **Ultimaker CuraEngine 4.13.1** (`AGPLv3`) — https://github.com/Ultimaker/CuraEngine
- **Clipper (Polyclipping)** (`BSL-1.0`, bundled in CuraEngine) — http://www.angusj.com/delphi/clipper.php
- **RapidJSON v1.1.0** (`MIT`) — https://github.com/Tencent/rapidjson
- **stb** (`MIT` / Public Domain, commit `d5d052c806eee2ca1f858cb58b2f062d9fa25b90`) — https://github.com/nothings/stb
- **Ultimaker Cura 4.13.1 Definitions** (`fdmprinter.def.json`, `fdmextruder.def.json`, `LGPLv3`) — https://github.com/Ultimaker/Cura

As a combined work, `libcuraengine_cli.so` and the reproducible Docker + Android NDK r27c build toolchain in this repository are licensed under the **GNU Affero General Public License v3.0** (see [LICENSE](./LICENSE)).
