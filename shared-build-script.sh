#!/bin/bash

# This script builds shared skia libs for Slackware64 current
# Updated with correct GN args from gn args --list

SKIA_REPO="https://skia.googlesource.com/skia.git"
SKIA_DIR="skia"
BRANCH="main"
BUILD_DIR="out/Portable"

if [ ! -d "$SKIA_DIR" ]; then
    echo "Cloning Skia repository..."
    git clone $SKIA_REPO $SKIA_DIR
else
    echo "Skia repository already cloned."
fi

cd $SKIA_DIR

echo "Checking out the branch: $BRANCH"
git checkout $BRANCH
git pull origin $BRANCH

echo "Syncing Skia dependencies..."
python3 tools/git-sync-deps

echo "Cleaning previous builds..."
rm -rf $BUILD_DIR || true
mkdir -p $BUILD_DIR

echo "Generating build files with GN for shared libraries..."
bin/gn gen $BUILD_DIR --args='
is_official_build=true
is_debug=false
is_component_build=true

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
'

echo "Building Skia shared libraries..."
ninja -C $BUILD_DIR -j$(nproc)

echo "Skia shared libraries built successfully!"
