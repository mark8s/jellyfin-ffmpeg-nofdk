#!/bin/bash

# 原先是从 git 克隆 libiconv 再克隆整个 gnulib（历史很大），构建机连 GitHub 很不稳，
# 连续 6 次克隆都被断开。这里改用 GNU 官方发布包 libiconv-1.19.tar.gz：
# 它已经带好 configure 和导入后的 gnulib，不需要 autogen，也不需要联网。
# 源码包放在 builder/prefetch/，构建时挂载到容器里的 /prefetch。
#SCRIPT_ORIG="https://git.savannah.gnu.org/git/libiconv.git"
#SCRIPT_REPO="https://skia.googlesource.com/third_party/libiconv"
SCRIPT_COMMIT="v1.19"
SCRIPT_TAGFILTER="v?.*"
ICONV_TARBALL="libiconv-1.19.tar.gz"
ICONV_SHA256="88dd96a8c0464eca144fc791ae60cd31cd8ee78321e67397e25fc095c4a19aa6"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerstage() {
    to_df "RUN --mount=src=${SELF},dst=/stage.sh --mount=src=prefetch,dst=/prefetch run_stage /stage.sh"
}

ffbuild_dockerbuild() {
    # iconv is macOS built-in
    [[ $TARGET == mac* ]] && return 0

    echo "${ICONV_SHA256}  /prefetch/${ICONV_TARBALL}" | sha256sum -c - || return 1
    tar xzf "/prefetch/${ICONV_TARBALL}"
    cd "libiconv-1.19"

    local myconf=(
        --prefix="$FFBUILD_PREFIX"
        --enable-extra-encodings
        --disable-shared
        --enable-static
        --with-pic
    )

    if [[ $TARGET == win* || $TARGET == linux* ]]; then
        myconf+=(
            --host="$FFBUILD_TOOLCHAIN"
        )
    else
        echo "Unknown target"
        return -1
    fi

    ./configure "${myconf[@]}"
    make -j$(nproc)
    make install
}

ffbuild_configure() {
    echo --enable-iconv
}

ffbuild_unconfigure() {
    echo --disable-iconv
}