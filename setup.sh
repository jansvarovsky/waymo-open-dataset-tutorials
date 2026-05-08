#!/bin/bash
# Sets up the Python environment to run the Waymo Open Dataset tutorials.
# Target: CPU-only Ubuntu instance (tested on RunPod with Python 3.11).
# Run from the repo root: bash setup.sh
set -e

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
VENV_DIR="$REPO_DIR/waymo-venv"

echo "=== [1/7] Creating Python 3.11 virtual environment at $VENV_DIR ==="
# --clear wipes any existing site-packages so re-runs start clean
python3.11 -m venv --clear "$VENV_DIR"
source "$VENV_DIR/bin/activate"

echo "=== [2/7] Upgrading pip ==="
pip install --upgrade pip

echo "=== [3/7] Installing TensorFlow CPU 2.13 ==="
pip install tensorflow-cpu==2.13.0

echo "=== [4/7] Installing waymo-open-dataset (--no-deps to skip yanked jaxlib==0.4.13) ==="
# The package metadata pins jaxlib==0.4.13 which no longer exists on PyPI.
# None of the package's Python code actually imports jax, so skipping it is safe.
pip install --no-deps waymo-open-dataset-tf-2-12-0==1.6.7

echo "=== [5/6] Installing remaining dependencies (pinned, skipping jax/jaxlib) ==="
pip install \
  absl-py==1.4.0 \
  dacite==1.8.1 \
  "dask[dataframe]==2023.3.1" \
  einsum==0.3.0 \
  google-auth==2.16.2 \
  immutabledict==2.2.0 \
  matplotlib==3.6.1 \
  numpy==1.23.5 \
  pandas==1.5.3 \
  pillow==9.2.0 \
  plotly==5.13.1 \
  pyarrow==16.0.0 \
  scikit-image==0.20.0 \
  scikit-learn==1.2.2 \
  setuptools==67.6.0 \
  tensorflow-probability==0.21.0 \
  visu3d==1.5.1

echo "=== [6/6] Installing Jupyter and extras ==="
# Pin opencv to 4.8.x — later versions require numpy>=2, which breaks the waymo package.
# Pin matplotlib-inline to 0.1.7 — 0.2.x calls a private matplotlib API removed in 3.6.
pip install \
  "opencv-python-headless==4.8.1.78" \
  "matplotlib-inline==0.1.7" \
  jupyter \
  ipykernel
# Force-pin numpy after all installs — some transitive dep may re-upgrade it.
pip install "numpy==1.23.5" --force-reinstall --no-deps
python -m ipykernel install --user --name waymo-venv --display-name "Python (waymo-venv)"

echo ""
echo "=== Setup complete ==="
echo ""
echo "--- GCS authentication (required once per pod) ---"
echo "Install gcloud if needed, then run:"
echo "  gcloud auth application-default login"
echo ""
echo "Activate env : source $VENV_DIR/bin/activate"
echo "Start Jupyter : jupyter notebook --ip=0.0.0.0 --port=8888 --no-browser $REPO_DIR/waymo-open-dataset/"
