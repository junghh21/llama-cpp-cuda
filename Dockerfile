FROM nvidia/cuda:12.2.0-devel-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    CMAKE_ARGS="-DGGML_CUDA=on" \
    FORCE_CMAKE=1 \
    MODEL_PATH=/app/models/active.gguf \
    N_GPU_LAYERS=-1 \
    N_CTX=4096

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-dev \
    build-essential \
    cmake \
    ninja-build \
    libgomp1 \
    curl \
    ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN pip3 install --no-cache-dir --upgrade pip setuptools wheel && \
    pip3 install --no-cache-dir fastapi uvicorn pydantic && \
    pip3 install --no-cache-dir llama-cpp-python \
      --extra-index-url https://abetlen.github.io/llama-cpp-python/whl/cu122 || \
    pip3 install --no-cache-dir llama-cpp-python

CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8000"]
