import os
import struct
import numpy as np
import matplotlib.pyplot as plt
import tensorflow as tf
from tensorflow.keras import layers, models
from sklearn.metrics import confusion_matrix, classification_report
import seaborn as sns

# ---------------------------------------------------------
# BLOCK 1: Paths & Setup
# ---------------------------------------------------------
DATASET_PATH = r"C:\Users\matur\Desktop\Chakri_Mini_Project\archive"
RESULTS_DIR = r"C:\Users\matur\Desktop\Chakri_Mini_Project\HardwareAccelerator\Results"

# ---------------------------------------------------------
# BLOCK 2: Loading the IDX Dataset
# ---------------------------------------------------------
def load_mnist_images(filename):
    with open(filename, 'rb') as f:
        # The IDX format uses a magic number and dimensions in the header (16 bytes)
        magic, num, rows, cols = struct.unpack(">IIII", f.read(16))
        # Read the rest of the file into a NumPy array
        images = np.fromfile(f, dtype=np.uint8).reshape(num, rows, cols, 1)
    return images

def load_mnist_labels(filename):
    with open(filename, 'rb') as f:
        # Labels header only has magic number and item count (8 bytes)
        magic, num = struct.unpack(">II", f.read(8))
        labels = np.fromfile(f, dtype=np.uint8)
    return labels

print("Loading Dataset...")
train_images = load_mnist_images(os.path.join(DATASET_PATH, 'train-images.idx3-ubyte'))
train_labels = load_mnist_labels(os.path.join(DATASET_PATH, 'train-labels.idx1-ubyte'))
test_images = load_mnist_images(os.path.join(DATASET_PATH, 't10k-images.idx3-ubyte'))
test_labels = load_mnist_labels(os.path.join(DATASET_PATH, 't10k-labels.idx1-ubyte'))

# ---------------------------------------------------------
# BLOCK 3: Padding & Normalization
# ---------------------------------------------------------
# LeNet-5 expects 32x32 images, but MNIST is 28x28. 
# We add a 2-pixel border of zeros on all sides (Padding).
train_images = np.pad(train_images, ((0,0),(2,2),(2,2),(0,0)), 'constant')
test_images = np.pad(test_images, ((0,0),(2,2),(2,2),(0,0)), 'constant')

# Normalization: Convert 0-255 pixel values to 0.0-1.0
train_images = train_images.astype('float32') / 255.0
test_images = test_images.astype('float32') / 255.0

# Visualize a sample before training
plt.figure(figsize=(4,4))
plt.imshow(train_images[0].reshape(32, 32), cmap='gray')
plt.title(f"Sample Image - Label: {train_labels[0]}")
plt.savefig(os.path.join(RESULTS_DIR, "sample_image.png"))
plt.close()

# ---------------------------------------------------------
# BLOCK 4: Building LeNet-5
# ---------------------------------------------------------
print("Building LeNet-5 Model...")
model = models.Sequential()

# Layer 1: Convolution (6 filters, 5x5) -> Output: 28x28x6
model.add(layers.Conv2D(6, kernel_size=(5, 5), strides=(1, 1), activation='tanh', input_shape=(32,32,1), padding='valid'))

# Layer 2: Average Pooling (2x2) -> Output: 14x14x6
model.add(layers.AveragePooling2D(pool_size=(2, 2), strides=(2, 2)))

# Layer 3: Convolution (16 filters, 5x5) -> Output: 10x10x16
model.add(layers.Conv2D(16, kernel_size=(5, 5), strides=(1, 1), activation='tanh', padding='valid'))

# Layer 4: Average Pooling (2x2) -> Output: 5x5x16
model.add(layers.AveragePooling2D(pool_size=(2, 2), strides=(2, 2)))

# Layer 5: Flatten (Converts 5x5x16 to 400 nodes)
model.add(layers.Flatten())

# Layer 6: Fully Connected 1 (120 nodes)
model.add(layers.Dense(120, activation='tanh'))

# Layer 7: Fully Connected 2 (84 nodes)
model.add(layers.Dense(84, activation='tanh'))

# Layer 8: Output (10 nodes for digits 0-9)
model.add(layers.Dense(10, activation='softmax'))

model.compile(optimizer='adam', loss='sparse_categorical_crossentropy', metrics=['accuracy'])
model.summary()

# ---------------------------------------------------------
# BLOCK 5: Training the Model
# ---------------------------------------------------------
print("Starting Training...")
# We use 5 epochs to prevent overfitting while getting excellent accuracy.
history = model.fit(train_images, train_labels, epochs=5, validation_data=(test_images, test_labels))

# ---------------------------------------------------------
# BLOCK 6: Plotting Accuracy & Loss
# ---------------------------------------------------------
plt.figure(figsize=(10, 4))
# Accuracy Plot
plt.subplot(1, 2, 1)
plt.plot(history.history['accuracy'], label='Train Accuracy')
plt.plot(history.history['val_accuracy'], label='Validation Accuracy')
plt.title('Model Accuracy')
plt.legend()
# Loss Plot
plt.subplot(1, 2, 2)
plt.plot(history.history['loss'], label='Train Loss')
plt.plot(history.history['val_loss'], label='Validation Loss')
plt.title('Model Loss')
plt.legend()
plt.savefig(os.path.join(RESULTS_DIR, "training_metrics.png"))
plt.close()

# ---------------------------------------------------------
# BLOCK 7: Confusion Matrix & Classification Report
# ---------------------------------------------------------
print("Generating Reports...")
predictions = model.predict(test_images)
predicted_classes = np.argmax(predictions, axis=1)

# Confusion Matrix
cm = confusion_matrix(test_labels, predicted_classes)
plt.figure(figsize=(8, 6))
sns.heatmap(cm, annot=True, fmt='d', cmap='Blues')
plt.title("Confusion Matrix")
plt.ylabel('True Label')
plt.xlabel('Predicted Label')
plt.savefig(os.path.join(RESULTS_DIR, "confusion_matrix.png"))
plt.close()

# Classification Report
report = classification_report(test_labels, predicted_classes)
with open(os.path.join(RESULTS_DIR, "classification_report.txt"), "w") as f:
    f.write("LeNet-5 Classification Report\n")
    f.write("=============================\n")
    f.write(report)

# ---------------------------------------------------------
# BLOCK 8: Saving the Model & Weights
# ---------------------------------------------------------
# Save the full Keras model
model.save(os.path.join(RESULTS_DIR, "lenet5_model.h5"))
# Save just the weights for Phase 3 (Quantization)
model.save_weights(os.path.join(RESULTS_DIR, "lenet5_weights.weights.h5"))

print(f"Training Complete! All results exported to {RESULTS_DIR}")
