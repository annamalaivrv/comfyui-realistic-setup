#!/bin/bash
#
# ComfyUI Realistic Portrait Setup Script
# For RunPod template: runpod/pytorch:2.4.0-py3.11-cuda12.4.1-devel-ubuntu22.04
#
# Optimized for ~10GB storage (fits in 20GB pod)
#
# Usage:
#   cd /workspace
#   wget -O setup.sh https://raw.githubusercontent.com/annamalaivrv/comfyui-realistic-setup/main/setup.sh
#   bash setup.sh
#
# This script is idempotent - safe to re-run
#

set -e  # Exit on error

WORKSPACE="/workspace"
COMFY_DIR="$WORKSPACE/ComfyUI"

echo "=============================================="
echo "ComfyUI Realistic Portrait Setup"
echo "Template: RunPod PyTorch 2.4.0"
echo "Target: ~10GB installation"
echo "=============================================="

cd "$WORKSPACE"

#----------------------------------------------
# INSTALL CLAUDE CODE
#----------------------------------------------
echo ""
echo ">>> Installing Claude Code..."

if ! command -v claude &> /dev/null; then
    # Install Node.js if not present
    if ! command -v node &> /dev/null; then
        curl -fsSL https://deb.nodesource.com/setup_20.x | bash - > /dev/null 2>&1
        apt-get install -y nodejs -qq > /dev/null 2>&1
        echo "[OK] Node.js installed"
    fi

    npm install -g @anthropic-ai/claude-code -q 2>/dev/null
    echo "[OK] Claude Code installed"
else
    echo "[SKIP] Claude Code already installed"
fi

#----------------------------------------------
# INSTALL COMFYUI
#----------------------------------------------
echo ""
echo ">>> Setting up ComfyUI..."

if [ ! -d "$COMFY_DIR" ]; then
    git clone https://github.com/comfyanonymous/ComfyUI.git
    echo "[OK] ComfyUI cloned"
else
    echo "[SKIP] ComfyUI already exists"
fi

cd "$COMFY_DIR"

# Create virtual environment
if [ ! -d "venv" ]; then
    python -m venv venv
    echo "[OK] Virtual environment created"
else
    echo "[SKIP] Virtual environment already exists"
fi

# Activate venv
source venv/bin/activate

# Install ComfyUI requirements
echo "Installing ComfyUI dependencies..."
pip install --upgrade pip -q
pip install -r requirements.txt -q
pip install insightface onnxruntime-gpu -q
echo "[OK] Dependencies installed"

# Create model directories
mkdir -p models/{checkpoints,vae,controlnet,loras,upscale_models,embeddings,clip_vision,ipadapter,insightface/models/buffalo_l}
echo "[OK] Directories created"

#----------------------------------------------
# CUSTOM NODES
#----------------------------------------------
echo ""
echo ">>> Installing Custom Nodes..."

cd "$COMFY_DIR/custom_nodes"

# ComfyUI Manager
if [ ! -d "ComfyUI-Manager" ]; then
    git clone https://github.com/ltdrdata/ComfyUI-Manager.git
    echo "[OK] ComfyUI-Manager installed"
else
    echo "[SKIP] ComfyUI-Manager already exists"
fi

# IPAdapter Plus
if [ ! -d "ComfyUI_IPAdapter_plus" ]; then
    git clone https://github.com/cubiq/ComfyUI_IPAdapter_plus.git
    echo "[OK] IPAdapter Plus installed"
else
    echo "[SKIP] IPAdapter Plus already exists"
fi

# ControlNet Auxiliary Preprocessors
if [ ! -d "comfyui_controlnet_aux" ]; then
    git clone https://github.com/Fannovel16/comfyui_controlnet_aux.git
    cd comfyui_controlnet_aux
    pip install -r requirements.txt -q 2>/dev/null || true
    cd ..
    echo "[OK] ControlNet Aux installed"
else
    echo "[SKIP] ControlNet Aux already exists"
fi

cd "$COMFY_DIR"

#----------------------------------------------
# CHECKPOINT (~2GB)
#----------------------------------------------
echo ""
echo ">>> Downloading Checkpoint..."

if [ ! -f "models/checkpoints/majicmixRealistic_v7.safetensors" ]; then
    wget -q --show-progress -O "models/checkpoints/majicmixRealistic_v7.safetensors" \
        "https://civitai.com/api/download/models/176425"
    echo "[OK] MajicMIX Realistic v7 downloaded"
else
    echo "[SKIP] MajicMIX Realistic already exists"
fi

#----------------------------------------------
# VAE (~320MB)
#----------------------------------------------
echo ""
echo ">>> Downloading VAE..."

if [ ! -f "models/vae/vae-ft-mse-840000-ema-pruned.safetensors" ]; then
    wget -q --show-progress -O "models/vae/vae-ft-mse-840000-ema-pruned.safetensors" \
        "https://huggingface.co/stabilityai/sd-vae-ft-mse-original/resolve/main/vae-ft-mse-840000-ema-pruned.safetensors"
    echo "[OK] VAE downloaded"
