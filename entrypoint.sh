#!/bin/bash
set -e

LLAMA_SERVER_PATH="/workspace/llama.cpp-gfx906/build/bin/llama-server"
LLAMA_REPO_DIR="/workspace/llama.cpp-gfx906"

# Default values if not set in environment
LLAMA_PORT="${LLAMA_PORT:-8080}"
LLAMA_MODEL="${LLAMA_MODEL:-}"
LLAMA_GPU_LAYERS="${LLAMA_GPU_LAYERS:-99}"
LLAMA_CTX_SIZE="${LLAMA_CTX_SIZE:-4096}"
LLAMA_EXTRA_ARGS="${LLAMA_EXTRA_ARGS:-}"

# Check if llama-server exists
if [ ! -f "$LLAMA_SERVER_PATH" ]; then
    echo "llama-server not found. Building llama.cpp for MI50..."
    
    cd /workspace
    
    if [ ! -d "$LLAMA_REPO_DIR" ]; then
        echo "Cloning llama.cpp-gfx906..."
        git clone https://github.com/logicalor/llama.cpp-gfx906.git
    fi
    
    cd "$LLAMA_REPO_DIR"
    echo "Running compile script for MI50..."
    ./SCRIPT_compile_MI50.sh
    
    echo "Build complete!"
fi

# Add llama.cpp binaries to PATH
export PATH="/workspace/llama.cpp-gfx906/build/bin:$PATH"

# If no model specified, just drop to bash
if [ -z "$LLAMA_MODEL" ]; then
    echo "No LLAMA_MODEL specified in environment. Dropping to shell."
    echo "Available binaries in PATH:"
    ls /workspace/llama.cpp-gfx906/build/bin/ 2>/dev/null || echo "  (none yet - build may have failed)"
    exec /bin/bash
fi

# Check if model file exists
if [ ! -f "$LLAMA_MODEL" ]; then
    echo "ERROR: Model file not found: $LLAMA_MODEL"
    echo "Please check your LLAMA_MODEL path in .env"
    exec /bin/bash
fi

# Set HIP_VISIBLE_DEVICES if specified
if [ -n "$HIP_VISIBLE_DEVICES" ]; then
    export HIP_VISIBLE_DEVICES="$HIP_VISIBLE_DEVICES"
fi

echo "Starting llama-server..."
echo "  Model: $LLAMA_MODEL"
echo "  Port: $LLAMA_PORT"
echo "  GPU Layers: $LLAMA_GPU_LAYERS"
echo "  Context Size: $LLAMA_CTX_SIZE"
echo "  Visible GPUs: ${HIP_VISIBLE_DEVICES:-all}"

exec llama-server \
    --model "$LLAMA_MODEL" \
    --port "$LLAMA_PORT" \
    --host 0.0.0.0 \
    --n-gpu-layers "$LLAMA_GPU_LAYERS" \
    --ctx-size "$LLAMA_CTX_SIZE" \
    $LLAMA_EXTRA_ARGS
