#!/bin/bash

SCRIPT_REPO="https://github.com/freetype/freetype.git"
SCRIPT_COMMIT="1803559c4ee407d0bcbf2a67dbe96690cee869d2"

ffbuild_enabled() {
    return 0
}

ffbuild_dockerbuild() {
    git-mini-clone "$SCRIPT_REPO" "$SCRIPT_COMMIT" freetype
    cd freetype

    # git-mini-clone fetches a GitHub archive, which has no submodule gitlinks, so
    # autogen.sh would find subprojects/dlg empty ("cp: cannot stat .../dlg.h").
    # Fetch the dlg commit pinned by this FreeType commit explicitly.
    if [[ ! -f subprojects/dlg/include/dlg/dlg.h ]]; then
        rm -rf subprojects/dlg
        git-mini-clone "https://github.com/nyorain/dlg.git" "395ccad2c1e0daae535c4d20bb0a3f2424648e17" subprojects/dlg
    fi

    ./autogen.sh

    local myconf=(
        --prefix="$FFBUILD_PREFIX"
        --disable-shared
        --enable-static
    )

    if [[ $TARGET == win* || $TARGET == linux* ]]; then
        myconf+=(
            --host="$FFBUILD_TOOLCHAIN"
        )
    elif [[ $TARGET == mac* ]]; then
        :
    else
        echo "Unknown target"
        return -1
    fi

    ./configure "${myconf[@]}"
    make -j$(nproc)
    make install

    # freetype2 does not link to macOS built-in iconv in its pkgconfig, add it
    if [[ $TARGET == mac* ]]; then
        sed -i '' '/^Libs:/ s/$/ -liconv/' "$FFBUILD_PREFIX"/lib/pkgconfig/freetype2.pc
    fi
}

ffbuild_configure() {
    echo --enable-libfreetype
}

ffbuild_unconfigure() {
    echo --disable-libfreetype
}
