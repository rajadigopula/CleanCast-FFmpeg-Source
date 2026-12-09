# CleanCast FFmpeg Audio-Only Inventory

This inventory lists the FFmpeg components the CleanCast build needs.
Target FFmpeg commit: `dc07f98934edb0d78d7a7cdacd65188af9423045` (`n7.1-184-gdc07f98934`).

## 1. Output Profiles: Encoders & Muxers

CleanCast supports 49 output profiles across 20 containers/extensions:

| Profile ID | Extension(s) | Muxer | Encoder | Custom Args / Notes |
|---|---|---|---|---|
| `wav-pcm16` | `.wav` | `wav` | *(none — internal writer)* | *(internal WAV writer, no ffmpeg encode)* |
| `wav-pcm24` | `.wav` | `wav` | `pcm_s24le` | |
| `wav-pcm32` | `.wav` | `wav` | `pcm_s32le` | |
| `wav-f32` | `.wav` | `wav` | `pcm_f32le` | |
| `wav-bwf24` | `.wav` | `wav` | `pcm_s24le` | `-write_bext 1` |
| `rf64-pcm24` | `.wav` | `wav` | `pcm_s24le` | `-rf64 always` |
| `flac-16` | `.flac` | `flac` | `flac` | |
| `flac-24` | `.flac` | `flac` | `flac` | `-sample_fmt s32` |
| `mp3-320cbr` | `.mp3` | `mp3` | `libmp3lame` | 320 kbps CBR |
| `m4a-aac-256` | `.m4a` | `ipod` | `aac` | 256 kbps CBR |
| `m4a-alac-16` | `.m4a` | `ipod` | `alac` | |
| `m4a-alac-24` | `.m4a` | `ipod` | `alac` | `-sample_fmt s32p -bits_per_raw_sample 24` |
| `aac-adts-256` | `.aac` | `adts` | `aac` | 256 kbps CBR |
| `opus-160` | `.opus` | `opus` | `libopus` | 160 kbps CBR |
| `mov-pcm16` | `.mov` | `mov` | `pcm_s16le` | |
| `mp4-aac-256` | `.mp4` | `mp4` | `aac` | 256 kbps CBR |
| `mkv-pcm16` | `.mkv` | `matroska` | `pcm_s16le` | |
| `mka-pcm16` | `.mka` | `matroska` | `pcm_s16le` | |
| `mka-flac-16` | `.mka` | `matroska` | `flac` | |
| `mka-flac-24` | `.mka` | `matroska` | `flac` | `-sample_fmt s32 -bits_per_raw_sample 24` |
| `mka-opus-160` | `.mka` | `matroska` | `libopus` | 160 kbps CBR |
| `mka-aac-256` | `.mka` | `matroska` | `aac` | 256 kbps CBR |
| `mka-vorbis-q6` | `.mka` | `matroska` | `libvorbis` | `-qscale:a 6` |
| `mka-ac3-448` | `.mka` | `matroska` | `ac3` | 448 kbps CBR |
| `caf-pcm16` | `.caf` | `caf` | `pcm_s16le` | |
| `caf-pcm24` | `.caf` | `caf` | `pcm_s24le` | |
| `aiff-pcm16` | `.aif`, `.aiff` | `aiff` | `pcm_s16be` | |
| `aiff-pcm24` | `.aif`, `.aiff` | `aiff` | `pcm_s24be` | |
| `aifc-pcm16` | `.afc`, `.aifc` | `aiff` | `pcm_s16le` | |
| `w64-pcm16` | `.w64` | `w64` | `pcm_s16le` | |
| `w64-pcm24` | `.w64` | `w64` | `pcm_s24le` | |
| `w64-pcm32` | `.w64` | `w64` | `pcm_s32le` | |
| `w64-f32` | `.w64` | `w64` | `pcm_f32le` | |
| `m4b-aac-256` | `.m4b` | `ipod` | `aac` | `-brand "M4B "` |
| `adts-aac-256` | `.adts` | `adts` | `aac` | 256 kbps CBR |
| `ogg-vorbis-q6` | `.ogg`, `.oga` | `ogg` | `libvorbis` | `-qscale:a 6` |
| `ogg-opus-160` | `.ogg` | `ogg` | `libopus` | 160 kbps CBR |
| `ogg-flac-16` | `.ogg` | `ogg` | `flac` | |
| `ogg-flac-24` | `.ogg` | `ogg` | `flac` | `-sample_fmt s32 -bits_per_raw_sample 24` |
| `ac3-448cbr` | `.ac3` | `ac3` | `ac3` | 448 kbps CBR |
| `eac3-256cbr` | `.eac3` | `eac3` | `eac3` | 256 kbps CBR |
| `webm-opus-160` | `.webm` | `webm` | `libopus` | 160 kbps CBR |
| `webm-vorbis-q6` | `.webm` | `webm` | `libvorbis` | `-qscale:a 6` |
| `wv-16` | `.wv` | `wv` | `wavpack` | |
| `wv-24` | `.wv` | `wv` | `wavpack` | `-sample_fmt s32p -bits_per_raw_sample 24` |
| `tta-16` | `.tta` | `tta` | `tta` | |
| `tta-24` | `.tta` | `tta` | `tta` | `-sample_fmt s32 -bits_per_raw_sample 24` |
| `au-pcm16` | `.au` | `au` | `pcm_s16be` | |
| `mp2-384cbr` | `.mp2` | `mp2` | `mp2` | 384 kbps CBR |

