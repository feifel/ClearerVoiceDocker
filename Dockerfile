# CUDA 12.9.1 + cuDNN runtime on Ubuntu 22.04
FROM nvidia/cuda:12.9.1-cudnn-runtime-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1

# System deps: python3, pip, ffmpeg, git (optional), and runtime tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-venv python3-pip python3-dev \
    ffmpeg \
    git \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Ensure 'python' points to python3
RUN update-alternatives --install /usr/bin/python python /usr/bin/python3 1

# Upgrade pip/setuptools/wheel
RUN python -m pip install --upgrade pip setuptools wheel

# Install PyTorch + torchaudio nightly built for CUDA 12.9 (cu129)
# NOTE: Nightly channel because CUDA 12.9 wheels may not be in torch stable yet.
# If this fails or becomes unstable, consider cu128 (CUDA 12.8) with stable wheels.
RUN pip install --pre --upgrade \
    torch torchvision torchaudio \
    --index-url https://download.pytorch.org/whl/nightly/cu129

# Install ClearVoice and supporting libs
# Prefer PyPI package for ClearVoice
RUN pip install --upgrade clearvoice soundfile numpy

# Create app directory
WORKDIR /app

# Create cache directory with proper permissions  
RUN mkdir -p /app/cache && chmod 777 /app/cache  
  
# Set environment variables for cache  
ENV HF_HOME=/app/cache  
ENV TRANSFORMERS_CACHE=/app/cache  
ENV HUGGINGFACE_HUB_CACHE=/app/cache  

# Copy entrypoint
COPY app/denoise.py /app/denoise.py

# Non-root user
RUN useradd -m appuser && chown -R appuser:appuser /app
USER appuser

# Usage:
# docker run --rm --gpus all -v $PWD:/data image-name /data/in.wav /data/out.wav
ENTRYPOINT ["python", "-u", "/app/denoise.py"]
