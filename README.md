# ComfyUI Realistic Portrait Setup

One-click setup script for ComfyUI optimized for **realistic South Asian portrait generation** with age control, skin texture, and pose control.

## Target Environment
- **Platform:** RunPod (or any cloud GPU)
- **Template:** `runpod/pytorch:2.4.0-py3.11-cuda12.4.1-devel-ubuntu22.04`
- **Storage:** ~10GB (fits in 20GB pod)

## Quick Start

```bash
cd /workspace
wget -O setup.sh https://raw.githubusercontent.com/annamalaivrv/comfyui-realistic-setup/main/setup.sh
bash setup.sh
```

Then start ComfyUI:
```bash
cd /workspace/ComfyUI && source venv/bin/activate
python main.py --listen 0.0.0.0 --port 8188
```

## What Gets Installed

### Models (~8GB)

| Category | Model | Size |
|----------|-------|------|
| **Checkpoint** | MajicMIX Realistic v7 | 2.0GB |
| **VAE** | vae-ft-mse-840000 | 320MB |
| **ControlNet** | OpenPose | 1.4GB |
| **IPAdapter** | FaceID Plus V2 + CLIP + InsightFace | ~2.5GB |
| **LoRAs** | age_slider, skin_detail, hands | ~600MB |
| **DWPose** | yolox + dw-ll | 335MB |
| **Upscaler** | 4x-UltraSharp | 64MB |
| **Embeddings** | EasyNegative, bad-hands-5 | ~30KB |

### Custom Nodes
- ComfyUI-Manager
- ComfyUI_IPAdapter_plus
- comfyui_controlnet_aux (OpenPose, DWPose)

## Recommended Settings

### Workflow Configuration
```
Checkpoint: majicmixRealistic_v7.safetensors
VAE: vae-ft-mse-840000-ema-pruned.safetensors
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
EasyNegative, bad-hands-5, deformed, ugly, blurry, teenage face, baby skin
```

## Features

- **Idempotent:** Safe to re-run if interrupted
- **Fast:** Skips already-downloaded files
- **Minimal:** Only essential models for realistic portraits
- **Optimized:** Fits in 20GB pod storage

## Model Sources

| Model | Source |
|-------|--------|
| MajicMIX Realistic | [Civitai](https://civitai.com/models/43331) |
| ControlNet v1.1 | [HuggingFace](https://huggingface.co/lllyasviel/ControlNet-v1-1) |
| IPAdapter FaceID | [HuggingFace](https://huggingface.co/h94/IP-Adapter-FaceID) |
| Age Slider | [Civitai](https://civitai.com/models/128417) |
| Skin Detail | [Civitai](https://civitai.com/models/147499) |
| Hands LoRA | [HuggingFace](https://huggingface.co/vclansience/SD_lora) |

## License

Scripts are MIT licensed. Individual models have their own licenses - check the source links above.
