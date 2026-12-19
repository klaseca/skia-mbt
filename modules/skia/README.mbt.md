# klaseca/skia

High-level native MoonBit bindings for the C API provided by mono/skia's
SkiaSharp native library.

## Native dependency

Install Node.js and the prerequisites in the
[building guide](https://github.com/klaseca/skia-mbt/blob/main/docs/building-skia.md).
Add the dependency from the application module containing `moon.mod`.
From a workspace root, use `moon -C <member> add klaseca/skia` instead.

```sh
moon add klaseca/skia
```

Run setup from the workspace root containing `moon.work` or from the
standalone application root containing `moon.mod`.

```sh
moonx klaseca/skia-setup/cmd
```

The build hook finds the pinned SkiaSharp installation under
`_build/.artifacts/skia`. On Windows the application loads the project DLL
without changes to `PATH`. To distribute it, run the setup command again with
`--stage dist` and place the executable in `dist`.

An explicit `SKIA_PATH` overrides the project installation. See the
[installation guide](https://github.com/klaseca/skia-mbt#installation)
for the expected directory layout and runtime configuration.

## Usage

For GPU rendering, first create and make current a native OpenGL context in the
window host. The native Skia build must include Ganesh/OpenGL support.

```mbt nocheck
let context = try! @skia.GlContext()
defer context.dispose()
let surface = try! context.surface(width=640, height=360)
defer surface.dispose()
surface.canvas().clear(@skia.Color(a=255, r=255, g=255, b=255))
try! context.flush()
// The host now swaps its native window buffers.
```

Surface dimensions are physical pixels and must match the native framebuffer.
Recreate the surface after resize. GPU surface/context disposal must happen
explicitly, with the native OpenGL context current on the creating thread;
dispose surfaces before the Skia context, then destroy the native context.
`GlSurface.read_pixels()` is for screenshots and validation, not presentation.

## Offscreen surfaces

Use `Surface(width~, height~)` for a BGRA8 premultiplied CPU surface. For another
format, pass an `ImageInfo` to `Surface::raster`. Color and alpha constants come
from `klaseca/skia-sys`, imported here as `@sys`:

```mbt check
///|
test "compose an RGB565 layer on a BGRA8 image" {
  let layer = @skia.Surface::raster(
    @skia.ImageInfo(
      width=64,
      height=48,
      color_type=@sys.RGB_565_SK_COLORTYPE,
      alpha_type=@sys.OPAQUE_SK_ALPHATYPE,
    ),
  )
  defer layer.dispose()
  layer.canvas().clear(@skia.Color(a=255, r=80, g=120, b=200))
  let output = @skia.Surface(width=128, height=96)
  defer output.dispose()
  output.canvas().clear(@skia.Color(a=0, r=0, g=0, b=0))
  let paint = @skia.Paint()
  defer paint.dispose()
  layer.draw(output.canvas(), paint, x=16.0, y=12.0)
  let pixels = output.read_pixels()
  assert_eq(pixels.data[0:4], b"\x00\x00\x00\x00")
  assert_eq(pixels.data[(12 * 128 + 16) * 4 + 3], b'\xff')
}
```

`Surface::raster(info, row_bytes?, properties?)` allocates CPU storage. A zero
`row_bytes` lets Skia choose the minimum stride for the requested format.
`properties` accepts a `skia-sys.Surfaceprops`; the native surface copies its
flags and pixel geometry, so the supplied properties can be disposed afterwards.

`GlContext::render_target` and `D3d12Context::render_target` allocate GPU storage
without first wrapping a window framebuffer. They accept `ImageInfo` and optional
`samples`, `origin`, `budgeted`, `mipmapped` and `properties`. For example, with an
already initialized GPU context:

```mbt nocheck
let layer = context.render_target(
  @skia.ImageInfo(width=512, height=512, color_type=@sys.RGBA_F16_SK_COLORTYPE),
  samples=4,
  origin=@sys.TOP_LEFT_GR_SURFACE_ORIGIN,
  budgeted=false,
)
defer layer.dispose()
```

Unsupported formats or allocation options raise an error. GPU allocation does
not silently switch to CPU. GPU surfaces must be disposed before their graphics
context; OpenGL also requires that native context to be current.

Both `Surface` and `GlSurface` provide `make_surface(width~, height~)`. The new
surface has independent pixels and inherits the source's format, alpha, color
space, surface properties and backend. GPU sample count, origin, budgeting and
mipmap choices are inherited. Use `make_surface_with_info(info)` to select a new
size or format while preserving the backend and its options. Raster row padding
is not inherited; Skia chooses the new surface's stride.

`surface.draw(canvas, paint, x?, y?, sampling?)` draws on another canvas, following
its transform and clip. `sampling` accepts `skia-sys.SamplingOptions` for nearest,
linear or cubic filtering. GPU-to-GPU drawing within a context needs no CPU
readback. These operations support editor layers, image composition and reusable
graphics independently of a UI framework.

`ImageInfo.color_space` accepts a borrowed `skia-sys.Colorspace`. Those low-level
handles are managed explicitly with `colorspace_ref`/`colorspace_unref`. Keep the
pointer valid whenever its ImageInfo is used; each created native surface retains
its own reference. `surface.read_pixels()` converts any supported surface format
to a tightly packed BGRA8 premultiplied `PixelBuffer`. `Surface::row_bytes()`
describes this readback layout, not native CPU row padding or GPU texture pitch.

## Resource lifetime

Raster surfaces, paints, fonts and other owned handles have native finalizers.
Call `dispose()` when deterministic
release matters and do not use a resource after disposing it.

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

`Canvas` is a dependent view. It does not own the native canvas and retains its
surface for as long as the view remains reachable.

`Typeface::default()` selects the platform default. One typeface can be reused
to create multiple fonts and can be disposed after they have been created.
