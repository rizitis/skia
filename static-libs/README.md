# skia static libs

`libskia.a` is the core library. The other modules are needed only if
your program uses the feature they provide.

## Libraries

**Core**

- `libskia.a`: core Skia (2D drawing, text, images, GPU backends).

**Text**

- `libskshaper.a`: text shaping with HarfBuzz, for complex scripts (Arabic, Indic, etc.).
- `libskparagraph.a`: paragraph layout, line breaking, multi-line and bidi text. Needs skshaper and skunicode.
- `libskunicode_core.a`: Unicode support used by skparagraph and skshaper.
- `libskunicode_icu.a`: ICU backend for skunicode (uses system ICU).

**Animation and SVG**

- `libskottie.a`: Lottie (JSON) animation player. Needs sksg, jsonreader, skresources and skshaper.
- `libsksg.a`: scene graph used by skottie.
- `libjsonreader.a`: JSON parser used by skottie.
- `libskresources.a`: resource loading (images, fonts) for skottie and svg.
- `libsvg.a`: SVG rendering.

**Geometry**

- `libbentleyottmann.a`: line segment intersection (Bentley-Ottmann).

**GPU (Dawn / WebGPU)**

- `libdawn_combined.a`: Dawn, the WebGPU implementation (Vulkan backend here).
- `libtint_combined.a`: Tint, the WGSL shader compiler used by Dawn.

`libskia.a` uses Dawn and Tint but does not contain them, so these two
are always needed when linking `libskia.a`.

**Already inside libskia.a**

These come out of the build as separate files, but their code is
already in `libskia.a`. You do not need to link them:

- `libskcms.a`: color management, ICC profiles.
- `libwuffs.a`: Wuffs decoders (GIF).
- `libjxl.a`, `libbrotli.a`, `libhighway.a`: JPEG XL decoding.
- `libpiex.a`: preview images from camera raw files.
- `libdng_sdk.a`: Adobe DNG SDK, DNG/raw decoding.

**Not needed by libskia.a**

- `libcompression_utils_portable.a`: compression helpers on top of zlib.

## Linking

Static libs must come before the libs they depend on. Take only the
modules you use from this order:

```
-lskottie -lsksg -ljsonreader -lskresources -lsvg -lskparagraph \
-lskshaper -lskunicode_icu -lskunicode_core \
-lskia -ldawn_combined -ltint_combined
```

then the system libraries Skia was built against:

freetype2, harfbuzz, fontconfig, icu, libpng, libjpeg-turbo, libwebp,
expat, zlib, plus X11, GL and Vulkan.
