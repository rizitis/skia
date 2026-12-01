to build libSkiaSharp for .NET

This uses SkiaSharp's own skia fork (`externals/skia`), not the
googlesource skia that skia-build.sh builds. It does not share sources
or deps with it.

Run all blocks in the same shell, `SONAME` is used in the second one.

```
git clone --depth 1 https://github.com/mono/SkiaSharp.git
cd SkiaSharp
git submodule update --init --depth 1 externals/skia
SONAME=$(awk '$1 == "libSkiaSharp" && $2 == "soname" { print $3 }' scripts/VERSIONS.txt)
echo "soname: $SONAME"
```

```
cd externals/skia
mkdir -p _build
cat > _build/args.gn << EOF
is_official_build=true
target_os="linux"
target_cpu="x64"
skia_use_icu=true
skia_use_piex=true
skia_enable_skottie=true
skia_enable_tools=false
skia_use_vulkan=true
skia_use_system_libjpeg_turbo=false
skia_use_dng_sdk=false
extra_cflags=[ "-DSKIA_C_DLL" ]
extra_ldflags=[ "-Wl,--version-script=../../../native/linux/libSkiaSharp/libSkiaSharp.map" ]
linux_soname_version="$SONAME"
EOF
```

```
python3 tools/git-sync-deps
bin/gn gen _build
ninja -C _build SkiaSharp
ls -lh _build/libSkiaSharp.so*
```

The SONAME is the full file name (`libSkiaSharp.so.159.0.0`), so no
`.so.159` link is needed. .NET loads `libSkiaSharp.so`, so only this
link goes in the package:

```
libSkiaSharp.so -> libSkiaSharp.so.<soname>
```
