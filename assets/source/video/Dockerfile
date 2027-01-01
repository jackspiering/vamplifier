# What Bloodshot needs to draw a film on Linux without a graphics card.
FROM archlinux:latest
RUN pacman -Syu --noconfirm --needed base-devel clang lld llvm shaderc ffmpeg mesa vulkan-swrast \
      vulkan-icd-loader vulkan-tools wayland wayland-protocols libxcb libxkbcommon fontconfig harfbuzz \
      freetype2 fribidi icu glu cairo libpng zlib noto-fonts ttf-dejavu ttf-liberation \
      git curl unzip util-linux jq \
 && pacman -Scc --noconfirm
RUN mkdir -p /opt/wgpu-29 && cd /opt/wgpu-29 \
 && curl -fsSLO https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip \
 && unzip -q wgpu-linux-x86_64-release.zip && rm wgpu-linux-x86_64-release.zip
RUN useradd -u 1000 -m film
USER film
ENV WGPU_HOME=/opt/wgpu-29
