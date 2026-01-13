# ComfyUI Realistic Portrait Setup

One-click setup script for ComfyUI optimized for **realistic South Asian portrait generation** with age control, skin texture, and pose control. Includes Claude Code for AI-assisted workflow development.

## Target Environment
- **Platform:** RunPod (or any cloud GPU)
- **Template:** `runpod/pytorch:2.4.0-py3.11-cuda12.4.1-devel-ubuntu22.04`
- **Storage:** ~10GB (fits in 20GB pod)
- **Setup Time:** ~10-15 minutes

---

## Quick Start

### Step 1: Download and Run Setup
```bash
cd /workspace
wget -O setup.sh https://raw.githubusercontent.com/annamalaivrv/comfyui-realistic-setup/main/setup.sh
bash setup.sh
```

### Step 2: Start ComfyUI
```bash
bash /workspace/start_comfyui.sh
```

### Step 3: Access ComfyUI
Open your browser to: `http://<YOUR_POD_IP>:8188`

### Step 4: Use Claude Code (Optional)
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
├── start_comfyui.sh          # Quick start script
└── setup.sh                  # This setup script
```

---

## Model Sources

| Model | Source |
|-------|--------|
| MajicMIX Realistic | [Civitai](https://civitai.com/models/43331) |
| VAE ft-mse | [HuggingFace](https://huggingface.co/stabilityai/sd-vae-ft-mse-original) |
| ControlNet v1.1 | [HuggingFace](https://huggingface.co/lllyasviel/ControlNet-v1-1) |
| IPAdapter FaceID | [HuggingFace](https://huggingface.co/h94/IP-Adapter-FaceID) |
| Age Slider | [Civitai](https://civitai.com/models/128417) |
| Skin Detail | [Civitai](https://civitai.com/models/147499) |
| Hands LoRA | [HuggingFace](https://huggingface.co/vclansience/SD_lora) |
| DWPose | [HuggingFace](https://huggingface.co/yzd-v/DWPose) |
| 4x-UltraSharp | [HuggingFace](https://huggingface.co/uwg/upscaler) |
| EasyNegative | [HuggingFace](https://huggingface.co/datasets/gsdf/EasyNegative) |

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

## Features

- **Idempotent:** Safe to re-run if interrupted
- **Fast:** Skips already-downloaded files
- **Minimal:** Only essential models for realistic portraits (~10GB)
- **Includes Claude Code:** AI assistant for workflow help

---

## License

Scripts are MIT licensed. Individual models have their own licenses - check the source links above.
