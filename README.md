# skia

Precompiled skia static and shared libs for Slackware64-current.

For how and when to use the static libs, read https://github.com/rizitis/skia/blob/main/static-libs/README.md

## Build your own

`skia-build.sh` clones skia (or updates an existing clone), syncs its deps and builds it.

```
bash skia-build.sh            # shared libs in skia/out/Portable
bash skia-build.sh --static   # static libs in skia/out/FullBuild
```

Options:

```
--clean      remove the build dir before building
--no-update  skip git pull and git-sync-deps
```

`SKIA_DIR`, `BRANCH`, `BUILD_DIR` and `JOBS` can be set from the environment.

The libs are built with `-mavx -mfma -msse4.2`, so they need a CPU with AVX and FMA.

Upstream build docs: https://skia.org/docs/user/build/
