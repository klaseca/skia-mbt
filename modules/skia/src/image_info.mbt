///|
/// Pixel dimensions and format for raster and GPU surfaces. Color/alpha types
/// use the constants from skia-sys. Color-space pointers are borrowed: keep them
/// valid whenever this description is used. Each created native surface retains
/// its own reference, independent of the caller's color-space reference.
pub struct ImageInfo {
  width : Int32
  height : Int32
  color_type : Int32
  alpha_type : Int32
  color_space : @sys.Colorspace?
}

///|
pub fn ImageInfo::ImageInfo(
  width~ : Int32,
  height~ : Int32,
  color_type~ : Int32 = @sys.BGRA_8888_SK_COLORTYPE,
  alpha_type~ : Int32 = @sys.PREMUL_SK_ALPHATYPE,
  color_space? : @sys.Colorspace,
) -> ImageInfo {
  { width, height, color_type, alpha_type, color_space, }
}

///|
fn ImageInfo::to_sys(self : Self) -> @sys.Imageinfo {
  @sys.Imageinfo(
    self.color_space.unwrap_or(null_color_space(@sys.Pointer::null())),
    self.width,
    self.height,
    self.color_type,
    self.alpha_type,
  )
}

///|
fn null_color_space(pointer : @sys.Pointer) -> @sys.Colorspace = "%identity"

///|
fn ImageInfo::resized(self : Self, width : Int32, height : Int32) -> ImageInfo {
  { ..self, width, height, }
}

///|
fn ImageInfo::validate(self : Self) -> Unit raise SkiaError {
  // Surface readback uses packed BGRA8, whose row stride must fit Int32.
  guard self.width > 0 && self.height > 0 && self.width <= @int.MAX_VALUE / 4 else {
    raise InvalidSurfaceSize(width=self.width, height=self.height)
  }
}
