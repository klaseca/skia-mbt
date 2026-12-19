# klaseca/skia-sys

Generated low-level native MoonBit bindings to the C API provided by mono/skia's
SkiaSharp native library. Application code should normally use the safer
`klaseca/skia` module instead.

This module exposes C-shaped functions and types for the native backend. Opaque
resources configured by the binding generator use finalizer-backed wrappers;
value structs are represented by generated MoonBit values and matching C ABI
helpers.

`Surfaceprops` is an owned resource with a finalizer. `surface_get_props` returns
a dependent view that retains the native surface; releasing that view does not
delete the surface's embedded properties. This allows copying properties into a
new surface even after the original MoonBit surface handle is disposed.

`Colorspace` and ICC profile handles currently follow the C API's explicit
ownership rules. Release color-space references with `colorspace_unref` and ICC
profiles with `colorspace_icc_profile_delete`. Surface creation retains its own
color-space reference; an `Imageinfo` value only borrows the pointer it contains.

## Native dependency

Follow the [installation instructions](https://github.com/klaseca/skia-mbt#installation)
to build Skia once for the application. To use an existing installation, set
`SKIA_PATH` to the absolute directory containing `include/c/sk_types.h` and the `libSkiaSharp` library
under `out/<system>/<architecture>/release`. That path takes precedence
over the project install.

The repository release matching this package pins the compatible checkout and
documents how to build it in the
[building guide](https://github.com/klaseca/skia-mbt/blob/main/docs/building-skia.md).
The native prebuild hook requires Node.js and reports the exact missing path
before compilation starts.

The hook reads the build environment directly from environment variables,
including `MOON_HOST_OS` and `MOON_HOST_ARCH` supplied by MoonBit. These select
the native library layout for the host, not a cross-compilation target. Compiler
and linker configuration is emitted as JSON to standard output.

On Windows the application loads the project DLL automatically. For a manual
`SKIA_PATH` installation, place the matching `libSkiaSharp.dll` beside the
executable or add its directory to `PATH`. Linux and macOS builds use the
runtime search path emitted by the native build hook.

Files ending in `_gen.mbt` and `_stub_gen.c` are generated and must not be
edited manually. Binding contributors should use the generator command from the
[repository](https://github.com/klaseca/skia-mbt).
