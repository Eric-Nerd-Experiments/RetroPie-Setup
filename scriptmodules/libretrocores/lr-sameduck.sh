#!/usr/bin/env bash

# This file is part of RetroPie-Extra, a supplement to RetroPie.
# For more information, please visit:
#
# https://github.com/RetroPie/RetroPie-Setup
# https://github.com/Exarkuniv/RetroPie-Extra
#
# See the LICENSE file distributed with this source and at
# https://raw.githubusercontent.com/Exarkuniv/RetroPie-Extra/master/LICENSE
#

rp_module_id="lr-sameduck"
rp_module_desc="Mega Duck emulator - SameBoy Port for libretro"
rp_module_help="ROM Extensions: .bin .zip .7z\n\nCopy your Mega Duck roms to $romdir/megaduck.\n"
rp_module_licence="MIT https://raw.githubusercontent.com/libretro/SameBoy/buildbot/LICENSE"
rp_module_repo="git https://github.com/libretro/sameduck.git"
rp_module_section="opt"
rp_module_flags=""



function sources_lr-sameduck() {
    gitPullOrClone
}

function build_lr-sameduck() {
    make clean
    CC=clang make -f Makefile libretro
    md_ret_require="$md_build/libretro/sameduck_libretro.so"
}

function install_lr-sameduck() {
    md_ret_files=(
	'libretro/sameduck_libretro.so'
    )
}

function configure_lr-sameduck() {
    local system
    for system in megaduck; do
        mkRomDir "$system"
        defaultRAConfig "$system"

        addEmulator 1 "$md_id" "$system" "$md_inst/sameduck_libretro.so"
        addSystem "$system"
    done
}