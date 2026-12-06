###############################################################################
#  Copyright (c) 2014-2023 libbitcoin-explorer developers (see COPYING).
#
# CMake toolchain file for cross-compiling libbitcoin projects on Linux for
# 64-bit ARM Android (arm64-v8a, e.g. for Termux on a Google Pixel) with the
# Android NDK, see build-bx.sh.
#
# Usage:
#   PKG_CONFIG_LIBDIR=<prefix>/lib/pkgconfig cmake \
#     -DCMAKE_TOOLCHAIN_FILE=builds/cmake/toolchain-aarch64-linux-android.cmake \
#     -DANDROID_NDK=<ndk> \
#     -DCMAKE_PREFIX_PATH=<prefix> -DCMAKE_INSTALL_PREFIX=<prefix> ...
#
# <ndk> defaults to the ANDROID_NDK_HOME or ANDROID_NDK_ROOT environment
# variable. <prefix> must contain dependencies built for aarch64 Android
# (boost, icu, zmq, secp256k1, libbitcoin-*), and PKG_CONFIG_LIBDIR must point
# into it so that pkg-config never resolves packages of the build host.
###############################################################################

if (NOT ANDROID_NDK)
    if (DEFINED ENV{ANDROID_NDK_HOME})
        set( ANDROID_NDK "$ENV{ANDROID_NDK_HOME}" )
    elseif (DEFINED ENV{ANDROID_NDK_ROOT})
        set( ANDROID_NDK "$ENV{ANDROID_NDK_ROOT}" )
    else()
        message( FATAL_ERROR "Set ANDROID_NDK (or ANDROID_NDK_HOME) to the Android NDK." )
    endif()
endif()

set( ANDROID_NDK "${ANDROID_NDK}" CACHE PATH "Android NDK." )
set( ANDROID_ABI "arm64-v8a" CACHE STRING "Android ABI." )
set( ANDROID_PLATFORM "android-24" CACHE STRING "Minimum Android API level (24 is Android 7.0, the minimum of Termux)." )
set( ANDROID_STL "c++_static" CACHE STRING "Android C++ library (static, bx needs only Android system libraries)." )

# 16 KB page alignment (required on 16 KB page devices), the default of NDK r28
# and newer.
set( ANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES ON CACHE BOOL "Support 16 KB page sizes." )

include( "${ANDROID_NDK}/build/cmake/android.toolchain.cmake" )

list( APPEND CMAKE_TRY_COMPILE_PLATFORM_VARIABLES
    ANDROID_NDK
    ANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES )

# The NDK adds its build host toolchain to CMAKE_PREFIX_PATH, which libbitcoin
# writes into the prefix of its pkg-config files (linking host libraries).
list( REMOVE_ITEM CMAKE_PREFIX_PATH "${ANDROID_TOOLCHAIN_ROOT}" )

# The NDK always compiles with debug information (for crash reports), which
# quadruples the size of the static libraries. Build release code as on the
# other targets.
foreach( FLAGS CMAKE_C_FLAGS CMAKE_CXX_FLAGS CMAKE_ASM_FLAGS )
    string( REGEX REPLACE "(^| )-g( |$)" " " ${FLAGS} "${${FLAGS}}" )
endforeach()

# Find the dependencies in the prefix besides the NDK sysroot.
list( APPEND CMAKE_FIND_ROOT_PATH ${CMAKE_PREFIX_PATH} )
