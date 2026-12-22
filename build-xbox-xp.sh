#!/usr/bin/env bash
set -euo pipefail

# Lean, standalone 32-bit Windows XP MPlayer build for original Xbox
# Target CPU: Intel Coppermine Celeron 733 MHz (Pentium III: MMX + MMXEXT + SSE only, NO SSE2)
# Target OS:  Windows XP SP2/SP3 32-bit (_WIN32_WINNT=0x0501, Subsystem 5.01)
# Target RAM: 64 MB system RAM (single-threaded FFmpeg, stripped decoders/demuxers/UI)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [ ! -d ffmpeg ]; then
  echo "Cloning FFmpeg release/7.1..."
  git clone --depth 1 --branch release/7.1 https://github.com/FFmpeg/FFmpeg.git ffmpeg
fi

if [ -f patches/ffmpeg-7.1-winxp.patch ]; then
  if patch -d ffmpeg -p1 --dry-run -s -N < patches/ffmpeg-7.1-winxp.patch >/dev/null 2>&1; then
    echo "Applying patches/ffmpeg-7.1-winxp.patch..."
    patch -d ffmpeg -p1 -N < patches/ffmpeg-7.1-winxp.patch
  fi
fi

DECODERS=(
  mpeg1video mpeg2video mpeg4 msmpeg4v1 msmpeg4v2 msmpeg4v3
  h264 mjpeg flv vp6 vp6a vp6f wmv1 wmv2 wmv3 vc1 rawvideo
  mp1 mp2 mp3 mp3float aac ac3 vorbis flac wmav1 wmav2
  pcm_u8 pcm_s8 pcm_s16le pcm_s16be pcm_u16le pcm_u16be
  pcm_s24le pcm_s24be pcm_s32le pcm_s32be pcm_f32le pcm_f32be
  pcm_alaw pcm_mulaw pcm_dvd
  adpcm_ms adpcm_ima_wav adpcm_ima_qt adpcm_swf adpcm_yamaha adpcm_xa
)

DEMUXERS=(
  avi mpegps mpegts matroska mov flv asf wav mp3 ogg
  mpegvideo m4v h264 aac ac3 flac rawvideo
)

PARSERS=(
  h264 mpegvideo mpeg4video mpegaudio aac ac3 vc1 mjpeg vp3 flac vorbis
)

PROTOCOLS=(
  file http tcp udp pipe
)

COMPONENT_ARGS=()
for d in "${DECODERS[@]}";  do COMPONENT_ARGS+=(--enable-decoder="${d}_decoder"); done
for d in "${DEMUXERS[@]}";  do COMPONENT_ARGS+=(--enable-demuxer="${d}_demuxer"); done
for p in "${PARSERS[@]}";   do COMPONENT_ARGS+=(--enable-parser="${p}_parser"); done
for p in "${PROTOCOLS[@]}"; do COMPONENT_ARGS+=(--enable-protocol="${p}_protocol"); done

CONFIGURE_ONLY="${1:-}"

./configure \
  --enable-cross-compile \
  --target=i686-mingw32 \
  --cc=i686-w64-mingw32-gcc \
  --host-cc=gcc \
  --ar=i686-w64-mingw32-ar \
  --ranlib=i686-w64-mingw32-ranlib \
  --nm=i686-w64-mingw32-nm \
  --windres=i686-w64-mingw32-windres \
  --as=i686-w64-mingw32-as \
  --yasm=nasm \
  --disable-runtime-cpudetection \
  --enable-mmx --enable-mmxext --enable-sse \
  --disable-sse2 --disable-sse3 --disable-ssse3 --disable-sse4 --disable-sse42 \
  --disable-avx --disable-avx2 --disable-avx512 --disable-avx512icl --disable-fma3 --disable-fma4 --disable-xop --disable-3dnow --disable-3dnowext \
  --disable-pthreads --disable-w32threads \
  --disable-mencoder --disable-gui --disable-menu \
  --disable-freetype --disable-fontconfig --disable-ass --disable-ass-internal \
  --disable-tv --disable-dvb --disable-vcd --disable-dvdnav --disable-dvdread --disable-bluray --disable-cddb \
  --disable-win32dll --disable-qtx --disable-real --disable-xanim \
  --disable-iconv --disable-nls \
  --disable-lirc --disable-lircc --disable-joystick --disable-apple-remote \
  --disable-ftp --disable-smb --disable-live --disable-nemesi --disable-librtmp --disable-gnutls \
  --disable-libmpeg2 --disable-liba52 --disable-libdca --disable-mad --disable-mpg123 \
  --disable-theora --disable-speex --disable-musepack --disable-faad --disable-faac \
  --disable-xvid --disable-x264 --disable-libvpx-lavc --disable-libopus --disable-libvorbis --disable-tremor \
  --disable-png --disable-jpeg --disable-gif --disable-pnm --disable-tga --disable-md5sum --disable-yuv4mpeg --disable-matrixview \
  --disable-sdl --disable-openal --disable-pulse --disable-jack --disable-ossaudio --disable-alsa \
  --enable-directx --enable-direct3d --enable-gl --enable-win32waveout \
  --disable-encoders \
  --disable-muxers \
  --disable-filters \
  --disable-decoders \
  --disable-demuxers \
  --disable-parsers \
  --disable-protocols \
  "${COMPONENT_ARGS[@]}" \
  --extra-cflags="-O2 -march=pentium3 -mtune=pentium3 -msse -mno-sse2 -mno-sse3 -mno-ssse3 -mno-sse4 -mno-avx -D_WIN32_WINNT=0x0501 -DWINVER=0x0501 -DNTDDI_VERSION=0x05010200" \
  --extra-ldflags="-static -static-libgcc -Wl,--subsystem,console:5.01"

if [ "$CONFIGURE_ONLY" = "--configure-only" ]; then
  exit 0
fi

make -j"$(nproc)"
i686-w64-mingw32-strip --strip-all mplayer.exe
ls -lh mplayer.exe
