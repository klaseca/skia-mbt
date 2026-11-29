// Generated file. Do not edit by hand.

///|
pub extern "c" fn colorspace_ref(colorspace : Colorspace) = "moonbit_skia_colorspace_ref"

///|
pub extern "c" fn colorspace_unref(colorspace : Colorspace) = "moonbit_skia_colorspace_unref"

///|
pub extern "c" fn colorspace_new_srgb() -> Colorspace = "moonbit_skia_colorspace_new_srgb"

///|
pub extern "c" fn colorspace_new_srgb_linear() -> Colorspace = "moonbit_skia_colorspace_new_srgb_linear"

///|
pub extern "c" fn colorspace_new_cicp(colorPrimaries : Int32, transferCharacteristics : Int32) -> Colorspace = "moonbit_skia_colorspace_new_cicp"

///|
pub extern "c" fn colorspace_new_icc(profile : ColorspaceIccProfile) -> Colorspace = "moonbit_skia_colorspace_new_icc"

///|
pub extern "c" fn colorspace_to_profile(colorspace : Colorspace, profile : ColorspaceIccProfile) = "moonbit_skia_colorspace_to_profile"

///|
pub extern "c" fn colorspace_gamma_close_to_srgb(colorspace : Colorspace) -> Bool = "moonbit_skia_colorspace_gamma_close_to_srgb"

///|
pub extern "c" fn colorspace_gamma_is_linear(colorspace : Colorspace) -> Bool = "moonbit_skia_colorspace_gamma_is_linear"

///|
pub extern "c" fn colorspace_make_linear_gamma(colorspace : Colorspace) -> Colorspace = "moonbit_skia_colorspace_make_linear_gamma"

///|
pub extern "c" fn colorspace_make_srgb_gamma(colorspace : Colorspace) -> Colorspace = "moonbit_skia_colorspace_make_srgb_gamma"

///|
pub extern "c" fn colorspace_is_srgb(colorspace : Colorspace) -> Bool = "moonbit_skia_colorspace_is_srgb"

///|
pub extern "c" fn colorspace_equals(src : Colorspace, dst : Colorspace) -> Bool = "moonbit_skia_colorspace_equals"

///|
pub extern "c" fn colorspace_icc_profile_delete(profile : ColorspaceIccProfile) = "moonbit_skia_colorspace_icc_profile_delete"

///|
pub extern "c" fn colorspace_icc_profile_new() -> ColorspaceIccProfile = "moonbit_skia_colorspace_icc_profile_new"

///|
#borrow(buffer)
pub extern "c" fn colorspace_icc_profile_parse(buffer : Bytes, length : UInt64, profile : ColorspaceIccProfile) -> Bool = "moonbit_skia_colorspace_icc_profile_parse"

///|
#borrow(color4f)
extern "c" fn color4f_to_color_ffi(color4f : Bytes, color4f_offset : Int32) -> UInt32 = "moonbit_skia_color4f_to_color_ffi"

///|
pub fn color4f_to_color(color4f : Color4f) -> UInt32 {
  color4f_to_color_ffi(color4f.bytes, color4f.offset)
}

///|
#borrow(color4f)
extern "c" fn color4f_from_color_ffi(color : UInt32, color4f : Bytes, color4f_offset : Int32) = "moonbit_skia_color4f_from_color_ffi"

///|
pub fn color4f_from_color(color : UInt32, color4f : Color4f) -> Unit {
  color4f_from_color_ffi(color, color4f.bytes, color4f.offset)
}
