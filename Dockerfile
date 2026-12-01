# Reclaimer for Linux servers. GPU encoding needs the NVIDIA Container Toolkit on the host (see README).
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    RECLAIMER_DOCKER=1 \
    RECLAIMER_DATA=/config \
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=compute,video,utility,graphics
# Ubuntu's ffmpeg includes NVENC/NVDEC (it loads the driver's encoder library at runtime); libvulkan1 lets
# libplacebo tone-map HDR on the GPU, fonts cover subtitles that don't bring their own.
RUN apt-get update \
 && apt-get install -y --no-install-recommends ffmpeg python3 ca-certificates libvulkan1 fonts-dejavu-core tzdata \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY reclaimer.py index.html LICENSE /app/
EXPOSE 36597
VOLUME /config
HEALTHCHECK --interval=60s --timeout=10s CMD python3 -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:36597/api/ping', timeout=5)" || exit 1
CMD ["python3", "/app/reclaimer.py"]
