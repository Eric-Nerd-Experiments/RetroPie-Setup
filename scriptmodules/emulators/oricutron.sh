#!/usr/bin/env bash

# This file is part of The RetroPie Project
#
# The RetroPie Project is the legal property of its developers, whose names are
# too numerous to list here. Please refer to the COPYRIGHT.md file distributed with this source.
#
# See the LICENSE.md file at the top-level directory of this distribution and
# at https://raw.githubusercontent.com/RetroPie/RetroPie-Setup/master/LICENSE.md
#

rp_module_id="oricutron"
rp_module_desc="Oricutron Oric 1/Oric Atmos emulator"
rp_module_help="ROM Extensions: .dsk .tap\n\nCopy your Oric games to $romdir/oric"
rp_module_licence="GPL2 https://raw.githubusercontent.com/pete-gordon/oricutron/4c359acfb6bd36d44e6d37891d7b6453324faf7d/main.h"
rp_module_repo="git https://github.com/pete-gordon/oricutron.git"
rp_module_section="exp"

function depends_oricutron() {
    local depends=(
        'cmake'
        'ninja'
        'sdl2'
    )
    isPlatform "x11" && depends+=('gtk3')

    getDepends "${depends[@]}"
}

function sources_oricutron() {
    gitPullOrClone
	# Extract Disks & ROMs From Source Code Snap Shot
    downloadAndExtract "http://www.petergordon.org.uk/oricutron/files/Oricutron_src_v12.zip" "$md_build/data"
}

function build_oricutron() {
    cmake . \
        -B"build" \
        -G"Ninja" \
        -DCMAKE_BUILD_RPATH_USE_ORIGIN="ON" \
        -DCMAKE_BUILD_TYPE="Release" \
        -DCMAKE_INSTALL_PREFIX="$md_inst" \
        -DUSE_SDL2="ON" \
        -Wno-dev
    ninja -C build clean
    ninja -C build
    md_ret_require="$md_build/Oricutron-sdl2""
}

function install_oricutron() {
    md_ret_files=(
        'build/Oricutron-sdl2'
        'data/disks'
        'data/images'
        'data/roms'
        'data/tapes'
        'oricutron.cfg'
    )
	 mv "$md_inst/roms/MICRODIS.ROM" "$md_inst/roms/microdis.rom"
}

function game_data_oricutron() {
    if [[ -d "$md_inst/disks" && ! -f "$romdir/oric/barbitoric.dsk" ]]; then
        # copy demo disks
        cp -v "$md_inst/disks/"* "$romdir/oric/"
        chown -R "$__user":"$__group" "$romdir/oric"
    fi
}

function configure_oricutron() {
    mkRomDir "oric"

    local machine
    local default
    for machine in atmos oric1 o16k telestrat pravetz; do
        default=0
        [[ "$machine" == "atmos" ]] && default=1
        addEmulator "$default" "$md_id-$machine" "oric" "pushd $md_inst; $md_inst/Oricutron-sdl2 --machine $machine %ROM% --fullscreen; popd"
    done
    addSystem "oric"

    [[ "$md_mode" == "install" ]] && game_data_oricutron
}
