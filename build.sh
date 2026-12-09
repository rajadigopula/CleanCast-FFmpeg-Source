#!/usr/bin/env bash
set -euo pipefail

# Cross-compile minimal audio-only LGPLv3 ffmpeg.exe + ffprobe.exe for x86_64-w64-mingw32.
# Runs on ubuntu-24.04 with mingw-w64, nasm, pkg-config, git, curl, zip, tar.
# Never uses --enable-gpl or --enable-nonfree.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# --- Pinned FFmpeg commit (matches BtbN n7.1-184-gdc07f98934) ----------------------------------
FFMPEG_COMMIT="dc07f98934edb0d78d7a7cdacd65188af9423045"
FFMPEG_VERSION="n7.1-184-gdc07f98934"
FFMPEG_GIT_PRIMARY="https://git.ffmpeg.org/ffmpeg.git"
FFMPEG_GIT_FALLBACK="https://github.com/FFmpeg/FFmpeg.git"

# --- Pinned static audio libraries (exact version + source tarball SHA-256) --------------------
LAME_VERSION="3.100"
LAME_TARBALL="lame-3.100.tar.gz"
LAME_URL="https://downloads.sourceforge.net/project/lame/lame/3.100/${LAME_TARBALL}"
LAME_SHA256="ddfe36cab873794038ae2c1210557ad34857a4b6bdc515785d1da9e175b1da1e"

OGG_VERSION="1.3.6"
OGG_TARBALL="libogg-1.3.6.tar.gz"
OGG_URL="https://downloads.xiph.org/releases/ogg/${OGG_TARBALL}"
OGG_SHA256="83e6704730683d004d20e21b8f7f55dcb3383cdf84c0daedf30bde175f774638"

VORBIS_VERSION="1.3.7"
VORBIS_TARBALL="libvorbis-1.3.7.tar.gz"
VORBIS_URL="https://downloads.xiph.org/releases/vorbis/${VORBIS_TARBALL}"
VORBIS_SHA256="0e982409a9c3fc82ee06e08205b1355e5c6aa4c36bca58146ef399621b0ce5ab"

OPUS_VERSION="1.6.1"
OPUS_TARBALL="opus-1.6.1.tar.gz"
OPUS_URL="https://downloads.xiph.org/releases/opus/${OPUS_TARBALL}"
OPUS_SHA256="6ffcb593207be92584df15b32466ed64bbec99109f007c82205f0194572411a1"

# --- Patent-status switches --------------------------------------------------------------------
# AAC: optional, controlled by AAC=1|0; set AAC=0 to strip all AAC components.
AAC="${AAC:-1}"
if [[ "${AAC}" != "0" && "${AAC}" != "1" ]]; then
  echo "ERROR: AAC must be 0 or 1 (got '${AAC}')" >&2
  exit 1
fi

# AC-3 / E-AC-3 / MP2: patent status "check" — kept separate so each can be dropped in one line.
CHECK_ENCODERS="ac3,eac3,mp2"
CHECK_MUXERS="ac3,eac3,mp2"
CHECK_DECODERS="ac3,eac3,mp2,mp2float"
CHECK_DEMUXERS="ac3,eac3"
CHECK_PARSERS="ac3"

# --- Base royalty-free / expired component lists (from INVENTORY.md) ---------------------------
BASE_ENCODERS="pcm_s16le,pcm_s24le,pcm_s32le,pcm_f32le,pcm_s16be,pcm_s24be,flac,alac,wavpack,tta,libmp3lame,libopus,libvorbis"
BASE_MUXERS="wav,flac,mp3,ipod,opus,mov,mp4,matroska,caf,aiff,w64,ogg,webm,wv,tta,au,pcm_f32le,pcm_s16le"
BASE_DECODERS="pcm_s16le,pcm_s16be,pcm_s24le,pcm_s24be,pcm_s32le,pcm_s32be,pcm_f32le,pcm_f32be,pcm_f64le,pcm_f64be,pcm_u8,pcm_s8,pcm_alaw,pcm_mulaw,flac,alac,wavpack,tta,mp3,mp3float,opus,vorbis"
BASE_DEMUXERS="wav,w64,aiff,caf,au,flac,mp3,ogg,mov,matroska,wv,tta,pcm_s16le,pcm_s24le,pcm_s32le,pcm_f32le"
BASE_PARSERS="flac,mpegaudio,opus,vorbis"
BASE_FILTERS="abuffer,aresample,aformat,anull"
BASE_PROTOCOLS="file,pipe"

