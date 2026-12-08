#!/bin/sh
# Build a self-contained pdftoppm (Poppler) for one bundle platform.
#
# Usage: scripts/build-pdftoppm.sh <linux-x64|linux-arm64|darwin-arm64> <bundle-directory>
#
# Writes <bundle-directory>/pdftoppm, a launcher, and pdftoppm-runtime/: the
# executable, a fonts.conf and the fonts it lists. Fontconfig only reads that
# configuration, so non-embedded PDF fonts (Helvetica, Arial, Times...) are
# substituted by the bundled metric-compatible Liberation fonts on every host.
#
# Sources are downloaded once into .artifacts/pdftoppm-sources/ and verified
# against the SHA-256 values below (also recorded in artifact-sources.json).
# Linux builds run in a manylinux_2_28 container (glibc 2.28); macOS builds run
# natively on Apple Silicon. Dependencies are linked statically, so the result
# only needs the platform C runtime.
set -eu

POPPLER=poppler-26.12.0.tar.xz
POPPLER_SHA256=1c15f3b4ce790e30bc3c4d32d98efb068a4d48701820ea377d257ced083be024
FREETYPE=freetype-2.15.0.tar.xz
FREETYPE_SHA256=93cd47eb719c325107f2d3cf087d06299e944c3b48a40b55537302304dea1dd5
LIBJPEG=libjpeg-turbo-3.2.1.tar.gz
LIBJPEG_SHA256=c27ad72a68da151177929aa969ae773a2da5ac2af9ce946079314fdac8cece7f
ZLIB=zlib-1.4.tar.xz
ZLIB_SHA256=4f11c512053d7bab8d9e9b89bde3575add3e4c50a383b42ef6cb837035fc5a7c
EXPAT=expat-2.11.0.tar.xz
EXPAT_SHA256=61e7614b602201c28a189dafee78f5bceaee192bbde46a930752ff09cf5542fa
FONTCONFIG=fontconfig-2.16.0.tar.xz
FONTCONFIG_SHA256=6a33dc555cc9ba8b10caf7695878ef134eeb36d0af366041f639b1da9b6ed220
LIBERATION=liberation-fonts-ttf-2.1.5.tar.gz
LIBERATION_SHA256=7191c669bf38899f73a2094ed00f7b800553364f90e2637010a69c0e268f25d0
DEJAVU=dejavu-fonts-ttf-2.37.tar.bz2
DEJAVU_SHA256=fa9ca4d13871dd122f61258a80d01751d603b4d3ee14095d65453b4e846e17d7

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
sources="$root/.artifacts/pdftoppm-sources"

fetch() {
  file=$1; sha=$2; url=$3
  if [ ! -f "$sources/$file" ]; then
    mkdir -p "$sources"
    curl -fsSL -o "$sources/$file.part" "$url"
    mv "$sources/$file.part" "$sources/$file"
  fi
  echo "$sha  $sources/$file" | shasum -a 256 -c - >/dev/null
}

