# llama.cpp ROCm (AMD GPU) Docker Container

Docker setup for running [llama.cpp](https://github.com/ggerganov/llama.cpp) with AMD GPUs using ROCm, optimized for MI50/Vega 20 GPUs.

## Features

- Ubuntu 24.04 base with ROCm 7.0
- Auto-builds llama.cpp on first run (using MI50-optimized fork)
- Configurable via `.env` file
- Supports multiple GPU selection via `HIP_VISIBLE_DEVICES`

## Quick Start

1. **Copy and configure environment:**
   ```bash
   cp .env.example .env
   # Edit .env with your settings
   ```

2. **Build and run:**
   ```bash
   docker compose build
   docker compose up -d
   ```

3. **Check logs:**
   ```bash
   docker compose logs -f
   ```

## Configuration

All configuration is done via the `.env` file:

| Variable | Default | Description |
|----------|---------|-------------|
| `MODELS_PATH` | `./models` | Host path to your GGUF model files |
| `WORKSPACE_PATH` | `./workspace` | Host path for llama.cpp build |
| `LLAMA_MODEL` | (none) | Path to model inside container (e.g., `/models/model.gguf`) |
| `LLAMA_PORT` | `8080` | Port for llama-server |
| `LLAMA_GPU_LAYERS` | `99` | Number of layers to offload to GPU |
| `LLAMA_CTX_SIZE` | `4096` | Context window size |
| `HSA_OVERRIDE_GFX_VERSION` | `9.0.6` | GPU architecture override (MI50/Vega) |
| `HIP_VISIBLE_DEVICES` | (all) | Comma-separated GPU indices (e.g., `0,1`) |
| `LLAMA_EXTRA_ARGS` | (none) | Additional llama-server arguments |

## Usage

### Running the server

With `LLAMA_MODEL` set in `.env`, the container will automatically start `llama-server`:

```bash
docker compose up -d
# Access at http://localhost:8080
```

### Interactive shell

Without `LLAMA_MODEL` set, or to access the container:

```bash
docker compose exec llama-rocm bash
```

### First run

On first run, the entrypoint script will:
1. Clone [llama.cpp-gfx906](https://github.com/logicalor/llama.cpp-gfx906)
2. Run the MI50 compile script
3. Start llama-server (if model is configured)

This takes several minutes. Monitor with `docker compose logs -f`.

## GPU Selection

To use specific GPUs:

```bash
# Single GPU
HIP_VISIBLE_DEVICES=0

# Multiple GPUs
HIP_VISIBLE_DEVICES=0,1
```

## HSA Override

For older AMD GPUs, set the appropriate GFX version:

| GPU | HSA_OVERRIDE_GFX_VERSION |
|-----|--------------------------|
| MI50 / Vega 20 | `9.0.6` |
| MI100 | `9.0.8` |
| RDNA2 (6000 series) | `10.3.0` |
| RDNA3 (7000 series) | `11.0.0` |

## Troubleshooting

**Check GPU visibility:**
```bash
docker compose exec llama-rocm rocminfo
```

**View build logs:**
```bash
docker compose logs -f
```

**Rebuild from scratch:**
```bash
docker compose down
rm -rf workspace/llama.cpp-gfx906
docker compose up -d
```
