#!/usr/bin/env bash
# Setup ComfyUI + TRELLIS.2 su pod Linux con GPU Blackwell (sm_120).
# Le wheel precompilate del repository sono compilate SOLO per sm_120
# (i file contengono "sm_120"): su 4090/A6000/H100 danno "no kernel image".
# Verificato: RTX 5090. Vedi docs/RUNBOOK.md sezione 4.
set -uo pipefail
LOG=/var/log/trellis_setup.log
exec >> "$LOG" 2>&1
echo "=== START $(date) ==="

export DEBIAN_FRONTEND=noninteractive
export PIP_DISABLE_PIP_VERSION_CHECK=1
apt-get update -qq
apt-get install -y -qq python3-venv python3-pip git ffmpeg libgl1 libglib2.0-0 >/dev/null 2>&1

PYV=$(python3 -c 'import sys;print("%d.%d"%sys.version_info[:2])')
echo "python: $PYV (le wheel richiedono 3.12)"

mkdir -p /work && cd /work
if [ ! -d ComfyUI ]; then
  git clone --depth 1 https://github.com/comfyanonymous/ComfyUI.git || exit 1
fi
cd /work/ComfyUI
[ -d venv ] || python3 -m venv venv
./venv/bin/pip install -q -U pip wheel setuptools

echo "--- torch 2.9.1 cu128 (da PyPI: download.pytorch.org e' strozzato su molti host) ---"
if python3 -c "import torch" 2>/dev/null; then
  echo "torch gia' presente: $(python3 -c 'import torch;print(torch.__version__)')"
  [ -d venv ] || python3 -m venv --system-site-packages venv
else
  [ -d venv ] || python3 -m venv venv
  ./venv/bin/pip install -q torch==2.9.1 torchvision torchaudio || echo "TORCH_FAIL"
fi

echo "--- comfyui requirements ---"
./venv/bin/pip install -q -r requirements.txt || echo "REQ_FAIL"

mkdir -p custom_nodes
cd custom_nodes
[ -d ComfyUI-Trellis2 ] || git clone --depth 1 https://github.com/visualbruno/ComfyUI-Trellis2.git
cd ComfyUI-Trellis2

echo "--- wheel: una per una con --no-deps (il batch va in ResolutionImpossible) ---"
for w in wheels/Linux/Torch291/*.whl; do
  if /work/ComfyUI/venv/bin/pip install -q --no-deps "$w" >/tmp/w.log 2>&1; then
    echo "OK $(basename "$w")"
  else
    echo "FAIL $(basename "$w")"; tail -3 /tmp/w.log
  fi
done
[ -f requirements.txt ] && /work/ComfyUI/venv/bin/pip install -q -r requirements.txt || true
/work/ComfyUI/venv/bin/pip install -q trimesh plyfile zstandard easydict || echo "EXTRAS_FAIL"

cd /work/ComfyUI
echo "--- huggingface hub ---"
./venv/bin/pip install -q huggingface_hub

echo "--- pesi TRELLIS.2-4B (pubblici, 16 GB) ---"
mkdir -p models/microsoft models/facebook
./venv/bin/hf download microsoft/TRELLIS.2-4B --local-dir models/microsoft/TRELLIS.2-4B 2>&1 | tail -2 || echo "HF_TRELLIS_FAIL"

echo "--- DINOv3: repo ufficiale facebook (gated, token approvato) ---"
if [ -f /root/.hf_token ]; then
  export HF_TOKEN=$(cat /root/.hf_token)
  ./venv/bin/hf download facebook/dinov3-vitl16-pretrain-lvd1689m --local-dir models/facebook/dinov3-vitl16-pretrain-lvd1689m 2>&1 | tail -2 || echo "DINOV3_UFFICIALE_FAIL"
  echo "sha256 pesi ufficiali:"
  sha256sum models/facebook/dinov3-vitl16-pretrain-lvd1689m/model.safetensors 2>/dev/null
else
  echo "token assente: uso il mirror pubblico camenduru"
  ./venv/bin/hf download camenduru/dinov3-vitl16-pretrain-lvd1689m --local-dir models/facebook/dinov3-vitl16-pretrain-lvd1689m 2>&1 | tail -2 || echo "DINOV3_MIRROR_FAIL"
fi

echo "--- patch DINOv3 per transformers 5.x (rope_embeddings non esiste piu') ---"
python3 - <<'PY'
p = "custom_nodes/ComfyUI-Trellis2/trellis2/modules/image_feature_extractor.py"
s = open(p).read()
if "patch HistoriaKids" not in s:
    start = s.index("    def extract_features(self, image: torch.Tensor)")
    end = s.index("    @torch.no_grad()", start)
    new = '''    def extract_features(self, image: torch.Tensor) -> torch.Tensor:
        # patch HistoriaKids: transformers 5.x non espone rope_embeddings,
        # usiamo il forward del modello che gestisce il RoPE internamente.
        image = image.to(self.model.embeddings.patch_embeddings.weight.dtype)
        out = self.model(pixel_values=image)
        hidden_states = out.last_hidden_state if hasattr(out, "last_hidden_state") else out[0]
        return F.layer_norm(hidden_states, hidden_states.shape[-1:])

'''
    open(p, "w").write(s[:start] + new + s[end:])
    print("patch applicata")
else:
    print("patch gia' presente")
PY

echo "--- verifica torch/cuda + moduli ---"
./venv/bin/python -c "import torch;print('torch',torch.__version__,'cuda',torch.cuda.is_available(),torch.cuda.get_device_name(0) if torch.cuda.is_available() else '')" || echo "CHECK_FAIL"
./venv/bin/python -c "import o_voxel, cumesh, nvdiffrast, flex_gemm, trimesh; print('moduli OK')" || echo "MODULI_FAIL"

du -sh /work/ComfyUI 2>/dev/null
df -h / | tail -1
echo "=== FINE $(date) ==="
