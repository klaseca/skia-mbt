# Building Skia

For applications using the bindings, see the
[one-command source build](../README.md#build-skia-from-source).
The command below builds the pinned submodule for development in this repository.

The build command supports native Windows, Linux, and macOS hosts. It detects
the host architecture, synchronizes Skia's source dependencies, generates the
GN build, and invokes Ninja for the `SkiaSharp` shared library.

## Prerequisites

All platforms require:

- Git
- Python 3.10 or newer

Platform toolchains:

- Windows: Visual Studio 2022 with the Desktop development with C++ workload.
  LLVM with `clang-cl` and `lld-link` is strongly recommended. The build command
  initializes the Visual Studio environment through `vswhere` and automatically
  selects LLVM when found on `PATH` or in the Visual Studio LLVM installation.
  Without LLVM it uses MSVC and prints a performance advisory. Running it from
  an existing Developer shell also works.
- Linux: Clang, a C++20 standard library, and development headers for
  Fontconfig, OpenGL, and X11.
- macOS: Xcode command-line tools.

## Build

From the repository root:

```sh
git submodule update --init --recursive
python modules/skia-setup/build-support/build_skia.py
```

The build is incremental. To regenerate and compile without synchronizing
Skia's source dependencies again:

```sh
python modules/skia-setup/build-support/build_skia.py --skip-deps
```

On Windows, add `--d3d12` to enable Direct3D 12 alongside OpenGL:

```powershell
python modules/skia-setup/build-support/build_skia.py --skip-deps --d3d12
```

This build includes the C++ bridge that submits the Skia frame with its back
buffer in the state expected by DXGI presentation.

To remove the current host's output directory before building:

```sh
python modules/skia-setup/build-support/build_skia.py --clean
```

The script has no dependency on the MoonBit project layout. When it is placed
outside this repository, pass the checkout explicitly with `--skia-dir`; an
external depot_tools checkout can be selected with `--depot-tools-dir` or the
`DEPOT_TOOLS` environment variable.

On Windows, set `CLANG_WIN` to explicitly select an LLVM installation directory.
It must contain `bin/clang-cl.exe` and `bin/lld-link.exe`; an invalid explicit
path is reported as an error. Leave `CLANG_WIN` unset for automatic discovery
with an MSVC fallback. Rebuilding an existing MSVC build after LLVM is installed
switches it to Clang automatically.

Skia uses Clang's vector extensions for CPU rendering. Its
[build documentation](https://skia.org/docs/user/build/#highly-recommended-build-with-clang-cl)
strongly recommends `clang-cl` on Windows: MSVC builds can render translucent
fills and other CPU operations substantially more slowly.

The generated release library is stored under:

```text
externals/skia/out/<system>/<architecture>/release
```

The system component is `windows`, `linux`, or `macos`. The resulting checkout
has the complete layout consumed by the MoonBit package:

```text
externals/skia/include/c/sk_types.h
externals/skia/out/<system>/<architecture>/release/libSkiaSharp.*
```

Before running MoonBit commands, set the absolute `SKIA_PATH` environment
variable to the Skia root:

```sh
# Linux and macOS
export SKIA_PATH=/absolute/path/to/skia-mbt/externals/skia
```

```powershell
# Windows PowerShell
$env:SKIA_PATH = "C:\absolute\path\to\skia-mbt\externals\skia"
```

The build hook uses the host system and architecture to select the matching
library under that root.

On Windows, the resulting `libSkiaSharp.dll` must be discoverable when running
a native executable. Add the current host's output directory to `PATH` for the
shell that runs `moon test` or `moon run`:

```powershell
$env:PATH = "$env:SKIA_PATH\out\windows\x64\release;$env:PATH"
```

Replace `x64` when building for another architecture. Linux and macOS builds
receive a runtime search path through the MoonBit link configuration.

Headers and the library are resolved from the same `SKIA_PATH` root so
incompatible installations cannot be mixed accidentally. A separately prepared
dependency can be used only if it reproduces the same `include/c` and
`out/<system>/<architecture>/release` layout.

## Updating the setup module

Edit the Python and C++ sources in `modules/skia-setup/build-support/`.
Moon embeds them automatically when building or packaging `skia-setup`.
Commit changes to `build_script_gen.mbt` and `d3d12_source_gen.mbt` alongside
the corresponding sources. Both the CLI and application scripts can run from
the compiled WASM without the source checkout.
