///|
pub struct PixelBuffer {
  data : Bytes
  width : Int32
  height : Int32
  row_bytes : Int32
}

///|
pub fn PixelBuffer::PixelBuffer(
  width~ : Int32,
  height~ : Int32,
) -> PixelBuffer raise SkiaError {
  if width <= 0 || height <= 0 {
    raise InvalidPixelBufferSize(width~, height~)
  }
  if width > @int.MAX_VALUE / 4 {
    raise InvalidPixelBufferSize(width~, height~)
  }
  let row_bytes = width * 4
  if height > @int.MAX_VALUE / row_bytes {
    raise InvalidPixelBufferSize(width~, height~)
  }
  { data: Bytes::make(row_bytes * height, b'\x00'), width, height, row_bytes, }
}

///|
pub struct Surface {
  priv raw : @sys.Surface
  priv info : ImageInfo
  priv gpu : GpuSurfaceOptions?
}

///|
pub fn Surface::Surface(
  width~ : Int32,
  height~ : Int32,
) -> Surface raise SkiaError {
  Surface::raster(ImageInfo(width~, height~))
}

///|
/// Allocate CPU pixels with an explicit format. A zero row_bytes lets Skia
/// choose the minimum valid stride for that format. Properties are copied.
pub fn Surface::raster(
  info : ImageInfo,
  row_bytes~ : UInt64 = 0,
  properties? : @sys.Surfaceprops,
) -> Surface raise SkiaError {
  info.validate()
  let props = properties.unwrap_or_else(() => @sys.surfaceprops_new(0, 0))
  defer (if properties is None { @sys.surfaceprops_delete(props) })
  let raw = @sys.surface_new_raster(info.to_sys(), row_bytes, props)
  guard !raw.is_null() else {
    raise SurfaceCreateFailed(width=info.width, height=info.height)
  }
  { raw, info, gpu: None, }
}

///|
fn Surface::to_sys(self : Self) -> @sys.Surface {
  self.raw
}

///|
/// Allocate independent pixels, preserving the source's format, color space,
/// surface properties and CPU/GPU backend. GPU allocation options are inherited.
/// GPU surfaces must be disposed before their native graphics context.
pub fn Surface::make_surface(
  self : Self,
  width~ : Int32,
  height~ : Int32,
) -> Surface raise SkiaError {
  self.make_surface_with_info(self.info.resized(width, height))
}

///|
/// Create a surface on the same backend with a different size or pixel format.
/// GPU options and surface properties are inherited; unsupported combinations
/// fail rather than silently changing backend or falling back to BGRA8.
pub fn Surface::make_surface_with_info(
  self : Self,
  info : ImageInfo,
) -> Surface raise SkiaError {
  make_compatible_surface(self.raw, self.gpu, info)
}

///|
fn make_compatible_surface(
  raw : @sys.Surface,
  gpu : GpuSurfaceOptions?,
  info : ImageInfo,
) -> Surface raise SkiaError {
  // This dependent view retains the native parent while its context, color
  // space and embedded properties are borrowed by the new allocation.
  let properties = @sys.surface_get_props(raw)
  match gpu {
    None => Surface::raster(info, properties~)
    Some(options) =>
      create_gpu_surface(
        @sys.surface_get_recording_context(raw),
        info,
        options,
        properties~,
      )
  }
}

///|
/// Draw this surface without reading pixels back to the CPU. Coordinates use
/// the destination canvas transform. Paint controls alpha and compositing.
pub fn Surface::draw(
  self : Self,
  canvas : Canvas,
  paint : Paint,
  x~ : Float = 0.0,
  y~ : Float = 0.0,
  sampling? : @sys.SamplingOptions,
) -> Unit {
  match sampling {
    None => @sys.surface_draw(self.raw, canvas.raw, x, y, paint.to_sys())
    Some(sampling) =>
      @sys.surface_draw_with_sampling(
        self.raw,
        canvas.raw,
        x,
        y,
        sampling,
        paint.to_sys(),
      )
  }
}

///|
pub fn Surface::canvas(self : Self) -> Canvas {
  Canvas::from_sys(@sys.surface_get_canvas(self.to_sys()))
}

///|
pub fn Surface::width(self : Self) -> Int32 {
  self.info.width
}

///|
pub fn Surface::height(self : Self) -> Int32 {
  self.info.height
}

///|
/// Stride of the tightly packed BGRA8 buffer returned by read_pixels, which
/// converts from the surface format. This is not a GPU texture's native pitch.
pub fn Surface::row_bytes(self : Self) -> Int32 {
  self.info.width * 4
}

///|
pub fn Surface::read_pixels(self : Self) -> PixelBuffer raise SkiaError {
  let buffer = PixelBuffer(width=self.info.width, height=self.info.height)
  self.read_pixels_into(buffer)
  buffer
}

///|
pub fn Surface::read_pixels_into(
  self : Self,
  buffer : PixelBuffer,
) -> Unit raise SkiaError {
  if buffer.width != self.info.width ||
    buffer.height != self.info.height ||
    buffer.row_bytes < self.row_bytes() ||
    buffer.data.length() / buffer.row_bytes < buffer.height {
    raise InvalidPixelBufferSize(width=buffer.width, height=buffer.height)
  }
  let info = @sys.imageinfo_bgra8888_premul(self.info.width, self.info.height)
  if !@sys.surface_read_pixels(
      self.raw,
      info,
      buffer.data,
      buffer.row_bytes.to_uint64(),
      0,
      0,
    ) {
    raise SurfaceReadPixelsFailed
  }
}

///|
pub fn Surface::write_png(self : Self, path : Bytes) -> Unit raise SkiaError {
  let status = @sys.skia_write_surface_png(self.to_sys(), path)
  if status != 0 {
    raise WritePngFailed(status~)
  }
}

///|
pub fn Surface::dispose(self : Self) -> Unit {
  @sys.surface_unref(self.raw)
}
