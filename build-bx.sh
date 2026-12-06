#!/bin/bash
###############################################################################
#  Copyright (c) 2014-2023 libbitcoin-explorer developers (see COPYING).
###############################################################################
# Build a self-contained bx and its dependencies on Linux, natively or
# cross-compiled for 64-bit Windows, 64-bit ARM Linux and 64-bit ARM Android
# (Termux), and optionally package each target for deployment. ICU, Boost,
# secp256k1, ZeroMQ and libbitcoin-system, -protocol, -client and -network
# are built as static libraries into a private prefix per target, then bx is
# built from this source tree. Nothing is installed into the host system and
# sudo is not required.
#
# Targets:
# linux                    Linux for the architecture of the build host.
# linux-aarch64            64-bit ARM Linux (e.g. Raspberry Pi with
#                            64-bit Raspberry Pi OS), cross-compiled with
#                            aarch64-linux-gnu-g++ on other hosts.
# linux-x86_64             64-bit x86 Linux (native on x86_64 hosts only).
# android-aarch64          64-bit ARM Android 7.0 (API 24) and newer, to run
#                            in Termux,
#                            cross-compiled with the Android NDK.
# windows                  64-bit Windows, cross-compiled with mingw-w64.
# all                      windows, linux-x86_64, linux-aarch64 and
#                            android-aarch64.
#
# Linux executables link glibc dynamically and everything else statically,
# so they run on distributions with the same or a newer glibc than the build
# host or cross toolchain (e.g. glibc 2.35 of Ubuntu 22.04). Android
# executables link only Android system libraries (libc, libm, libdl)
# dynamically and are aligned for 16 KB memory pages.
#
# Script options:
# --target=<list>          Comma-separated targets (defaults to linux, or to
#                            all with --deploy).
# --deploy[=<path>]        Package the prefix of each target (bx, headers and
#                            static libraries) as
#                            <path>/bx-<version>-<os>-<arch>.tar.gz, to be
#                            extracted into /usr/local (as /usr/local/bx), and
#                            for Linux targets also as Debian (.deb) and RPM
#                            (.rpm) packages installing /usr/local/bx with
#                            /usr/local/bin/bx. Android is packaged for
#                            Termux ($PREFIX/opt/bx with $PREFIX/bin/bx) as
#                            .tar.gz and Termux .deb. Write
#                            <path>/SHA256SUMS. <path> defaults to ./dist.
# --formats=<list>         Comma-separated package formats of --deploy:
#                            tar.gz, deb and/or rpm (defaults to all).
# --maintainer=<identity>  Package maintainer, "Name <email>" (defaults to
#                            $DEBFULLNAME <$DEBEMAIL> or a neutral identity).
# --build-dir=<path>       Location of downloaded and intermediate files
#                            (single target, defaults to ./build-<target>).
# --prefix=<path>          Install location of the static libraries and bx
#                            (single target, defaults to <build-dir>/prefix).
# --local-repos=<path>     Build the libbitcoin libraries found in <path>
#                            (e.g. <path>/libbitcoin-system) instead of
#                            cloning them from GitHub (envinci, version3).
# --ndk=<path>             Android NDK r27 or newer for android-aarch64
#                            (defaults to $ANDROID_NDK_HOME or
#                            $ANDROID_NDK_ROOT, otherwise NDK r30 is
#                            downloaded into <build-dir>).
# --without-icu            Compile without ICU (no BIP-38/BIP-39 passphrase
#                            normalization, smaller executable).
# --with-tests             Also build libbitcoin-explorer-test and run its
#                            offline tests (Linux targets, through qemu-aarch64
#                            for linux-aarch64 when it is installed; for
#                            android-aarch64 it is only built, run it in
#                            Termux).
# --jobs=<number>          Number of parallel build jobs (defaults to cores).
# --help                   Display usage, overriding script execution.
#
# Requirements (Debian/Ubuntu package names):
#   g++ make cmake autoconf automake libtool pkg-config git curl bzip2 patch,
#   mingw-w64 for windows, g++-aarch64-linux-gnu for linux-aarch64, unzip for
#   android-aarch64 (to unpack the NDK), dpkg (dpkg-deb) and rpm (rpmbuild)
#   for the deb and rpm formats of --deploy, and optionally wine64 (bx.exe)
#   and qemu-user (linux-aarch64) to run tests.
#
# bx reads its default configuration from /usr/local/bx/etc/libbitcoin/bx.cfg
# on Linux (override with --config or BX_CONFIG), from
# $PREFIX/opt/bx/etc/libbitcoin/bx.cfg in Termux and from
# C:\ProgramData\libbitcoin\bx.cfg on Windows.
#
# The result is <build-dir>/bx (or bx.exe). Completed steps are skipped when
# the script is run again; delete <build-dir>/.done-<name> to rebuild a single
# dependency (e.g. .done-libbitcoin-system) or <build-dir> to start over.
###############################################################################
set -euo pipefail

MINGW_TRIPLET="x86_64-w64-mingw32"
GITHUB_OWNER="envinci"
LIBBITCOIN_BRANCH="version3"
SECP256K1_BRANCH="version7"
DEPLOY_PREFIX="/usr/local/bx"
LINK_PREFIX="/usr/local"
ALL_TARGETS="windows,linux-x86_64,linux-aarch64,android-aarch64"

# Android 7.0, the minimum of Termux.
ANDROID_API="24"
TERMUX_PREFIX="/data/data/com.termux/files/usr"

# NDK_VERSION="r27d"
# NDK_ARCHIVE="android-ndk-r27d-linux.zip"
# NDK_SHA256="601246087a682d1944e1e16dd85bc6e49560fe8b6d61255be2829178c8ed15d9"
# NDK_URLS=(
# "https://dl.google.com/android/repository/android-ndk-r27d-linux.zip")

