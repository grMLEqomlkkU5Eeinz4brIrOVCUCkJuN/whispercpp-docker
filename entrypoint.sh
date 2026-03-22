#!/bin/bash
set -e

MODEL_FILE="/app/models/ggml-${WHISPER_MODEL}.bin"

if [ ! -f "$MODEL_FILE" ]; then
    echo "Model ${WHISPER_MODEL} not found, downloading..."
    /app/models/download-ggml-model.sh "$WHISPER_MODEL" /app/models
else
    echo "Model ${WHISPER_MODEL} already downloaded."
fi

exec /app/bin/whisper-server \
    --model "$MODEL_FILE" \
    --port "$WHISPER_PORT" \
    --inference-path "$WHISPER_INFERENCE_PATH" \
    --language "$WHISPER_LANGUAGE" \
    --print-progress \
    --print-colors
