# CleanCast FFmpeg Audio-Only Inventory

Source of truth: the CleanCast engine's format registry and related audio decode, preflight and conformance logic.
Target FFmpeg commit: `dc07f98934edb0d78d7a7cdacd65188af9423045` (`n7.1-184-gdc07f98934`).

## 1. Output Profiles: Encoders & Muxers

The CleanCast engine format registry defines 49 output profiles across 20 containers/extensions:

| Profile ID | Extension(s) | Muxer | Encoder | Custom Args / Notes | Patent Status |
|---|---|---|---|---|---|
| `wav-pcm16` | `.wav` | `wav` | *(none — internal writer)* | `Pcm16WavStream` (no ffmpeg encode) | Royalty-free / expired |
| `wav-pcm24` | `.wav` | `wav` | `pcm_s24le` | | Royalty-free / expired |
| `wav-pcm32` | `.wav` | `wav` | `pcm_s32le` | | Royalty-free / expired |
| `wav-f32` | `.wav` | `wav` | `pcm_f32le` | | Royalty-free / expired |
| `wav-bwf24` | `.wav` | `wav` | `pcm_s24le` | `-write_bext 1` | Royalty-free / expired |
| `rf64-pcm24` | `.wav` | `wav` | `pcm_s24le` | `-rf64 always` | Royalty-free / expired |
| `flac-16` | `.flac` | `flac` | `flac` | | Royalty-free / expired |
| `flac-24` | `.flac` | `flac` | `flac` | `-sample_fmt s32` | Royalty-free / expired |
| `mp3-320cbr` | `.mp3` | `mp3` | `libmp3lame` | 320 kbps CBR | Royalty-free / expired |
| `m4a-aac-256` | `.m4a` | `ipod` | `aac` | 256 kbps CBR | Build option (`AAC=1\|0`) |
| `m4a-alac-16` | `.m4a` | `ipod` | `alac` | | Royalty-free / expired |
| `m4a-alac-24` | `.m4a` | `ipod` | `alac` | `-sample_fmt s32p -bits_per_raw_sample 24` | Royalty-free / expired |
| `aac-adts-256` | `.aac` | `adts` | `aac` | 256 kbps CBR | Build option (`AAC=1\|0`) |
| `opus-160` | `.opus` | `opus` | `libopus` | 160 kbps CBR | Royalty-free / expired |
| `mov-pcm16` | `.mov` | `mov` | `pcm_s16le` | | Royalty-free / expired |
| `mp4-aac-256` | `.mp4` | `mp4` | `aac` | 256 kbps CBR | Build option (`AAC=1\|0`) |
| `mkv-pcm16` | `.mkv` | `matroska` | `pcm_s16le` | | Royalty-free / expired |
| `mka-pcm16` | `.mka` | `matroska` | `pcm_s16le` | | Royalty-free / expired |
| `mka-flac-16` | `.mka` | `matroska` | `flac` | | Royalty-free / expired |
| `mka-flac-24` | `.mka` | `matroska` | `flac` | `-sample_fmt s32 -bits_per_raw_sample 24` | Royalty-free / expired |
| `mka-opus-160` | `.mka` | `matroska` | `libopus` | 160 kbps CBR | Royalty-free / expired |
| `mka-aac-256` | `.mka` | `matroska` | `aac` | 256 kbps CBR | Build option (`AAC=1\|0`) |
| `mka-vorbis-q6` | `.mka` | `matroska` | `libvorbis` | `-qscale:a 6` | Royalty-free / expired |
| `mka-ac3-448` | `.mka` | `matroska` | `ac3` | 448 kbps CBR | **check** |
| `caf-pcm16` | `.caf` | `caf` | `pcm_s16le` | | Royalty-free / expired |
| `caf-pcm24` | `.caf` | `caf` | `pcm_s24le` | | Royalty-free / expired |
| `aiff-pcm16` | `.aif`, `.aiff` | `aiff` | `pcm_s16be` | | Royalty-free / expired |
| `aiff-pcm24` | `.aif`, `.aiff` | `aiff` | `pcm_s24be` | | Royalty-free / expired |
| `aifc-pcm16` | `.afc`, `.aifc` | `aiff` | `pcm_s16le` | | Royalty-free / expired |
| `w64-pcm16` | `.w64` | `w64` | `pcm_s16le` | | Royalty-free / expired |
| `w64-pcm24` | `.w64` | `w64` | `pcm_s24le` | | Royalty-free / expired |
| `w64-pcm32` | `.w64` | `w64` | `pcm_s32le` | | Royalty-free / expired |
| `w64-f32` | `.w64` | `w64` | `pcm_f32le` | | Royalty-free / expired |
| `m4b-aac-256` | `.m4b` | `ipod` | `aac` | `-brand "M4B "` | Build option (`AAC=1\|0`) |
| `adts-aac-256` | `.adts` | `adts` | `aac` | 256 kbps CBR | Build option (`AAC=1\|0`) |
| `ogg-vorbis-q6` | `.ogg`, `.oga` | `ogg` | `libvorbis` | `-qscale:a 6` | Royalty-free / expired |
| `ogg-opus-160` | `.ogg` | `ogg` | `libopus` | 160 kbps CBR | Royalty-free / expired |
| `ogg-flac-16` | `.ogg` | `ogg` | `flac` | | Royalty-free / expired |
| `ogg-flac-24` | `.ogg` | `ogg` | `flac` | `-sample_fmt s32 -bits_per_raw_sample 24` | Royalty-free / expired |
| `ac3-448cbr` | `.ac3` | `ac3` | `ac3` | 448 kbps CBR | **check** |
| `eac3-256cbr` | `.eac3` | `eac3` | `eac3` | 256 kbps CBR | **check** |
| `webm-opus-160` | `.webm` | `webm` | `libopus` | 160 kbps CBR | Royalty-free / expired |
| `webm-vorbis-q6` | `.webm` | `webm` | `libvorbis` | `-qscale:a 6` | Royalty-free / expired |
| `wv-16` | `.wv` | `wv` | `wavpack` | | Royalty-free / expired |
| `wv-24` | `.wv` | `wv` | `wavpack` | `-sample_fmt s32p -bits_per_raw_sample 24` | Royalty-free / expired |
| `tta-16` | `.tta` | `tta` | `tta` | | Royalty-free / expired |
| `tta-24` | `.tta` | `tta` | `tta` | `-sample_fmt s32 -bits_per_raw_sample 24` | Royalty-free / expired |
| `au-pcm16` | `.au` | `au` | `pcm_s16be` | | Royalty-free / expired |
| `mp2-384cbr` | `.mp2` | `mp2` | `mp2` | 384 kbps CBR | **check** |