NDK_VERSION="r30"
NDK_ARCHIVE="android-ndk-r30-linux.zip"
NDK_SHA256="753611f410d002cfcd3f3dc2ef49aad532089d3180b436c060a90bf0fcb64df2"
NDK_URLS=(
"https://dl.google.com/android/repository/android-ndk-r30-linux.zip")

ICU_ARCHIVE="icu4c-55_2-src.tgz"
ICU_SHA256="eda2aa9f9c787748a2e2d310590720ca8bcc6252adf6b4cfb03b65bef9d66759"
ICU_URLS=(
"https://github.com/unicode-org/icu/releases/download/release-55-2/icu4c-55_2-src.tgz"
"https://github.com/enVinci/libbitcoin-explorer/releases/download/v3.8.0/icu4c-55_2-src.tgz"
"https://bitbucket.org/envinci1/libbitcoin-explorer/downloads/icu4c-55_2-src.tgz")

BOOST_ARCHIVE="boost_1_73_0.tar.bz2"
BOOST_SHA256="4eb3b8d442b426dc35346235c8733b5ae35ba431690e38c6a8263dce9fcbb402"
BOOST_URLS=(
"http://downloads.sourceforge.net/project/boost/boost/1.73.0/boost_1_73_0.tar.bz2"
"https://github.com/enVinci/libbitcoin-explorer/releases/download/v3.8.0/boost_1_73_0.tar.bz2"
"https://bitbucket.org/envinci1/libbitcoin-explorer/downloads/boost_1_73_0.tar.bz2")

ZMQ_ARCHIVE="zeromq-4.3.4.tar.gz"
ZMQ_SHA256="c593001a89f5a85dd2ddf564805deb860e02471171b3f204944857336295c3e5"
ZMQ_URLS=(
"https://github.com/zeromq/libzmq/releases/download/v4.3.4/zeromq-4.3.4.tar.gz"
"https://github.com/enVinci/libbitcoin-explorer/releases/download/v3.8.0/zeromq-4.3.4.tar.gz"
"https://bitbucket.org/envinci1/libbitcoin-explorer/downloads/zeromq-4.3.4.tar.gz")

BOOST_OPTIONS=(
"--with-atomic"
"--with-chrono"
"--with-date_time"
"--with-filesystem"
"--with-iostreams"
"--with-locale"
"--with-log"
"--with-program_options"
"--with-regex"
"--with-system"
"--with-thread"
"--with-test")

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
SOURCE_DIR=$(dirname "$SCRIPT")

# Utilities.
#==============================================================================
usage()
{
    sed -n '/^# Build a self-contained/,/^####/{/^####/d;s/^# \{0,1\}//;p}' \
        "$SCRIPT"
}

message()
{
    printf '\n==> %s\n' "$*"
}

