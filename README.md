[![Build Status](https://github.com/libbitcoin/libbitcoin-explorer/actions/workflows/ci.yml/badge.svg?branch=version3)](https://github.com/libbitcoin/libbitcoin-explorer/actions/workflows/ci.yml)

[![Coverage Status](https://coveralls.io/repos/libbitcoin/libbitcoin-explorer/badge.svg?branch=version3)](https://coveralls.io/r/libbitcoin/libbitcoin-explorer?branch=version3)

# Libbitcoin Explorer

*The Bitcoin Command Line Tool*

[Documentation](https://github.com/libbitcoin/libbitcoin-explorer/wiki) is available on the wiki.

[Downloads](https://github.com/libbitcoin/libbitcoin-explorer/wiki/Download-BX) are available for Linux, Macintosh and Windows.

**License Overview**

All files in this repository fall under the license specified in [COPYING](COPYING). The project is licensed as [AGPL with a lesser clause](https://wiki.unsystem.net/en/index.php/Libbitcoin/License). It may be used within a proprietary project, but the core library and any changes to it must be published online. Source code for this library must always remain free for everybody to access.

**About Libbitcoin**

The libbitcoin toolkit is a set of cross platform C++ libraries for building bitcoin applications. The toolkit consists of several libraries, most of which depend on the foundational [libbitcoin-system](https://github.com/libbitcoin/libbitcoin-system) library. Each library's repository can be cloned and built using common [automake](http://www.gnu.org/software/automake) 1.14+ instructions or [cmake](https://cmake.org) 3.5+ instructions. There are no packages yet in distribution however each library includes an installation script (described below) which is regularly verified via [github actions](https://github.com/features/actions).

**About Libbitcoin Explorer**

Libbitcoin Explorer (BX) is a command line tool for working with Bitcoin. It can be built as a single portable executable for Linux, macOS or Windows and is available for download as a signed single executable for each. BX exposes over 80 commands and supports network communication with [libbitcoin-server](https://github.com/libbitcoin/libbitcoin-server) or its predecessor [Obelisk](https://github.com/spesmilo/obelisk), and the P2P Bitcoin network. BX is well documented and supports simple and advanced scenarios, including stealth and multisig.

## Installation

Libbitcoin Explorer (BX) can be built from sources or downloaded as a signed portable [single file executable](https://github.com/libbitcoin/libbitcoin-explorer/wiki/Download-BX).

On Linux and macOS libbitcoin-explorer can be build using Autotools and cmake. This process is accomplished via the provided installation scripts `install.sh` or `install-cmake.sh`. These scripts provide a basis for installation of the dependencies of the project. Both support the use of the argument `--help` for further parameterization.

Installation of libbitcoin-explorer comes with requirements listed below.

 * C++11 compiler, currently minimum [GCC 4.8.0](https://gcc.gnu.org/projects/cxx0x.html) or Clang based on [LLVM 3.5](http://llvm.org/releases/3.5.0/docs/ReleaseNotes.html)
 * [Autoconf](https://www.gnu.org/software/autoconf/)
 * [Automake](https://www.gnu.org/software/automake/) 1.14+
 * [libtool](https://www.gnu.org/software/libtool/)
 * [pkg-config](https://www.freedesktop.org/wiki/Software/pkg-config/)
 * [git](https://git-scm.com/)
 * [wget](https://www.gnu.org/software/wget/)

Use of `install-cmake.sh` additionally requires [cmake](https://cmake.org) 3.5+.

A minimal libbitcoin-explorer build requires boost 1.73.0 to 1.76.0i, libsecp256k1, and [zmq](http://www.zeromq.org) 4.3.4. The [libbitcoin/secp256k1](https://github.com/libbitcoin/secp256k1/tree/version7) repository is forked from [bitcoin-core/secp256k1](https://github.com/bitcoin-core/secp256k1) in order to control for changes and to incorporate the necessary Visual Studio build. The original repository can be used directly but recent changes to the public interface may cause build breaks. The `--enable-module-recovery` switch is required. Both of these are able to be provided via the installation script(s).

Detailed instructions are provided below.

  * [Debian/Ubuntu](#debianubuntu)
  * [Macintosh](#macintosh)
  * [Install Script Execution](#install-script-execution)
    * [Building with All Features](#building-with-all-features)
    * [Building Local Changes on Linux](#building-local-changes-on-linux)
  * [Windows](#windows)
  * [Self-Contained Builds and Cross-Compilation](#self-contained-builds-and-cross-compilation)

### Debian/Ubuntu

Below is a breakdown of preparation required to install libbitcoin-explorer. Once an appropriate [compiler](http://en.wikipedia.org/wiki/Compiler) and [build system](http://wikipedia.org/wiki/GNU_build_system) are in place, proceed to [Install Script Execution](#installscript) below to perform installation.

#### Compiler

The current minimum verified compilers for this project are [gcc](https://en.wikipedia.org/wiki/GNU_Compiler_Collection) 9.4.0 and [clang](https://en.wikipedia.org/wiki/Clang) 11.0.0.

To see your GCC version:
```sh
$ g++ --version
```
```
g++ (Ubuntu 9.4.0-1ubuntu1~20.04.1) 9.4.0
Copyright (C) 2019 Free Software Foundation, Inc.
This is free software; see the source for copying conditions.  There is NO
warranty; not even for MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
```
If necessary, upgrade your GCC compiler as follows:
```sh
$ sudo apt install g++-9
$ sudo update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-9.4 50
$ sudo update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-9.4 50
$ sudo update-alternatives --install /usr/bin/gcov gcov /usr/bin/gcov-9.4 50
```

To see your clang version:
```sh
$ clang++ --version
```
```
Ubuntu clang version 11.0.0-2~ubuntu20.04.1
Target: x86_64-pc-linux-gnu
Thread model: posix
InstalledDir: /usr/bin
```
If necessary, upgrade your clang compiler as follows:
```sh
$ sudo apt install clang-11
$ sudo update-alternatives --install /usr/bin/clang++ /usr/bin/clang++-11 50
$ sudo update-alternatives --install /usr/bin/clang /usr/bin/clang-11 50
```

#### Build System

Next install the [build system](http://wikipedia.org/wiki/GNU_build_system) (Automake minimum 1.14) and git:
```sh
$ sudo apt install build-essential autoconf automake libtool pkg-config git
```

#### Boost (Not Recommended)

Next install the [Boost](http://www.boost.org) (1.73.0 - 1.76.0) development package. This can be accomplished via parameterization of the installation script during libbitcoin-explorer installation and it is recommended to the reader that this approach be used.

Due to the current state of packaging, boost is not provided by the standard packaging system at the required minimum version. This requires either manual source compilation (as is controlled within the installation scripts) or trusting a 3rd party [Personal Package Archive](https://launchpad.net/ubuntu/+ppas). Verification of the build is done against the sources (required for proper use of ICU).

A user may find [Martin Hierholzer's PPA](https://launchpad.net/~mhier/+archive/ubuntu/libboost-latest) useful. This is left for the adventurous reader.

#### ZMQ

Next install the [ZMQ](http://www.zeromq.org) (4.3.4) development package. This can be accomplished via parameterization of the installation script during libbitcoin-protocol installation or via the `libzmq3-dev` package as follows:

```sh
$ sudo apt install libzmq3-dev
```

### Macintosh

The macOS preparation differs from Linux the supported compiler and manner of dependency installation.

#### Compiler

Libbitcoin compiles with [clang](https://clang.llvm.org) on macOS and requires C++11 support. Installation has been verified using Clang based on [LLVM 14](http://llvm.org/t/llvm-14-0-6-release). This version or newer should be installed as part of the Xcode command line tools.

To see your Clang/LLVM  version:
```sh
$ clang++ --version
```
You may encounter a prompt to install the Xcode command line developer tools, in which case accept the prompt.
```
Apple LLVM version 6.0 (clang-600.0.54) (based on LLVM 3.5svn)
Target: x86_64-apple-darwin14.0.0
Thread model: posix
```
If required update your version of the command line tools as follows:
```sh
$ xcode-select --install
```

#### Build System

Libbitcoin supports both [Homebrew](http://brew.sh) and [MacPorts](https://www.macports.org) package managers. Both require Apple's [Xcode](https://developer.apple.com/xcode) command line tools. Neither requires Xcode as the tools may be installed independently.

##### Using Homebrew

First install [Homebrew](https://brew.sh). 

Next install the [build system](http://wikipedia.org/wiki/GNU_build_system) (Automake minimum 1.14) and [wget](http://www.gnu.org/software/wget):
```sh
$ brew install autoconf automake libtool pkgconfig wget
```

##### Using MacPorts

First install [MacPorts](https://www.macports.org/install.php).

Next install the [build system](http://wikipedia.org/wiki/GNU_build_system) (Automake minimum 1.14) and [wget](http://www.gnu.org/software/wget):
```sh
$ sudo port install autoconf automake libtool pkgconfig wget
```

#### Boost (Not Recommended)

As above, it has been noted that the installation scripts can control the installation of boost from sources. This is desirable due to package system support changes. Installation from Homebrew or MacPorts may be accomplished, however significant parameterization may be required due to version requirements. This is left to the adventerous reader.

#### ZMQ

Next install the [ZMQ](http://www.zeromq.org) (4.3.4) development package. This can be accomplished via parameterization of the installation script during libbitcoin-protocol installation or via [Homebrew](https://formulae.brew.sh) as follows:

```sh
$ brew install zeromq
```

### Install Script Execution

The [autotools install script](https://github.com/libbitcoin/libbitcoin-explorer/blob/version3/install.sh) and [cmake install script](https://github.com/libbitcoin/libbitcoin-explorer/blob/version3/install-cmake.sh) are written so that the manual build steps for each dependency can be inferred by a developer.

You can run either install script from any directory on your system. By default this will build libbitcoin-explorer in a subdirectory named `build-libbitcoin-explorer` and install it to `/usr/local/`. The install script requires `sudo` only if you do not have access to the installation location, which you can change using the `--prefix` option on the installer command line.

The build script clones, builds and installs six unpackaged repositories, namely:

- [libbitcoin/secp256k1](https://github.com/libbitcoin/secp256k1)
- [libbitcoin/libbitcoin-system](https://github.com/libbitcoin/libbitcoin-system)
- [libbitcoin/libbitcoin-protocol](https://github.com/libbitcoin/libbitcoin-protocol)
- [libbitcoin/libbitcoin-client](https://github.com/libbitcoin/libbitcoin-client)
- [libbitcoin/libbitcoin-network](https://github.com/libbitcoin/libbitcoin-network)
- [libbitcoin/libbitcoin-explorer](https://github.com/libbitcoin/libbitcoin-explorer)

The script builds from the head of their `version7` and `version3` branches respectively. The `master` branch is a staging area for changes. The version branches are considered release quality.

The below provides examples for install script execution. The use of `./install.sh` may be substituted with `./install-cmake.sh` in order to use cmake tools to build the libbitcoin repositories. It should be noted that autotools is still required for [libbitcoin/secp256k1](https://github.com/libbitcoin/secp256k1) and most other install script managed dependencies.

#### Build Options

Any set of `./configure` options can be passed via the build script, for example:
```sh
$ CFLAGS="-Og -g" ./install.sh --prefix=/home/me/myprefix
```

#### Compiling with ICU (International Components for Unicode)

Since the addition of [BIP-39](https://github.com/bitcoin/bips/blob/master/bip-0039.mediawiki) and later [BIP-38](https://github.com/bitcoin/bips/blob/master/bip-0038.mediawiki) support, libbitcoin conditionally incorporates [ICU](http://site.icu-project.org). To use the BIP-38 and BIP-39 passphrase normalization features libbitcoin must be compiled with the `--with-icu` option.
```sh
$ ./install.sh --with-icu
```

#### Building ICU, Boost and/or ZMQ

The installer can download and install any or all of these dependencies. ICU is a large package that is not typically preinstalled at a sufficient level. Using these builds ensures compiler and configuration compatibility across all of the build components. It is recommended to use a prefix directory when building these components.
```sh
$ ./install.sh --with-icu --build-icu --build-boost --build-zmq --prefix=/home/me/myprefix
```

#### Building with All Features

The following builds a static `bx` with every feature: ICU (BIP-38, BIP-39 passphrases, Electrum and non-English mnemonic normalization), BIP-85, and the online commands with CurveZMQ (`cert-new`, encrypted server connections). The result is installed to `/usr/local/bx/bin/bx`.
```sh
$ ./install-cmake.sh --with-icu --build-icu --build-boost --build-zmq --disable-shared --prefix=/usr/local/bx
```

`--disable-shared` links all libraries statically into `bx`, so it does not depend on the libraries in the prefix at run time. The script calls `sudo` itself where the prefix requires it. It also installs bash completion into `/etc/bash_completion.d/`.

#### Building Local Changes on Linux

`install-cmake.sh` clones each repository from GitHub (`envinci`, `version3`), so by default it builds only pushed commits. There are three ways to build local, unpushed changes.

**1. Full build from local checkouts.** `--local-repos=<path>` builds each libbitcoin repository found in `<path>` (for example `$HOME/Downloads/libbitcoin-system` and `$HOME/Downloads/libbitcoin-explorer`) instead of cloning it; the remaining repositories are cloned. Local checkouts are built out of source and are not modified.
```sh
$ ./install-cmake.sh --with-icu --build-icu --build-boost --build-zmq --disable-shared \
    --prefix=/usr/local/bx --local-repos=$HOME/Downloads
```

**2. Rebuild only the changed projects** against the prefix of a previous full build. This takes minutes instead of rebuilding ICU and Boost:
```sh
PREFIX=/usr/local/bx     # prefix of a previous install-cmake.sh build
SOURCES=$HOME/Downloads  # directory containing the libbitcoin-* checkouts
BUILD=$HOME/bx-build     # out-of-source build directories

export PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig"
OPTIONS=(
    -DCMAKE_BUILD_TYPE=Release
    -DCMAKE_PREFIX_PATH="$PREFIX"
    -DCMAKE_INSTALL_PREFIX="$PREFIX"
    -DBUILD_SHARED_LIBS=OFF
    -DBOOST_ROOT="$PREFIX"
    -DBoost_NO_SYSTEM_PATHS=ON
    -Dpkgconfigdir="$PREFIX/lib/pkgconfig"
    -Dwith-icu=yes)

# libbitcoin-system (skip when unchanged).
cmake -S "$SOURCES/libbitcoin-system/builds/cmake" -B "$BUILD/libbitcoin-system" \
    "${OPTIONS[@]}" -Dwith-tests=no -Dwith-examples=no
cmake --build "$BUILD/libbitcoin-system" --parallel "$(nproc)"
sudo cmake --install "$BUILD/libbitcoin-system"

# libbitcoin-explorer, with its offline unit tests.
cmake -S "$SOURCES/libbitcoin-explorer/builds/cmake" -B "$BUILD/libbitcoin-explorer" \
    "${OPTIONS[@]}" -Dwith-console=yes -Dwith-tests=yes
cmake --build "$BUILD/libbitcoin-explorer" --parallel "$(nproc)"
(cd "$BUILD/libbitcoin-explorer" && ctest --output-on-failure)
sudo cmake --install "$BUILD/libbitcoin-explorer"
```

* `-Dwith-icu=yes` must match the prefix build (`--with-icu`); omit it for a prefix built without ICU.
* `sudo` is only needed because `/usr/local/bx` is owned by root.
* Rebuild in dependency order: system, protocol, client, network, explorer. If a change to libbitcoin-system alters types used by protocol, client or network, rebuild those too (same options).
* Check the result, for example with `$PREFIX/bin/bx bip85-mnemonic --help`.

**3. Self-contained executable without installing anything.** `build-bx.sh` builds every dependency into `build-linux/` without `sudo`, and skips completed steps when run again (see [Self-Contained Builds and Cross-Compilation](#self-contained-builds-and-cross-compilation)):
```sh
$ ./build-bx.sh --local-repos=$HOME/Downloads --with-tests
$ build-linux/bx bip85-mnemonic --help
```

### Windows

Visual Studio solutions are maintained for all libbitcoin libraries. NuGet packages exist for dependencies. ICU is integrated into Windows and therefore not required as an additional dependency when using ICU features.

> The libbitcoin execution environment supports `Windows XP Service Pack 2` and newer.

#### Supported Compilers

Libbitcoin requires a C++11 compiler, which means Visual Studio 2013 (with a pre-release compiler update) or later. Download and install one of the following free tools as necessary:

* [Visual Studio 2022 Community](https://www.visualstudio.com/downloads)

#### NuGet Repository

Dependencies apart from the libbitcoin libraries are available as [NuGet packages](https://www.nuget.org):

* Packages maintained by [sergey.shandar](http://www.nuget.org/profiles/sergey.shandar)
 * [boost](http://www.nuget.org/packages/boost)
 * [boost\_chrono-vc141](http://www.nuget.org/packages/boost_chrono-vc141)
 * [boost\_date\_time-vc141](http://www.nuget.org/packages/boost_date_time-vc141)
 * [boost\_filesystem-vc141](http://www.nuget.org/packages/boost_filesystem-vc141)
 * [boost\_iostreams-vc141](http://www.nuget.org/packages/boost_iostreams-vc141)
 * [boost\_locale-vc141](http://www.nuget.org/packages/boost_locale-vc141)
 * [boost\_log_setup-vc141](http://www.nuget.org/packages/boost_log_setup-vc141)
 * [boost\_log-vc141](http://www.nuget.org/packages/boost_log-vc141)
 * [boost\_program\_options-vc141](http://www.nuget.org/packages/boost_program_options-vc141)
 * [boost\_regex-vc141](http://www.nuget.org/packages/boost_regex-vc141)
 * [boost\_system-vc141](http://www.nuget.org/packages/boost_system-vc141)
 * [boost\_thread-vc141](http://www.nuget.org/packages/boost_thread-vc141)
 * [boost\_unit\_test\_framework-vc141](http://www.nuget.org/packages/boost_unit_test_framework-vc141)
* Packages maintained by [evoskuil](http://www.nuget.org/profiles/evoskuil)
 * [secp256k1\_vc141](http://www.nuget.org/packages/secp256k1_vc141)
 * [libzmq\_vc141](http://www.nuget.org/packages/libzmq_vc141)

The packages can be viewed using the [NuGet package manager](http://docs.nuget.org/docs/start-here/managing-nuget-packages-using-the-dialog) from the libbitcoin solution. The package manager will prompt for download of any missing packages.

The libbitcoin solution files are configured with references to these packages. The location of the NuGet repository is controlled by the [nuget.config](https://github.com/libbitcoin/libbitcoin-explorer/blob/version3/builds/msvc/nuget.config) file `repositoryPath` setting **and** the `NuGetPackageRoot` element of **each** [\[project\].props](https://github.com/libbitcoin/libbitcoin-explorer/blob/version3/builds/msvc/vs2022/libbitcoin-explorer/libbitcoin-explorer.props) file.

#### Build Libbitcoin Projects

Visual Studio solutions are maintained for all libbitcoin libraries.

After cloning the the repository the libbitcoin build can be performed from within Visual Studio or using the `build_all.bat` script provided in the `builds\msvc\build\` subdirectory. The script automatically downloads all required NuGet packages.

> Tip: The `build_all.bat` script builds *all* valid configurations for *all* compilers. The build time can be significantly reduced by disabling all but the desired configuration in `build_base.bat` and `build_all.bat`.

The libbitcoin dynamic (DLL) build configurations do not compile, as the exports have not yet been fully implemented. These are currently disabled in the build scripts but you will encounter numerous errors if you build then manually.

Note that all dependencies must be fulfilled. This can be accomplished by building libbitcoin repository projects in the following order:

1. [libbitcoin/libbitcoin-system](https://github.com/libbitcoin/libbitcoin-system)
2. [libbitcoin/libbitcoin-protocol](https://github.com/libbitcoin/libbitcoin-protocol)
3. [libbitcoin/libbitcoin-client](https://github.com/libbitcoin/libbitcoin-client)
4. [libbitcoin/libbitcoin-network](https://github.com/libbitcoin/libbitcoin-network)
5. [libbitcoin/libbitcoin-explorer](https://github.com/libbitcoin/libbitcoin-explorer)

#### Optional: Building secp256k1

The secp256k1 package above is maintained using the same [Visual Studio template](https://github.com/evoskuil/visual-studio-template) as all libbitcoin libraries. If so desired it can be built locally, in the same manner as libbitcoin.

* [libbitcoin/secp256k1/version7](https://github.com/libbitcoin/secp256k1/tree/version7/builds/msvc)

This change is properly accomplished by disabling the "NuGet Dependencies" in the Visual Studio properties user interface and then importing `secp256k1.import.props`, which references `secp256k1.import.xml`.

### Self-Contained Builds and Cross-Compilation

The [build script](https://github.com/enVinci/libbitcoin-explorer/blob/version3/build-bx.sh) `build-bx.sh` builds a self-contained `bx` on Linux, natively or cross-compiled for Windows, 64-bit ARM Linux and Android ([Termux](https://termux.dev)), and can package every target for deployment. ICU, Boost, secp256k1, ZeroMQ and the libbitcoin libraries are built as static libraries into a private prefix per target (`build-<target>/prefix`), so nothing is installed into the host system and `sudo` is not required. Downloaded archives are verified with SHA-256, and completed steps are skipped when the script is run again.

| Target | Result | Toolchain (Debian/Ubuntu package) |
| --- | --- | --- |
| `linux` (default) | `build-linux/bx` for the architecture of the build host | `g++` |
| `linux-aarch64` | `build-linux-aarch64/bx` for 64-bit ARM Linux, e.g. Raspberry Pi (64-bit Raspberry Pi OS) | `g++-aarch64-linux-gnu` |
| `android-aarch64` | `build-android-aarch64/bx` for 64-bit ARM Android 7.0 (API 24) and newer, to run in Termux | [Android NDK](https://developer.android.com/ndk) r30, downloaded automatically (`unzip`) |
| `windows` | `build-windows/bx.exe` for 64-bit Windows, no DLLs required | `mingw-w64` |
| `all` | `windows`, `linux-x86_64`, `linux-aarch64` and `android-aarch64` | |

Linux executables link only glibc dynamically (libstdc++ and all other libraries statically), so they run on distributions with the same or a newer glibc than the build host or cross toolchain, e.g. glibc 2.35 on Ubuntu 22.04, Debian 12 or Raspberry Pi OS Bookworm and newer. Android executables link only the Android system libraries (`libc`, `libm`, `libdl`) dynamically and are aligned for 16 KB memory pages (required by Android 15 and newer devices). The mingw-w64 compilers must use the posix thread model (`x86_64-w64-mingw32-g++-posix`), which the script selects automatically.

On Debian/Ubuntu install the build tools and the toolchains of the desired targets:
```sh
$ sudo apt-get install g++ make cmake autoconf automake libtool pkg-config git curl bzip2 patch \
    unzip g++-aarch64-linux-gnu mingw-w64 rpm
```

Then build from the repository root, for example:
```sh
$ ./build-bx.sh                                  # build-linux/bx
$ ./build-bx.sh --target=linux-aarch64           # build-linux-aarch64/bx
$ ./build-bx.sh --target=android-aarch64         # build-android-aarch64/bx
$ ./build-bx.sh --target=windows                 # build-windows/bx.exe
$ ./build-bx.sh --target=linux --local-repos=$HOME/Downloads --with-tests
```

Further options are `--without-icu`, `--with-tests` (build and run the offline unit tests), `--local-repos=<path>` (build the libbitcoin libraries found in `<path>`, e.g. `$HOME/Downloads/libbitcoin-system`, instead of cloning them), `--ndk=<path>` (use an installed Android NDK r27 or newer instead of downloading r30 into the build directory, also taken from `ANDROID_NDK_HOME`), `--build-dir`, `--prefix` and `--jobs`, see `./build-bx.sh --help`. The Android NDK is available for x86_64 build hosts only.

On Linux, bx reads its default configuration from `/usr/local/bx/etc/libbitcoin/bx.cfg` (override with `--config` or the `BX_CONFIG` environment variable), in Termux from `$PREFIX/opt/bx/etc/libbitcoin/bx.cfg`, on Windows from `C:\ProgramData\libbitcoin\bx.cfg`.

#### Deployment

`--deploy` builds all targets (or those selected with `--target`) and packages the prefix of each, with bx, headers, static libraries and bash completion, into `dist/`, and writes `dist/SHA256SUMS`:

| Package | Targets | Installs |
| --- | --- | --- |
| `bx-<version>-<os>-<arch>.tar.gz` | all | the directory `bx`, to be extracted into `/usr/local` (Termux: `$PREFIX/opt`) |
| `bx_<version>-<release>_<arch>.deb` | Linux | `/usr/local/bx`, `/usr/local/bin/bx` and its bash completion |
| `bx-<version>-<release>.<arch>.rpm` | Linux | `/usr/local/bx`, `/usr/local/bin/bx` and its bash completion |
| `bx_<version>-<release>_aarch64.deb` | Android | Termux package of `$PREFIX/opt/bx`, `$PREFIX/bin/bx` and its bash completion |

```sh
$ ./build-bx.sh --deploy --local-repos=$HOME/Downloads
$ ls dist
bx_3.8.0-1_aarch64.deb  bx_3.8.0-1_arm64.deb             bx-3.8.0-linux-aarch64.tar.gz   SHA256SUMS
bx-3.8.0-1.aarch64.rpm  bx-3.8.0-1.x86_64.rpm            bx-3.8.0-linux-x86_64.tar.gz
bx_3.8.0-1_amd64.deb    bx-3.8.0-android-aarch64.tar.gz  bx-3.8.0-windows-x86_64.tar.gz
```

Debian and Ubuntu name the architectures `amd64` (x86_64) and `arm64` (aarch64), rpm and Termux `x86_64` and `aarch64`, so the packages of each target are:

| Target | `.deb` (Debian, Ubuntu, Raspberry Pi OS) | `.rpm` (Fedora, RHEL, Rocky) | `.tar.gz` |
| --- | --- | --- | --- |
| `linux-x86_64` | `bx_3.8.0-1_amd64.deb` | `bx-3.8.0-1.x86_64.rpm` | `bx-3.8.0-linux-x86_64.tar.gz` |
| `linux-aarch64` | `bx_3.8.0-1_arm64.deb` | `bx-3.8.0-1.aarch64.rpm` | `bx-3.8.0-linux-aarch64.tar.gz` |
| `android-aarch64` | `bx_3.8.0-1_aarch64.deb` (Termux only) | | `bx-3.8.0-android-aarch64.tar.gz` |
| `windows` | | | `bx-3.8.0-windows-x86_64.tar.gz` |

The pkg-config and cmake files of all packages are relocated for `/usr/local/bx` (Termux: `$PREFIX/opt/bx`, i.e. `/data/data/com.termux/files/usr/opt/bx`). The deb and rpm packages depend only on the glibc version required by bx, the Termux package has no dependencies. Creating them requires `dpkg-deb` (package `dpkg`, preinstalled on Debian and Ubuntu) and `rpmbuild` (package `rpm`); select formats with `--formats=tar.gz,deb,rpm`. Set the package maintainer with `--maintainer="Name <email>"` or the `DEBFULLNAME` and `DEBEMAIL` environment variables.

To install, for example on a Raspberry Pi (Raspberry Pi OS) or another Debian/Ubuntu system:
```sh
$ sha256sum --check --ignore-missing SHA256SUMS
$ sudo apt install ./bx_3.8.0-1_arm64.deb
$ bx help
```

On Fedora, RHEL or Rocky Linux 9 and newer: `sudo dnf install ./bx-3.8.0-1.x86_64.rpm`. On other systems extract the archive: `sudo tar -xzf bx-3.8.0-linux-aarch64.tar.gz -C /usr/local`, then run `/usr/local/bx/bin/bx`.

On Android, install [Termux](https://termux.dev) from F-Droid or GitHub, copy `bx_3.8.0-1_aarch64.deb` to the phone (e.g. into `Download`, made accessible in Termux by `termux-setup-storage`) and install it in Termux, without root:
```sh
$ cp ~/storage/downloads/bx_3.8.0-1_aarch64.deb ~
$ apt install ./bx_3.8.0-1_aarch64.deb
$ bx help
```

Alternatively extract the archive with `tar -xzf bx-3.8.0-android-aarch64.tar.gz -C $PREFIX/opt` and run `$PREFIX/opt/bx/bin/bx`. Remove the package with `apt remove bx`.

#### Testing

`--with-tests` runs the offline unit tests on Linux, and for `linux-aarch64` through [qemu](https://www.qemu.org) user emulation when `qemu-aarch64` or `qemu-aarch64-static` (package `qemu-user` or `qemu-user-static`) is installed. The aarch64 executables can also be run manually on an x86_64 host, where `-L` points qemu to the aarch64 glibc of the cross toolchain (package `libc6-arm64-cross`, installed with `g++-aarch64-linux-gnu`). The test executable is only built with `--with-tests`:
```sh
$ qemu-aarch64 -L /usr/aarch64-linux-gnu build-linux-aarch64/bx help
$ qemu-aarch64 -L /usr/aarch64-linux-gnu build-linux-aarch64/libbitcoin-explorer-test
```

If binfmt_misc is set up for aarch64 (packages `qemu-user-binfmt` or `qemu-user-static`), the executables also start directly, e.g. `QEMU_LD_PREFIX=/usr/aarch64-linux-gnu build-linux-aarch64/bx help`.

Windows executables can be tried on Linux with [Wine](https://www.winehq.org) (`WINEDEBUG=-all` silences its diagnostics):
```sh
$ WINEDEBUG=-all wine64 build-windows/bx.exe help
$ WINEDEBUG=-all wine64 build-windows/libbitcoin-explorer-test.exe
```

For `android-aarch64`, `--with-tests` builds `build-android-aarch64/libbitcoin-explorer-test` but does not run it. Android executables need the Android C library and dynamic linker (`/system/bin/linker64`), which neither the build host nor the NDK provides, so qemu alone cannot run them. Run the tests on the phone: copy `libbitcoin-explorer-test` into the Termux home directory (files on the shared storage cannot be executed), then run `chmod +x libbitcoin-explorer-test && ./libbitcoin-explorer-test` in Termux. On an x86_64 host they also run in the [Termux Docker image](https://github.com/termux/termux-docker), which contains the Android runtime, through qemu user emulation when binfmt_misc runs aarch64 executables in containers (package `qemu-user-static`):
```sh
$ docker run --rm --platform linux/arm64 -v $PWD/build-android-aarch64:/mnt:ro \
    termux/termux-docker:aarch64 /mnt/bx help
$ docker run --rm --platform linux/arm64 -v $PWD/build-android-aarch64:/mnt:ro \
    termux/termux-docker:aarch64 /mnt/libbitcoin-explorer-test
```

The online tests (suite `network`) require the libbitcoin community servers, which are not generally reachable, and are therefore only run when selected explicitly, e.g. `libbitcoin-explorer-test --run_test=network`.
