# Hardware Acceleration Design for LeNet-5 CNN using Verilog HDL

## Overview
This project implements a hardware accelerator for the LeNet-5 Convolutional Neural Network (CNN) architecture using Verilog HDL. By migrating the computationally intensive layers of LeNet-5 into custom hardware, this design achieves significant performance improvements and power efficiency compared to software-only implementations.

## Features
* **Verilog HDL Implementation**: Full RTL design of the LeNet-5 inference pipeline.
* **Optimized Convolutional Layers**: Hardware-accelerated MAC (Multiply-Accumulate) units for high-throughput image processing.
* **Efficient Memory Architecture**: Optimized data flow for weights and biases to minimize latency.
* **Fully Synthesizable**: Designed to be synthesized onto standard FPGA platforms.

## Repository Structure
* `HardwareAccelerator/`: Contains the Verilog source code, testbenches, and hardware design files for the CNN layers.
* `General/`: Contains general project documentation, reference scripts, and utilities.

## Getting Started

### Prerequisites
* A Verilog simulator (e.g., ModelSim, Vivado Simulator, Icarus Verilog).
* An FPGA synthesis tool (if deploying to hardware) such as Xilinx Vivado or Intel Quartus.

### Simulation
1. Navigate to the `HardwareAccelerator` directory.
2. Compile the design files and the testbench using your preferred simulator.
3. Run the simulation to verify the functional correctness of the CNN inference.

## Future Work
* Integration with a soft-core processor (e.g., MicroBlaze/Nios II) for data feeding.
* Optimization of the memory bandwidth using block RAMs.
* Real-time image classification demonstration on an FPGA board.