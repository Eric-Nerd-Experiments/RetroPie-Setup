#!/usr/bin/env bash

# This file is part of The RetroPie Project
#
# The RetroPie Project is the legal property of its developers, whose names are
# too numerous to list here. Please refer to the COPYRIGHT.md file distributed with this source.
#
# See the LICENSE.md file at the top-level directory of this distribution and
# at https://raw.githubusercontent.com/RetroPie/RetroPie-Setup/master/LICENSE.md
#

rp_module_id="px68k"
rp_module_desc="SHARP X68000 Emulator"
rp_module_help="You need to copy a X68000 bios file (iplrom30.dat, iplromco.dat, iplrom.dat, or iplromxv.dat), and the font file (cgrom.dat or cgrom.tmp) to $biosdir/keropi. Use F12 to access the in emulator menu."
rp_module_repo="git https://github.com/TurtleBazooka/px68k.git master"
rp_module_section="exp"
rp_module_flags=""

function depends_px68k() {
    local depends=(
        'fluidsynth'
        'freepats-general-midi'
        'sdl3_ttf'
        'sdl3'
    )
    getDepends "${depends[@]}"
}

function sources_px68k() {
    gitPullOrClone
}

function build_px68k() {
    make clean
    make YMFM=ON FLUID=ON
    md_ret_require="$md_build/px68k.sdl3"
}

function install_px68k() {
    md_ret_files=(
        'px68k.sdl3'
        'readme.txt'
        'README.md'
        'version.txt'
    )
}

function configure_px68k() {
    mkRomDir "x68000"

    moveConfigDir "$home/.keropi" "$md_conf_root/x68000"
    mkUserDir "$biosdir/keropi"

    local bios
    for bios in cgrom.dat iplrom30.dat iplromco.dat iplrom.dat iplromxv.dat; do
        if [[ -f "$biosdir/$bios" ]]; then
            mv "$biosdir/$bios" "$biosdir/keropi/$bios"
        fi
        ln -sf "$biosdir/keropi/$bios" "$md_conf_root/x68000/$bios"
    done

    addEmulator 1 "$md_id" "x68000" "$md_inst/px68k.sdl3 %ROM%"
    addSystem "x68000"

    [[ "$md_mode"  == "remove" ]] && return

    # generate a minimal config file when no configuration is present
    local conf="$md_conf_root/x68000/config"
    if [[ ! -f "$conf" ]]; then
        echo "[WinX68k]" > "$conf"
        echo "StartDir=$romdir/x68000" >> "$conf"
        echo "MenuLanguage=1" >> "$conf" # anything non-zero means US
        # when fluidsynth is enabled, add the soundfont path
        echo "SoundFontFile=/usr/share/sounds/sf2/TimGM6mb.sf2" >> "$conf"
    fi
    chown "$__user":"$__group" "$conf"
}
