#!/usr/bin/env bash

# This file is part of The RetroPie Project
#
# The RetroPie Project is the legal property of its developers, whose names are
# too numerous to list here. Please refer to the COPYRIGHT.md file distributed with this source.
#
# See the LICENSE.md file at the top-level directory of this distribution and
# at https://raw.githubusercontent.com/RetroPie/RetroPie-Setup/master/LICENSE.md
#

rp_module_id="atari800"
rp_module_desc="Atari 800: Atari 400, 800, 600XL, 800XL, 130XE & 5200 Emulator"
rp_module_help="ROM Extensions: .a52 .bas .bin .car .xex .atr .xfd .dcm .atr.gz .xfd.gz\n\nCopy your Atari800 games to $romdir/atari800\n\nCopy your Atari 5200 roms to $romdir/atari5200 You need to copy the Atari 800/5200 BIOS files (5200.ROM, ATARIBAS.ROM, ATARIOSB.ROM and ATARIXL.ROM) to the folder $biosdir and then on first launch configure it to scan that folder for roms (F1 -> Emulator Configuration -> System Rom Settings)"
rp_module_licence="GPL2 https://raw.githubusercontent.com/atari800/atari800/master/COPYING"
rp_module_repo="git https://github.com/atari800/atari800 :_get_branch_atari800"
rp_module_section="opt"
rp_module_flags=""

function _get_branch_atari800() {
    download "https://api.github.com/repos/atari800/atari800/releases/latest" - | grep -m 1 tag_name | cut -d\" -f4
}

function depends_atari800() {
    local depends=(
        'libpng'
        'sdl2'
        'zlib'
    )
    getDepends "${depends[@]}"
}

function sources_atari800() {
    gitPullOrClone
}

function build_atari800() {
    local params=()
    ./autogen.sh
    ./configure --prefix="$md_inst" ${params[@]}
    make clean
    make
    md_ret_require="$md_build/src/atari800"
}

function install_atari800() {
    cd src
    make install
}

function _add_emulators_atari800() {
     local params=(
        "-config $md_conf_root/$md_id/atari800.cfg"
        "-fullscreen"
        "-video-accel"
    )


    local cmd="$md_inst/atari800.sh %ROM% ${params[*]}"
    addEmulator 1 "$md_id" "atari800" "$cmd"
    addEmulator 1 "$md_id-800" "atari800" "$cmd -atari"
    addEmulator 1 "$md_id-800xl" "atari800" "$cmd -xl"
    addEmulator 1 "$md_id-130xe" "atari800" "$cmd -xe"
    addEmulator 1 "$md_id-5200" "atari5200" "$cmd -5200"
}

function configure_atari800() {
    mkRomDir "atari800"
    mkRomDir "atari5200"

    if [[ "$md_mode" == "install" ]]; then
        mkUserDir "$md_conf_root/atari800"

        # copy launch script (used for unpacking archives)
        sed "s#EMULATOR#/bin/$md_id#" "$scriptdir/scriptmodules/$md_type/atari800/atari800.sh" >"$md_inst/$md_id.sh"
        chmod a+x "$md_inst/$md_id.sh"
    fi

 
    _add_emulators_atari800
    addSystem "atari800"
    addSystem "atari5200"

}