fail()
{
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

is_done()
{
    [[ -f "$BUILD_DIR/.done-$1" ]]
}

mark_done()
{
    touch "$BUILD_DIR/.done-$1"
}

require_tool()
{
    command -v "$1" > /dev/null || fail "'$1' is required but was not found."
}

# Download an archive into <build-dir>/downloads, verifying its sha256.
download()
{
    local ARCHIVE=$1
    local SHA256=$2
    shift 2
    local FILE="$BUILD_DIR/downloads/$ARCHIVE"

    mkdir -p "$BUILD_DIR/downloads"
    if [[ -f "$FILE" ]] && echo "$SHA256  $FILE" | sha256sum --check --status; then
        return
    fi

    local URL
    for URL in "$@"; do
        message "Downloading $URL"
        if curl --fail --location --retry 3 --output "$FILE.part" "$URL" &&
            echo "$SHA256  $FILE.part" | sha256sum --check --status; then
            mv "$FILE.part" "$FILE"
            return
        fi
        echo "Download failed or checksum mismatch: $URL" >&2
    done

    rm -f "$FILE.part"
    fail "unable to download $ARCHIVE"
}

# Extract a downloaded archive into <build-dir>/src (fresh on every call).
extract()
{
    local ARCHIVE=$1
    local DIRECTORY=$2

    rm -rf "${BUILD_DIR:?}/src/$DIRECTORY"
    mkdir -p "$BUILD_DIR/src"
    tar --extract --file "$BUILD_DIR/downloads/$ARCHIVE" --directory "$BUILD_DIR/src"
}

clone()
{
    local REPOSITORY=$1
    local BRANCH=$2
    local DIRECTORY="$BUILD_DIR/src/$REPOSITORY"

    if [[ ! -d "$DIRECTORY/.git" ]]; then
        rm -rf "$DIRECTORY"
        git clone --depth 1 --branch "$BRANCH" \
            "https://github.com/$GITHUB_OWNER/$REPOSITORY" "$DIRECTORY"
    fi
}

# Print the path of a local checkout of a libbitcoin repository, if any.
local_repository()
{
    local REPOSITORY=$1

    if [[ -n $LOCAL_REPOS && -f "$LOCAL_REPOS/$REPOSITORY/builds/cmake/CMakeLists.txt" ]]; then
        echo "$LOCAL_REPOS/$REPOSITORY"
    fi
}

# Use the given Android NDK, or download and unpack NDK_VERSION into
# <build-dir>.
install_ndk()
{
    NDK=${NDK:-${ANDROID_NDK_HOME:-${ANDROID_NDK_ROOT:-}}}

    if [[ -z $NDK ]]; then
        NDK="$BUILD_DIR/android-ndk-$NDK_VERSION"
        if ! is_done "ndk-$NDK_VERSION"; then
            [[ $HOST_ARCH == x86_64 ]] ||
                fail "the Android NDK $NDK_VERSION requires an x86_64 build host, use --ndk."
            require_tool curl
            require_tool unzip
            download "$NDK_ARCHIVE" "$NDK_SHA256" "${NDK_URLS[@]}"
            message "Unpacking the Android NDK $NDK_VERSION"
            rm -rf "$NDK"
            unzip -q "$BUILD_DIR/downloads/$NDK_ARCHIVE" -d "$BUILD_DIR"
            mark_done "ndk-$NDK_VERSION"
        fi
    fi

    [[ -f "$NDK/build/cmake/android.toolchain.cmake" ]] ||
        fail "'$NDK' is not an Android NDK, check --ndk or ANDROID_NDK_HOME."
    NDK=$(cd "$NDK" && pwd)

    # The static libraries in <build-dir> must not mix NDK versions.
    local REVISION BUILT
    REVISION=$(sed -n 's/^Pkg\.Revision *= *//p' "$NDK/source.properties")
    BUILT=$(cat "$BUILD_DIR/.ndk-revision" 2> /dev/null || true)
    [[ -z $BUILT || $BUILT == "$REVISION" ]] ||
        fail "$BUILD_DIR was built with NDK $BUILT, delete it to build with NDK $REVISION."
    echo "$REVISION" > "$BUILD_DIR/.ndk-revision"
}

# Configure and build a libbitcoin cmake project out of source.
build_cmake_project()
{
    local NAME=$1
    local PROJECT_SOURCE=$2
    shift 2
    local OBJECT_DIR="$BUILD_DIR/obj/$NAME"

    message "Building $NAME ($PROJECT_SOURCE)"
    cmake -S "$PROJECT_SOURCE/builds/cmake" -B "$OBJECT_DIR" \
        "${CMAKE_TARGET_OPTIONS[@]}" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_PREFIX_PATH="$PREFIX" \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" \
        -DBUILD_SHARED_LIBS=OFF \
        -DBOOST_ROOT="$PREFIX" \
        -DBoost_NO_SYSTEM_PATHS=ON \
        -Dpkgconfigdir="$PREFIX/lib/pkgconfig" \
        -Dwith-icu="$WITH_ICU" \
        "$@"
    cmake --build "$OBJECT_DIR" --parallel "$JOBS"
}

# Dependency builds.
#==============================================================================
build_icu()
{
    is_done icu && return
    download "$ICU_ARCHIVE" "$ICU_SHA256" "${ICU_URLS[@]}"
    extract "$ICU_ARCHIVE" icu

    local ICU_SOURCE="$BUILD_DIR/src/icu/source"
    local ICU_OPTIONS=(
        "--disable-extras"
        "--disable-icuio"
        "--disable-layout"
        "--disable-layoutex"
        "--disable-tests"
        "--disable-samples")

    if [[ $CROSS == yes ]]; then
        # Cross builds of ICU use data tools compiled for the build host.
        message "Building ICU tools for the build host"
        rm -rf "$BUILD_DIR/obj/icu-host"
        mkdir -p "$BUILD_DIR/obj/icu-host"
        pushd "$BUILD_DIR/obj/icu-host" > /dev/null
        CC=gcc CXX=g++ CFLAGS="-O2 -w" CXXFLAGS="-O2 -w" \
            "$ICU_SOURCE/configure" "${ICU_OPTIONS[@]}"
        make -j "$JOBS"
        popd > /dev/null

        ICU_OPTIONS+=(
            "--with-cross-build=$BUILD_DIR/obj/icu-host"
            "--disable-tools")
    fi

    message "Building ICU"
    rm -rf "$BUILD_DIR/obj/icu"
    mkdir -p "$BUILD_DIR/obj/icu"
    pushd "$BUILD_DIR/obj/icu" > /dev/null
    CC="$CC" CXX="$CXX" CFLAGS="-O2 -w" CXXFLAGS="-O2 -w" \
        "$ICU_SOURCE/configure" \
        "${HOST_OPTIONS[@]}" \
        "--prefix=$PREFIX" \
        "--enable-static" \
        "--disable-shared" \
        "${ICU_OPTIONS[@]}"
    make -j "$JOBS"
    make install
    popd > /dev/null

    if [[ $TARGET_OS == windows ]]; then
        # The mingw cross build installs the data as sicudt.a, leaving the
        # empty stub data library as libsicudt.a. Also provide the library
        # names that boost.locale links (icuuc, icui18n, icudata), otherwise
        # boost silently builds without its ICU backend.
        pushd "$PREFIX/lib" > /dev/null
        mv -f sicudt.a libsicudt.a
        ln -sf libsicuuc.a libicuuc.a
        ln -sf libsicuin.a libicui18n.a
        ln -sf libsicudt.a libicudata.a
        popd > /dev/null
    fi

    "$NM" "$PREFIX/lib/libicudata.a" | grep icudt55_dat > /dev/null ||
        fail "the ICU data library does not contain the ICU data."

    mark_done icu
}

build_boost()
{
    is_done boost && return
    download "$BOOST_ARCHIVE" "$BOOST_SHA256" "${BOOST_URLS[@]}"
    extract "$BOOST_ARCHIVE" boost_1_73_0

    message "Building Boost"
    pushd "$BUILD_DIR/src/boost_1_73_0" > /dev/null

    # Backports of boostorg/numeric_conversion 50a1eae (Boost 1.81) and of
    # the Boost.Log 1.80 strictest_lock.hpp: clang 16 and newer (e.g. of the
    # Android NDK) reject the out of range enum values of mpl::integral_c.
    sed -i -e 's|"boost/mpl/integral_c.hpp"|"boost/type_traits/integral_constant.hpp"|' \
        -e 's|<boost/mpl/integral_c.hpp>|<boost/type_traits/integral_constant.hpp>|' \
        -e 's|mpl::integral_c<|boost::integral_constant<|g' \
        boost/numeric/conversion/detail/int_float_mixture.hpp \
        boost/numeric/conversion/detail/sign_mixture.hpp \
        boost/numeric/conversion/detail/udt_builtin_mixture.hpp \
        boost/log/utility/strictest_lock.hpp

    local LOCALE_OPTIONS=()
    local TARGET_OPTIONS=()

    if [[ $WITH_ICU == yes ]]; then
        # Boost ICU detection cannot link static ICU libraries, ICU is linked
        # into bx through pkg-config (as install-cmake.sh does).
        printf "%s" "int main() { return 0; }" > libs/regex/build/has_icu_test.cpp
        printf "%s" "int main() { return 0; }" > libs/locale/build/has_icu_test.cpp
        LOCALE_OPTIONS+=(
            "boost.locale.icu=on"
            "boost.locale.iconv=off"
            "boost.locale.posix=off"
            "-sICU_PATH=$PREFIX")
    elif [[ $TARGET_OS == windows || $TARGET_OS == android ]]; then
        # Android provides iconv only from API 28 on.
        LOCALE_OPTIONS+=(
            "boost.locale.icu=off"
            "boost.locale.iconv=off"
            "boost.locale.posix=off"
            "--disable-icu")
    else
        LOCALE_OPTIONS+=(
            "boost.locale.icu=off"
            "boost.locale.iconv=on"
            "boost.locale.posix=on"
            "--disable-icu")
    fi

    ./bootstrap.sh --with-toolset=gcc

    if [[ $TARGET_OS == android ]]; then
        printf "using clang : android : %s : <archiver>%s <ranlib>%s ;\n" \
            "$CXX" "$AR" "$RANLIB" > user-config-cross.jam

        TARGET_OPTIONS+=(
            "--user-config=user-config-cross.jam"
            "toolset=clang-android"
            "address-model=64"
            "target-os=android"
            "threadapi=pthread"
            "architecture=arm"
            "binary-format=elf"
            "abi=aapcs")
    elif [[ $CROSS == yes ]]; then
        printf "using gcc : cross : %s : <archiver>%s <ranlib>%s <rc>%s ;\n" \
            "$CXX" "$TRIPLET-ar" "$TRIPLET-ranlib" "$TRIPLET-windres" \
            > user-config-cross.jam

        TARGET_OPTIONS+=(
            "--user-config=user-config-cross.jam"
            "toolset=gcc-cross"
            "address-model=64")

        if [[ $TARGET_OS == windows ]]; then
            TARGET_OPTIONS+=(
                "target-os=windows"
                "threadapi=win32"
                "architecture=x86"
                "binary-format=pe"
                "abi=ms")

            if [[ $WITH_ICU == yes ]]; then
                TARGET_OPTIONS+=("define=U_STATIC_IMPLEMENTATION")
            fi
        else
            TARGET_OPTIONS+=(
                "target-os=linux"
                "threadapi=pthread"
                "architecture=arm"
                "binary-format=elf"
                "abi=aapcs")
        fi
    else
        TARGET_OPTIONS+=("toolset=gcc")
    fi

    ./b2 install \
        "--prefix=$PREFIX" \
        "--layout=system" \
        "${TARGET_OPTIONS[@]}" \
        "cxxstd=11" \
        "variant=release" \
        "threading=multi" \
        "link=static" \
        "warnings=off" \
        "-sNO_BZIP2=1" \
        "-sNO_ZSTD=1" \
        "-sNO_LZMA=1" \
        "-sNO_ZLIB=1" \
        "${LOCALE_OPTIONS[@]}" \
        "-j$JOBS" \
        "-d0" \
        "-q" \
        "${BOOST_OPTIONS[@]}"

    popd > /dev/null

    if [[ $WITH_ICU == yes ]] &&
        ! "$NM" -C "$PREFIX/lib/libboost_locale.a" | grep impl_icu > /dev/null; then
        fail "boost.locale was built without its ICU backend."
    fi

    mark_done boost
}

build_secp256k1()
{
    is_done secp256k1 && return
    clone secp256k1 "$SECP256K1_BRANCH"

    message "Building secp256k1"
    pushd "$BUILD_DIR/src/secp256k1" > /dev/null
    ./autogen.sh
    popd > /dev/null

    rm -rf "$BUILD_DIR/obj/secp256k1"
    mkdir -p "$BUILD_DIR/obj/secp256k1"
    pushd "$BUILD_DIR/obj/secp256k1" > /dev/null
    CC="$CC" CFLAGS="-O2 -w" CC_FOR_BUILD=gcc \
        "$BUILD_DIR/src/secp256k1/configure" \
        "${HOST_OPTIONS[@]}" \
        "--prefix=$PREFIX" \
        "--enable-static" \
        "--disable-shared" \
        "--disable-tests" \
        "--disable-exhaustive-tests" \
        "--disable-benchmark" \
        "--enable-module-recovery" \
        "--with-bignum=no"
    make -j "$JOBS"
    make install
    popd > /dev/null

    mark_done secp256k1
}

build_zmq()
{
    is_done zmq && return
    download "$ZMQ_ARCHIVE" "$ZMQ_SHA256" "${ZMQ_URLS[@]}"
    extract "$ZMQ_ARCHIVE" zeromq-4.3.4

    # Backport of zeromq/libzmq 438d5d8 (4.3.5): libc++ 18 and newer (e.g. of
    # the Android NDK) require allocators to define rebind.
    patch --quiet --directory="$BUILD_DIR/src/zeromq-4.3.4" -p1 <<'EOF'
--- a/src/secure_allocator.hpp
+++ b/src/secure_allocator.hpp
@@ -95,6 +95,17 @@
 #else
 template <typename T> struct secure_allocator_t : std::allocator<T>
 {
+    secure_allocator_t () ZMQ_DEFAULT;
+
+    template <class U>
+    secure_allocator_t (const secure_allocator_t<U> &) ZMQ_NOEXCEPT
+    {
+    }
+
+    template <class U> struct rebind
+    {
+        typedef secure_allocator_t<U> other;
+    };
 };
 #endif
 }
EOF
    message "Building ZeroMQ"
    rm -rf "$BUILD_DIR/obj/zmq"
    mkdir -p "$BUILD_DIR/obj/zmq"
    pushd "$BUILD_DIR/obj/zmq" > /dev/null
    CC="$CC" CXX="$CXX" CFLAGS="-O2 -w" CXXFLAGS="-O2 -w" \
        "$BUILD_DIR/src/zeromq-4.3.4/configure" \
        "${HOST_OPTIONS[@]}" \
        "--prefix=$PREFIX" \
        "--enable-static" \
        "--disable-shared" \
        "--disable-Werror" \
        "--disable-perf" \
        "--disable-curve-keygen" \
        "--disable-libbsd" \
        "--disable-libunwind" \
        "--without-docs"
    # Only the library is needed (the zmq test utilities do not build on mingw).
    make -j "$JOBS" src/libzmq.la src/libzmq.pc
    make install-libLTLIBRARIES install-includeHEADERS install-pkgconfigDATA
    popd > /dev/null

    # An explicit -lstdc++ would link the shared libstdc++ despite
    # -static-libstdc++, and is redundant as bx is linked by the C++ compiler.
    sed -i 's/ -lstdc++//' "$PREFIX/lib/pkgconfig/libzmq.pc"

    mark_done zmq
}