ENCODERS="${BASE_ENCODERS}"
MUXERS="${BASE_MUXERS}"
DECODERS="${BASE_DECODERS}"
DEMUXERS="${BASE_DEMUXERS}"
PARSERS="${BASE_PARSERS}"

if [[ -n "${CHECK_ENCODERS}" ]]; then ENCODERS="${ENCODERS},${CHECK_ENCODERS}"; fi
if [[ -n "${CHECK_MUXERS}" ]]; then MUXERS="${MUXERS},${CHECK_MUXERS}"; fi
if [[ -n "${CHECK_DECODERS}" ]]; then DECODERS="${DECODERS},${CHECK_DECODERS}"; fi
if [[ -n "${CHECK_DEMUXERS}" ]]; then DEMUXERS="${DEMUXERS},${CHECK_DEMUXERS}"; fi
if [[ -n "${CHECK_PARSERS}" ]]; then PARSERS="${PARSERS},${CHECK_PARSERS}"; fi

if [[ "${AAC}" == "1" ]]; then
  ENCODERS="${ENCODERS},aac"
  MUXERS="${MUXERS},adts"
  DECODERS="${DECODERS},aac"
  DEMUXERS="${DEMUXERS},aac"
  PARSERS="${PARSERS},aac"
fi

# --- Toolchain & deterministic environment -----------------------------------------------------
HOST="x86_64-w64-mingw32"
export CC="${HOST}-gcc"
export CXX="${HOST}-g++"
export AR="${HOST}-ar"
export RANLIB="${HOST}-ranlib"
export STRIP="${HOST}-strip"
export WINDRES="${HOST}-windres"

export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-1738328280}"
export TZ=UTC
export LC_ALL=C

WORK_DIR="${WORK_DIR:-/tmp/ffmpeg-audio-build}"
OUT_DIR="${OUT_DIR:-${PWD}/dist-ffmpeg-audio}"
SRC_DIR="${WORK_DIR}/sources"
BUILD_DIR="${WORK_DIR}/build"
PREFIX="${WORK_DIR}/prefix"
NPROC="$(nproc 2>/dev/null || echo 4)"

mkdir -p "${SRC_DIR}" "${BUILD_DIR}" "${PREFIX}" "${OUT_DIR}"

COMMON_FLAGS="-O2 -ffile-prefix-map=${WORK_DIR}=/build"
export PKG_CONFIG_PATH="${PREFIX}/lib/pkgconfig"

download_and_verify() {
  local url="$1"
  local file="$2"
  local expected_sha="$3"
  local dest="${SRC_DIR}/${file}"

  if [[ ! -f "${dest}" ]]; then
    echo "Downloading ${file}..."
    curl -fsSL --retry 3 --retry-delay 2 "${url}" -o "${dest}"
  fi

  local actual_sha
  actual_sha="$(sha256sum "${dest}" | awk '{print $1}')"
  if [[ "${actual_sha}" != "${expected_sha}" ]]; then
    echo "ERROR: SHA-256 mismatch for ${file}" >&2
    echo "  expected: ${expected_sha}" >&2
    echo "  actual:   ${actual_sha}" >&2
    rm -f "${dest}"
    exit 1
  fi
  echo "Verified ${file} (${actual_sha})"
}

# --- 1. Fetch and verify library tarballs ------------------------------------------------------
download_and_verify "${LAME_URL}" "${LAME_TARBALL}" "${LAME_SHA256}"
download_and_verify "${OGG_URL}" "${OGG_TARBALL}" "${OGG_SHA256}"
download_and_verify "${VORBIS_URL}" "${VORBIS_TARBALL}" "${VORBIS_SHA256}"
download_and_verify "${OPUS_URL}" "${OPUS_TARBALL}" "${OPUS_SHA256}"

