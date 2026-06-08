# Fatigue phase-field modeling

This repository provides the input files for fatigue phase-field modeling of a dog-bone specimen using the Felino/MOOSE finite element framework.

The example contains a coupled displacement and phase-field formulation for fatigue crack evolution under cyclic loading.

## Files

| File | Description |
|---|---|
| `NA_disp.i` | Main displacement input file. It defines the mechanical problem, loading condition, fatigue cycle control, and MultiApp coupling. |
| `NA_f.i` | Phase-field fatigue input file. It defines the fatigue degradation function, fracture energy, phase-field evolution, and damage irreversibility. |
| `dogbone5.inp` | Finite element mesh of the dog-bone specimen. |

## How to run

Put the three files in the same folder:

```text
NA_disp.i
NA_f.i
dogbone5.inp

