#!/usr/bin/env bash
# Builds the royalty-free codec libraries FFmpeg links on macOS, from
# source, into the same prefix as FFmpeg itself.
#
#   scripts/codecs-macos.sh [out-dir]
#
# Why not Homebrew. Homebrew only bottles for the three newest macOS
# releases, so on a macOS 15 runner its libvpx, SVT-AV1, Opus and dav1d
# are built for macOS 14. Bundled into the app they raise its real
# minimum to 14, and macOS refuses to load them on anything older: the
# app dies at launch on every Mac that cannot go past Ventura, which is
# every Intel iMac from 2017 and most Intel Macs still in use. Built
# here they carry the same minimum as the rest of the app (#342).
#
# Each is BSD or BSD-like, so nothing here is GPL and nothing changes
# FFmpeg's LGPL configuration.
set -euo pipefail

workspace=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-$workspace/vendor/ffmpeg/macos}
macos_min=${MACOSX_DEPLOYMENT_TARGET:-12.0}
jobs=$(sysctl -n hw.ncpu 2>/dev/null || echo 4)
work=${CODECS_WORK_DIR:-$workspace/vendor/codecs/src}

opus_version=${OPUS_VERSION:-1.5.2}
vpx_version=${VPX_VERSION:-1.15.0}
dav1d_version=${DAV1D_VERSION:-1.5.1}
svtav1_version=${SVTAV1_VERSION:-2.3.0}

mkdir -p "$work" "$out"
export MACOSX_DEPLOYMENT_TARGET="$macos_min"
export CFLAGS="-mmacosx-version-min=$macos_min${CFLAGS:+ $CFLAGS}"
export CXXFLAGS="-mmacosx-version-min=$macos_min${CXXFLAGS:+ $CXXFLAGS}"
export LDFLAGS="-mmacosx-version-min=$macos_min${LDFLAGS:+ $LDFLAGS}"
export PKG_CONFIG_PATH="$out/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"

fetch() { # fetch <url> <file>
  [ -f "$work/$2" ] && return 0
  echo "Fetching $2"
  curl -fsSL --retry 5 --retry-all-errors -o "$work/$2" "$1"
}

echo "Building codecs for macOS $macos_min into $out"

# --- Opus (BSD) -------------------------------------------------------
fetch "https://downloads.xiph.org/releases/opus/opus-$opus_version.tar.gz" \
      "opus-$opus_version.tar.gz"
rm -rf "$work/opus-$opus_version"
tar -xf "$work/opus-$opus_version.tar.gz" -C "$work"
(
  cd "$work/opus-$opus_version"
  ./configure --prefix="$out" --enable-shared --disable-static \
              --disable-doc --disable-extra-programs
  make -j"$jobs"
  make install
)

# --- libvpx (BSD), VP8 and VP9 ----------------------------------------
# libvpx carries its own hand-written configure, with one named target
# per macOS release. When the machine is newer than any target it knows
# - a Darwin 24 runner against a libvpx that stops at darwin23 - it
# quietly falls back to generic-gnu and links with ELF flags, and the
# build dies on `ld: unknown options: -z -soname --version-script`.
# So the target is named here, trying the newest first and stepping back
# until one is accepted: that keeps working when the runners move on.
fetch "https://github.com/webmproject/libvpx/archive/refs/tags/v$vpx_version.tar.gz" \
      "libvpx-$vpx_version.tar.gz"
rm -rf "$work/libvpx-$vpx_version"
tar -xf "$work/libvpx-$vpx_version.tar.gz" -C "$work"
(
  cd "$work/libvpx-$vpx_version"
  case "$(uname -m)" in
    arm64) cpu=arm64 ;;
    *)     cpu=x86_64 ;;
  esac
  darwin_now=$(uname -r | cut -d. -f1)
  configured=0
  for n in $(seq "$darwin_now" -1 17); do
    target="$cpu-darwin$n-gcc"
    echo "Trying libvpx target $target"
    if ./configure --prefix="$out" --target="$target" \
                   --enable-shared --disable-static \
                   --disable-examples --disable-tools --disable-docs \
                   --disable-unit-tests --enable-vp9-highbitdepth; then
      configured=1
      echo "libvpx target: $target"
      break
    fi
    make distclean >/dev/null 2>&1 || true
  done
  [ "$configured" -eq 1 ] || { echo "no libvpx darwin target was accepted" >&2; exit 1; }
  make -j"$jobs"
  make install
)
# generic-gnu leaves ELF .so files behind; the app needs Mach-O dylibs.
if ls "$out"/lib/libvpx.so* >/dev/null 2>&1; then
  echo "libvpx was built for Linux, not macOS" >&2
  exit 1
fi

# --- dav1d (BSD), the AV1 decoder -------------------------------------
fetch "https://downloads.videolan.org/pub/videolan/dav1d/$dav1d_version/dav1d-$dav1d_version.tar.xz" \
      "dav1d-$dav1d_version.tar.xz"
rm -rf "$work/dav1d-$dav1d_version"
tar -xf "$work/dav1d-$dav1d_version.tar.xz" -C "$work"
(
  cd "$work/dav1d-$dav1d_version"
  meson setup build --prefix="$out" --libdir=lib \
        --default-library=shared --buildtype=release \
        -Denable_tools=false -Denable_tests=false
  ninja -C build
  ninja -C build install
)

# --- SVT-AV1 (BSD-3 + AOM patent licence), the AV1 encoder ------------
fetch "https://gitlab.com/AOMediaCodec/SVT-AV1/-/archive/v$svtav1_version/SVT-AV1-v$svtav1_version.tar.gz" \
      "svt-av1-$svtav1_version.tar.gz"
rm -rf "$work/SVT-AV1-v$svtav1_version"
tar -xf "$work/svt-av1-$svtav1_version.tar.gz" -C "$work"
(
  cd "$work/SVT-AV1-v$svtav1_version"
  # SVT-AV1 vendors cpuinfo, whose CMakeLists still asks for compatibility
  # with CMake 3.1. CMake 4 refuses that outright, so Homebrew's cmake
  # stops at «CMake Error at third_party/cpuinfo/CMakeLists.txt:1». This
  # is the escape hatch CMake 4 ships for exactly that case.
  cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
        -DCMAKE_INSTALL_PREFIX="$out" \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DCMAKE_OSX_DEPLOYMENT_TARGET="$macos_min" \
        -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DBUILD_APPS=OFF
  cmake --build build -j"$jobs"
  cmake --install build
)

# Every dylib must claim the deployment target we asked for, or the app
# it is bundled into will not start on that macOS after all.
echo
echo "Deployment target of each codec:"
fail=0
for lib in "$out"/lib/*.dylib; do
  [ -e "$lib" ] || continue
  minos=$(otool -l "$lib" | awk '/LC_BUILD_VERSION/{f=1} f&&/minos/{print $2; exit}')
  printf '  %-28s %s\n' "$(basename "$lib")" "${minos:-unknown}"
  case "$minos" in
    "$macos_min"|12.0|11*|10*) ;;
    "") echo "    cannot read its deployment target" >&2; fail=1 ;;
    *) echo "    wants macOS $minos, above the $macos_min the app declares" >&2; fail=1 ;;
  esac
done
[ "$fail" -eq 0 ] || { echo "codecs-macos.sh: a codec is built for too new a macOS" >&2; exit 1; }
echo "All codecs are good for macOS $macos_min and later."