# --- 2. Build static dependencies --------------------------------------------------------------
echo "Building libogg ${OGG_VERSION}..."
tar -xzf "${SRC_DIR}/${OGG_TARBALL}" -C "${BUILD_DIR}"
pushd "${BUILD_DIR}/libogg-${OGG_VERSION}" >/dev/null
CFLAGS="${COMMON_FLAGS}" ./configure \
  --host="${HOST}" \
  --prefix="${PREFIX}" \
  --enable-static \
  --disable-shared
make -j"${NPROC}"
make install
popd >/dev/null

echo "Building libvorbis ${VORBIS_VERSION}..."
tar -xzf "${SRC_DIR}/${VORBIS_TARBALL}" -C "${BUILD_DIR}"
pushd "${BUILD_DIR}/libvorbis-${VORBIS_VERSION}" >/dev/null
CFLAGS="${COMMON_FLAGS}" ./configure \
  --host="${HOST}" \
  --prefix="${PREFIX}" \
  --with-ogg="${PREFIX}" \
  --enable-static \
  --disable-shared \
  --disable-oggtest
make -j"${NPROC}"
make install
popd >/dev/null

echo "Building opus ${OPUS_VERSION}..."
tar -xzf "${SRC_DIR}/${OPUS_TARBALL}" -C "${BUILD_DIR}"
pushd "${BUILD_DIR}/opus-${OPUS_VERSION}" >/dev/null
CFLAGS="${COMMON_FLAGS}" ./configure \
  --host="${HOST}" \
  --prefix="${PREFIX}" \
  --enable-static \
  --disable-shared \
  --disable-doc \
  --disable-extra-programs
make -j"${NPROC}"
make install
popd >/dev/null

echo "Building lame ${LAME_VERSION}..."
tar -xzf "${SRC_DIR}/${LAME_TARBALL}" -C "${BUILD_DIR}"
pushd "${BUILD_DIR}/lame-${LAME_VERSION}" >/dev/null
CFLAGS="${COMMON_FLAGS}" ./configure \
  --host="${HOST}" \
  --prefix="${PREFIX}" \
  --enable-static \
  --disable-shared \
  --disable-frontend \
  --disable-decoder \
  --disable-gtktest
make -j"${NPROC}"
make install
popd >/dev/null

# --- 3. Fetch FFmpeg at exact commit -----------------------------------------------------------
FFMPEG_SRC="${BUILD_DIR}/ffmpeg"
if [[ ! -d "${FFMPEG_SRC}/.git" ]]; then
  mkdir -p "${FFMPEG_SRC}"
  git -C "${FFMPEG_SRC}" init
  if ! git -C "${FFMPEG_SRC}" fetch --depth=1 "${FFMPEG_GIT_PRIMARY}" "${FFMPEG_COMMIT}"; then
    echo "Primary FFmpeg remote failed; falling back to GitHub mirror..."
    git -C "${FFMPEG_SRC}" fetch --depth=1 "${FFMPEG_GIT_FALLBACK}" "${FFMPEG_COMMIT}"
  fi
  git -C "${FFMPEG_SRC}" checkout --detach FETCH_HEAD
fi

ACTUAL_COMMIT="$(git -C "${FFMPEG_SRC}" rev-parse HEAD)"
if [[ "${ACTUAL_COMMIT}" != "${FFMPEG_COMMIT}" ]]; then
  echo "ERROR: FFmpeg commit mismatch: expected ${FFMPEG_COMMIT}, got ${ACTUAL_COMMIT}" >&2
  exit 1
fi

# Create clean FFmpeg source tarball for LGPL source bundle before building
FFMPEG_SRC_TARBALL="${SRC_DIR}/ffmpeg-${FFMPEG_COMMIT}.tar.gz"
git -C "${FFMPEG_SRC}" archive --format=tar --prefix="ffmpeg-${FFMPEG_COMMIT}/" HEAD | gzip -n > "${FFMPEG_SRC_TARBALL}"

