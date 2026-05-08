# waymo-tutorial-fix

Working fixes to run Waymo Open Dataset tutorials outside of Google Colab.

The [Waymo Open Dataset](https://github.com/waymo-research/waymo-open-dataset)
tutorials were originally designed to run on Google Colab, but their
dependencies have aged out of compatibility with current Colab and PyPI.
This repo will contain lightly patched versions of those tutorials along with a
`setup.sh` that installs the exact pinned dependency stack needed to run them
on a plain Ubuntu instance (tested on RunPod CPU pods).

This first commit is the unmodified Waymo version of the files.

## Tutorials

- `waymo-tutorial/tutorial_vision_based_e2e_driving.ipynb` — vision-based
  end-to-end driving tutorial ([upstream](https://github.com/waymo-research/waymo-open-dataset/blob/master/tutorial/tutorial_vision_based_e2e_driving.ipynb))
