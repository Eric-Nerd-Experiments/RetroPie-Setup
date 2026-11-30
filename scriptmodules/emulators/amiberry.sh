#!/usr/bin/env bash

# This file is part of The RetroPie Project
#
# The RetroPie Project is the legal property of its developers, whose names are
# too numerous to list here. Please refer to the COPYRIGHT.md file distributed with this source.
#
# See the LICENSE.md file at the top-level directory of this distribution and
# at https://raw.githubusercontent.com/RetroPie/RetroPie-Setup/master/LICENSE.md
#

rp_module_id="amiberry"
rp_module_desc="Amiga emulator with JIT support (forked from uae4arm)"
rp_module_help="ROM Extension: .adf .chd .ipf .lha .zip\n\nCopy your Amiga games to $romdir/amiga\n\nCopy the required BIOS files\nkick13.rom\nkick20.rom\nkick31.rom\nto $biosdir/amiga"
rp_module_licence="GPL3 https://raw.githubusercontent.com/BlitterStudio/amiberry/master/LICENSE"
rp_module_repo="git https://github.com/BlitterStudio/amiberry :_get_branch_amiberry"
rp_module_section="opt"
rp_module_flags=""

function _update_hook_amiberry() {
    local rom
    mkUserDir "$biosdir/amiga"
    for rom in kick13.rom kick20.rom kick31.rom; do
        # if we have a kickstart rom in $biosdir, move it to $biosdir/amiga and symlink the old location
        if [[ -f "$biosdir/$rom" && ! -h "$biosdir/$rom" ]]; then
            moveConfigFile "$biosdir/$rom" "$biosdir/amiga/$rom"
        fi
    done
}

function _get_branch_amiberry() {
    download "https://api.github.com/repos/BlitterStudio/amiberry/releases/latest" - | grep -m 1 tag_name | cut -d\" -f4
}

function depends_amiberry() {
    local depends=(
        'clang'
        'cmake'
        'flac'
        'libmpeg2'
        'libpng'
        'libserialport'
        'libxml2'
        'lld'
        'mpg123'
        'portmidi'
        'sdl2_image'
        'sdl2_ttf'
        'sdl2'
        'wget'
        'zlib'
    )
    getDepends "${depends[@]}"
}

function sources_amiberry() {
    gitPullOrClone
   # Set Fullscreen By Default
    applyPatch "$md_data/01_set_fullscreen.patch"
}

function build_amiberry() {
   # Build CAPSImg
    make clean
    cd external/capsimg
    ./bootstrap
    ./configure
    make clean
    make
    cp capsimg.so "$md_build/plugins"
    cd "$md_build"
    cmake . \
        -B"build" \
        -G"Ninja" \
        -DCMAKE_BUILD_RPATH_USE_ORIGIN="ON" \
        -DCMAKE_BUILD_TYPE="Release" \
        -DCMAKE_INSTALL_PREFIX="${md_inst}" \
        -DCMAKE_C_COMPILER="clang" \
        -DCMAKE_CXX_COMPILER="clang++" \
        -DCMAKE_EXE_LINKER_FLAGS_INIT="-fuse-ld=lld" \
        -DCMAKE_MODULE_LINKER_FLAGS_INIT="-fuse-ld=lld" \
        -DCMAKE_SHARED_LINKER_FLAGS_INIT="-fuse-ld=lld" \
        -Wno-dev
    ninja -C build clean
    ninja -C build
    md_ret_require="$md_build/amiberry"
}

function install_amiberry() {
    md_ret_files=(
        'abr'
        'amiberry'
        'data'
        'plugins'
        'kickstarts'
    )

    cp -R "$md_build/whdboot" "$md_inst/whdboot-dist"
}

function configure_amiberry() {
    addEmulator 1 "amiberry" "amiga" "$md_inst/amiberry.sh %ROM%"
    addEmulator 0 "amiberry-a500" "amiga" "$md_inst/amiberry.sh %ROM% --model A500"
    addEmulator 0 "amiberry-a500plus" "amiga" "$md_inst/amiberry.sh %ROM% --model A500P"
    addEmulator 0 "amiberry-a1200" "amiga" "$md_inst/amiberry.sh %ROM% --model A1200"
    addEmulator 0 "amiberry-a4000" "amiga" "$md_inst/amiberry.sh %ROM% --model A4000"
    addEmulator 0 "amiberry-cdtv" "amiga" "$md_inst/amiberry.sh %ROM% --model CDTV"
    addEmulator 0 "amiberry-cd32" "amiga" "$md_inst/amiberry.sh %ROM% --model CD32"
    addSystem "amiga"

    [[ "$md_mode" == "remove" ]] && return

    mkRomDir "amiga"

    mkUserDir "$md_conf_root/amiga"
    mkUserDir "$md_conf_root/amiga/amiberry"

    # move config / save folders to $md_conf_root/amiga/amiberry
    local dir
    for dir in conf nvram savestates screenshots; do
        moveConfigDir "$md_inst/$dir" "$md_conf_root/amiga/amiberry/$dir"
    done

    # set various media paths to the 'amiga' rom folder
    iniConfig "=" "" "$md_inst/conf/amiberry.conf"
    iniSet "rom_path" "$biosdir/amiga"
    iniSet "floppy_path" "$romdir/amiga"
    iniSet "harddrive_path" "$romdir/amiga"
    iniSet "cdrom_path" "$romdir/amiga"
    iniSet "lha_path" "$romdir/amiga"
    chown "$__user":"$__group" "$md_inst/conf/amiberry.conf"

    # check for cd32.nvr and move it to $md_conf_root/amiga/amiberry/nvram
    if [[ -f "$md_conf_root/amiga/amiberry/cd32.nvr" ]]; then
        mv "$md_conf_root/amiga/amiberry/cd32.nvr" "$md_conf_root/amiga/amiberry/nvram/"
    fi

    moveConfigDir "$md_inst/kickstarts" "$biosdir/amiga"
    chown -R "$__user":"$__group" "$biosdir/amiga"

    # symlink the retroarch config / autoconfigs for amiberry to use
    ln -sf "$configdir/all/retroarch/autoconfig" "$md_inst/controllers"
    ln -sf "$configdir/all/retroarch.cfg" "$md_inst/conf/retroarch.cfg"

    local config_dir="$md_conf_root/amiga/amiberry"

    # create whdboot config area
    moveConfigDir "$md_inst/whdboot" "$config_dir/whdboot"

    # copy game-data, save-data folders, boot-data.zip and WHDLoad
    cp -R "$md_inst/whdboot-dist/"{game-data,save-data,boot-data.zip,WHDLoad} "$config_dir/whdboot/"

    chown -R "$__user":"$__group" "$config_dir/whdboot"

    # copy shared uae4arm/amiberry launch script while setting is_amiberry=1
    sed "s/is_amiberry=0/is_amiberry=1/" "$md_data/../uae4arm/uae4arm.sh" >"$md_inst/amiberry.sh"
    chmod a+x "$md_inst/amiberry.sh"

    local script="+Start Amiberry.sh"
    cat > "$romdir/amiga/$script" << _EOF_
#!/bin/bash
"$md_inst/amiberry.sh"
_EOF_
    chmod a+x "$romdir/amiga/$script"
    chown "$__user":"$__group" "$romdir/amiga/$script"
}