else
    echo "[SKIP] VAE already exists"
fi

#----------------------------------------------
# CONTROLNET - OpenPose Only (~1.4GB)
#----------------------------------------------
echo ""
echo ">>> Downloading ControlNet OpenPose..."

if [ ! -f "models/controlnet/control_v11p_sd15_openpose.pth" ]; then
    wget -q --show-progress -O "models/controlnet/control_v11p_sd15_openpose.pth" \
        "https://huggingface.co/lllyasviel/ControlNet-v1-1/resolve/main/control_v11p_sd15_openpose.pth"
    echo "[OK] OpenPose ControlNet downloaded"
else
    echo "[SKIP] OpenPose ControlNet already exists"
fi

#----------------------------------------------
# DWPOSE MODELS (~335MB)
#----------------------------------------------
echo ""
echo ">>> Downloading DWPose models..."

DWPOSE_DIR="custom_nodes/comfyui_controlnet_aux/ckpts/yzd-v/DWPose"
mkdir -p "$DWPOSE_DIR"

if [ ! -f "$DWPOSE_DIR/yolox_l.onnx" ]; then
    wget -q --show-progress -O "$DWPOSE_DIR/yolox_l.onnx" \
        "https://huggingface.co/yzd-v/DWPose/resolve/main/yolox_l.onnx"
    echo "[OK] YOLOX downloaded"
else
    echo "[SKIP] YOLOX already exists"
fi

if [ ! -f "$DWPOSE_DIR/dw-ll_ucoco_384.onnx" ]; then
    wget -q --show-progress -O "$DWPOSE_DIR/dw-ll_ucoco_384.onnx" \
        "https://huggingface.co/yzd-v/DWPose/resolve/main/dw-ll_ucoco_384.onnx"
    echo "[OK] DWPose estimator downloaded"
else
    echo "[SKIP] DWPose estimator already exists"
fi

#----------------------------------------------
# IPADAPTER MODELS (~2.5GB total)
#----------------------------------------------
echo ""
echo ">>> Downloading IPAdapter FaceID models..."

# CLIP Vision
if [ ! -f "models/clip_vision/CLIP-ViT-H-14-laion2B-s32B-b79K.safetensors" ]; then
    wget -q --show-progress -O "models/clip_vision/CLIP-ViT-H-14-laion2B-s32B-b79K.safetensors" \
        "https://huggingface.co/h94/IP-Adapter/resolve/main/models/image_encoder/model.safetensors"
    echo "[OK] CLIP Vision downloaded"
else
    echo "[SKIP] CLIP Vision already exists"
fi

# IPAdapter FaceID Plus V2
if [ ! -f "models/ipadapter/ip-adapter-faceid-plusv2_sd15.bin" ]; then
    wget -q --show-progress -O "models/ipadapter/ip-adapter-faceid-plusv2_sd15.bin" \
        "https://huggingface.co/h94/IP-Adapter-FaceID/resolve/main/ip-adapter-faceid-plusv2_sd15.bin"
    echo "[OK] IPAdapter FaceID Plus V2 downloaded"
else
    echo "[SKIP] IPAdapter FaceID Plus V2 already exists"
fi

# IPAdapter FaceID LoRA
if [ ! -f "models/loras/ip-adapter-faceid-plusv2_sd15_lora.safetensors" ]; then
    wget -q --show-progress -O "models/loras/ip-adapter-faceid-plusv2_sd15_lora.safetensors" \
        "https://huggingface.co/h94/IP-Adapter-FaceID/resolve/main/ip-adapter-faceid-plusv2_sd15_lora.safetensors"
    echo "[OK] IPAdapter FaceID LoRA downloaded"
else
    echo "[SKIP] IPAdapter FaceID LoRA already exists"
fi

# InsightFace buffalo_l model
INSIGHTFACE_DIR="models/insightface/models/buffalo_l"
if [ ! -f "$INSIGHTFACE_DIR/1k3d68.onnx" ]; then
    echo "Downloading InsightFace buffalo_l models..."
    wget -q --show-progress -O "$INSIGHTFACE_DIR/1k3d68.onnx" \
        "https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/buffalo_l/1k3d68.onnx"
    wget -q --show-progress -O "$INSIGHTFACE_DIR/2d106det.onnx" \
        "https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/buffalo_l/2d106det.onnx"
    wget -q --show-progress -O "$INSIGHTFACE_DIR/det_10g.onnx" \
        "https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/buffalo_l/det_10g.onnx"
    wget -q --show-progress -O "$INSIGHTFACE_DIR/genderage.onnx" \
        "https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/buffalo_l/genderage.onnx"
    wget -q --show-progress -O "$INSIGHTFACE_DIR/w600k_r50.onnx" \
        "https://huggingface.co/datasets/Gourieff/ReActor/resolve/main/models/buffalo_l/w600k_r50.onnx"
    echo "[OK] InsightFace models downloaded"
