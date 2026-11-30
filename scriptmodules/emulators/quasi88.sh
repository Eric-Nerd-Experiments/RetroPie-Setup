#!/usr/bin/env bash

# This file is part of The RetroPie Project
#
# The RetroPie Project is the legal property of its developers, whose names are
# too numerous to list here. Please refer to the COPYRIGHT.md file distributed with this source.
#
# See the LICENSE.md file at the top-level directory of this distribution and
# at https://raw.githubusercontent.com/RetroPie/RetroPie-Setup/master/LICENSE.md
#

rp_module_id="quasi88"
rp_module_desc="NEC PC-8801 emulator"
rp_module_help="ROM Extensions: .d88 .88d .cmt .t88\n\nCopy your pc88 games to to $romdir/pc88\n\nCopy bios files FONT.ROM, N88.ROM, N88KNJ1.ROM, N88KNJ2.ROM, and N88SUB.ROM to $biosdir/pc88"
rp_module_repo="git https://github.com/winterheart/quasi88.git master"
rp_module_licence="BSD https://raw.githubusercontent.com/winterheart/quasi88/master/LICENSE.txt"
rp_module_section="exp"
rp_module_flags="sdl2"

function depends_quasi88() {
    local depends=(
        'clang'
        'cmake'
        'lld'
        'ninja'
        'sdl2'
    )
    getDepends "${depends[@]}"
}


function sources_quasi88() {
    gitPullOrClone

}

function build_quasi88() {
    cmake . \
        -B"build" \
        -G"Ninja" \
        -DCMAKE_BUILD_RPATH_USE_ORIGIN="ON" \
        -DCMAKE_BUILD_TYPE="Release" \
        -DCMAKE_INSTALL_PREFIX="$md_inst" \
        -DCMAKE_C_COMPILER="clang" \
        -DCMAKE_CXX_COMPILER="clang++" \
        -DCMAKE_EXE_LINKER_FLAGS_INIT="-fuse-ld=lld" \
        -DCMAKE_MODULE_LINKER_FLAGS_INIT="-fuse-ld=lld" \
        -DCMAKE_SHARED_LINKER_FLAGS_INIT="-fuse-ld=lld" \
        -DDISKDIR="$romdir/pc88" \
        -DENABLE_JOYSTICK="SDL" \
        -DROMDIR="$biosdir/pc88" \
        -DTAPEDIR="$romdir/pc88" \
        -Wno-dev
    ninja -C build clean
    ninja -C build
    md_ret_require="$md_build/build/quasi88.sdl"
}

function install_quasi88() {
    md_ret_files=(
        "build/quasi88.sdl"
        "document"
        "LICENSE.txt"
        "README.md"
        "ChangeLog.md"
		"keyconf.rc"
        'quasi88.rc"
    )
}

function configure_quasi88() {
    mkRomDir "pc88"
    moveConfigDir "$home/.quasi88" "$md_conf_root/pc88"
    mkUserDir "$biosdir/pc88"

    addEmulator 1 "$md_id" "pc88" "$md_inst/quasi88.sdl -f6 IMAGE-NEXT1 -f7 IMAGE-NEXT2 -f8 NOWAIT -f9 ROMAJI -f10 NUMLOCK -fullscreen %ROM%"
    addSystem "pc88"

    [[ "$mode" == "remove" ]] && return

    # add a minimal configuration file
    local conf="$md_conf_root/pc88/quasi88.ini"
    if [[ ! -f "$conf" ]]; then
cat > "$conf" << EOF
-auto_mouse
-nostatus
-double
-english
-use_joy
-verbose 1
-romdir "$biosdir/pc88"
-diskdir "$romdir/pc88"
-tapedir "$romdir/pc88"
EOF
    chown "$__user":"$__group" "$conf"
    fi
}
