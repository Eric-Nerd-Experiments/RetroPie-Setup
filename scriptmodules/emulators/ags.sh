#!/usr/bin/env bash

# This file is part of The RetroPie Project
#
# The RetroPie Project is the legal property of its developers, whose names are
# too numerous to list here. Please refer to the COPYRIGHT.md file distributed with this source.
#
# See the LICENSE.md file at the top-level directory of this distribution and
# at https://raw.githubusercontent.com/RetroPie/RetroPie-Setup/master/LICENSE.md
#

rp_module_id="ags"
rp_module_desc="Adventure Game Studio - Adventure game engine"
rp_module_help="ROM Extension: .exe\n\nCopy your Adventure Game Studio roms to $romdir/ags/<game>/"
rp_module_licence="OTHER https://raw.githubusercontent.com/adventuregamestudio/ags/master/License.txt"
rp_module_repo="git https://github.com/adventuregamestudio/ags.git release-3.6.0"
rp_module_section="opt"
rp_module_flags=""

function depends_ags() {
    local depends=(
        'clang'
        'cmake'
        'doxygen'
        'freetype2'
        'libogg'
        'libtheora'
        'libvorbis'
        'libxxf86vm'
        'lld'
        'ninja'
        'sdl2_mixer'
        'sdl2'
    )
    getDepends "${depends[@]}"
}

function sources_ags() {
    gitPullOrClone
}

function build_ags() {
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
        -DAGS_USE_LOCAL_ALL_LIBRARIES="ON" \
        -DAGS_USE_LOCAL_SDL2_SOUND="OFF" \
        -Wno-dev
    ninja -C build clean
    ninja -C build
    md_ret_require="$md_build/ags"
}

function install_ags() {
    ninja -C build install/strip
    # install Eawpatches GUS patch set (see: http://liballeg.org/digmid.html)
    download "http://www.eglebbk.dds.nl/program/download/digmid.dat" - | bzcat >"$md_inst/bin/patches.dat"
}

function configure_ags() {
    local launcher="$md_inst/launch_ags.sh"

    moveConfigDir "$home/.local/share/ags" "$md_conf_root/ags"
    mkRomDir "ags"

    if [[ "$md_mode" == "install" ]]; then
        _create_launcher_ags "$launcher"
    fi

    addEmulator 1 "$md_id" "ags" "bash '$launcher' %ROM%" "Adventure Game Studio" ".exe"
    addSystem "ags"
}

function _create_launcher_ags() {
    local launcher="$1"
    local binary="$md_inst/bin/ags"
    local params=(
        "--fullscreen"
        "--gfxdriver ogl"
    )

    cat > "$launcher" << _EOF_
#! /usr/bin/env bash

# ROM usually denotes ".../roms/ags/<something>.exe" whereas the game files are
# expected in "<something>/" subfolder. <something>.exe and <something>/ are
# expected to be sibling in the $romdir/ags folder.
ROM=\$1
fn="\${ROM##*/}"
subfolder="\${fn%.*}"
path="\${ROM%/*}"

# only hint the emulator to the subfolder if it exists, because some games
# can be run with a single AGS exe and do not require a game subfolder
if [[ -d "\$path/\$subfolder/" ]] ; then
    ROM="\$path/\$subfolder/"
fi

echo "ROM parameter for AGS engine: \$ROM" >> /dev/shm/runcommand.log
$binary "${params[*]}" "\$ROM"
_EOF_

    chown "$__user":"$__group" "$launcher"
    chmod u+x "$launcher"
}
