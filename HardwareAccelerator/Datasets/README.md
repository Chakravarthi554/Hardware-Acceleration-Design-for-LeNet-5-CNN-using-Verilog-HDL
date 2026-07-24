# Datasets Folder

This folder stores the raw MNIST dataset files used to train and test the LeNet-5 model.

## What to add here:
Copy the 4 files from your `archive/` folder into this folder:

| File | Size | Description |
|------|------|-------------|
| `train-images.idx3-ubyte` | ~47 MB | 60,000 training images (28x28 grayscale) |
| `train-labels.idx1-ubyte` | ~60 KB | 60,000 training labels (digits 0-9) |
| `t10k-images.idx3-ubyte` | ~7.8 MB | 10,000 test images |
| `t10k-labels.idx1-ubyte` | ~10 KB | 10,000 test labels |

## Why this folder exists:
Your thesis guide will ask: *"Where is the dataset you used?"*

Instead of pointing to a random `archive/` folder on your Desktop, you keep it neatly 
inside your project. This shows **professional project organization**.

## When is it used?
- During **Phase 2** (Training): `train_lenet5.py` reads images from here.
- During **Phase 3** (Quantization): `quantize_lenet5.py` reads test images for validation.