### Internal Pipe Muxers & Encoders

Raw PCM piped to and from ffmpeg:
- Muxers: `pcm_f32le`, `pcm_s16le`
- Encoders: `pcm_f32le`, `pcm_s16le`

### Unique Enable Lists: Encoders & Muxers

- **Encoders (base, 13)**: `pcm_s16le`, `pcm_s24le`, `pcm_s32le`, `pcm_f32le`, `pcm_s16be`, `pcm_s24be`, `flac`, `alac`, `wavpack`, `tta`, `libmp3lame`, `libopus`, `libvorbis`
- **Encoders (AAC, switchable, 1)**: `aac`
- **Encoders (check list, 3)**: `ac3`, `eac3`, `mp2`
- **Muxers (base, 18)**: `wav`, `flac`, `mp3`, `ipod`, `opus`, `mov`, `mp4`, `matroska`, `caf`, `aiff`, `w64`, `ogg`, `webm`, `wv`, `tta`, `au`, `pcm_f32le`, `pcm_s16le`
- **Muxers (AAC, switchable, 1)**: `adts`
- **Muxers (check list, 3)**: `ac3`, `eac3`, `mp2`

## 2. Input: Decoders, Demuxers & Parsers

- **No video decoders needed**: the build is audio-only; decoded audio is written as `-f f32le -acodec pcm_f32le` or `-f s16le -acodec pcm_s16le`.
- **Demuxers**:
  - Containers & audio formats: `wav` (covers WAV/RF64), `w64`, `aiff`, `caf`, `au`, `flac`, `mp3`, `ogg`, `mov` (covers `mov,mp4,m4a,3gp,3g2,mj2`), `matroska` (covers `matroska,webm`), `wv`, `tta`
  - Raw PCM pipe demuxers: `pcm_s16le`, `pcm_s24le`, `pcm_s32le`, `pcm_f32le`
  - Switchable (`AAC=1|0`): `aac` (raw ADTS `.aac`/`.adts`)
  - Check list: `ac3`, `eac3`
- **Decoders**:
  - PCM (input containers + internal pipe): `pcm_s16le`, `pcm_s16be`, `pcm_s24le`, `pcm_s24be`, `pcm_s32le`, `pcm_s32be`, `pcm_f32le`, `pcm_f32be`, `pcm_f64le`, `pcm_f64be`, `pcm_u8`, `pcm_s8`, `pcm_alaw`, `pcm_mulaw`
  - Lossless: `flac`, `alac`, `wavpack`, `tta`
  - Lossy: `mp3`, `mp3float`, `opus`, `vorbis`
  - Switchable (`AAC=1|0`): `aac`
  - Check list: `ac3`, `eac3`, `mp2`, `mp2float`
- **Parsers**:
  - Base: `flac`, `mpegaudio`, `opus`, `vorbis`
  - Switchable (`AAC=1|0`): `aac`
  - Check list: `ac3`

## 3. Filters

- **No filters are needed**: CleanCast does not use `-af`, `-filter`, `-filter_complex` or `lavfi`.
- **Auto-inserted filters** (used internally by ffmpeg for `-ar`, `-ac`, `-sample_fmt`):
  - `abuffer`, `abuffersink`, `aresample`, `aformat`, `anull`

## 4. Protocols & `ffprobe` Usage

- **Protocols**: `file`, `pipe` (no network protocols; `--disable-network`).
- **`ffprobe` calls**:
  - `ffprobe -v error -show_format -show_streams -of json <path>`
  - `ffprobe -show_format -show_streams -print_format json <path>`
  - `ffprobe -v error -show_entries format=duration -of csv=p=0 <path>`
  - `ffprobe -v error -select_streams a:0 -show_entries stream=sample_rate,channels -of csv=p=0 <path>`

## 5. AAC

AAC components (encoder, decoder, parser, ADTS muxer/demuxer) are included unless the build is run with `AAC=0`.