# --- 4. Configure and build FFmpeg -------------------------------------------------------------
FFMPEG_BUILD="${BUILD_DIR}/ffmpeg-obj"
mkdir -p "${FFMPEG_BUILD}"
pushd "${FFMPEG_BUILD}" >/dev/null

CONFIGURE_LOG="${FFMPEG_BUILD}/configure.log"
"${FFMPEG_SRC}/configure" \
  --arch=x86_64 \
  --target-os=mingw32 \
  --cross-prefix="${HOST}-" \
  --prefix="${PREFIX}/ffmpeg" \
  --pkg-config=pkg-config \
  --pkg-config-flags="--static" \
  --extra-cflags="-I${PREFIX}/include ${COMMON_FLAGS}" \
  --extra-ldflags="-L${PREFIX}/lib -static -static-libgcc" \
  --disable-everything \
  --disable-autodetect \
  --disable-network \
  --disable-doc \
  --disable-debug \
  --disable-ffplay \
  --enable-ffmpeg \
  --enable-ffprobe \
  --enable-version3 \
  --enable-static \
  --disable-shared \
  --enable-decoder="${DECODERS}" \
  --enable-encoder="${ENCODERS}" \
  --enable-muxer="${MUXERS}" \
  --enable-demuxer="${DEMUXERS}" \
  --enable-parser="${PARSERS}" \
  --enable-filter="${BASE_FILTERS}" \
  --enable-protocol="${BASE_PROTOCOLS}" \
  --enable-libmp3lame \
  --enable-libopus \
  --enable-libvorbis 2>&1 | tee "${CONFIGURE_LOG}"

if grep -qi "did not match anything" "${CONFIGURE_LOG}"; then
  echo "ERROR: FFmpeg configure reported unmatched component(s):" >&2
  grep -i "did not match anything" "${CONFIGURE_LOG}" >&2
  exit 1
fi

# Verify license flags in generated config.h before compiling
if grep -qE '^#define CONFIG_GPL 1$' config.h || grep -qE '^#define CONFIG_NONFREE 1$' config.h; then
  echo "ERROR: GPL or nonfree enabled in FFmpeg config.h! Aborting." >&2
  exit 1
fi

make -j"${NPROC}"
make install

CONFIG_LINE="$(sed -n 's/^#define FFMPEG_CONFIGURATION "\(.*\)"$/\1/p' config.h)"
popd >/dev/null

# Strip binaries for compact distribution
"${STRIP}" "${PREFIX}/ffmpeg/bin/ffmpeg.exe" "${PREFIX}/ffmpeg/bin/ffprobe.exe"

# Verify only Windows system DLLs are imported (no libgcc/libwinpthread/libstdc++ DLLs)
OBJDUMP="${HOST}-objdump"
check_dll_imports() {
  local bin="$1"
  local dlls
  dlls="$("${OBJDUMP}" -p "${bin}" | awk '/DLL Name:/ {print $3}' | sort -u)"
  local bad=0
  while IFS= read -r dll; do
    [[ -z "${dll}" ]] && continue
    local base="${dll%.dll}"
    base="${base%.DLL}"
    if [[ ! "${base,,}" =~ ^(kernel32|msvcrt|user32|advapi32|bcrypt|shell32|ole32|ws2_32|api-ms-win-.*)$ ]]; then
      echo "ERROR: Non-system DLL import in $(basename "${bin}"): ${dll}" >&2
      bad=1
    fi
  done <<< "${dlls}"
  if [[ "${bad}" -ne 0 ]]; then
    exit 1
  fi
  echo "${dlls}"
}

FFMPEG_DLLS="$(check_dll_imports "${PREFIX}/ffmpeg/bin/ffmpeg.exe")"
FFPROBE_DLLS="$(check_dll_imports "${PREFIX}/ffmpeg/bin/ffprobe.exe")"

# --- 5. Package output zip (matching BtbN layout: <top-folder>/bin/{ffmpeg,ffprobe}.exe) --------
PKG_NAME="ffmpeg-${FFMPEG_VERSION}-win64-lgpl-audio-7.1"
PKG_ROOT="${WORK_DIR}/pkg/${PKG_NAME}"
rm -rf "${WORK_DIR}/pkg"
mkdir -p "${PKG_ROOT}/bin"

