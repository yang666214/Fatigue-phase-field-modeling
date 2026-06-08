# Fatigue phase-field modeling

This repository provides the input files for fatigue phase-field modeling of a dog-bone specimen using the Felino/MOOSE finite element framework.

The example is associated with the following paper:

> **Fatigue phase-field modeling: comparison and calibration**  
> *International Journal of Mechanical Sciences*, 2026.  
> ScienceDirect link: https://www.sciencedirect.com/science/article/pii/S0020740326006545

---

## Overview

This repository contains a fatigue phase-field simulation example for a dog-bone specimen under cyclic loading.

The model uses a coupled displacement and phase-field formulation. The mechanical problem is solved in the main input file, while the phase-field fatigue problem is solved through a coupled sub-application.

The repository only provides the input files required for the numerical example. The finite element solver is not included. Users should install MOOSE and Felino before running the simulation.

---

## Main functions

This example includes the following functions:

- Fatigue phase-field simulation of a dog-bone specimen
- Coupled displacement and phase-field formulation
- MultiApp coupling between the mechanical problem and the phase-field fatigue problem
- Fatigue-cycle-based damage accumulation
- Fatigue degradation of fracture resistance
- Damage irreversibility for fatigue crack evolution
- Finite element mesh input using an Abaqus `.inp` file


---

## Repository structure

```text
Fatigue-phase-field-modeling/
│
├── README.md
├── NA_disp.i
├── NA_f.i
└── dogbone5.inp
```

The files are:

| File | Description |
|---|---|
| `NA_disp.i` | Main displacement input file. It defines the mechanical problem, loading condition, fatigue-cycle variable, MultiApp coupling, and output settings. |
| `NA_f.i` | Phase-field fatigue input file. It defines the phase-field fracture problem, fatigue history variable, fatigue degradation function, and damage irreversibility. |
| `dogbone5.inp` | Finite element mesh of the dog-bone specimen. |

---

## Installation

This repository requires MOOSE and Felino.

### 1. Install MOOSE

Please install MOOSE following the official guide:

```text
https://mooseframework.inl.gov/getting_started/installation/
```

After installation, activate the MOOSE environment:

```bash
conda activate moose
```

### 2. Install Felino

Clone and compile Felino:

```bash
cd ~/projects
git clone https://github.com/DanielChou0916/felino.git
cd felino
make -j4
```

After compilation, the executable should be available as:

```text
~/projects/felino/felino-opt
```

---

## Usage

Clone this repository:

```bash
cd ~/projects
git clone https://github.com/yang666214/Fatigue-phase-field-modeling.git
cd Fatigue-phase-field-modeling
```

Run the main input file:

```bash
~/projects/felino/felino-opt -i NA_disp.i
```

For a parallel run:

```bash
mpiexec -n 4 ~/projects/felino/felino-opt -i NA_disp.i
```

Only the main input file should be executed directly:

```text
NA_disp.i
```

The phase-field fatigue input file:

```text
NA_f.i
```

is called automatically through the MultiApp coupling.

Please keep the following three files in the same folder:

```text
NA_disp.i
NA_f.i
dogbone5.inp
```

The output file base is:

```text
A_Dogbone2
```

The output files may include Exodus and CSV results, such as:

```text
A_Dogbone2.e
A_Dogbone2.csv
```

The Exodus file can be visualized using ParaView.

---

## Associated publications

This repository is associated with the following publication:

> **Fatigue phase-field modeling: comparison and calibration**  
> *International Journal of Mechanical Sciences*, 2026.  
> ScienceDirect link: https://www.sciencedirect.com/science/article/pii/S0020740326006545

A related repository for hydrogen-assisted fatigue phase-field modeling is available at:

```text
https://github.com/yang666214/phase-field-hydrogen-fatigue
```

---

## Citation

If you use this repository or the provided input files in your research, please cite the associated paper:

```bibtex
@article{Yang2026FatiguePhaseFieldModeling,
  title   = {Fatigue phase-field modeling: comparison and calibration},
  author  = {Yang, Shiyuan and others},
  journal = {International Journal of Mechanical Sciences},
  year    = {2026},
  note    = {Article URL: https://www.sciencedirect.com/science/article/pii/S0020740326006545}
}
```

Please check the final author list, volume, page number, and DOI from the published paper when preparing formal bibliographies.

---

## Contact

For questions, suggestions, or collaboration, please contact:

**Shiyuan Yang**  
Email: syyang214000@gmail.com
