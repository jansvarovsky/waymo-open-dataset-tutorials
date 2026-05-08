# waymo-tutorial-fix

Working fixes to run Waymo Open Dataset tutorials outside of Google Colab.

The [Waymo Open Dataset](https://github.com/waymo-research/waymo-open-dataset)
tutorials were originally designed to run on Google Colab, but their
dependencies have aged out of compatibility with current Colab and PyPI.
This repo contains lightly patched versions of those tutorials along with a
`setup.sh` that installs the exact pinned dependency stack needed to run them
on a plain Ubuntu instance (tested on RunPod CPU pods).

This first commit is the unmodified Waymo version of the files.

## Tutorials

- `waymo-open-dataset/tutorial_vision_based_e2e_driving.ipynb` — vision-based
  end-to-end driving tutorial ([upstream](https://github.com/waymo-research/waymo-open-dataset/blob/master/tutorial/tutorial_vision_based_e2e_driving.ipynb))

## Quick start

```bash
git clone <this-repo>
bash setup.sh
source waymo-venv/bin/activate
jupyter notebook --ip=0.0.0.0 --port=8888 --no-browser waymo-open-dataset/
```

Select the **Python (waymo-venv)** kernel when opening the notebook.

### GCS authentication

The dataset lives in a private GCS bucket accessible to registered Waymo
accounts. You need to authenticate once per pod/machine:

```bash
gcloud auth application-default login
```

Follow the prompts. Credentials are saved to
`~/.config/gcloud/application_default_credentials.json` and picked up
automatically by the notebook.

## What was fixed

### `jaxlib==0.4.13` no longer on PyPI

`waymo-open-dataset-tf-2-12-0==1.6.7` pins `jaxlib==0.4.13` as a hard
dependency, but that version was yanked from PyPI. The package's Python code
doesn't actually import jax, so we install with `--no-deps` and skip it.

### `opencv-python-headless` requires `numpy>=2`

The waymo package requires `numpy==1.23.5` (also required by TF 2.13), but
current opencv pulls in numpy 2.x. Fix: pin
`opencv-python-headless==4.8.1.78`, the last version that only requires
`numpy>=1.21.2`.

### `matplotlib-inline==0.2.x` incompatible with `matplotlib==3.6.1`

Version 0.2.x calls `matplotlib.rcParams._get("backend")`, a private method
removed in matplotlib 3.6. Fix: pin `matplotlib-inline==0.1.7`.

### `rater_feedback_utils` missing from the published wheel

The tutorial imports `waymo_open_dataset.metrics.python.rater_feedback_utils`,
which is absent from the PyPI wheel. We have copied it into `waymo-open-dataset` instead.

### GCS credentials must be set before TensorFlow is imported

TF's GCS plugin caches its auth state at import time. Setting
`GOOGLE_APPLICATION_CREDENTIALS` via `os.environ` after TF is already running
has no effect. Fix: the notebook sets the env var in its very first cell,
before any imports.
