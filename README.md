# ComfyUI Realistic Portrait Setup

One-click setup for ComfyUI optimized for **realistic South Asian portrait generation** with age control, skin texture, and pose control.

## Target Environment
- **Platform:** RunPod (or any cloud GPU)
- **Template:** `runpod/pytorch:2.4.0-py3.11-cuda12.4.1-devel-ubuntu22.04`
- **Storage:** ~10GB (fits in 20GB pod)

---

## Quick Start

### Option A: Claude Code Setup (Recommended)

Let Claude Code read the setup instructions and configure everything:

```bash
# 1. Run bootstrap (installs gh, Node.js, Claude Code)
curl -fsSL https://raw.githubusercontent.com/annamalaivrv/comfyui-realistic-setup/main/bootstrap.sh | bash

# 2. Launch Claude Code
cd /workspace/comfyui-realistic-setup
claude

# 3. Tell Claude:
#    "Read SETUP.md and set up the environment"
```

**Why this approach?**
- Claude adapts to errors and fixes issues dynamically
- Can handle edge cases (disk space, failed downloads)
- Human-readable instructions in SETUP.md

### Option B: Traditional Script

Run the setup script directly:

```bash
cd /workspace
wget -O setup.sh https://raw.githubusercontent.com/annamalaivrv/comfyui-realistic-setup/main/setup.sh
bash setup.sh
```

---

## After Setup

### Start ComfyUI
```bash
bash /workspace/start_comfyui.sh
```

### Access ComfyUI
Open your browser to: `http://<YOUR_POD_IP>:8188`

### Use Claude Code
```bash
claude
```

---

## What Gets Installed

### Tools
| Tool | Purpose |
|------|---------|
| **Claude Code** | AI coding assistant for workflow development |
| **ComfyUI** | Stable Diffusion GUI |
| **GitHub CLI** | Repository management |
| **Node.js 20** | Required for Claude Code |

### Models (~8GB)

| Category | Model | Size |
|----------|-------|------|
| **Checkpoint** | MajicMIX Realistic v7 | 2.0GB |
| **VAE** | vae-ft-mse-840000 | 320MB |
| **ControlNet** | OpenPose | 1.4GB |
| **CLIP Vision** | ViT-H-14 | 2.4GB |
| **IPAdapter** | FaceID Plus V2 | 1.5GB |
| **InsightFace** | buffalo_l | 900MB |
| **LoRAs** | age_slider, skin_detail, hands | ~600MB |
| **DWPose** | yolox + dw-ll | 335MB |
| **Upscaler** | 4x-UltraSharp | 64MB |
| **Embeddings** | EasyNegative, bad-hands-5 | ~30KB |

### Custom Nodes
| Node | Purpose |
|------|---------|
| ComfyUI-Manager | Install/manage nodes |
| ComfyUI_IPAdapter_plus | Face ID preservation |
| comfyui_controlnet_aux | OpenPose, DWPose preprocessors |

---

## Recommended Workflow Settings

### Checkpoint & VAE
```
Checkpoint: majicmixRealistic_v7.safetensors
VAE: vae-ft-mse-840000-ema-pruned.safetensors
```

### Sampler Settings
```
Sampler: euler_ancestral
Steps: 26
CFG: 4.2
```

### LoRA Stack for Mid-30s Realistic Portrait
```
age_slider_v2: +2 to +3 (positive = older)
add_skin_detail: 0.5
realistic_facial_skin_details: 0.3
hands_sd15_v3: 0.5 (if hands visible)
```

### IPAdapter FaceID Settings
```
weight: 0.85
weight_faceidv2: 1.1
```

### Negative Prompt
```
EasyNegative, bad-hands-5, deformed, ugly, blurry, teenage face, baby skin, poreless skin, plastic skin, CGI
```

---

## Directory Structure

```
/workspace/
├── ComfyUI/
│   ├── models/
│   │   ├── checkpoints/      # majicmixRealistic_v7.safetensors
│   │   ├── vae/              # vae-ft-mse-840000-ema-pruned.safetensors
│   │   ├── controlnet/       # control_v11p_sd15_openpose.pth
│   │   ├── loras/            # age_slider, skin_detail, hands, etc.
│   │   ├── clip_vision/      # CLIP-ViT-H-14
│   │   ├── ipadapter/        # ip-adapter-faceid-plusv2_sd15.bin
│   │   ├── insightface/      # buffalo_l models
│   │   ├── upscale_models/   # 4x-UltraSharp.pth
│   │   └── embeddings/       # EasyNegative, bad-hands-5
│   ├── custom_nodes/
│   │   ├── ComfyUI-Manager/
│   │   ├── ComfyUI_IPAdapter_plus/
│   │   └── comfyui_controlnet_aux/
│   └── venv/                 # Python virtual environment
├── comfyui-realistic-setup/  # This repo
│   ├── SETUP.md              # Instructions for Claude Code
│   ├── setup.sh              # Traditional setup script
│   └── bootstrap.sh          # Minimal bootstrap script
└── start_comfyui.sh          # Quick start script
```

---

## Troubleshooting

### ComfyUI won't start
```bash
cd /workspace/ComfyUI
source venv/bin/activate
python main.py --listen 0.0.0.0 --port 8188
```

### Port already in use
```bash
pkill -f "python.*main.py"
bash /workspace/start_comfyui.sh
```

### Re-run setup (safe to re-run)
```bash
bash /workspace/setup.sh
```

---

## License

Scripts are MIT licensed. Individual models have their own licenses - check model sources.
