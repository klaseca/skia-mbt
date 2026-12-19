# Skia bindings for MoonBit

[![Mooncakes Version](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fmooncakes.io%2Fapi%2Fv0%2Fmanifest%2Fklaseca%2Fskia&query=version&prefix=v&label=skia&color=d08700)](https://mooncakes.io/docs/klaseca/skia)
[![Mooncakes Version](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fmooncakes.io%2Fapi%2Fv0%2Fmanifest%2Fklaseca%2Fskia-sys&query=version&prefix=v&label=skia-sys&color=d08700)](https://mooncakes.io/docs/klaseca/skia-sys)

This repository contains MoonBit bindings and native setup for the Skia C API.

- `klaseca/skia` is the small, safe high-level API used by applications.
- `klaseca/skia-sys` contains generated low-level bindings to Skia's C API.
- `klaseca/skia-setup` prepares Skia in the application build directory.

The bindings target the native backend.

Use the MoonBit compiler version recorded in [`.moonbit-version`](.moonbit-version).

## Installation

Run this command in the application module containing `moon.mod`. From a
workspace root, use `moon -C <member> add klaseca/skia` instead.

```sh
moon add klaseca/skia
```

`klaseca/skia-sys` is pulled in transitively. Use it directly only when the
high-level API does not expose the required Skia operation.

### Build Skia from source

Install Node.js and the prerequisites in the [build guide](docs/building-skia.md).
Run the setup command once from
the directory containing `moon.work` for a workspace or `moon.mod` for a standalone
application.

```sh
moonx klaseca/skia-setup/cmd
moon build
moon test
moon run .
```

Setup fetches the pinned mono/skia revision, runs GN and Ninja, and records
the result under `_build/.artifacts/skia` for later Moon invocations. The
Windows build includes Direct3D 12 support. Pass the same `--target-dir` to
setup and Moon when using a custom build directory. Use `--offline` to reuse
a completed installation matching the current recipe and toolchain settings.
The project build hook and `--stage` require the exact pinned revision. Run setup again
after updating the bindings.

To package the application, run the setup command again with `--stage dist` to
export the currently selected runtime library. Use the same `--target-dir` as
the build.

### Recover a damaged installation

> **Warning:** `moon clean` removes the Skia installation and its cached build
> under `_build/.artifacts/skia`. After cleaning, run `moonx klaseca/skia-setup/cmd`
> to fetch and rebuild Skia. `--reinstall` requires the cached build.

Use `moonx klaseca/skia-setup/cmd --reinstall` to restore files from the
selected local build even if the current compiler settings have changed.
This skips downloads and compilation. Use `--refresh` for a fresh checkout
and full rebuild if the cache itself is damaged.
After updating the bindings or setup package, run ordinary setup first.
See the [setup options](modules/skia-setup/README.md) for details.

### Use an existing build

Set `SKIA_PATH` to the absolute path where you unpacked or installed a
compatible binary build with matching headers. Its directory has the
following layout.

```text
<SKIA_PATH>/include/c/sk_types.h
<SKIA_PATH>/out/<system>/<architecture>/release/libSkiaSharp.*
```

`<system>` is `windows`, `linux`, or `macos`; supported architecture names are
`x64`, `arm64`, `x86`, and `arm` where supported by the host.

```sh
# Linux and macOS
export SKIA_PATH=/absolute/path/to/skia
moon build
```

```powershell
# Windows PowerShell
$env:SKIA_PATH = "C:\Libraries\skia"
$env:PATH = "$env:SKIA_PATH\out\windows\x64\release;$env:PATH"
moon build
```

On Windows, `libSkiaSharp.dll` must also be discoverable through `PATH` when an
executable starts. Linux and macOS builds embed a runtime search path to the
selected release directory.

The native build hook requires Node.js. A missing or incompatible dependency is
reported during the MoonBit prebuild step with the exact header or library path
that was checked.

The hook reads the build environment directly from environment variables.
MoonBit supplies `MOON_HOST_OS` and `MOON_HOST_ARCH` to select the native library
layout. These identify the host; cross-compilation is not currently supported.

## Using the high-level API

`GlContext` wraps Skia Ganesh for a native OpenGL context created by the host
(for example, SDL). `context.surface(width~, height~)` wraps the current window
framebuffer, using physical pixel dimensions; `context.flush()` submits work
before the host swaps buffers. Native Skia must be built with Ganesh/OpenGL
support, as enabled by this repository's build script.

Hosts can pass their native GL procedure loader to `GlContext(loader=...)`
while the context is current. This lets Skia use the host's context API,
including EGL contexts on Wayland.

GPU contexts require explicit `dispose()` while their native OpenGL context is
current on the creating thread. Dispose GPU surfaces before the Skia context,
then destroy the native context and window. A framebuffer resize requires a new
surface. `GlSurface.read_pixels()` is available for screenshots and validation;
ordinary GPU presentation needs no readback.

`ImageInfo` describes dimensions, pixel format, alpha and color space.
`Surface.raster(info)` creates CPU storage; `GlContext.render_target(info, ...)`
and `D3d12Context.render_target(info, ...)` create independent GPU targets, with
sample count, origin, budgeting and mipmaps selected by the caller. These targets
can be used for editor layers, image composition and cached graphics without a UI
framework. A compatible `make_surface(width~, height~)` inherits the source's
format and backend options; `make_surface_with_info(info)` selects another format.
`surface.draw(canvas, paint, x?, y?, sampling?)` composites the result without CPU
readback. See the [offscreen surface examples](modules/skia/README.mbt.md#offscreen-surfaces).

Raster surfaces, paints, fonts and other owned handles have MoonBit finalizers.
Use `dispose()` when
deterministic native resource release matters:

```mbt nocheck
let surface = try! @skia.Surface(width=640, height=360)
defer surface.dispose()

let paint = @skia.Paint()
defer paint.dispose()

let typeface = try! @skia.Typeface::default()
defer typeface.dispose()

let font = try! @skia.Font(typeface, size=32.0)
defer font.dispose()

surface.canvas().draw_text(b"MoonBit + Skia", x=48.0, y=96.0, font, paint)
try! surface.write_png(b"out.png")
```

`dispose()` is idempotent. It releases the native resource immediately; the
finalizer is the fallback for resources that are not disposed explicitly. Do
not call methods on an owned resource after disposing it.

`Canvas` is a dependent view returned by `Surface::canvas()`. It does not own or
destroy the native canvas, but its generated wrapper retains the underlying
surface for as long as the canvas remains reachable. It therefore has no
`dispose()` method.

`Typeface::default()` selects the platform's default typeface. Reuse the same
typeface when creating fonts of different sizes; each `Font` retains its native
typeface independently.

### Pixel readback

For SDL-style window rendering, read the raster surface into a reusable BGRA8888
premultiplied pixel buffer. A `PixelBuffer` can only be created through its
checked constructor; its fields are readable but cannot be replaced.

```mbt nocheck
let pixels = try! @skia.PixelBuffer(width=640, height=360)

// In the render loop, after drawing:
try! surface.read_pixels_into(pixels)

// Upload `pixels.data` with pitch `pixels.row_bytes`.
```

`read_pixels_into` verifies the dimensions, row stride, and backing storage
before passing the buffer to Skia.

## Building the native dependency from source

This repository pins the compatible mono/skia checkout. Build it locally after
cloning; the command selects the current operating system and architecture on
Windows, Linux, and macOS:

```sh
git submodule update --init --recursive
python modules/skia-setup/build-support/build_skia.py
```

The output already follows the `SKIA_PATH` layout described above. See
[Building Skia](docs/building-skia.md) for platform prerequisites and
incremental rebuild options.

Set `SKIA_PATH` as shown above, then run the native checks and drawing example
from the repository root. On Windows, also add the release directory to
`PATH`:

```sh
moon check --target native
moon test --target native
moon run examples/drawing --target native
```

The drawing example writes `skia-drawing.png`.

## Regenerating low-level bindings

Binding generation requires Node.js. Install the pinned
`moonbit-bindgen` dependency and run the project-owned Skia adapter:

```sh
npm install
npm run bindgen
```

The adapter reads `bindgen/skia_sys.config.ts` and writes generated MoonBit and
C files into `modules/skia-sys/src`. Generated files have `_gen.mbt` or
`_stub_gen.c` suffixes and must not be edited manually.

To update the pinned Skia revision, update the `externals/skia` submodule and
run `npm run bindgen`. It records the checked-out revision in
`modules/skia-setup/revision_gen.mbt` and `modules/skia-sys/src/skia_revision_gen.json`.

The following generated metadata is kept in version control:

- `modules/skia-sys/src/.bindgen.json` records files owned by the generator so
  stale generated files can be removed safely.
- `bindgen/skia.skipped.json` records C declarations that the current binding
  model cannot generate yet.

After changing the configuration or generator, review generated changes and
run:

```sh
moon info
moon fmt
moon test --target native
```
