# jellyfin-ffmpeg no-fdk (GPL)

Based on jellyfin-ffmpeg **8.1.3-2**.

## Goal

Build a portable Linux amd64 **GPL** jellyfin-ffmpeg **without** `libfdk-aac` / `--enable-nonfree`.

Verified binary:
- no `libfdk_aac` encoder
- no `--enable-nonfree` in `-buildconf`
- `tonemap_opencl` includes `bt2390`
- OpenCL + VAAPI work on Intel iGPU

## Build

On a Linux host with Docker Buildx:

```bash
./build-linux-amd64
# equivalent: ./build linux64 gpl
```

Artifact:
`builder/artifacts/jellyfin-ffmpeg_8.1.3-2_portable_linux64-gpl.tar.xz`

## Local changes vs upstream 8.1.3-2

1. `builder/scripts.d/20-libiconv.sh` — use official `libiconv-1.19` release tarball from `builder/prefetch/` instead of git + gnulib submodule (avoids flaky GitHub clones on slow links).
2. `builder/generate.sh` — set `GIT_HTTP_LOW_SPEED_LIMIT/TIME` in the image ENV so git aborts hung fetches sooner.

Temporary LAN HTTP proxy patches used during one build were **not** kept in this tree.

## Note on fdk

The Linux portable **gpl** variant already excludes nonfree codecs such as fdk-aac.
Windows `msys2/` scripts in upstream still mention `--enable-libfdk-aac`; they are unused by the Linux gpl portable build path above.
