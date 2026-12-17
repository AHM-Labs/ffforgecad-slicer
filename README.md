# FFForgeCAD Native Slicer (`libcuraengine_cli.so`)

Reproducible Docker + Android NDK r27c cross-compilation toolchain for **Ultimaker CuraEngine 4.13.1** (`arm64-v8a`), distributed under **AGPLv3** as the corresponding source repository for FFForgeCAD's isolated native slicer subprocess.

## Features
- Native `arm64-v8a` binary (`libcuraengine_cli.so`), 16 KB page-aligned (`-Wl,-z,max-page-size=16384`) for Android 15+ devices.
- Links only against Android Bionic (`libm.so`, `libdl.so`, `libc.so`) with `ANDROID_STL=c++_shared`.
- Includes `fdmprinter.def.json` and `fdmextruder.def.json` from Ultimaker Cura `4.13.1`.
- Executed by FFForgeCAD across a clean OS process boundary (`ProcessBuilder` in `CuraEngineRunner.kt`).

## Building (Windows PowerShell + Docker)

```powershell
.\build-curaengine.ps1
```

This builds the Docker NDK image, compiles & strips `libcuraengine_cli.so`, verifies ELF `NEEDED` libraries with `llvm-readelf`, and extracts the binary and definition JSONs.

## License
GNU Affero General Public License v3.0 — see [LICENSE](./LICENSE) and [NOTICE.md](./NOTICE.md).
