to build libSkiaSharp for NET

```
git clone https://github.com/mono/SkiaSharp.git
cd SkiaSharp
git submodule update --init --recursive externals/skia
awk '$1 == "libSkiaSharp" && $2 == "soname" { print $3 }' scripts/VERSIONS.txt
```
take the soname version from there and replace it in , then  cmd:
```
cd externals/skia
mkdir -p _build
cat > _build/args.gn << 'EOF'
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
extra_ldflags=[ "-Wl,--version-script=/mnt/data/GITHUB/skia/SkiaSharp/native/linux/libSkiaSharp/libSkiaSharp.map" ]
linux_soname_version="147.0.0"
EOF
```

```
python3 tools/git-sync-deps
bin/gn gen _build
ninja -C _build SkiaSharp
ls -lh _build/libSkiaSharp.so*
```