build_libbitcoin()
{
    local REPOSITORY=$1
    local PROJECT_SOURCE=$2
    shift 2

    is_done "$REPOSITORY" && return
    rm -rf "$BUILD_DIR/obj/$REPOSITORY"
    build_cmake_project "$REPOSITORY" "$PROJECT_SOURCE" "$@"
    cmake --install "$BUILD_DIR/obj/$REPOSITORY"
    mark_done "$REPOSITORY"
}

build_explorer()
{
    local OBJECT_DIR="$BUILD_DIR/obj/libbitcoin-explorer"
    local BX="bx$EXE_SUFFIX"
    local TEST="libbitcoin-explorer-test$EXE_SUFFIX"

    # Remove the executables to force a relink, cmake does not track the
    # static libraries.
    rm -f "$OBJECT_DIR/$BX" "$OBJECT_DIR/$TEST"
    build_cmake_project libbitcoin-explorer "$SOURCE_DIR" \
        -Dwith-console=yes \
        -Dwith-tests="$WITH_TESTS" \
        -Dsysconfdir="$DEPLOY_PREFIX/etc"
    cmake --install "$OBJECT_DIR"

    "$STRIP" -o "$BUILD_DIR/$BX" "$OBJECT_DIR/$BX"

    # Devices with 16 KB memory pages (e.g. Android 15 and newer) require
    # every loadable segment to be aligned to at least 16 KB.
    if [[ $TARGET_OS == android ]] &&
        "$OBJDUMP" -p "$BUILD_DIR/$BX" | grep ' LOAD ' |
        grep -v 'align 2\*\*\(1[4-9]\|[2-9][0-9]\)$' > /dev/null; then
        fail "$BX is not aligned for 16 KB pages, use NDK r27 or newer."
    fi

    if [[ $WITH_TESTS == yes ]]; then
        cp "$OBJECT_DIR/$TEST" "$BUILD_DIR/"

        if [[ $TARGET_OS == linux && ($CROSS == no || -n $EMULATOR) ]]; then
            message "Running libbitcoin-explorer offline tests"
            (cd "$OBJECT_DIR" && ctest --output-on-failure)
        elif [[ $TARGET_OS == linux ]]; then
            message "Skipping tests, qemu-$TARGET_ARCH was not found"
        elif [[ $TARGET_OS == android ]]; then
            message "Skipping tests, run $BUILD_DIR/$TEST in Termux"
        fi
    fi
}

