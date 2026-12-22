# MPlayer for Original Xbox (Windows XP)

Lean, self-contained 32-bit Windows XP `mplayer.exe` cross-compiled for the original Xbox:

- **CPU:** Intel Coppermine Celeron 733 MHz (Pentium III — **MMX + MMXEXT + SSE only, NO SSE2**)
- **OS:** Windows XP SP2/SP3 32-bit (`_WIN32_WINNT=0x0501`, PE Subsystem `5.01`, zero Vista+ imports)
- **RAM:** 64 MB system memory (single-threaded FFmpeg, stripped encoders/muxers/filters/GUI/font libs)
- **Video Output:** `directx` (DirectDraw YUY2/UYVY overlay for NV2A `PVIDEO`), `direct3d`, `gl`, `null`
- **Audio Output:** `dsound`, `win32`, `null`

## Source Base

- **MPlayer:** upstream SVN trunk `r38701`
- **FFmpeg:** `release/7.1` (commit `c9651e8`) with `patches/ffmpeg-7.1-winxp.patch` (guards Vista+ `WC_ERR_INVALID_CHARS` flag in `libavutil/wchar_filename.h`)

## Local Patches in This Fork

- `configure`:
  - Preserve user-supplied `-D_WIN32_WINNT=0x0501` instead of overwriting with `0x0600`.
  - Add `--disable-avx512`, `--disable-avx512icl`, and `--disable-decoders` / `--disable-encoders` / `--disable-demuxers` / `--disable-muxers` / `--disable-parsers` / `--disable-protocols` / `--disable-filters`.
  - Disable `HAVE_EMMINTRIN_H` and `ATTR_TARGET_SSE2` when `--disable-sse2` is set so GCC emits zero SSE2 code.
  - Disable `CONFIG_FRAME_THREAD_ENCODER` for single-threaded builds.
- `libvo/gl_common.c`, `libvo/w32_common.c`, `mpcommon.c`, `udp_sync.c`, `stream/{tcp,udp,librtsp/rtsp_rtp}.c`:
  - GCC 14 Win32 calling convention (`GLAPIENTRY`) and strict pointer/Winsock2 casts.
- `patches/ffmpeg-7.1-winxp.patch`:
  - Define `WC_ERR_INVALID_CHARS 0` when targeting Windows XP (`_WIN32_WINNT=0x0501`).

## Rebuilding (Debian/Ubuntu Linux Host)

Requires `gcc-mingw-w64-i686-win32`, `binutils-mingw-w64-i686`, `mingw-w64-i686-dev`, `nasm`, `yasm`, `make`, `patch`, `git`:

```bash
./build-xbox-xp.sh
```

Produces a stripped, standalone `mplayer.exe` (zero external runtime DLLs).

## Running on Xbox (Windows XP)

Copy `mplayer.exe` and `mplayer-xbox.conf` to the Xbox, then run:

```cmd
mplayer.exe -include mplayer-xbox.conf sample.avi
mplayer.exe -include mplayer-xbox.conf http://192.168.1.x:8080/video.mpg
```

To benchmark CPU decode speed without display overhead:

```cmd
mplayer.exe -include mplayer-xbox.conf -vo null -ao null -benchmark sample.mp4
```

To test DirectDraw YUY2 overlay explicitly once NV2A `PVIDEO` is wired:

```cmd
mplayer.exe -include mplayer-xbox.conf -vo directx -vf format=yuy2 sample.avi
```
