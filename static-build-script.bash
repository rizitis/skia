#!/bin/bash
# Static build for Slackware current
# Updated with correct GN args from gn args --list
set -e
set -x

BUILD_DIR="skia"
OUT_DIR="out/FullBuild"
JOBS=$(nproc)

if [ ! -d "$BUILD_DIR" ]; then
    git clone --recursive https://github.com/google/skia.git
fi

cd skia

python3 tools/git-sync-deps

mkdir -p $OUT_DIR

bin/gn gen $OUT_DIR --args='
is_official_build=true
is_debug=false
is_component_build=false

skia_use_gl=true
skia_use_vulkan=true
skia_use_metal=false
skia_use_dawn=true
skia_use_vma=true

skia_use_freetype=true
skia_use_zlib=true
skia_use_expat=true
skia_use_harfbuzz=true
skia_use_icu=true
skia_use_fontconfig=true
skia_use_x11=true
skia_use_wuffs=true
skia_use_piex=true

skia_use_libjpeg_turbo_decode=true
skia_use_libjpeg_turbo_encode=true
skia_use_libpng_decode=true
skia_use_libpng_encode=true
skia_use_libwebp_decode=true
skia_use_libwebp_encode=true
skia_use_libavif=true
skia_use_libjxl_decode=true
skia_use_jpeg_gainmaps=true

skia_use_system_freetype2=true
skia_use_system_harfbuzz=true
skia_use_system_expat=true
skia_use_system_libjpeg_turbo=true
skia_use_system_libpng=true
skia_use_system_libwebp=true
skia_use_system_zlib=true
skia_use_system_icu=true

skia_enable_skottie=true
skia_enable_svg=true
skia_enable_pdf=true
skia_enable_skshaper=true
skia_enable_graphite=true
skia_enable_bentleyottmann=true
skia_enable_discrete_gpu=true
skia_enable_fontmgr_fontconfig=true

extra_cflags=["-mavx", "-mfma", "-msse4.2"]
extra_ldflags=["-static-libstdc++", "-static-libgcc"]
'

ninja -C $OUT_DIR -j$JOBS

echo "Skia static build completed successfully! Libraries are in $OUT_DIR"