has_format()
{
    [[ ",$FORMATS," == *",$1,"* ]]
}

# Debian package of the staged root (installs /usr/local/bx), or Termux package
# for Android (installs $PREFIX/opt/bx).
package_deb()
{
    local ARCH="$TARGET_ARCH"
    local DEPENDS=""
    if [[ $TARGET_OS == linux ]]; then
        case $TARGET_ARCH in
            x86_64) ARCH="amd64" ;;
            aarch64) ARCH="arm64" ;;
        esac
        DEPENDS="Depends: libc6 (>= $GLIBC)"
    fi

    local FILE="$DIST_DIR/bx_$VERSION-${RELEASE}_$ARCH.deb"
    local SIZE
    SIZE=$(du -sk "$ROOT" | cut -f1)

    message "Packaging $FILE"
    (cd "$ROOT" && find . -type f -printf '%P\0' | sort -z | xargs -0 md5sum) \
        > "$STAGE/md5sums"
    mkdir -p "$ROOT/DEBIAN"
    mv "$STAGE/md5sums" "$ROOT/DEBIAN/md5sums"

    cat > "$ROOT/DEBIAN/control" <<EOF
Package: bx
Version: $VERSION-$RELEASE
Architecture: $ARCH
Maintainer: $MAINTAINER
Installed-Size: $SIZE
${DEPENDS:+$DEPENDS
}Section: utils
Priority: optional
Homepage: $HOMEPAGE
Description: $SUMMARY
$(printf '%s\n' "$DESCRIPTION" | sed 's/^/ /')
EOF

    dpkg-deb --root-owner-group -Zxz --build "$ROOT" "$FILE" > /dev/null
    rm -rf "$ROOT/DEBIAN"
}

