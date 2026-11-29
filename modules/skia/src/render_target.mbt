///|
priv struct GpuSurfaceOptions {
  samples : Int32
  origin : Int32
  budgeted : Bool
  mipmapped : Bool
}

///|
/// Allocate a GPU surface independently of a window framebuffer. The context
/// must remain current/alive until the surface is disposed. Unsupported formats
/// or sample counts are reported as creation failures, without a CPU fallback.
pub fn GlContext::render_target(
  self : Self,
  info : ImageInfo,
  samples~ : Int32 = 0,
  origin~ : Int32 = @sys.TOP_LEFT_GR_SURFACE_ORIGIN,
  budgeted~ : Bool = true,
  mipmapped~ : Bool = false,
  properties? : @sys.Surfaceprops,
) -> Surface raise SkiaError {
  guard self.raw.val is Some(context) &&
    !@sys.gr_direct_context_is_abandoned(context) else {
    raise GlContextAbandoned
  }
  create_gpu_surface(
    context.as_recording_context(),
    info,
    { samples, origin, budgeted, mipmapped, },
    properties?,
  )
}

///|
/// Create an independent GPU surface on this device/queue. Dispose it before
/// disposing the context. Pixel format and GPU allocation options are explicit.
pub fn D3d12Context::render_target(
  self : Self,
  info : ImageInfo,
  samples~ : Int32 = 0,
  origin~ : Int32 = @sys.TOP_LEFT_GR_SURFACE_ORIGIN,
  budgeted~ : Bool = true,
  mipmapped~ : Bool = false,
  properties? : @sys.Surfaceprops,
) -> Surface raise SkiaError {
  guard self.raw is Some(context) &&
    !@sys.gr_direct_context_is_abandoned(context) else {
    raise D3d12ContextAbandoned
  }
  create_gpu_surface(
    context.as_recording_context(),
    info,
    { samples, origin, budgeted, mipmapped, },
    properties?,
  )
}

///|
fn create_gpu_surface(
  context : @sys.GrRecordingContext,
  info : ImageInfo,
  options : GpuSurfaceOptions,
  properties? : @sys.Surfaceprops,
) -> Surface raise SkiaError {
  info.validate()
  guard options.samples >= 0 else {
    raise InvalidSurfaceSampleCount(samples=options.samples)
  }
  guard options.origin == @sys.TOP_LEFT_GR_SURFACE_ORIGIN ||
    options.origin == @sys.BOTTOM_LEFT_GR_SURFACE_ORIGIN else {
    raise InvalidSurfaceOrigin(origin=options.origin)
  }
  let limit = @sys.gr_recording_context_max_render_target_size(context)
  guard info.width <= limit && info.height <= limit else {
    raise InvalidSurfaceSize(width=info.width, height=info.height)
  }
  let props = properties.unwrap_or_else(() => @sys.surfaceprops_new(0, 0))
  defer (if properties is None { @sys.surfaceprops_delete(props) })
  let raw = @sys.surface_new_render_target(
    context,
    options.budgeted,
    info.to_sys(),
    options.samples,
    options.origin,
    props,
    options.mipmapped,
  )
  guard !raw.is_null() else {
    raise SurfaceCreateFailed(width=info.width, height=info.height)
  }
  { raw, info, gpu: Some(options), }
}
