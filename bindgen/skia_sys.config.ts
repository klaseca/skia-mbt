import { defineConfig } from 'moonbit-bindgen/c'

export const skiaSysConfig = defineConfig({
  projectRoot: '..',
  includeDir: 'externals/skia/include/c',
  headers: [
    'sk_types.h',
    'sk_colorspace.h',
    'sk_general.h',
    'sk_graphics.h',
    'sk_data.h',
    'sk_surface.h',
    'sk_canvas.h',
    'sk_font.h',
    'sk_typeface.h',
    'sk_paint.h',
    'sk_path.h',
    'sk_image.h',
    'gr_context.h',
  ],
  outputDir: 'modules/skia-sys/src',
  functionMode: 'discover',
  unsupportedPolicy: 'report',
  renames: {
    types: {
      sk_string_t: 'StringLib',
    },
  },
  functions: [
    {
      name: 'gr_glinterface_assemble_interface',
      synchronousCallback: { callback: 'get', context: 'ctx' },
    },
    {
      name: 'gr_direct_context_make_metal',
      params: {
        device: { passing: 'pointer' },
        queue: { passing: 'pointer' },
      },
    },
    {
      name: 'sk_font_measure_text',
      params: {
        bounds: {
          passing: 'null',
        },
        paint: {
          passing: 'null',
        },
      },
    },
    {
      name: 'sk_fontmgr_legacy_create_typeface',
      params: {
        familyName: {
          passing: 'null',
        },
      },
    },
    {
      name: 'sk_get_surface',
      return: {
        lifetime: 'retained',
      },
    },
    {
      name: 'sk_surface_get_canvas',
      return: {
        lifetime: {
          kind: 'dependent',
          ownerArg: 0,
        },
      },
    },
    {
      name: 'sk_surface_get_props',
      return: {
        lifetime: {
          kind: 'dependent',
          ownerArg: 0,
        },
      },
    },
  ],
  resources: {
    sk_surfaceprops_t: {
      release: 'sk_surfaceprops_delete',
      defaultLifetime: 'owned',
    },
    gr_glinterface_t: {
      release: 'gr_glinterface_unref',
      defaultLifetime: 'owned',
    },
    gr_backendrendertarget_t: {
      release: 'gr_backendrendertarget_delete',
      defaultLifetime: 'owned',
    },
    sk_image_t: {
      release: 'sk_image_unref',
      defaultLifetime: 'owned',
    },
    sk_data_t: {
      release: 'sk_data_unref',
      defaultLifetime: 'owned',
    },
    sk_font_t: {
      release: 'sk_font_delete',
      defaultLifetime: 'owned',
    },
    sk_paint_t: {
      release: 'sk_paint_delete',
      defaultLifetime: 'owned',
    },
    sk_path_t: {
      release: 'sk_path_delete',
      defaultLifetime: 'owned',
    },
    sk_surface_t: {
      release: 'sk_surface_unref',
      retain: 'sk_refcnt_safe_ref',
      defaultLifetime: 'owned',
    },
    sk_typeface_t: {
      release: 'sk_typeface_unref',
      defaultLifetime: 'owned',
    },
    sk_canvas_t: {
      release: 'sk_canvas_destroy',
      defaultLifetime: 'owned',
    },
  },
  constantPrefixes: [
    'LINEAR_SK_FILTER_MODE',
    'NONE_SK_MIPMAP_MODE',
    'RGBA_8888_SK_COLORTYPE',
    'BGRA_8888_SK_COLORTYPE',
    'UNKNOWN_SK_COLORTYPE',
    'ALPHA_8_SK_COLORTYPE',
    'RGB_565_SK_COLORTYPE',
    'ARGB_4444_SK_COLORTYPE',
    'RGB_888X_SK_COLORTYPE',
    'RGBA_1010102_SK_COLORTYPE',
    'BGRA_1010102_SK_COLORTYPE',
    'RGB_101010X_SK_COLORTYPE',
    'BGR_101010X_SK_COLORTYPE',
    'BGR_101010X_XR_SK_COLORTYPE',
    'BGRA_10101010_XR_SK_COLORTYPE',
    'RGBA_10X6_SK_COLORTYPE',
    'GRAY_8_SK_COLORTYPE',
    'RGBA_F16_NORM_SK_COLORTYPE',
    'RGBA_F16_SK_COLORTYPE',
    'RGB_F16F16F16X_SK_COLORTYPE',
    'RGBA_F32_SK_COLORTYPE',
    'R8G8_UNORM_SK_COLORTYPE',
    'A16_FLOAT_SK_COLORTYPE',
    'R16G16_FLOAT_SK_COLORTYPE',
    'A16_UNORM_SK_COLORTYPE',
    'R16_UNORM_SK_COLORTYPE',
    'R16G16_UNORM_SK_COLORTYPE',
    'R16G16B16A16_UNORM_SK_COLORTYPE',
    'SRGBA_8888_SK_COLORTYPE',
    'R8_UNORM_SK_COLORTYPE',
    'UNKNOWN_SK_ALPHATYPE',
    'OPAQUE_SK_ALPHATYPE',
    'PREMUL_SK_ALPHATYPE',
    'UNPREMUL_SK_ALPHATYPE',
    'UNKNOWN_SK_PIXELGEOMETRY',
    'RGB_H_SK_PIXELGEOMETRY',
    'BGR_H_SK_PIXELGEOMETRY',
    'RGB_V_SK_PIXELGEOMETRY',
    'BGR_V_SK_PIXELGEOMETRY',
    'NONE_SK_SURFACE_PROPS_FLAGS',
    'TOP_LEFT_GR_SURFACE_ORIGIN',
    'BOTTOM_LEFT_GR_SURFACE_ORIGIN',
  ],
  valueStructs: {
    sk_cubic_resampler_t: {},
    sk_sampling_options_t: {},
    sk_color4f_t: {},
    sk_fontmetrics_t: {},
    sk_imageinfo_t: {},
    sk_ipoint_t: {},
    sk_irect_t: {},
    sk_isize_t: {},
    sk_matrix_t: {},
    sk_matrix44_t: {},
    sk_point3_t: {},
    sk_point_t: {},
    sk_rect_t: {},
    sk_rsxform_t: {},
    sk_size_t: {},
    gr_gl_framebufferinfo_t: {},
  },
})