# RPM package of the staged root (installs /usr/local/bx).
package_rpm()
{
    local FILE="$DIST_DIR/bx-$VERSION-$RELEASE.$TARGET_ARCH.rpm"
    local TOPDIR="$STAGE/rpmbuild"

    message "Packaging $FILE"
    mkdir -p "$TOPDIR/SPECS"

    cat > "$TOPDIR/SPECS/bx.spec" <<EOF
Name: bx
Version: $VERSION
Release: $RELEASE
Summary: $SUMMARY
License: AGPL-3.0-or-later
URL: $HOMEPAGE
Packager: $MAINTAINER
AutoReqProv: no
Requires: glibc >= $GLIBC

# The files are prebuilt (possibly for another architecture): no stripping,
# debug information or buildroot checks.
%global __os_install_post %{nil}
%global __arch_install_post %{nil}
%global debug_package %{nil}
%global _build_id_links none
%global _binary_payload w6T.xzdio

%description
$DESCRIPTION

%files
%defattr(-,root,root,-)
$DEPLOY_PREFIX
/usr/local/bin/bx
%dir /usr/local/share/bash-completion
%dir /usr/local/share/bash-completion/completions
/usr/local/share/bash-completion/completions/bx
EOF

    # Without an %install section the staged root is packaged as it is.
    rpmbuild -bb --quiet --target "$TARGET_ARCH-linux" \
        --define "_topdir $TOPDIR" \
        --buildroot "$ROOT" \
        "$TOPDIR/SPECS/bx.spec" > /dev/null
    mv "$TOPDIR/RPMS/$TARGET_ARCH/$(basename "$FILE")" "$FILE"
}

# Package the prefix, relocated to the deployment prefix, in the requested
# formats into <dist>, and update <dist>/SHA256SUMS:
#   bx-<version>-<os>-<arch>.tar.gz  (all targets, extract into /usr/local,
#   or into $PREFIX/opt of Termux)
#   bx_<version>-<release>_<arch>.deb and bx-<version>-<release>.<arch>.rpm
#   (Linux targets, install /usr/local/bx and /usr/local/bin/bx)
#   bx_<version>-<release>_<arch>.deb (Android, Termux package installing
#   $PREFIX/opt/bx and $PREFIX/bin/bx)
package_target()
{
    local VERSION
    VERSION=$(sed -n 's/^ *set( PACKAGE_VERSION "\([^"]*\)" )/\1/p' \
        "$SOURCE_DIR/builds/cmake/CMakeLists.txt")
    local RELEASE="1"
    local NAME="bx-${VERSION:?}-$TARGET_OS-$TARGET_ARCH"
    local HOMEPAGE="https://github.com/enVinci/libbitcoin-explorer"
    local SUMMARY="Bitcoin command line tool (libbitcoin-explorer)"
    local DESCRIPTION
    DESCRIPTION=$(printf '%s\n' \
        "Bitcoin Explorer (bx) with BIP-39, BIP-38 and BIP-85 support, and the" \
        "static libbitcoin development kit (headers and libraries of" \
        "libbitcoin, Boost, ICU, ZeroMQ and secp256k1) in $DEPLOY_PREFIX.")
    local STAGE="$BUILD_DIR/package"
    local ROOT="$STAGE/root"
    local BX_ROOT="$ROOT$DEPLOY_PREFIX"
    local PATTERN
    local GLIBC

    rm -rf "$STAGE"
    mkdir -p "$(dirname "$BX_ROOT")" "$DIST_DIR"
    cp -a "$PREFIX" "$BX_ROOT"

    # Replace the build prefix in text files (pkg-config, cmake, libtool,
    # icu-config) by the deployment prefix.
    PATTERN=$(printf '%s' "$PREFIX" | sed 's/[][\.*^$|]/\\&/g')
    grep -rlIZF -- "$PREFIX" "$BX_ROOT" |
        xargs -0 -r sed -i "s|$PATTERN|$DEPLOY_PREFIX|g"

    "$STRIP" "$BX_ROOT/bin/bx$EXE_SUFFIX"

    if [[ $TARGET_OS != windows ]]; then
        mkdir -p "$BX_ROOT/share/bash-completion/completions"
        cp "$SOURCE_DIR/data/bx" "$BX_ROOT/share/bash-completion/completions/bx"
    fi

    if has_format tar.gz; then
        message "Packaging $DIST_DIR/$NAME.tar.gz"
        tar --create --gzip --file "$DIST_DIR/$NAME.tar.gz" \
            --directory "$(dirname "$BX_ROOT")" --sort=name --owner=0 \
            --group=0 --numeric-owner "$(basename "$BX_ROOT")"
    fi

    if [[ $TARGET_OS != windows ]] && (has_format deb || has_format rpm); then
        # Put bx and its bash completion in the default search paths.
        mkdir -p "$ROOT$LINK_PREFIX/bin" \
            "$ROOT$LINK_PREFIX/share/bash-completion/completions"
        ln -s "$DEPLOY_PREFIX/bin/bx" "$ROOT$LINK_PREFIX/bin/bx"
        ln -s "$DEPLOY_PREFIX/share/bash-completion/completions/bx" \
            "$ROOT$LINK_PREFIX/share/bash-completion/completions/bx"

        if [[ $TARGET_OS == linux ]]; then
            # The newest glibc symbol version required by bx.
            GLIBC=$("$OBJDUMP" -T "$BX_ROOT/bin/bx" | grep -o 'GLIBC_[0-9.]*' |
                sed 's/^GLIBC_//' | sort -uV | tail -1)
        fi

        if has_format deb; then
            package_deb
        fi

        if [[ $TARGET_OS == linux ]] && has_format rpm; then
            package_rpm
        fi
    fi

    rm -rf "$STAGE"
    (cd "$DIST_DIR" && sha256sum $(ls bx-*.tar.gz bx_*.deb bx-*.rpm 2> /dev/null) \
        > SHA256SUMS)
}

# Initialize.
#==============================================================================
TARGETS=""
BUILD_DIR=""
PREFIX=""
LOCAL_REPOS=""
NDK=""
WITH_ICU="yes"
WITH_TESTS="no"
DEPLOY="no"
DIST_DIR="dist"
FORMATS="tar.gz,deb,rpm"
MAINTAINER=""
JOBS=$(nproc)
PASS_OPTIONS=()