### Internal Pipe Muxers & Encoders

The CleanCast engine decodes input media to raw PCM over stdout pipe using:
- Muxers: `f32le`, `s16le`
- Encoders: `pcm_f32le`, `pcm_s16le`

### Unique Enable Lists: Encoders & Muxers

- **Encoders (base, 13)**: `pcm_s16le`, `pcm_s24le`, `pcm_s32le`, `pcm_f32le`, `pcm_s16be`, `pcm_s24be`, `flac`, `alac`, `wavpack`, `tta`, `libmp3lame`, `libopus`, `libvorbis`
- **Encoders (AAC, switchable, 1)**: `aac`
- **Encoders (check list, 3)**: `ac3`, `eac3`, `mp2`
- **Muxers (base, 18)**: `wav`, `flac`, `mp3`, `ipod`, `opus`, `mov`, `mp4`, `matroska`, `caf`, `aiff`, `w64`, `ogg`, `webm`, `wv`, `tta`, `au`, `f32le`, `s16le`
- **Muxers (AAC, switchable, 1)**: `adts`
- **Muxers (check list, 3)**: `ac3`, `eac3`, `mp2`

## 2. Input: Decoders, Demuxers & Parsers

Confirmed from the CleanCast engine audio decode and output conformance logic:
- **No video decoders needed**: The CleanCast engine decodes solely to `-f f32le -acodec pcm_f32le` or `-f s16le -acodec pcm_s16le` (audio-only pipe). The engine's stream probe queries the primary audio stream or `-select_streams a:0`. The engine's output conformance check verifies `codec_type == "audio"` and requires that there are no other (non-audio) streams.
- **Demuxers**:
  - Containers & audio formats: `wav` (covers WAV/RF64), `w64`, `aiff`, `caf`, `au`, `flac`, `mp3`, `ogg`, `mov` (covers `mov,mp4,m4a,3gp,3g2,mj2`), `matroska` (covers `matroska,webm`), `wv`, `tta`
  - Raw PCM pipe demuxers (CleanCast engine high-depth/16-bit stdin pipe to ffmpeg): `s16le`, `s24le`, `s32le`, `f32le`
  - Switchable (`AAC=1|0`): `aac` (raw ADTS `.aac`/`.adts`)
  - Check list: `ac3`, `eac3`
- **Decoders**:
  - PCM (input containers + internal pipe): `pcm_s16le`, `pcm_s16be`, `pcm_s24le`, `pcm_s24be`, `pcm_s32le`, `pcm_s32be`, `pcm_f32le`, `pcm_f32be`, `pcm_f64le`, `pcm_f64be`, `pcm_u8`, `pcm_s8`, `pcm_alaw`, `pcm_mulaw`
  - Lossless: `flac`, `alac`, `wavpack`, `tta`
  - Lossy (royalty-free / expired): `mp3`, `mp3float`, `opus`, `vorbis`
  - Switchable (`AAC=1|0`): `aac`
  - Check list: `ac3`, `eac3`, `mp2`, `mp2float`
- **Parsers**:
  - Base: `flac`, `mpegaudio`, `opus`, `vorbis`
  - Switchable (`AAC=1|0`): `aac`
  - Check list: `ac3`

## 3. Filters

Confirmed from the CleanCast engine:
- **No `-af`, `-filter`, `-filter_complex`, or `lavfi` arguments** are passed by the engine.
- **Auto-inserted filters** (used internally by ffmpeg for `-ar`, `-ac`, `-sample_fmt`):
  - `abuffer`, `abuffersink`, `aresample`, `aformat`, `anull`

## 4. Protocols & `ffprobe` Usage

- **Protocols**: `file`, `pipe` (no network protocols; `--disable-network`).
- **`ffprobe` calls**:
  - Output conformance: `ffprobe -v error -show_format -show_streams -of json <path>`
  - Format preflight: `ffprobe -v error -show_entries format=duration -of csv=p=0 <path>`
  - Audio decode path: `FFProbe.Analyse(<path>)` (`-show_format -show_streams -print_format json`) and fallback `ffprobe -v error -select_streams a:0 -show_entries stream=sample_rate,channels -of csv=p=0 <path>`

## 5. Patent Status Summary

- **Royalty-free / expired**: PCM (`pcm_*`), FLAC (`flac`), ALAC (`alac`), WavPack (`wavpack`), TTA (`tta`), MP3 (`libmp3lame` / `mp3`), Opus (`libopus` / `opus`), Vorbis (`libvorbis` / `vorbis`).
- **Build option (switchable via `AAC=1|0`)**: AAC (`aac` encoder/decoder/parser/demuxer, `adts` muxer).
- **Check (kept in separate list variable)**: AC-3 (`ac3`), E-AC-3 (`eac3`), MP2 (`mp2`).
