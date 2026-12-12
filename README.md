# CleanCast FFmpeg Source (audio-only LGPLv3 build)

This repository provides the exact source code and build script for the
audio-only LGPLv3 build of FFmpeg (`ffmpeg.exe` and `ffprobe.exe`) that is
bundled with CleanCast for Windows.

## Versions

| Component | Version | Licence |
|---|---|---|
| FFmpeg | `n7.1-184-gdc07f98934` (release/7.1 branch, commit `dc07f98934edb0d78d7a7cdacd65188af9423045`) | LGPL-3.0-or-later (`--enable-version3`; no `--enable-gpl`, no `--enable-nonfree`) |
| LAME (`libmp3lame`) | 3.100 | LGPL-2.0-or-later |
| libogg | 1.3.6 | BSD-3-Clause |
| libvorbis | 1.3.7 | BSD-3-Clause |
| Opus | 1.6.1 | BSD-3-Clause |

The four external libraries are linked statically into `ffmpeg.exe` and
`ffprobe.exe`. The build is cross-compiled for `x86_64-w64-mingw32` on
ubuntu-24.04 with GCC 13 (mingw-w64). The full configure line, library
SHA-256 checksums and DLL imports are recorded in `BUILDINFO.txt` in the
release.

## Source

The complete corresponding source for the current build is attached to the release
[ffmpeg-audio-n7.1-184-r2](https://github.com/rajadigopula/CleanCast-FFmpeg-Source/releases/tag/ffmpeg-audio-n7.1-184-r2)
as `ffmpeg-n7.1-184-gdc07f98934-win64-lgpl-audio-7.1-sources.tar.gz`. It
contains:

- `lgpl-sources/ffmpeg-dc07f98934edb0d78d7a7cdacd65188af9423045.tar.gz` (FFmpeg source)
- `lgpl-sources/lame-3.100.tar.gz`
- `lgpl-sources/libogg-1.3.6.tar.gz`
- `lgpl-sources/libvorbis-1.3.7.tar.gz`
- `lgpl-sources/opus-1.6.1.tar.gz`
- `lgpl-sources/build.sh` (the build script, identical to `build.sh` in this repository)
- `lgpl-sources/BUILDINFO.txt`

The same release also has the Windows binaries
(`ffmpeg-n7.1-184-gdc07f98934-win64-lgpl-audio-7.1.zip`), `BUILDINFO.txt` and
`SHA256SUMS` (SHA-256 checksums of the other three files).

### Earlier releases

- [ffmpeg-audio-n7.1-184-r1](https://github.com/rajadigopula/CleanCast-FFmpeg-Source/releases/tag/ffmpeg-audio-n7.1-184-r1):
  the earlier build, which also included the AAC encoder, decoder, parser and
  the ADTS muxer/demuxer. Its source and build script are kept unchanged in
  that release and at the `ffmpeg-audio-n7.1-184-r1` tag. CleanCast no longer
  ships this build.

## How to rebuild

On Ubuntu 24.04, install the build tools:

```sh
sudo apt-get update
sudo apt-get install -y mingw-w64 nasm pkg-config git curl zip tar
```

Then run the build script from this repository:

```sh
bash build.sh
```

The script downloads the four pinned library tarballs and checks their
SHA-256, fetches FFmpeg at the exact commit above, builds static libraries
and FFmpeg, and writes to `dist-ffmpeg-audio/`:

- `ffmpeg-n7.1-184-gdc07f98934-win64-lgpl-audio-7.1.zip`
- `ffmpeg-n7.1-184-gdc07f98934-win64-lgpl-audio-7.1-sources.tar.gz`
- `BUILDINFO.txt`
- `SHA256SUMS`

See `INVENTORY.md` for the list of enabled encoders, decoders, muxers and demuxers.

## Replacing the bundled FFmpeg

CleanCast lets you use your own build of `ffmpeg.exe` and `ffprobe.exe`
instead of the bundled one:

- In the CleanCast app: **Settings > FFmpeg location > Custom**, then choose
  the folder containing your `ffmpeg.exe` and `ffprobe.exe`.
- With the CleanCast command-line engine: pass `--ffmpeg-path <path>`.

## Licence

FFmpeg is licensed under the GNU Lesser General Public License version 3 or
later. The licence texts are included here: [COPYING.LGPLv3](COPYING.LGPLv3)
and [COPYING.GPLv3](COPYING.GPLv3). LAME is licensed under LGPL-2.0-or-later;
libogg, libvorbis and Opus are under BSD-3-Clause (their licence texts are in
their source tarballs inside the sources release asset).