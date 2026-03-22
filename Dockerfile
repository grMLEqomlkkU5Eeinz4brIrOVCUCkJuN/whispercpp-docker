FROM ubuntu:22.04 AS build

WORKDIR /app

RUN apt-get update && \
    apt-get install -y build-essential cmake git \
    && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

COPY whisper.cpp/ .

RUN cmake -B build && \
    cmake --build build --config Release -t whisper-server

FROM ubuntu:22.04 AS runtime

WORKDIR /app

RUN apt-get update && \
    apt-get install -y curl wget \
    && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

COPY --from=build /app/build/bin/whisper-server /app/bin/whisper-server
COPY --from=build /app/models/download-ggml-model.sh /app/models/download-ggml-model.sh
COPY entrypoint.sh /app/entrypoint.sh

RUN chmod +x /app/entrypoint.sh /app/models/download-ggml-model.sh

ENV WHISPER_MODEL=large-v3
ENV WHISPER_PORT=34158
ENV WHISPER_LANGUAGE=zh
ENV WHISPER_INFERENCE_PATH=/v1/audio/transcriptions

EXPOSE ${WHISPER_PORT}

# Mount models directory here to persist downloads across container restarts
VOLUME /app/models

ENTRYPOINT ["/app/entrypoint.sh"]
