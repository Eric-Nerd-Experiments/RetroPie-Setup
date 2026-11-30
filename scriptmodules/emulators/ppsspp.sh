#!/usr/bin/env bash

# This file is part of The RetroPie Project
#
# The RetroPie Project is the legal property of its developers, whose names are
# too numerous to list here. Please refer to the COPYRIGHT.md file distributed with this source.
#
# See the LICENSE.md file at the top-level directory of this distribution and
# at https://raw.githubusercontent.com/RetroPie/RetroPie-Setup/master/LICENSE.md
#

rp_module_id="ppsspp"
rp_module_desc="PlayStation Portable emulator PPSSPP"
rp_module_help="ROM Extensions: .iso .pbp .cso\n\nCopy your PlayStation Portable roms to $romdir/psp"
rp_module_licence="GPL2 https://raw.githubusercontent.com/hrydgard/ppsspp/master/LICENSE.TXT"
rp_module_repo="git https://github.com/hrydgard/ppsspp.git"
rp_module_section="opt"
rp_module_flags=""


function depends_ppsspp() {
    local depends=(
        'clang'
        'cmake'
        'glew'
        'glslang'
        'libglvnd'
        'libpng'
        'libzip'
        'lld'
        'miniupnpc'
        'ninja'
        'sdl2_ttf'
        'sdl2'
        'snappy'
        'zlib'
    )
    getDepends "${depends[@]}"
}

function sources_ppsspp() {
    gitPullOrClone
}
	function build_ppsspp() {
    local binary="PPSSPPSDL"
    local params=()

    isPlatform "kms"  && params+=('-DUSE_WAYLAND_WSI=OFF')
    isPlatform "x86"  && isPlatform "64bit" && params+=('-DX86=OFF' '-DX86_64=ON')

    if [[ "${md_id}" == "lr-ppsspp" ]]; then
        params+=('-DLIBRETRO=ON')
        binary="lib/ppsspp_libretro.so"
    fi

    cmake . \
        -B"build" \
        -G"Ninja" \
        -DCMAKE_BUILD_RPATH_USE_ORIGIN="ON" \
        -DCMAKE_BUILD_TYPE="Release" \
        -DCMAKE_C_COMPILER="clang" \
        -DCMAKE_CXX_COMPILER="clang++" \
        -DCMAKE_INSTALL_PREFIX="$md_inst" \
        -DCMAKE_LINKER_TYPE="LLD" \
        -DBUILD_TESTING="OFF" \
        -DENABLE_CTEST="OFF" \
        -DHEADLESS="OFF" \
        -DUSE_DISCORD="OFF" \
        -DUSE_FFMPEG="ON" \
        -DUSE_SYSTEM_FFMPEG="OFF" \
        -DUSE_SYSTEM_LIBPNG="ON" \
        -DUSE_SYSTEM_LIBZIP="ON" \
        -DUSE_SYSTEM_MINIUPNPC="ON" \
        -DUSE_SYSTEM_SNAPPY="ON" \
        -DUSE_SYSTEM_ZSTD="ON" \
        -DUSING_QT_UI="OFF" \
        "${params[@]}" \
        -Wno-dev
    ninja -C build clean
    ninja -C build
    md_ret_require="$md_build/build/$binary"
}

function install_ppsspp() {
    md_ret_files=(
        'build/assets'
        'build/PPSSPPSDL'
    )
}

function configure_ppsspp() {
    local extra_params=()
    if ! isPlatform "x11"; then
        extra_params+=(--fullscreen)
    fi

    mkRomDir "psp"
    if [[ "$md_mode" == "install" ]]; then
        moveConfigDir "$home/.config/ppsspp" "$md_conf_root/psp"
        mkUserDir "$md_conf_root/psp/PSP"
        ln -snf "$romdir/psp" "$md_conf_root/psp/PSP/GAME"
    fi

    addEmulator 0 "$md_id" "psp" "pushd $md_inst; $md_inst/PPSSPPSDL ${extra_params[*]} %ROM%; popd"
    addSystem "psp"

    # if we are removing the last remaining psp emu - remove the symlink
    if [[ "$md_mode" == "remove" ]]; then
        if [[ -h "$home/.config/ppsspp" && ! -f "$md_conf_root/psp/emulators.cfg" ]]; then
            rm -f "$home/.config/ppsspp"
        fi
    fi
}
