///|
test "compatible surfaces have independent contents and draw through the destination canvas" {
  let source = @skia.Surface(width=8, height=6)
  defer source.dispose()
  source.canvas().clear(@skia.Color(a=255, r=200, g=20, b=40))
  let destination = source.make_surface(width=12, height=10)
  defer destination.dispose()
  destination.canvas().clear(@skia.Color(a=0, r=0, g=0, b=0))
  let paint = @skia.Paint()
  defer paint.dispose()
  source.draw(destination.canvas(), paint, x=2.0, y=3.0)
  let pixels = destination.read_pixels()
  assert_eq(pixels.data[0:4], b"\x00\x00\x00\x00")
  let offset = (3 * 12 + 2) * 4
  assert_eq(pixels.data[offset:offset + 4], b"\x28\x14\xc8\xff")
  assert_eq(source.read_pixels().data[0:4], b"\x28\x14\xc8\xff")
}

///|
test "compatible raster surfaces inherit RGB565 instead of falling back to BGRA8" {
  let info = @skia.ImageInfo(
    width=4,
    height=3,
    color_type=@sys.RGB_565_SK_COLORTYPE,
    alpha_type=@sys.OPAQUE_SK_ALPHATYPE,
  )
  let source = @skia.Surface::raster(info)
  let resized = source.make_surface(width=6, height=5)
  defer resized.dispose()
  source.dispose()
  let color = @skia.Color(a=255, r=101, g=107, b=113)
  resized.canvas().clear(color)
  let reference = @skia.Surface::raster(
    @skia.ImageInfo(
      width=6,
      height=5,
      color_type=@sys.RGB_565_SK_COLORTYPE,
      alpha_type=@sys.OPAQUE_SK_ALPHATYPE,
    ),
  )
  defer reference.dispose()
  reference.canvas().clear(color)
  let bgra = @skia.Surface(width=6, height=5)
  defer bgra.dispose()
  bgra.canvas().clear(color)
  assert_eq(resized.read_pixels().data, reference.read_pixels().data)
  assert_false(resized.read_pixels().data == bgra.read_pixels().data)
  assert_eq((resized.width(), resized.height()), (6, 5))
  let converted = resized.make_surface_with_info(
    @skia.ImageInfo(width=2, height=2),
  )
  defer converted.dispose()
  converted.canvas().clear(color)
  assert_eq(converted.read_pixels().data[0:4], bgra.read_pixels().data[0:4])
  // A temporary parent may be collected before the derived surface is used.
  let temporary = @skia.Surface::raster(info).make_surface(width=6, height=5)
  defer temporary.dispose()
  temporary.canvas().clear(color)
  assert_eq(temporary.read_pixels().data, reference.read_pixels().data)
}

///|
test "explicit float surface format converts readback and validates raster stride" {
  let surface = @skia.Surface::raster(
    @skia.ImageInfo(width=3, height=2, color_type=@sys.RGBA_F16_SK_COLORTYPE),
    row_bytes=32,
  )
  defer surface.dispose()
  surface.canvas().clear(@skia.Color(a=255, r=200, g=20, b=40))
  let readback = surface.read_pixels()
  assert_eq((readback.width, readback.height, readback.row_bytes), (3, 2, 12))
  assert_eq(readback.data[0:4], b"\x28\x14\xc8\xff")
  let invalid = try {
    ignore(
      @skia.Surface::raster(
        @skia.ImageInfo(
          width=3,
          height=2,
          color_type=@sys.RGBA_F16_SK_COLORTYPE,
        ),
        row_bytes=8,
      ),
    )
    false
  } catch {
    SurfaceCreateFailed(width=3, height=2) => true
    error => raise error
  }
  assert_true(invalid)
}

///|
test "surface draw accepts explicit filtering with different pixel output" {
  let source = @skia.Surface(width=2, height=1)
  defer source.dispose()
  let paint = @skia.Paint()
  defer paint.dispose()
  source.canvas().clear(@skia.Color(a=255, r=255, g=0, b=0))
  paint.set_color(@skia.Color(a=255, r=0, g=0, b=255))
  source
  .canvas()
  .draw_round_rect(@skia.Rect(left=1, top=0, right=2, bottom=1), 0, 0, paint)
  paint.set_color(@skia.Color(a=255, r=255, g=255, b=255))
  let nearest = @skia.Surface(width=8, height=4)
  defer nearest.dispose()
  nearest.canvas().scale(4, 4)
  source.draw(nearest.canvas(), paint)
  let linear = @skia.Surface(width=8, height=4)
  defer linear.dispose()
  linear.canvas().scale(4, 4)
  source.draw(
    linear.canvas(),
    paint,
    sampling=@sys.SamplingOptions(
      0,
      false,
      @sys.CubicResampler(0, 0),
      @sys.LINEAR_SK_FILTER_MODE,
      @sys.NONE_SK_MIPMAP_MODE,
    ),
  )
  assert_false(nearest.read_pixels().data == linear.read_pixels().data)
}

///|
test "compatible surfaces retain linear color space after releasing parent and caller references" {
  let space = @sys.colorspace_new_srgb_linear()
  let source = @skia.Surface::raster(
    @skia.ImageInfo(width=3, height=2, color_space=space),
  )
  let child = source.make_surface(width=3, height=2)
  source.dispose()
  @sys.colorspace_unref(space)
  defer child.dispose()
  let grandchild = child.make_surface(width=3, height=2)
  defer grandchild.dispose()
  let reference_space = @sys.colorspace_new_srgb_linear()
  defer @sys.colorspace_unref(reference_space)
  let reference = @skia.Surface::raster(
    @skia.ImageInfo(width=3, height=2, color_space=reference_space),
  )
  defer reference.dispose()
  let legacy = @skia.Surface(width=3, height=2)
  defer legacy.dispose()
  let paint = @skia.Paint()
  defer paint.dispose()
  paint.set_color(@skia.Color(a=128, r=0, g=0, b=0))
  for surface in [child, grandchild, reference, legacy] {
    surface.canvas().clear(@skia.Color(a=255, r=255, g=255, b=255))
    surface
    .canvas()
    .draw_round_rect(@skia.Rect(left=0, top=0, right=3, bottom=2), 0, 0, paint)
  }
  assert_eq(child.read_pixels().data, reference.read_pixels().data)
  assert_eq(grandchild.read_pixels().data, reference.read_pixels().data)
  // Readback without a destination color space exposes the stored components.
  // Drawing into sRGB makes the source's linear interpretation observable.
  let srgb = @sys.colorspace_new_srgb()
  defer @sys.colorspace_unref(srgb)
  let converted = @skia.Surface::raster(
    @skia.ImageInfo(width=3, height=2, color_space=srgb),
  )
  defer converted.dispose()
  let unconverted = @skia.Surface::raster(
    @skia.ImageInfo(width=3, height=2, color_space=srgb),
  )
  defer unconverted.dispose()
  paint.set_color(@skia.Color(a=255, r=255, g=255, b=255))
  child.draw(converted.canvas(), paint)
  legacy.draw(unconverted.canvas(), paint)
  assert_false(converted.read_pixels().data == unconverted.read_pixels().data)
}
