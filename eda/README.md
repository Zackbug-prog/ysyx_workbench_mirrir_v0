# MiniRV EDA Evaluation

## 1. Overview

This directory contains the EDA synthesis and timing evaluation results of the MiniRV CPU implemented as part of the NPC project.

The evaluation uses ECC (EDA Compiler and Checker) to perform RTL synthesis, timing analysis, and power estimation.

The main objective is to evaluate the hardware timing characteristics of MiniRV and estimate its maximum operating frequency.

## 2. EDA Environment

| Item | Description |
|---|---|
| RTL Design | MiniRV |
| EDA Tool | ECC |
| Synthesis Engine | Yosys |
| PDK | ICSprout55 |
| Target Frequency | 440 MHz (STA-derived result) |

The PDK and EDA tool dependencies are maintained locally and are not included in this repository.

## 3. Synthesis and Timing Analysis

ECC was used to synthesize the MiniRV RTL and perform static timing analysis (STA).

The generated reports are stored in:

```text
eda/reports/minirv/
├── timing_max.rpt
├── qor_summary.rpt
├── power.rpt
├── Synthesis_check.rpt
└── sta.log
```

### Timing Evaluation

The timing analysis reported a maximum operating frequency of approximately:

**440 MHz**

This value is derived from the ECC timing evaluation and represents the estimated maximum frequency under the configured synthesis and timing constraints.

The actual timing margin depends on the implementation constraints and physical design assumptions.

### Synthesis Results

Detailed synthesis and timing information can be found in:

- `timing_max.rpt` — Maximum-delay timing paths.
- `qor_summary.rpt` — Quality-of-results summary.
- `power.rpt` — Power estimation.
- `Synthesis_check.rpt` — Synthesis checks.
- `sta.log` — Static timing analysis log.

## 4. Archbench Performance Evaluation

Archbench was used to evaluate the NPC performance under different logical timer frequency configurations.

Two experiments have been completed.

| Configuration | NPC_FREQ_HZ | Archbench MEAN |
|---|---:|---:|
| Experiment A | 1000 MHz | 4130 Marks |
| Experiment B | 100 MHz | 412 Marks |
| Experiment C | 440 MHz | Estimated: approximately 1817 Marks |

The 440 MHz score is a linear estimate based on the 1000 MHz baseline. It has not yet been verified by an actual Archbench run at 440 MHz.

### Experimental Observations

Reducing the logical timer frequency by a factor of ten resulted in approximately a tenfold reduction in benchmark scores.

The host-side simulation wall time remained largely unchanged.

This demonstrates the distinction between:

- Logical execution time reported by the simulated CPU timer.
- Actual host execution time required by the Verilator simulation.

**Important:** `NPC_FREQ_HZ` configures the simulated timer model. Changing this parameter does not change the physical clock frequency of the RTL or prove that the hardware can operate at the configured frequency.

## 5. Repository Structure

```text
eda/
├── ecc/
│   └── minirv/
│       ├── ecc.toml
│       └── rtl/
│           └── filelist.f
├── reports/
│   └── minirv/
│       ├── timing_max.rpt
│       ├── qor_summary.rpt
│       ├── power.rpt
│       ├── Synthesis_check.rpt
│       └── sta.log
└── README.md
```

Local PDK files, ECC internal dependencies, and EDA tool installations are excluded from version control.

## 6. Future Work

- Validate the 440 MHz configuration using another Archbench run.
- Further investigate critical timing paths.
- Explore RTL optimization to improve timing performance.
- Evaluate the impact of hardware optimization on benchmark performance.