else
    echo "[SKIP] InsightFace models already exist"
fi

#----------------------------------------------
# LORAS (~600MB)
#----------------------------------------------
echo ""
echo ">>> Downloading LoRAs..."

# Age Slider v2 (~3MB)
if [ ! -f "models/loras/age_slider_v2.safetensors" ]; then
    wget -q --show-progress -O "models/loras/age_slider_v2.safetensors" \
        "https://civitai.com/api/download/models/143150"
    echo "[OK] Age Slider v2 downloaded"
else
    echo "[SKIP] Age Slider v2 already exists"
fi

# Add Skin Detail (~289MB)
if [ ! -f "models/loras/add_skin_detail.safetensors" ]; then
    wget -q --show-progress -O "models/loras/add_skin_detail.safetensors" \
        "https://civitai.com/api/download/models/206597"
    echo "[OK] Add Skin Detail downloaded"
else
    echo "[SKIP] Add Skin Detail already exists"
fi

# Realistic Facial Skin Details (~9MB)
if [ ! -f "models/loras/realistic_facial_skin_details.safetensors" ]; then
    wget -q --show-progress -O "models/loras/realistic_facial_skin_details.safetensors" \
        "https://civitai.com/api/download/models/105889"
    echo "[OK] Realistic Facial Skin Details downloaded"
else
    echo "[SKIP] Realistic Facial Skin Details already exists"
fi

# Hands SD15 v3 (~289MB)
if [ ! -f "models/loras/hands_sd15_v3.safetensors" ]; then
    wget -q --show-progress -O "models/loras/hands_sd15_v3.safetensors" \
        "https://huggingface.co/vclansience/SD_lora/resolve/main/Hand%20v3%20SD1.5.safetensors"
    echo "[OK] Hands LoRA downloaded"
else
    echo "[SKIP] Hands LoRA already exists"
fi

#----------------------------------------------
# UPSCALER (~64MB)
#----------------------------------------------
echo ""
echo ">>> Downloading Upscaler..."

if [ ! -f "models/upscale_models/4x-UltraSharp.pth" ]; then
    wget -q --show-progress -O "models/upscale_models/4x-UltraSharp.pth" \
        "https://huggingface.co/uwg/upscaler/resolve/main/ESRGAN/4x-UltraSharp.pth"
    echo "[OK] 4x-UltraSharp downloaded"
else
    echo "[SKIP] 4x-UltraSharp already exists"
fi

#----------------------------------------------
# EMBEDDINGS (~30KB)
#----------------------------------------------
echo ""
echo ">>> Downloading Embeddings..."

if [ ! -f "models/embeddings/EasyNegative.safetensors" ]; then
    wget -q --show-progress -O "models/embeddings/EasyNegative.safetensors" \
        "https://huggingface.co/datasets/gsdf/EasyNegative/resolve/main/EasyNegative.safetensors"
    echo "[OK] EasyNegative downloaded"
else
    echo "[SKIP] EasyNegative already exists"
fi

if [ ! -f "models/embeddings/bad-hands-5.pt" ]; then
    wget -q --show-progress -O "models/embeddings/bad-hands-5.pt" \
        "https://huggingface.co/yesyeahvh/bad-hands-5/resolve/main/bad-hands-5.pt"
    echo "[OK] bad-hands-5 downloaded"
else
    echo "[SKIP] bad-hands-5 already exists"
fi

#----------------------------------------------
# CREATE START SCRIPT
#----------------------------------------------
echo ""
echo ">>> Creating start script..."

cat > "$WORKSPACE/start_comfyui.sh" << 'EOF'
#!/bin/bash
cd /workspace/ComfyUI
source venv/bin/activate
python main.py --listen 0.0.0.0 --port 8188
EOF
chmod +x "$WORKSPACE/start_comfyui.sh"
echo "[OK] Start script created: /workspace/start_comfyui.sh"

#----------------------------------------------
# SUMMARY
#----------------------------------------------
echo ""
echo "=============================================="
echo "Setup Complete!"
echo "=============================================="
echo ""
echo "Storage usage:"
du -sh models/checkpoints models/vae models/controlnet models/loras \
       models/clip_vision models/ipadapter models/insightface \
       models/upscale_models models/embeddings 2>/dev/null | sort -rh
echo ""
echo "Total models:"
du -sh models/
echo ""
echo "Total ComfyUI:"
du -sh "$COMFY_DIR"
echo ""
echo "=============================================="
echo "NEXT STEPS:"
echo "=============================================="
echo ""
echo "1. Start ComfyUI:"
echo "   bash /workspace/start_comfyui.sh"
echo ""
echo "2. Access ComfyUI:"
echo "   Open browser to: http://<POD_IP>:8188"
echo ""
echo "3. Use Claude Code:"
echo "   claude"
echo ""
echo "=============================================="
