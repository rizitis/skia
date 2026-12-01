#!/bin/bash
# Build Skia for Slackware64-current, shared (default) or static

set -euo pipefail

SKIA_REPO=${SKIA_REPO:-https://skia.googlesource.com/skia.git}
SKIA_DIR=${SKIA_DIR:-skia}
BRANCH=${BRANCH:-main}
JOBS=${JOBS:-$(nproc)}

CLEAN=no
UPDATE=yes
STATIC=no

usage() {
    cat <<EOF
Usage: $0 [--static] [--clean] [--no-update]
  --static     build static libs in out/FullBuild (default: shared in out/Portable)
  --clean      remove the build dir before building
  --no-update  skip git pull and git-sync-deps
EOF
}

for arg in "$@"; do
    case $arg in
        --static) STATIC=yes ;;
        --clean) CLEAN=yes ;;
        --no-update) UPDATE=no ;;
        -h|--help) usage; exit 0 ;;
        *) echo "unknown option: $arg" >&2; usage >&2; exit 1 ;;
    esac
done

if [ "$STATIC" = yes ]; then
    BUILD_DIR=${BUILD_DIR:-out/FullBuild}
    COMPONENT=false
    LIB_GLOB='*.a'
else
    BUILD_DIR=${BUILD_DIR:-out/Portable}
    COMPONENT=true
    LIB_GLOB='*.so'
fi

for tool in git python3 ninja; do
    command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 1; }
done

GN_ARGS="
is_official_build=true
is_debug=false
is_component_build=$COMPONENT
"'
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

if [ ! -d "$SKIA_DIR/.git" ]; then
    echo "Cloning Skia..."
    git clone "$SKIA_REPO" "$SKIA_DIR"
    # a fresh clone always needs its deps
    UPDATE=yes
fi

cd "$SKIA_DIR"

if [ "$UPDATE" = yes ]; then
    echo "Updating $BRANCH..."
    git checkout "$BRANCH"
    git pull --ff-only origin "$BRANCH"
    echo "Syncing dependencies..."
    python3 tools/git-sync-deps
fi

if [ "$CLEAN" = yes ]; then
    echo "Removing $BUILD_DIR..."
    rm -rf "$BUILD_DIR"
fi

echo "Generating build files in $BUILD_DIR..."
gen_out=$(bin/gn gen "$BUILD_DIR" --args="$GN_ARGS" 2>&1) || {
    echo "$gen_out" >&2
    exit 1
}
echo "$gen_out"

# gn warnings break find_headers.py later (gen/skia.h), so stop here
if grep -q '^WARNING' <<<"$gen_out"; then
    echo "gn reported a warning, fix the args above before building" >&2
    exit 1
fi

echo "Building with $JOBS jobs..."
ninja -C "$BUILD_DIR" -j"$JOBS"

echo "Build finished. Libraries in $BUILD_DIR:"
find "$BUILD_DIR" -maxdepth 1 -name "$LIB_GLOB" -printf '  %f\n'
