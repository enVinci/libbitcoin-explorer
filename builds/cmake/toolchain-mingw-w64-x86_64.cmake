###############################################################################
#  Copyright (c) 2014-2023 libbitcoin-explorer developers (see COPYING).
#
# CMake toolchain file for cross-compiling libbitcoin projects on Linux for
# 64-bit Windows with mingw-w64 (see build-bx.sh).
#
# Usage:
#   PKG_CONFIG_LIBDIR=<prefix>/lib/pkgconfig cmake \
#     -DCMAKE_TOOLCHAIN_FILE=builds/cmake/toolchain-mingw-w64-x86_64.cmake \
#     -DCMAKE_PREFIX_PATH=<prefix> -DCMAKE_INSTALL_PREFIX=<prefix> ...
#
# <prefix> must contain dependencies built for Windows (boost, icu, zmq,
# secp256k1, libbitcoin-*), and PKG_CONFIG_LIBDIR must point into it so that
# pkg-config never resolves Linux host packages.
###############################################################################

set( CMAKE_SYSTEM_NAME Windows )
set( CMAKE_SYSTEM_PROCESSOR x86_64 )

set( MINGW_TRIPLET "x86_64-w64-mingw32" CACHE STRING "mingw-w64 target triplet." )

# The posix thread model is required for std::thread/std::mutex (winpthreads).
find_program( CMAKE_C_COMPILER NAMES ${MINGW_TRIPLET}-gcc-posix ${MINGW_TRIPLET}-gcc REQUIRED )
find_program( CMAKE_CXX_COMPILER NAMES ${MINGW_TRIPLET}-g++-posix ${MINGW_TRIPLET}-g++ REQUIRED )
find_program( CMAKE_RC_COMPILER NAMES ${MINGW_TRIPLET}-windres )

set( CMAKE_FIND_ROOT_PATH "/usr/${MINGW_TRIPLET}" ${CMAKE_PREFIX_PATH} )
set( CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER )
set( CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY )
set( CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY )
set( CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY )

# Dependencies are static libraries, so their headers must not declare their
# symbols as __declspec(dllimport).
set( CMAKE_C_FLAGS_INIT "-DU_STATIC_IMPLEMENTATION -DZMQ_STATIC" )
set( CMAKE_CXX_FLAGS_INIT "-DU_STATIC_IMPLEMENTATION -DZMQ_STATIC" )

# Produce a self-contained executable (no libgcc, libstdc++ or winpthread DLLs).
set( CMAKE_EXE_LINKER_FLAGS_INIT "-static -static-libgcc -static-libstdc++" )

# Winsock and related system libraries required by boost (asio, log) and zmq,
# appended after the static libraries on every link line. These are cache
# entries because Platform/Windows-GNU overwrites the *_INIT variables.
set( MINGW_SYSTEM_LIBRARIES "-lws2_32 -lmswsock -liphlpapi -lbcrypt -lsecur32 -lpsapi -lkernel32 -luser32 -lgdi32 -lwinspool -lshell32 -lole32 -loleaut32 -luuid -lcomdlg32 -ladvapi32" )
set( CMAKE_C_STANDARD_LIBRARIES "${MINGW_SYSTEM_LIBRARIES}" CACHE STRING "Libraries linked by default with all C applications." )
set( CMAKE_CXX_STANDARD_LIBRARIES "${MINGW_SYSTEM_LIBRARIES}" CACHE STRING "Libraries linked by default with all C++ applications." )