for OPTION in "$@"; do
    case $OPTION in
        --target=*) TARGETS="${OPTION#*=}" ;;
        --build-dir=*) BUILD_DIR="${OPTION#*=}" ;;
        --prefix=*) PREFIX="${OPTION#*=}" ;;
        --local-repos=*) LOCAL_REPOS="${OPTION#*=}" ;;
        --ndk=*) NDK="${OPTION#*=}" ;;
        --without-icu) WITH_ICU="no" ;;
        --with-tests) WITH_TESTS="yes" ;;
        --deploy) DEPLOY="yes" ;;
        --deploy=*) DEPLOY="yes"; DIST_DIR="${OPTION#*=}" ;;
        --formats=*) FORMATS="${OPTION#*=}" ;;
        --maintainer=*) MAINTAINER="${OPTION#*=}" ;;
        --jobs=*) JOBS="${OPTION#*=}" ;;
        --help) usage; exit 0 ;;
        *) usage >&2; fail "unknown option '$OPTION'." ;;
    esac

    [[ $OPTION == --target=* ]] || PASS_OPTIONS+=("$OPTION")
done

if [[ -z $TARGETS ]]; then
    [[ $DEPLOY == yes ]] && TARGETS="all" || TARGETS="linux"
fi
TARGETS=${TARGETS//all/$ALL_TARGETS}

if [[ $DEPLOY == yes ]]; then
    IFS=',' read -ra FORMAT_LIST <<< "$FORMATS"
    for FORMAT in "${FORMAT_LIST[@]}"; do
        [[ $FORMAT == tar.gz || $FORMAT == deb || $FORMAT == rpm ]] ||
            fail "unknown package format '$FORMAT', use tar.gz, deb or rpm."
    done

    # Fail before building when a Linux or Termux package cannot be created.
    if [[ ($TARGETS == *linux* || $TARGETS == *android*) ]] && has_format deb; then
        command -v dpkg-deb > /dev/null ||
            fail "dpkg-deb is required for deb packages (package dpkg), or use --formats."
    fi
    if [[ $TARGETS == *linux* ]] && has_format rpm; then
        command -v rpmbuild > /dev/null ||
            fail "rpmbuild is required for rpm packages (package rpm), or use --formats."
    fi
fi

if [[ -z $MAINTAINER ]]; then
    if [[ -n ${DEBFULLNAME:-} && -n ${DEBEMAIL:-} ]]; then
        MAINTAINER="$DEBFULLNAME <$DEBEMAIL>"
    else
        MAINTAINER="libbitcoin-explorer <noreply@localhost>"
    fi
fi

# Build multiple targets one after the other, each by a separate invocation.
if [[ $TARGETS == *,* ]]; then
    [[ -z $BUILD_DIR && -z $PREFIX ]] ||
        fail "--build-dir and --prefix require a single target."

    IFS=',' read -ra TARGET_LIST <<< "$TARGETS"
    for TARGET in "${TARGET_LIST[@]}"; do
        "$SCRIPT" "--target=$TARGET" "${PASS_OPTIONS[@]}"
    done

    message "Built targets: $TARGETS"
    if [[ $DEPLOY == yes ]]; then
        (cd "$DIST_DIR" && ls -l $(cut -d" " -f3 SHA256SUMS) && cat SHA256SUMS)
    fi
    exit 0
fi

HOST_ARCH=$(uname -m)
TARGET=$TARGETS

case $TARGET in
    windows|windows-x86_64)
        TARGET="windows"
        TARGET_OS="windows"
        TARGET_ARCH="x86_64"
        ;;
    linux|"linux-$HOST_ARCH")
        TARGET="linux"
        TARGET_OS="linux"
        TARGET_ARCH="$HOST_ARCH"
        ;;
    linux-aarch64)
        TARGET_OS="linux"
        TARGET_ARCH="aarch64"
        ;;
    android|android-aarch64)
        TARGET="android-aarch64"
        TARGET_OS="android"
        TARGET_ARCH="aarch64"
        DEPLOY_PREFIX="$TERMUX_PREFIX/opt/bx"
        LINK_PREFIX="$TERMUX_PREFIX"
        ;;
    *)
        usage >&2
        fail "unknown or unsupported target '$TARGET' on a $HOST_ARCH host."
        ;;
esac

[[ $(uname -s) == Linux ]] || fail "bx must be built on Linux."

BUILD_DIR=${BUILD_DIR:-build-$TARGET}
mkdir -p "$BUILD_DIR"
BUILD_DIR=$(cd "$BUILD_DIR" && pwd)
PREFIX=${PREFIX:-$BUILD_DIR/prefix}
mkdir -p "$PREFIX"
PREFIX=$(cd "$PREFIX" && pwd)

EXE_SUFFIX=""
EMULATOR=""
HOST_OPTIONS=()

if [[ $TARGET_OS == windows ]]; then
    CROSS="yes"
    TRIPLET="$MINGW_TRIPLET"
    EXE_SUFFIX=".exe"
    CC=$(command -v "$TRIPLET-gcc-posix" || command -v "$TRIPLET-gcc" || true)
    CXX=$(command -v "$TRIPLET-g++-posix" || command -v "$TRIPLET-g++" || true)
    [[ -n $CC && -n $CXX ]] || fail "mingw-w64 compilers ($TRIPLET-gcc/g++) not found."
    "$CXX" -v 2>&1 | grep -q "Thread model: posix" ||
        fail "$CXX must use the posix thread model (update-alternatives --config $TRIPLET-g++)."
    CMAKE_TARGET_OPTIONS=(
        "-DCMAKE_TOOLCHAIN_FILE=$SOURCE_DIR/builds/cmake/toolchain-mingw-w64-x86_64.cmake")