cp "${PREFIX}/ffmpeg/bin/ffmpeg.exe" "${PKG_ROOT}/bin/ffmpeg.exe"
cp "${PREFIX}/ffmpeg/bin/ffprobe.exe" "${PKG_ROOT}/bin/ffprobe.exe"
cp "${FFMPEG_SRC}/COPYING.LGPLv3" "${PKG_ROOT}/COPYING.LGPLv3"
cp "${FFMPEG_SRC}/COPYING.GPLv3" "${PKG_ROOT}/COPYING.GPLv3"

COMPILER_VERSION="$("${CC}" --version | head -n1)"
cat > "${OUT_DIR}/BUILDINFO.txt" <<EOF
CleanCast FFmpeg Audio-Only LGPLv3 Build
========================================
FFmpeg version:   ${FFMPEG_VERSION}
FFmpeg commit:    ${FFMPEG_COMMIT}
Target host:      ${HOST}
Compiler:         ${COMPILER_VERSION}
SOURCE_DATE_EPOCH:${SOURCE_DATE_EPOCH}
AAC enabled:      ${AAC}

FFmpeg configuration:
${CONFIG_LINE}

Pinned libraries:
- lame ${LAME_VERSION} (${LAME_TARBALL}) sha256=${LAME_SHA256}
- libogg ${OGG_VERSION} (${OGG_TARBALL}) sha256=${OGG_SHA256}
- libvorbis ${VORBIS_VERSION} (${VORBIS_TARBALL}) sha256=${VORBIS_SHA256}
- opus ${OPUS_VERSION} (${OPUS_TARBALL}) sha256=${OPUS_SHA256}

DLL imports (ffmpeg.exe):
${FFMPEG_DLLS}

DLL imports (ffprobe.exe):
${FFPROBE_DLLS}
EOF

cp "${OUT_DIR}/BUILDINFO.txt" "${PKG_ROOT}/BUILDINFO.txt"

ZIP_NAME="${PKG_NAME}.zip"
pushd "${WORK_DIR}/pkg" >/dev/null
find "${PKG_NAME}" -exec touch -h -d "@${SOURCE_DATE_EPOCH}" {} +
zip -r -X "${OUT_DIR}/${ZIP_NAME}" "${PKG_NAME}" >/dev/null
popd >/dev/null

# --- 6. Package LGPL sources tarball -----------------------------------------------------------
SOURCES_STAGE="${WORK_DIR}/lgpl-sources"
rm -rf "${SOURCES_STAGE}"
mkdir -p "${SOURCES_STAGE}"
cp "${FFMPEG_SRC_TARBALL}" "${SOURCES_STAGE}/"
cp "${SRC_DIR}/${LAME_TARBALL}" "${SOURCES_STAGE}/"
cp "${SRC_DIR}/${OGG_TARBALL}" "${SOURCES_STAGE}/"
cp "${SRC_DIR}/${VORBIS_TARBALL}" "${SOURCES_STAGE}/"
cp "${SRC_DIR}/${OPUS_TARBALL}" "${SOURCES_STAGE}/"
cp "${SCRIPT_DIR}/build.sh" "${SOURCES_STAGE}/build.sh"
cp "${OUT_DIR}/BUILDINFO.txt" "${SOURCES_STAGE}/BUILDINFO.txt"

SOURCES_TARBALL="${PKG_NAME}-sources.tar.gz"
tar --sort=name --mtime="@${SOURCE_DATE_EPOCH}" --owner=0 --group=0 --numeric-owner \
  -czf "${OUT_DIR}/${SOURCES_TARBALL}" -C "${WORK_DIR}" "lgpl-sources"

# --- 7. Write SHA256SUMS -----------------------------------------------------------------------
pushd "${OUT_DIR}" >/dev/null
sha256sum "${ZIP_NAME}" "${SOURCES_TARBALL}" "BUILDINFO.txt" > SHA256SUMS
popd >/dev/null

echo "Build complete. Outputs in ${OUT_DIR}:"
ls -lh "${OUT_DIR}"
