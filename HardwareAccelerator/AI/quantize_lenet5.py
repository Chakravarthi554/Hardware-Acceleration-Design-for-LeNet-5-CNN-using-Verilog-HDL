import os
import struct
import time
import numpy as np
import matplotlib.pyplot as plt
import tensorflow as tf
from tensorflow.keras.models import load_model

# ---------------------------------------------------------
# BLOCK 1: Setup & Load Data
# ---------------------------------------------------------
PROJECT_ROOT = r"C:\Users\matur\Desktop\Chakri_Mini_Project\HardwareAccelerator"
DATASET_PATH = r"C:\Users\matur\Desktop\Chakri_Mini_Project\archive"
RESULTS_DIR = os.path.join(PROJECT_ROOT, "Results")
WEIGHTS_DIR = os.path.join(PROJECT_ROOT, "Weights")

os.makedirs(WEIGHTS_DIR, exist_ok=True)

def load_mnist_images(filename):
    with open(filename, 'rb') as f:
        magic, num, rows, cols = struct.unpack(">IIII", f.read(16))
        images = np.fromfile(f, dtype=np.uint8).reshape(num, rows, cols, 1)
    return images

def load_mnist_labels(filename):
    with open(filename, 'rb') as f:
        magic, num = struct.unpack(">II", f.read(8))
        labels = np.fromfile(f, dtype=np.uint8)
    return labels

print("Loading Test Dataset for Validation...")
test_images = load_mnist_images(os.path.join(DATASET_PATH, 't10k-images.idx3-ubyte'))
test_labels = load_mnist_labels(os.path.join(DATASET_PATH, 't10k-labels.idx1-ubyte'))
test_images = np.pad(test_images, ((0,0),(2,2),(2,2),(0,0)), 'constant')
test_images = test_images.astype('float32') / 255.0

# ---------------------------------------------------------
# BLOCK 2: Load FP32 Model & Measure Performance
# ---------------------------------------------------------
print("Loading FP32 Model...")
fp32_model = load_model(os.path.join(RESULTS_DIR, "lenet5_model.h5"))
fp32_size = os.path.getsize(os.path.join(RESULTS_DIR, "lenet5_model.h5")) / 1024 # KB

print("Evaluating FP32 Model...")
start_time = time.time()
fp32_loss, fp32_acc = fp32_model.evaluate(test_images, test_labels, verbose=0)
fp32_time = time.time() - start_time

# ---------------------------------------------------------
# BLOCK 3: TFLite Post-Training Quantization (PTQ)
# ---------------------------------------------------------
print("Performing INT8 Post-Training Quantization...")
def representative_data_gen():
    for i in range(100):
        yield [test_images[i:i+1]]

converter = tf.lite.TFLiteConverter.from_keras_model(fp32_model)
converter.optimizations = [tf.lite.Optimize.DEFAULT]
converter.representative_dataset = representative_data_gen
# Ensure all operations are restricted to INT8
converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS_INT8]
converter.inference_input_type = tf.int8
converter.inference_output_type = tf.int8

tflite_model_quant = converter.convert()
tflite_path = os.path.join(RESULTS_DIR, "lenet5_quantized.tflite")
with open(tflite_path, "wb") as f:
    f.write(tflite_model_quant)

int8_size = os.path.getsize(tflite_path) / 1024 # KB

# ---------------------------------------------------------
# BLOCK 4: Evaluate INT8 Model
# ---------------------------------------------------------
print("Evaluating INT8 Model...")
interpreter = tf.lite.Interpreter(model_path=tflite_path)
interpreter.allocate_tensors()
input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()
input_scale, input_zero_point = input_details[0]["quantization"]

# Pre-process inputs for INT8
test_images_int8 = np.round(test_images / input_scale + input_zero_point).astype(np.int8)

correct_predictions = 0
start_time = time.time()
for i in range(len(test_images_int8)):
    interpreter.set_tensor(input_details[0]['index'], [test_images_int8[i]])
    interpreter.invoke()
    output = interpreter.get_tensor(output_details[0]['index'])
    if np.argmax(output) == test_labels[i]:
        correct_predictions += 1
int8_time = time.time() - start_time
int8_acc = correct_predictions / len(test_images_int8)

# ---------------------------------------------------------
# BLOCK 5: Generate Comparison Graphs
# ---------------------------------------------------------
print("Generating Comparison Graphs...")
labels = ['FP32 Model', 'INT8 Model']
accuracies = [fp32_acc * 100, int8_acc * 100]
sizes = [fp32_size, int8_size]
times = [fp32_time, int8_time]

fig, (ax1, ax2, ax3) = plt.subplots(1, 3, figsize=(15, 5))

# Accuracy Plot
ax1.bar(labels, accuracies, color=['blue', 'green'])
ax1.set_title('Accuracy (%)')
ax1.set_ylim(90, 100)

# Memory Usage Plot
ax2.bar(labels, sizes, color=['red', 'orange'])
ax2.set_title('Memory Usage (KB)')

# Inference Time Plot
ax3.bar(labels, times, color=['purple', 'pink'])
ax3.set_title('Inference Time (Seconds for 10K imgs)')

plt.tight_layout()
plt.savefig(os.path.join(RESULTS_DIR, "quantization_comparison.png"))
plt.close()

# ---------------------------------------------------------
# BLOCK 6: Hardware 8-Bit Fixed Point Extraction (.hex)
# ---------------------------------------------------------
def float_to_hex8(val, frac_bits):
    """Converts a float to 8-bit Two's Complement Hex based on fractional bits."""
    # Scale float to integer
    int_val = int(round(val * (2 ** frac_bits)))
    # Clip to 8-bit limits (-128 to 127)
    int_val = max(min(int_val, 127), -128)
    # Convert to Two's Complement Hex
    if int_val < 0:
        int_val = (1 << 8) + int_val
    return f"{int_val:02X}"

print("Extracting Weights for Verilog Simulation...")
for layer in fp32_model.layers:
    if isinstance(layer, (tf.keras.layers.Conv2D, tf.keras.layers.Dense)):
        weights, biases = layer.get_weights()
        layer_name = layer.name
        
        # Calculate optimal fractional bits for this layer
        max_w = np.max(np.abs(weights))
        if max_w == 0: max_w = 1
        # Find how many bits we can use for fractions without overflowing 8-bits
        frac_bits = int(np.floor(np.log2(127.0 / max_w)))
        
        print(f"Extracting {layer_name}... Scaling by 2^{frac_bits}")
        
        # Open Hex files
        w_file = open(os.path.join(WEIGHTS_DIR, f"{layer_name}_w.hex"), "w")
        b_file = open(os.path.join(WEIGHTS_DIR, f"{layer_name}_b.hex"), "w")
        
        # Save Weights
        # Flatten the weights array so Verilog can read it linearly using $readmemh
        flat_weights = weights.flatten()
        for w in flat_weights:
            w_file.write(float_to_hex8(w, frac_bits) + "\n")
            
        # Save Biases
        flat_biases = biases.flatten()
        for b in flat_biases:
            b_file.write(float_to_hex8(b, frac_bits) + "\n")
            
        w_file.close()
        b_file.close()

print("Phase 3 Complete! All files generated in /Weights and /Results.")
