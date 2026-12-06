###############################################################################
#  Copyright (c) 2014-2023 libbitcoin-explorer developers (see COPYING).
#
# CMake toolchain file for cross-compiling libbitcoin projects on Linux for
# 64-bit ARM Linux with the GNU toolchain (Debian/Ubuntu g++-aarch64-linux-gnu),
# see build-bx.sh.
#
# Usage:
#   PKG_CONFIG_LIBDIR=<prefix>/lib/pkgconfig cmake \
#     -DCMAKE_TOOLCHAIN_FILE=builds/cmake/toolchain-aarch64-linux-gnu.cmake \
#     -DCMAKE_PREFIX_PATH=<prefix> -DCMAKE_INSTALL_PREFIX=<prefix> ...
#
# <prefix> must contain dependencies built for aarch64 (boost, icu, zmq,
# secp256k1, libbitcoin-*), and PKG_CONFIG_LIBDIR must point into it so that
# pkg-config never resolves packages of the build host.
###############################################################################

set( CMAKE_SYSTEM_NAME Linux )
set( CMAKE_SYSTEM_PROCESSOR aarch64 )

set( LINUX_TRIPLET "aarch64-linux-gnu" CACHE STRING "GNU target triplet." )
set( LINUX_SYSROOT "/usr/${LINUX_TRIPLET}" CACHE PATH "Target libraries of the cross toolchain." )

find_program( CMAKE_C_COMPILER NAMES ${LINUX_TRIPLET}-gcc REQUIRED )
find_program( CMAKE_CXX_COMPILER NAMES ${LINUX_TRIPLET}-g++ REQUIRED )

set( CMAKE_FIND_ROOT_PATH "${LINUX_SYSROOT}" ${CMAKE_PREFIX_PATH} )
set( CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER )
set( CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY )
set( CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY )
set( CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY )

# Static libstdc++/libgcc, glibc stays dynamic (getaddrinfo needs NSS).
set( CMAKE_EXE_LINKER_FLAGS_INIT "-static-libstdc++ -static-libgcc" )

# Run test executables (ctest) through qemu user emulation when installed.
find_program( QEMU_AARCH64 NAMES qemu-aarch64 qemu-aarch64-static )
if (QEMU_AARCH64)
    set( CMAKE_CROSSCOMPILING_EMULATOR "${QEMU_AARCH64};-L;${LINUX_SYSROOT}" )
endif()
