#!/bin/bash

SCRIPT_REPO="https://github.com/sekrit-twc/zimg.git"
SCRIPT_COMMIT="5e8c32222569edf3a712f83d7cff80ad4dd9ab6e"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerbuild() {
    git-mini-clone "$SCRIPT_REPO" "$SCRIPT_COMMIT" zimg
    cd zimg
    # git-mini-clone fetches a GitHub archive, which has no submodule gitlinks, so
    # "git submodule update" is a silent no-op and graphengine/ stays empty
    # (make: No rule to make target 'graphengine/graphengine/cpuinfo.cpp').
    # Fetch the graphengine commit pinned by this zimg commit explicitly.
    # (The test/extra/googletest submodule is only needed for tests and is skipped.)
    rm -rf graphengine
    git-mini-clone "https://github.com/sekrit-twc/graphengine.git" "f06d7cb4d589ea4657f01b13613efb7437c8ecda" graphengine

    ./autogen.sh

    local myconf=(
        --prefix="$FFBUILD_PREFIX"
        --disable-shared
        --enable-static
        --with-pic
    )

    if [[ $TARGET == win* || $TARGET == linux* ]]; then
        myconf+=(
            --host="$FFBUILD_TOOLCHAIN"
        )
    elif [[ $TARGET == mac* ]]; then
        if [ "$MACOS_BUILDER_CPU_ARCH" = "arm64" ] && [ "$TARGET" = "mac64" ]; then
            myconf+=(
                --host="x86_64-apple-darwin"
            )
        fi
    else
        echo "Unknown target"
        return -1
    fi

    ./configure "${myconf[@]}"
    make -j$(nproc)
    make install
}

ffbuild_configure() {
    echo --enable-libzimg
}

ffbuild_unconfigure() {
    echo --disable-libzimg
}
