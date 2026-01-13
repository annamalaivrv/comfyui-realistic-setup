#!/bin/bash
#
# Minimal Bootstrap for Claude Code Setup
#
# This script installs only the essentials:
# - GitHub CLI (gh)
# - Node.js 20
# - Claude Code CLI
#
# Then clones the repo and launches Claude Code to do the rest.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/annamalaivrv/comfyui-realistic-setup/main/bootstrap.sh | bash
#

set -e

echo "=============================================="
echo "ComfyUI Setup Bootstrap"
echo "=============================================="
echo ""

cd /workspace

# Install GitHub CLI if not present
if ! command -v gh &> /dev/null; then
    echo ">>> Installing GitHub CLI..."
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg 2>/dev/null
    chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list > /dev/null
    apt-get update -qq
    apt-get install -y gh -qq
    echo "[OK] GitHub CLI installed"
else
    echo "[SKIP] GitHub CLI already installed"
fi

# Install Node.js if not present
if ! command -v node &> /dev/null; then
    echo ">>> Installing Node.js 20..."
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash - > /dev/null 2>&1
    apt-get install -y nodejs -qq
    echo "[OK] Node.js installed"
else
    echo "[SKIP] Node.js already installed"
fi

# Install Claude Code if not present
if ! command -v claude &> /dev/null; then
    echo ">>> Installing Claude Code..."
    npm install -g @anthropic-ai/claude-code -q 2>/dev/null
    echo "[OK] Claude Code installed"
else
    echo "[SKIP] Claude Code already installed"
fi

# Clone repo if not present
REPO_DIR="/workspace/comfyui-realistic-setup"
if [ ! -d "$REPO_DIR" ]; then
    echo ">>> Cloning setup repo..."
    gh repo clone annamalaivrv/comfyui-realistic-setup "$REPO_DIR"
    echo "[OK] Repo cloned"
else
    echo "[SKIP] Repo already exists"
fi

echo ""
echo "=============================================="
echo "Bootstrap Complete!"
echo "=============================================="
echo ""
echo "Now run Claude Code to complete the setup:"
echo ""
echo "  cd $REPO_DIR"
echo "  claude"
echo ""
echo "Then tell Claude:"
echo "  'Read SETUP.md and set up the environment'"
echo ""
echo "=============================================="