# Runs inside the build environment: compile the dependencies, then pdftoppm.
compile() {
  work=$1; output=$2; jobs=$3
  prefix="$work/prefix"
  mkdir -p "$work" "$prefix"
  for archive in "$ZLIB" "$FREETYPE" "$LIBJPEG" "$EXPAT" "$FONTCONFIG" "$POPPLER" "$LIBERATION" "$DEJAVU"; do
    tar -xf "$sources/$archive" -C "$work"
  done
  common="-DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=$prefix -DCMAKE_PREFIX_PATH=$prefix -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DCMAKE_INSTALL_LIBDIR=lib"

  cmake -S "$work/zlib-1.4" -B "$work/build-zlib" $common -DZLIB_BUILD_SHARED=OFF -DZLIB_BUILD_TESTING=OFF
  cmake --build "$work/build-zlib" --parallel "$jobs" --target install

  cmake -S "$work/freetype-2.15.0" -B "$work/build-freetype" $common -DBUILD_SHARED_LIBS=OFF \
    -DFT_REQUIRE_ZLIB=ON -DFT_DISABLE_BZIP2=ON -DFT_DISABLE_PNG=ON -DFT_DISABLE_HARFBUZZ=ON -DFT_DISABLE_BROTLI=ON -DFT_DISABLE_HVF=ON
  cmake --build "$work/build-freetype" --parallel "$jobs" --target install

  cmake -S "$work/libjpeg-turbo-3.2.1" -B "$work/build-libjpeg" $common -DENABLE_SHARED=OFF -DWITH_TURBOJPEG=OFF
  cmake --build "$work/build-libjpeg" --parallel "$jobs" --target install

  cmake -S "$work/expat-2.11.0" -B "$work/build-expat" $common -DEXPAT_SHARED_LIBS=OFF \
    -DEXPAT_BUILD_TOOLS=OFF -DEXPAT_BUILD_EXAMPLES=OFF -DEXPAT_BUILD_TESTS=OFF -DEXPAT_BUILD_DOCS=OFF
  cmake --build "$work/build-expat" --parallel "$jobs" --target install

  # Only the library and its headers; the default configuration is never read.
  # The fallback cache directory can never be created, so no build path is written.
  (cd "$work/fontconfig-2.16.0" && ./configure --prefix="$prefix" --disable-shared --enable-static \
    --with-pic --disable-nls --disable-docs --disable-cache-build --disable-iconv \
    --with-cache-dir=/dev/null/fontconfig \
    FREETYPE_CFLAGS="-I$prefix/include/freetype2" FREETYPE_LIBS="-L$prefix/lib -lfreetype -lz" \
    EXPAT_CFLAGS="-I$prefix/include" EXPAT_LIBS="-L$prefix/lib -lexpat" >/dev/null)
  make -C "$work/fontconfig-2.16.0/src" -j "$jobs" install >/dev/null
  make -C "$work/fontconfig-2.16.0/fontconfig" install >/dev/null

  # Only the Splash renderer and the command-line utilities are needed.
  cmake -S "$work/poppler-26.12.0" -B "$work/build-poppler" $common -DBUILD_SHARED_LIBS=OFF \
    -DFONT_CONFIGURATION=fontconfig -DENABLE_UTILS=ON -DENABLE_CPP=OFF -DENABLE_GLIB=OFF \
    -DENABLE_GOBJECT_INTROSPECTION=OFF -DENABLE_QT5=OFF -DENABLE_QT6=OFF -DENABLE_BOOST=OFF \
    -DENABLE_BROTLI=OFF -DENABLE_LIBOPENJPEG=OFF -DENABLE_LCMS=OFF -DENABLE_LIBCURL=OFF \
    -DENABLE_LIBTIFF=OFF -DENABLE_NSS3=OFF -DENABLE_GPGME=OFF -DENABLE_HARFBUZZ=OFF \
    -DWITH_PNG=OFF -DWITH_Cairo=OFF -DBUILD_GTK_TESTS=OFF -DBUILD_QT5_TESTS=OFF \
    -DBUILD_QT6_TESTS=OFF -DBUILD_CPP_TESTS=OFF -DBUILD_MANUAL_TESTS=OFF -DENABLE_UNSTABLE_API_ABI_HEADERS=OFF \
    -DCMAKE_EXE_LINKER_FLAGS="${PDFTOPPM_LDFLAGS:-}" \
    -DCMAKE_CXX_STANDARD_LIBRARIES="$prefix/lib/libfontconfig.a $prefix/lib/libexpat.a $prefix/lib/libfreetype.a $prefix/lib/libz.a"
  cmake --build "$work/build-poppler" --parallel "$jobs" --target pdftoppm

  runtime="$output/pdftoppm-runtime"
  rm -rf "$output/pdftoppm" "$runtime"
  mkdir -p "$runtime/fonts"
  cp "$work/build-poppler/utils/pdftoppm" "$runtime/pdftoppm"
  strip "$runtime/pdftoppm"
  cp "$work"/liberation-fonts-ttf-2.1.5/*.ttf "$work/dejavu-fonts-ttf-2.37/ttf/DejaVuSans.ttf" \
    "$work/dejavu-fonts-ttf-2.37/ttf/DejaVuSans-Bold.ttf" "$runtime/fonts/"
  cat > "$runtime/fonts.conf" <<'CONF'
<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<!-- Only the bundled fonts: host font configuration is never read. -->
<fontconfig>
  <dir prefix="relative">fonts</dir>
  <!-- Without XDG_CACHE_HOME or HOME, fonts are scanned at each run and a warning is printed. -->
  <cachedir prefix="xdg">fontconfig</cachedir>
  <alias binding="same"><family>Helvetica</family><prefer><family>Liberation Sans</family></prefer></alias>
  <alias binding="same"><family>Arial</family><prefer><family>Liberation Sans</family></prefer></alias>
  <alias binding="same"><family>Times</family><prefer><family>Liberation Serif</family></prefer></alias>
  <alias binding="same"><family>Times New Roman</family><prefer><family>Liberation Serif</family></prefer></alias>
  <alias binding="same"><family>Courier</family><prefer><family>Liberation Mono</family></prefer></alias>
  <alias binding="same"><family>Courier New</family><prefer><family>Liberation Mono</family></prefer></alias>
  <alias><family>sans-serif</family><prefer><family>Liberation Sans</family><family>DejaVu Sans</family></prefer></alias>
  <alias><family>serif</family><prefer><family>Liberation Serif</family><family>DejaVu Sans</family></prefer></alias>
  <alias><family>monospace</family><prefer><family>Liberation Mono</family><family>DejaVu Sans</family></prefer></alias>
</fontconfig>
CONF
  cat > "$output/pdftoppm" <<'LAUNCHER'
#!/bin/sh
set -eu
bundle_dir=$(CDPATH= cd -- "${0%/*}" && pwd)
# Ignore host font configuration: use the bundled fonts only.
FONTCONFIG_FILE="$bundle_dir/pdftoppm-runtime/fonts.conf"; export FONTCONFIG_FILE
unset FONTCONFIG_PATH FONTCONFIG_SYSROOT
exec "$bundle_dir/pdftoppm-runtime/pdftoppm" "$@"
LAUNCHER
  chmod 755 "$output/pdftoppm" "$runtime/pdftoppm"
  chmod 644 "$runtime/fonts.conf" "$runtime"/fonts/*
}

if [ "${1:-}" = "--compile" ]; then
  # Internal entry point, also used inside the Linux container.
  compile "$2" "$3" "$4"
  exit 0
fi

platform=${1:?platform required}
output=${2:?bundle directory required}
fetch "$POPPLER" "$POPPLER_SHA256" "https://poppler.freedesktop.org/$POPPLER"
fetch "$FREETYPE" "$FREETYPE_SHA256" "https://download.savannah.gnu.org/releases/freetype/$FREETYPE"
fetch "$LIBJPEG" "$LIBJPEG_SHA256" "https://github.com/libjpeg-turbo/libjpeg-turbo/releases/download/3.2.1/$LIBJPEG"
fetch "$ZLIB" "$ZLIB_SHA256" "https://github.com/madler/zlib/releases/download/v1.4/$ZLIB"
fetch "$EXPAT" "$EXPAT_SHA256" "https://github.com/libexpat/libexpat/releases/download/R_2_11_0/$EXPAT"
fetch "$FONTCONFIG" "$FONTCONFIG_SHA256" "https://www.freedesktop.org/software/fontconfig/release/$FONTCONFIG"
fetch "$LIBERATION" "$LIBERATION_SHA256" "https://github.com/liberationfonts/liberation-fonts/files/7261482/$LIBERATION"
fetch "$DEJAVU" "$DEJAVU_SHA256" "https://github.com/dejavu-fonts/dejavu-fonts/releases/download/version_2_37/$DEJAVU"

mkdir -p "$output"
output=$(CDPATH= cd -- "$output" && pwd)
work="$root/.artifacts/pdftoppm-build/$platform"
rm -rf "$work"

case "$platform" in
  darwin-arm64)
    [ "$(uname -s)-$(uname -m)" = "Darwin-arm64" ] || { echo "darwin-arm64 must be built on macOS arm64" >&2; exit 1; }
    MACOSX_DEPLOYMENT_TARGET=15.0 compile "$work" "$output" "$(sysctl -n hw.ncpu)"
    ;;
  linux-x64|linux-arm64)
    arch=x86_64; docker_platform=linux/amd64
    [ "$platform" = linux-arm64 ] && { arch=aarch64; docker_platform=linux/arm64; }
    mkdir -p "$work"
    docker run --rm --platform "$docker_platform" \
      -v "$root/scripts:/vendor/scripts:ro" -v "$sources:/vendor/.artifacts/pdftoppm-sources:ro" \
      -v "$work:/work" -e PDFTOPPM_LDFLAGS="-static-libstdc++ -static-libgcc" \
      "quay.io/pypa/manylinux_2_28_$arch" \
      sh -c 'dnf install -y -q nasm gperf >/dev/null 2>&1 || true; mkdir -p /work/bundle; sh /vendor/scripts/build-pdftoppm.sh --compile /work/src /work/bundle "$(nproc)"'
    rm -rf "$output/pdftoppm" "$output/pdftoppm-runtime"
    cp -R "$work/bundle/pdftoppm" "$work/bundle/pdftoppm-runtime" "$output/"
    ;;
  *)
    echo "Unsupported platform: $platform" >&2; exit 1
    ;;
esac
echo "Built $output"
