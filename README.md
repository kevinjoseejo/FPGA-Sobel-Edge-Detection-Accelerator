\# FPGA-Based Sobel Edge Detection Accelerator



A SystemVerilog-based FPGA accelerator implementing real-time Sobel edge detection using BRAM-based line buffers and a five-stage pipelined processing architecture.



\## Project Overview



This project implements a hardware-accelerated Sobel edge detection algorithm for grayscale images using RTL design.



The accelerator processes incoming pixels through a sliding 3×3 window, calculates horizontal and vertical image gradients, estimates edge magnitude, and applies a programmable threshold to detect edges.



The design was developed and verified using \*\*Xilinx Vivado 2023.2\*\*, targeting the \*\*AMD Artix-7 XC7A35T FPGA\*\*.



\## Key Features



\- SystemVerilog RTL implementation.

\- 3×3 sliding window generation.

\- BRAM-based line buffers for efficient pixel storage.

\- Five-stage pipelined Sobel processing architecture.

\- Programmable edge-detection threshold.

\- Valid-signal pipelining for output alignment.

\- Python-based reference verification.

\- Synthesis and routed implementation analysis.



\## Architecture

### Top-Level Architecture

![Sobel Accelerator Architecture](images/architecture.png)

The accelerator consists of two main processing components:



\### 1. Window Generator



\- Uses two BRAM-based line buffers.

\- Stores previous image rows.

\- Generates a sliding 3×3 pixel window.

\- Supports continuous pixel-stream processing.



\### 2. Pipelined Sobel Processing Unit



The Sobel computation is divided into five stages:



| Stage | Operation |

|---|---|

| 1 | Calculate weighted pixel sums |

| 2 | Compute horizontal and vertical gradients (Gx, Gy) |

| 3 | Calculate absolute gradient values |

| 4 | Approximate gradient magnitude using |Gx| + |Gy| |

| 5 | Apply threshold comparison and generate edge output |



\## Tools and Technologies



\- \*\*HDL:\*\* SystemVerilog

\- \*\*Simulation:\*\* Vivado XSim

\- \*\*Synthesis and Implementation:\*\* Xilinx Vivado 2023.2

\- \*\*Target Device:\*\* AMD Artix-7 XC7A35T

\- \*\*Verification:\*\* Python, NumPy, Pillow

\- \*\*Version Control:\*\* Git and GitHub



\## Verification Results



The RTL implementation was verified against a Python-based reference model.



Test configuration:

\- Image dimensions: 64 × 64 pixels.

\- Input format: 8-bit grayscale.

\- Window size: 3 × 3.



| Parameter | Result |

|---|---:|

| Input pixels | 4,096 |

| Valid output pixels | 3,844 |

| Python reference outputs | 3,844 |

| RTL outputs | 3,844 |

| Mismatches | 0 |

| Verification status | PASSED |



The output count corresponds to the valid interior pixels of the image:

(64 − 2) × (64 − 2) = 3,844


## Visual Results

The following images demonstrate the Sobel edge detection results obtained using the Python reference implementation and the SystemVerilog RTL design.

### Original Input Image

![Original Input](images/input.jpg)

### Python Reference Output

![Python Sobel Output](images/python_edges.png)

### RTL Simulation Output

![RTL Sobel Output](images/rtl_edges.png)

### Python vs RTL Comparison

![Sobel Comparison](images/sobel_comparison.png)


\## FPGA Implementation Results



The following results are from the routed implementation report.



\### Resource Utilization



| Resource | Used | Available | Utilization |

|---|---:|---:|---:|

| Slice LUTs | 116 | 20,800 | 0.56% |

| Slice Registers | 272 | 41,600 | 0.65% |

| Block RAM Tiles | 1 | 50 | 2.00% |

| DSPs | 0 | 90 | 0% |



The two BRAM line buffers are implemented using two RAMB18E1 blocks, occupying one BRAM tile.



\### Timing Results



| Parameter | Result |

|---|---:|

| Clock period constraint | 3.8 ns |

| Equivalent clock frequency | 263.16 MHz |

| Worst Negative Slack (WNS) | +0.377 ns |

| Total Negative Slack (TNS) | 0 ns |

| Setup failing endpoints | 0 |

| Hold failing endpoints | 0 |



The routed implementation met the specified internal timing constraints.



\*\*Note:\*\* External input and output delay constraints were not specified for all ports. Therefore, these results should be interpreted as internal timing results under the applied clock constraint, not a complete system-level I/O timing analysis.



\## BRAM Optimization



The original line-buffer implementation used register arrays.



It was replaced with BRAM-based storage to reduce register and LUT usage.



This optimization reduced LUT utilization from approximately 3,750 to 116 and enabled efficient use of the FPGA's dedicated block RAM resources.



\## Repository Structure



```text

FPGA\_IMAGE\_ACCELERATOR/

│

├── FPGA\_IMAGE\_ACCELERATOR.srcs/

│   ├── constrs\_1/

│   │   └── new/

│   │       └── sobel\_constraints.xdc

│   │

│   ├── sim\_1/

│   │   └── new/

│   │       ├── sobel\_pipeline\_tb.sv

│   │       ├── sobel\_tb.sv

│   │       ├── sobel\_top\_pipelined\_tb.sv

│   │       ├── sobel\_top\_tb.sv

│   │       └── window\_generator\_tb.sv

│   │

│   └── sources\_1/

│       └── new/

│           ├── sobel\_core.sv

│           ├── sobel\_pipeline.sv

│           ├── sobel\_top.sv

│           ├── sobel\_top\_pipelined.sv

│           ├── window\_generator.sv

│           └── window\_generator\_original.sv

│

├── images/

│   ├── input.jpg

│   ├── grayscale\_64x64.png

│   ├── python\_edges.png

│   ├── rtl\_edges.png

│   └── sobel\_comparison.png

│

├── python/

│   └── prepare\_image.py

│

├── reports/

│   ├── implementation/

│   ├── synthesis/

│   └── verification/

│

├── .gitignore

├── FPGA\_IMAGE\_ACCELERATOR.xpr

└── README.md

```



\## Running the Project



1\. Clone or download this repository.

2\. Open `FPGA\_IMAGE\_ACCELERATOR.xpr` using Vivado 2023.2.

3\. Run the behavioral simulation using `sobel\_top\_pipelined\_tb`.

4\. Run the Python reference verification from the `python` directory.



Python verification command:



```cmd

py prepare\_image.py

```



Run the RTL simulation first to generate the latest RTL output file before executing Python verification.



\## Limitations



\- Verification was performed using behavioral simulation.

\- No physical FPGA board testing was performed.

\- Image verification was demonstrated using a 64×64 grayscale test image.

\- The magnitude calculation uses the approximation |Gx| + |Gy| rather than the exact Euclidean magnitude.

\- External I/O timing constraints were not fully specified.



\## Future Improvements



\- Extend verification to larger image resolutions.

\- Integrate a streaming image sensor interface.

\- Develop a VGA or HDMI output interface.

\- Evaluate performance on physical FPGA hardware.



\## Author



\*\*Kevin Jose Seejo\*\*



B.Tech Electronics and Communication Engineering

Indian Institute of Information Technology, Kottayam



Interested in RTL Design, Digital Systems and VLSI Design.

