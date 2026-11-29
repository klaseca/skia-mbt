// Generated file. Do not edit by hand.

#include <include/c/sk_colorspace.h>
#include <moonbit.h>
#include <stdint.h>

MOONBIT_FFI_EXPORT
void moonbit_skia_colorspace_ref(sk_colorspace_t * colorspace) {
  sk_colorspace_ref(colorspace);
}

MOONBIT_FFI_EXPORT
void moonbit_skia_colorspace_unref(sk_colorspace_t * colorspace) {
  sk_colorspace_unref(colorspace);
}

MOONBIT_FFI_EXPORT
sk_colorspace_t * moonbit_skia_colorspace_new_srgb(void) {
  return sk_colorspace_new_srgb();
}

MOONBIT_FFI_EXPORT
sk_colorspace_t * moonbit_skia_colorspace_new_srgb_linear(void) {
  return sk_colorspace_new_srgb_linear();
}

MOONBIT_FFI_EXPORT
sk_colorspace_t * moonbit_skia_colorspace_new_cicp(sk_colorspace_primaries_cicp_t colorPrimaries, sk_colorspace_transfer_fn_cicp_t transferCharacteristics) {
  return sk_colorspace_new_cicp(colorPrimaries, transferCharacteristics);
}

MOONBIT_FFI_EXPORT
sk_colorspace_t * moonbit_skia_colorspace_new_icc(const sk_colorspace_icc_profile_t * profile) {
  return sk_colorspace_new_icc(profile);
}

MOONBIT_FFI_EXPORT
void moonbit_skia_colorspace_to_profile(const sk_colorspace_t * colorspace, sk_colorspace_icc_profile_t * profile) {
  sk_colorspace_to_profile(colorspace, profile);
}

MOONBIT_FFI_EXPORT
int32_t moonbit_skia_colorspace_gamma_close_to_srgb(const sk_colorspace_t * colorspace) {
  return sk_colorspace_gamma_close_to_srgb(colorspace);
}

MOONBIT_FFI_EXPORT
int32_t moonbit_skia_colorspace_gamma_is_linear(const sk_colorspace_t * colorspace) {
  return sk_colorspace_gamma_is_linear(colorspace);
}

MOONBIT_FFI_EXPORT
sk_colorspace_t * moonbit_skia_colorspace_make_linear_gamma(const sk_colorspace_t * colorspace) {
  return sk_colorspace_make_linear_gamma(colorspace);
}

MOONBIT_FFI_EXPORT
sk_colorspace_t * moonbit_skia_colorspace_make_srgb_gamma(const sk_colorspace_t * colorspace) {
  return sk_colorspace_make_srgb_gamma(colorspace);
}

MOONBIT_FFI_EXPORT
int32_t moonbit_skia_colorspace_is_srgb(const sk_colorspace_t * colorspace) {
  return sk_colorspace_is_srgb(colorspace);
}

MOONBIT_FFI_EXPORT
int32_t moonbit_skia_colorspace_equals(const sk_colorspace_t * src, const sk_colorspace_t * dst) {
  return sk_colorspace_equals(src, dst);
}

MOONBIT_FFI_EXPORT
void moonbit_skia_colorspace_icc_profile_delete(sk_colorspace_icc_profile_t * profile) {
  sk_colorspace_icc_profile_delete(profile);
}

MOONBIT_FFI_EXPORT
sk_colorspace_icc_profile_t * moonbit_skia_colorspace_icc_profile_new(void) {
  return sk_colorspace_icc_profile_new();
}

MOONBIT_FFI_EXPORT
int32_t moonbit_skia_colorspace_icc_profile_parse(moonbit_bytes_t buffer, uint64_t length, sk_colorspace_icc_profile_t * profile) {
  return sk_colorspace_icc_profile_parse(((const void *)buffer), length, profile);
}

MOONBIT_FFI_EXPORT
uint32_t moonbit_skia_color4f_to_color_ffi(moonbit_bytes_t color4f, int32_t color4f_offset) {
  return sk_color4f_to_color(((const sk_color4f_t *)(color4f + color4f_offset)));
}

MOONBIT_FFI_EXPORT
void moonbit_skia_color4f_from_color_ffi(uint32_t color, moonbit_bytes_t color4f, int32_t color4f_offset) {
  sk_color4f_from_color(color, ((sk_color4f_t *)(color4f + color4f_offset)));
}
