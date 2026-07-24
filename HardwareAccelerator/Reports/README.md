# Reports Folder

This folder stores all generated analysis reports and comparison data.

## What to add here:

| File | Source | Description |
|------|--------|-------------|
| `classification_report.txt` | From `Results/` | Copy the per-digit precision/recall report |
| `model_summary.txt` | Run in Python | Output of `model.summary()` showing layer shapes |
| `quantization_report.txt` | You write this | FP32 vs INT8 accuracy, memory, speed comparison |
| `synthesis_report.txt` | From Cadence/Vivado | Resource utilization (LUTs, FFs, DSPs, BRAM) |
| `timing_report.txt` | From Cadence/Vivado | Maximum clock frequency, critical path |
| `power_report.txt` | From Cadence/Vivado | (Optional) Estimated power consumption |

## Why this folder exists:
`Results/` stores raw output FILES (images, models, weights).
`Reports/` stores ANALYSIS and INTERPRETATION of those results.

Think of it like this:
- `Results/` = The exam answer sheet (raw data)
- `Reports/` = The marks card with grades (analyzed summary)

## When is it used?
- During **thesis writing**: You copy numbers from these reports into your thesis tables.
- During **thesis defense**: Guide asks "What was your accuracy?" → You open this folder.
- During **comparison with base paper**: You compare your numbers vs the paper's numbers.

## How to generate model_summary.txt:
```python
from tensorflow.keras.models import load_model
model = load_model("Results/lenet5_model.h5")
with open("Reports/model_summary.txt", "w") as f:
    model.summary(print_fn=lambda x: f.write(x + "\n"))
```
