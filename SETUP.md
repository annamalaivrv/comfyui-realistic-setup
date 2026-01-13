# ComfyUI Realistic Portrait Setup Instructions

Read this file and execute the setup for a ComfyUI environment optimized for realistic South Asian portrait generation.

## Target Environment
- Platform: RunPod or any cloud GPU
- Template: `runpod/pytorch:2.4.0-py3.11-cuda12.4.1-devel-ubuntu22.04`
- Storage limit: ~10GB for models (fits in 20GB pod)
- Working directory: /workspace

## Step 1: Install ComfyUI

1. Clone ComfyUI to `/workspace/ComfyUI` if it doesn't exist
2. Create a Python virtual environment in `/workspace/ComfyUI/venv`
3. Activate the venv and install:
   - ComfyUI requirements.txt
   - insightface
   - onnxruntime-gpu

## Step 2: Install Custom Nodes

Install these in `/workspace/ComfyUI/custom_nodes/`:

| Node | Repository |
|------|------------|
| ComfyUI-Manager | https://github.com/ltdrdata/ComfyUI-Manager.git |
| ComfyUI_IPAdapter_plus | https://github.com/cubiq/ComfyUI_IPAdapter_plus.git |
| comfyui_controlnet_aux | https://github.com/Fannovel16/comfyui_controlnet_aux.git |

For comfyui_controlnet_aux, also install its requirements.txt.

## Step 3: Download Models

All models go in `/workspace/ComfyUI/models/`. Create subdirectories as needed.

### Checkpoint (~2GB)
| File | URL | Location |
|------|-----|----------|
| majicmixRealistic_v7.safetensors | https://civitai.com/api/download/models/176425 | checkpoints/ |

### VAE (~320MB)
| File | URL | Location |
|------|-----|----------|
| vae-ft-mse-840000-ema-pruned.safetensors | https://huggingface.co/stabilityai/sd-vae-ft-mse-original/resolve/main/vae-ft-mse-840000-ema-pruned.safetensors | vae/ |

### ControlNet (~1.4GB)
| File | URL | Location |
|------|-----|----------|
| control_v11p_sd15_openpose.pth | https://huggingface.co/lllyasviel/ControlNet-v1-1/resolve/main/control_v11p_sd15_openpose.pth | controlnet/ |

### DWPose Models (~335MB)
Location: `custom_nodes/comfyui_controlnet_aux/ckpts/yzd-v/DWPose/`

| File | URL |
|------|-----|
| yolox_l.onnx | https://huggingface.co/yzd-v/DWPose/resolve/main/yolox_l.onnx |
| dw-ll_ucoco_384.onnx | https://huggingface.co/yzd-v/DWPose/resolve/main/dw-ll_ucoco_384.onnx |

### CLIP Vision (~2.4GB)
| File | URL | Location |
|------|-----|----------|
| CLIP-ViT-H-14-laion2B-s32B-b79K.safetensors | https://huggingface.co/h94/IP-Adapter/resolve/main/models/image_encoder/model.safetensors | clip_vision/ |

### IPAdapter FaceID (~1.5GB)
| File | URL | Location |
|------|-----|----------|
| ip-adapter-faceid-plusv2_sd15.bin | https://huggingface.co/h94/IP-Adapter-FaceID/resolve/main/ip-adapter-faceid-plusv2_sd15.bin | ipadapter/ |
| ip-adapter-faceid-plusv2_sd15_lora.safetensors | https://huggingface.co/h94/IP-Adapter-FaceID/resolve/main/ip-adapter-faceid-plusv2_sd15_lora.safetensors | loras/ |

### InsightFace buffalo_l (~900MB)
Location: `models/insightface/models/buffalo_l/`

| File | URL |
|------|-----|
| 1k3d68.onnx | https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/buffalo_l/1k3d68.onnx |
| 2d106det.onnx | https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/buffalo_l/2d106det.onnx |
| det_10g.onnx | https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/buffalo_l/det_10g.onnx |
| genderage.onnx | https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/buffalo_l/genderage.onnx |
| w600k_r50.onnx | https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/buffalo_l/w600k_r50.onnx |

### LoRAs (~600MB)
| File | URL | Location |
|------|-----|----------|
| age_slider_v2.safetensors | https://civitai.com/api/download/models/143150 | loras/ |
| add_skin_detail.safetensors | https://civitai.com/api/download/models/206597 | loras/ |
| realistic_facial_skin_details.safetensors | https://civitai.com/api/download/models/105889 | loras/ |
| hands_sd15_v3.safetensors | https://huggingface.co/vclansience/SD_lora/resolve/main/Hand%20v3%20SD1.5.safetensors | loras/ |

### Upscaler (~64MB)
| File | URL | Location |
|------|-----|----------|
| 4x-UltraSharp.pth | https://huggingface.co/uwg/upscaler/resolve/main/ESRGAN/4x-UltraSharp.pth | upscale_models/ |

### Embeddings (~30KB)
| File | URL | Location |
|------|-----|----------|
| EasyNegative.safetensors | https://huggingface.co/datasets/gsdf/EasyNegative/resolve/main/EasyNegative.safetensors | embeddings/ |
| bad-hands-5.pt | https://huggingface.co/yesyeahvh/bad-hands-5/resolve/main/bad-hands-5.pt | embeddings/ |

## Step 4: Create Start Script

Create `/workspace/start_comfyui.sh`:
```bash
#!/bin/bash
cd /workspace/ComfyUI
source venv/bin/activate
python main.py --listen 0.0.0.0 --port 8188
```

Make it executable.

## Step 5: Verify Installation

1. Check all model files exist
2. Report total disk usage
3. Inform user how to start ComfyUI

## Notes

- Skip any file that already exists (idempotent)
- If a Civitai download fails (401), report it and continue
- Show progress for large downloads
- Total expected size: ~8-10GB
