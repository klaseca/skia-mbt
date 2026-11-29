///|
test "surface properties retain their native parent and can be reused after its handle is disposed" {
  let flags = @sys.NONE_SK_SURFACE_PROPS_FLAGS.reinterpret_as_uint()
  let geometry = @sys.BGR_H_SK_PIXELGEOMETRY
  let owned = @sys.surfaceprops_new(flags, geometry)
  let info = @sys.imageinfo_bgra8888_premul(4, 3)
  let parent = @sys.surface_new_raster(info, 0UL, owned)
  let borrowed = @sys.surface_get_props(parent)
  @sys.surface_unref(parent)
  @sys.surfaceprops_delete(owned)
  assert_eq(@sys.surfaceprops_get_flags(borrowed), flags)
  assert_eq(@sys.surfaceprops_get_pixel_geometry(borrowed), geometry)
  let next = @sys.surface_new_raster(info, 0UL, borrowed)
  defer @sys.surface_unref(next)
  @sys.surfaceprops_delete(borrowed)
  let copied = @sys.surface_get_props(next)
  defer @sys.surfaceprops_delete(copied)
  assert_eq(@sys.surfaceprops_get_flags(copied), flags)
  assert_eq(@sys.surfaceprops_get_pixel_geometry(copied), geometry)
}