elif [[ $TARGET == linux ]]; then
    CROSS="no"
    TRIPLET=""
    CC=$(command -v gcc || true)
    CXX=$(command -v g++ || true)
    # Static libstdc++/libgcc, glibc stays dynamic (getaddrinfo needs NSS).
    CMAKE_TARGET_OPTIONS=("-DCMAKE_EXE_LINKER_FLAGS=-static-libstdc++ -static-libgcc")
elif [[ $TARGET_OS == android ]]; then
    CROSS="yes"
    TRIPLET="$TARGET_ARCH-linux-android"
    install_ndk
    NDK_BIN=$(echo "$NDK"/toolchains/llvm/prebuilt/linux-*/bin)
    CC="$NDK_BIN/$TRIPLET$ANDROID_API-clang"
    CXX="$NDK_BIN/$TRIPLET$ANDROID_API-clang++"
    [[ -x $CC && -x $CXX ]] || fail "Android NDK compilers ($CC) not found."
    # The NDK provides only the LLVM binary utilities.
    export AR="$NDK_BIN/llvm-ar"
    export RANLIB="$NDK_BIN/llvm-ranlib"
    CMAKE_TARGET_OPTIONS=(
        "-DCMAKE_TOOLCHAIN_FILE=$SOURCE_DIR/builds/cmake/toolchain-$TRIPLET.cmake"
        "-DANDROID_NDK=$NDK"
        "-DANDROID_PLATFORM=android-$ANDROID_API")
else
    CROSS="yes"
    TRIPLET="$TARGET_ARCH-linux-gnu"
    CC=$(command -v "$TRIPLET-gcc" || true)
    CXX=$(command -v "$TRIPLET-g++" || true)
    [[ -n $CC && -n $CXX ]] ||
        fail "cross compilers ($TRIPLET-gcc/g++, package g++-$TRIPLET) not found."
    EMULATOR=$(command -v "qemu-$TARGET_ARCH" || command -v "qemu-$TARGET_ARCH-static" || true)
    CMAKE_TARGET_OPTIONS=(
        "-DCMAKE_TOOLCHAIN_FILE=$SOURCE_DIR/builds/cmake/toolchain-$TRIPLET.cmake")
fi

if [[ $TARGET_OS == android ]]; then
    HOST_OPTIONS=("--host=$TRIPLET")
    NM="$NDK_BIN/llvm-nm"
    OBJDUMP="$NDK_BIN/llvm-objdump"
    STRIP="$NDK_BIN/llvm-strip"
elif [[ $CROSS == yes ]]; then
    HOST_OPTIONS=("--host=$TRIPLET")
    NM="$TRIPLET-nm"
    OBJDUMP="$TRIPLET-objdump"
    STRIP="$TRIPLET-strip"
else
    NM="nm"
    OBJDUMP="objdump"
    STRIP="strip"
fi

for TOOL in gcc g++ make cmake autoreconf libtoolize pkg-config git curl \
    tar bzip2 patch sha256sum "$NM" "$OBJDUMP" "$STRIP"; do
    require_tool "$TOOL"
done

if [[ -n $LOCAL_REPOS ]]; then
    [[ -d $LOCAL_REPOS ]] || fail "the --local-repos directory '$LOCAL_REPOS' does not exist."
    LOCAL_REPOS=$(cd "$LOCAL_REPOS" && pwd)
fi

if [[ $DEPLOY == yes ]]; then
    mkdir -p "$DIST_DIR"
    DIST_DIR=$(cd "$DIST_DIR" && pwd)
fi

# Never resolve pkg-config packages of the build host.
export PKG_CONFIG_LIBDIR="$PREFIX/lib/pkgconfig"
export PKG_CONFIG_PATH=""

message "Building bx for $TARGET_OS-$TARGET_ARCH"
echo "source        : $SOURCE_DIR"
echo "build-dir     : $BUILD_DIR"
echo "prefix        : $PREFIX"
echo "compilers     : $CC, $CXX"
if [[ $TARGET_OS == android ]]; then
    echo "android       : API $ANDROID_API, NDK $NDK"
fi
echo "local-repos   : ${LOCAL_REPOS:-none (clone github.com/$GITHUB_OWNER/*, $LIBBITCOIN_BRANCH)}"
echo "with-icu      : $WITH_ICU"
echo "with-tests    : $WITH_TESTS${EMULATOR:+ (through $EMULATOR)}"
echo "deploy        : $([[ $DEPLOY == yes ]] && echo "$DIST_DIR ($FORMATS)" || echo no)"
echo "jobs          : $JOBS"

# Build.
#==============================================================================
LIBBITCOIN_OPTIONS=("-Dwith-tests=no" "-Dwith-examples=no")

if [[ $WITH_ICU == yes ]]; then
    build_icu
fi

build_boost
build_secp256k1

for REPOSITORY in libbitcoin-system libbitcoin-protocol libbitcoin-client \
    libbitcoin-network; do
    # ZeroMQ is required from libbitcoin-protocol on.
    if [[ $REPOSITORY == libbitcoin-protocol ]]; then
        build_zmq
    fi

    PROJECT_SOURCE=$(local_repository "$REPOSITORY")
    if [[ -z $PROJECT_SOURCE ]]; then
        clone "$REPOSITORY" "$LIBBITCOIN_BRANCH"
        PROJECT_SOURCE="$BUILD_DIR/src/$REPOSITORY"

        if [[ $REPOSITORY == libbitcoin-client ]]; then
            # A chrono count (long long on Android) and int64_t (long) are
            # different types, std::min requires the type explicitly.
            sed -i 's/std::min(count, maximum)/std::min<int64_t>(count, maximum)/' \
                "$PROJECT_SOURCE/src/dealer.cpp"
        fi
    fi

    build_libbitcoin "$REPOSITORY" "$PROJECT_SOURCE" "${LIBBITCOIN_OPTIONS[@]}"
done

build_explorer

if [[ $DEPLOY == yes ]]; then
    package_target
fi

message "Done: $BUILD_DIR/bx$EXE_SUFFIX"
