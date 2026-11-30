#!/usr/bin/env bash

# This file is part of The RetroPie Project
#
# The RetroPie Project is the legal property of its developers, whose names are
# too numerous to list here. Please refer to the COPYRIGHT.md file distributed with this source.
#
# See the LICENSE.md file at the top-level directory of this distribution and
# at https://raw.githubusercontent.com/RetroPie/RetroPie-Setup/master/LICENSE.md
#

rp_module_id="dolphin"
rp_module_desc="Gamecube/Wii emulator Dolphin"
rp_module_help="ROM Extensions: .gcm .iso .wbfs .ciso .gcz .rvz .wad .wbfs\n\nCopy your Gamecube roms to $romdir/gc and Wii roms to $romdir/wii"
rp_module_licence="GPL2 https://raw.githubusercontent.com/dolphin-emu/dolphin/master/COPYING"
rp_module_repo="git https://github.com/dolphin-emu/dolphin.git"
rp_module_section="exp"
rp_module_flags="64bit"

function depends_dolphin() {
    local depends=(
        'alsa-lib'
        'bluez-libs'
        'bzip2'
        'clang'
        'cmake'
        'curl'
        'enet'
        'ffmpeg'
        'fmt'
        'hidapi'
        'libffi'
        'libspng'
        'libusb'
        'libx11'
        'libxi'
        'libxkbcommon'
        'libxml2'
        'lz4'
        'lzo'
        'miniupnpc'
        'minizip-ng'
        'ninja'
        'pugixml'
        'qt6-base'
        'qt6-svg'
        'sdl2'
        'sfml'
        'soundtouch'
        'speexdsp'
        'xxhash'
        'xz'
        'zlib-ng'
        'zstd'
    )
    getDepends "${depends[@]}"
}

function sources_dolphin() {
    gitPullOrClone
    # Set Default Config Path(s)
    applyPatch "${md_data}/01_set_default_config_path.patch"

    # Fix MiniZip Name
    sed -e "s|\"minizip>=4.0.4\"|\"minizip-ng>=4.0.4\"|g" -i "${md_build}/CMakeLists.txt"
}

function build_dolphin() {
    # Dolphin Will Not Link With 'lld' Or 'mold'
    cmake . \
        -B"build" \
        -G"Ninja" \
        -DCMAKE_BUILD_RPATH_USE_ORIGIN="ON" \
        -DCMAKE_BUILD_TYPE="Release" \
        -DCMAKE_C_COMPILER="clang" \
        -DCMAKE_CXX_COMPILER="clang++" \
        -DCMAKE_EXE_LINKER_FLAGS="${LDFLAGS} -Wl,--copy-dt-needed-entries" \
        -DCMAKE_INSTALL_PREFIX="$md_inst" \
        -DENABLE_ANALYTICS="OFF" \
        -DENABLE_AUTOUPDATE="OFF" \
        -DENABLE_LTO="ON" \
        -DENABLE_QT="ON" \
        -DENABLE_SDL="ON" \
        -DENABLE_TESTS="OFF" \
        -DUSE_DISCORD_PRESENCE="OFF" \
        -DUSE_SYSTEM_LIBMGBA="OFF" \
        -DUSE_SYSTEM_LIBS="ON" \
		-DUSE_SYSTEM_MBEDTLS="OFF" \
        -Wno-dev
    ninja -C build clean
    ninja -C build
    md_ret_require="$md_build/build/Binaries/dolphin-emu"
}

function install_dolphin() {
ninja -C build install/strip
}

function configure_dolphin() {
    mkRomDir "gc"
    mkRomDir "wii"

    local launch_prefix
    isPlatform "kms" && launch_prefix="XINIT-WM:"

    addEmulator 0 "$md_id" "gc" "$launch_prefix$md_inst/bin/dolphin-emu-nogui -e %ROM%"
    addEmulator 1 "$md_id-gui" "gc" "$launch_prefix$md_inst/bin/dolphin-emu -b -e %ROM%"
    addEmulator 0 "$md_id" "wii" "$launch_prefix$md_inst/bin/dolphin-emu-nogui -e %ROM%"
    addEmulator 1 "$md_id-gui" "wii" "$launch_prefix$md_inst/bin/dolphin-emu -b -e %ROM%"

    addSystem "gc"
    addSystem "wii"

    [[ "$md_mode" == "remove" ]] && return

    # Move the other dolphin-emu options, memory card saves etc
    moveConfigDir "$home/.local/share/dolphin-emu" "$md_conf_root/gc/local"
    mkUserDir "$md_conf_root/gc/local"

    moveConfigDir "$home/.config/dolphin-emu" "$md_conf_root/gc/Config"
    mkUserDir "$md_conf_root/gc/Config"
    # preset a few options on a first installation
    if [[ ! -f "$md_conf_root/gc/Config/Dolphin.ini" ]]; then
        cat >"$md_conf_root/gc/Config/Dolphin.ini" <<_EOF_
[Display]
FullscreenDisplayRes = Auto
Fullscreen = True
RenderToMain = True
KeepWindowOnTop = True
[Interface]
ConfirmStop = False
[General]
ISOPath0 = "$home/RetroPie/roms/gc"
ISOPath1 = "$home/RetroPie/roms/wii"
ISOPaths = 2
[Core]
AutoDiscChange = True
_EOF_
    fi
    # use the GLES(3) render path on platforms where it's available
    if [[ ! -f "$md_conf_root/gc/Config/GFX.ini" ]] && isPlatform "gles3"; then
        cat >"$md_conf_root/gc/Config/GFX.ini" <<_EOF2_
[Settings]
PreferGLES = True
_EOF2_
    fi

    chown -R "$__user":"$__group" "$md_conf_root/gc/Config"
}
