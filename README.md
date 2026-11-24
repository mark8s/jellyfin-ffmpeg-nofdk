# jellyfin-ffmpeg-nofdk

基于 [jellyfin/jellyfin-ffmpeg](https://github.com/jellyfin/jellyfin-ffmpeg) **8.1.3-2** 的自用构建树：打出 **Linux amd64 便携版 GPL** 二进制，**不含** `libfdk-aac`，也**不启用** `--enable-nonfree`。

上游 FFmpeg 原始说明见 [`README.ffmpeg.md`](./README.ffmpeg.md)。

## 这个仓库解决什么问题

NAS / 自建服务（例如 HDR2SDR demo）需要 jellyfin-ffmpeg 的能力，尤其是：

- `tonemap_opencl` 的 **bt2390** 色调映射
- OpenCL / VAAPI 硬解硬编

但发行包或现成二进制里若带了 **Fraunhofer FDK AAC**（`libfdk_aac`），会引入 **nonfree** 许可，不适合直接对外分发或放进要求纯 GPL 的环境。

本仓库的目标就是：**保留 jellyfin 补丁后的色调映射与硬编能力，同时走 GPL 变体，去掉 fdk / nonfree。**

已在 Intel 核显环境验证过：

| 检查项 | 结果 |
| --- | --- |
| `libfdk_aac` 编码器 | 无 |
| `-buildconf` 中的 `--enable-nonfree` | 无 |
| `tonemap_opencl` / `bt2390` | 有 |
| OpenCL + VAAPI | 可用 |

产物示例：

`jellyfin-ffmpeg_8.1.3-2_portable_linux64-gpl.tar.xz`

## 仓库来源

- 上游项目：[jellyfin/jellyfin-ffmpeg](https://github.com/jellyfin/jellyfin-ffmpeg)
- 对应版本标签 / 包版本：**8.1.3-2**
- 构建路径：官方 portable builder（`./build-linux-amd64`，即 `linux64` + `gpl`）
- 本仓库是从该版本源码树导出后，加上下方构建相关改动，再推到 `mark8s/jellyfin-ffmpeg-nofdk`

说明：Linux portable 的 **gpl** 变体本身就不会开 nonfree / fdk。本仓库主要是固定这一构建路径，并补上慢网环境下的可复现改动。`msys2/` 里仍有上游遗留的 `--enable-libfdk-aac` 字样，**不会**被上述 Linux gpl 便携构建用到。

## 相对上游改了什么

相对 jellyfin-ffmpeg **8.1.3-2**，本树保留的改动只有构建可复现性相关，不改编解码算法本身：

1. **`builder/scripts.d/20-libiconv.sh`**
   - 原先：git 拉取 libiconv，再拉庞大的 gnulib 子模块，慢网或 GitHub 不稳定时极易失败。
   - 现在：改用 GNU 官方发布包 `libiconv-1.19.tar.gz`（放在 `builder/prefetch/`），本地校验 sha256 后解压构建，不依赖在线 git/gnulib。

2. **`builder/generate.sh`**
   - 在构建镜像 ENV 中增加 `GIT_HTTP_LOW_SPEED_LIMIT` / `GIT_HTTP_LOW_SPEED_TIME`，让卡住的 git 下载更快失败并进入重试，而不是长时间挂死。

构建过程中曾临时加过局域网 HTTP 代理参数，**没有**提交进本仓库。

## 如何构建

需要 Linux 主机，并已安装 Docker Buildx：

```bash
./build-linux-amd64
# 等价于：./build linux64 gpl
```

成功后产物在：

```text
builder/artifacts/jellyfin-ffmpeg_8.1.3-2_portable_linux64-gpl.tar.xz
```

解压后得到 `ffmpeg` / `ffprobe`。可用下面命令自检：

```bash
./ffmpeg -hide_banner -encoders | grep -i fdk || echo "no fdk"
./ffmpeg -buildconf | tr " " "\n" | grep -iE "fdk|nonfree" || echo "no fdk/nonfree"
./ffmpeg -hide_banner -h filter=tonemap_opencl | grep -i bt2390
```

## 许可

与上游一致：主体为 LGPL/GPL 组件组合；本仓库刻意走 **GPL 变体且不开 nonfree**，避免 FDK AAC 等非自由依赖。细节见上游 `LICENSE.md` / `COPYING.*`。
