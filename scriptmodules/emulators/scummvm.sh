#!/usr/bin/env bash

# This file is part of The RetroPie Project
#
# The RetroPie Project is the legal property of its developers, whose names are
# too numerous to list here. Please refer to the COPYRIGHT.md file distributed with this source.
#
# See the LICENSE.md file at the top-level directory of this distribution and
# at https://raw.githubusercontent.com/RetroPie/RetroPie-Setup/master/LICENSE.md
#

rp_module_id="scummvm"
rp_module_desc="ScummVM"
rp_module_help="Copy your ScummVM games to $romdir/scummvm"
rp_module_licence="GPL3 https://raw.githubusercontent.com/scummvm/scummvm/master/COPYING"
rp_module_repo="git https://github.com/scummvm/scummvm.git"
rp_module_section="opt"
rp_module_flags="sdl2"

function depends_scummvm() {
    local depends=(
        'a52dec'
        'curl'
        'faad2'
        'flac'
        'fluidsynth'
        'freetype2'
        'fribidi'
        'libjpeg-turbo'
        'libmad'
        'libmikmod'
        'libmpeg2'
        'libogg'
        'libpng'
        'libspeechd'
        'libtheora'
        'libvorbis'
        'libvpx'
        'sdl2_net'
        'sdl2'
        'zlib'
    )
    getDepends "${depends[@]}"
}

function sources_scummvm() {
    gitPullOrClone
}

function build_scummvm() {
    rpSwap on 750
    local params=(
        --disable-debug
        --disable-eventrecorder
        --enable-all-engines
        --enable-release
        --enable-vkeybd
        --prefix="${md_inst}"
    )

    ./configure "${params[@]}"
    make clean
    make
    strip "$md_build/scummvm"
    rpSwap off
    md_ret_require="$md_build/scummvm"
}

function install_scummvm() {
    make install
    mkdir -p "$md_inst/extra"
    cp -v backends/vkeybd/packs/vkeybd_*.zip "$md_inst/extra"
}

function configure_scummvm() {
    mkRomDir "scummvm"

    local dir
    for dir in .config .local/share; do
        moveConfigDir "$home/$dir/scummvm" "$md_conf_root/scummvm"
    done

    # Create startup script
    rm -f "$romdir/scummvm/+Launch GUI.sh"
    local name="ScummVM"
    cat > "$romdir/scummvm/+Start $name.sh" << _EOF_
#!/bin/bash
game="\$1"
pushd "$romdir/scummvm" >/dev/null
if ! grep -qs extrapath "\$HOME/.config/scummvm/scummvm.ini"; then
    params="--extrapath="$md_inst/extra""
fi
$md_inst/bin/scummvm --fullscreen \$params --joystick=0 "\$game"
while read id desc; do
    echo "\$desc" > "$romdir/scummvm/\$id.svm"
done < <($md_inst/bin/scummvm --list-targets | tail -n +3)
popd >/dev/null
_EOF_
    chown "$__user":"$__group" "$romdir/scummvm/+Start $name.sh"
    chmod u+x "$romdir/scummvm/+Start $name.sh"

    addEmulator 1 "$md_id" "scummvm" "bash $romdir/scummvm/+Start\ $name.sh %BASENAME%"
    addSystem "scummvm"
}
