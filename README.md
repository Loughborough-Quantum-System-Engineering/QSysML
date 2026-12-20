# QSysML v2 (version 1.0.0)

QSysML v2 is a SysML v2 library for modelling quantum systems.
The aim of this project is to give a foundation for modelling quantum systems, which is currently considered challenging.

The repository consists mainly of **.sysml** files and no tool-specific files.
To try any of the models, download the .sysml files and load them with a SysML v2 tool of your choice.

## Concept paper

The initial concept paper is **A Framework for Managing the Models of Engineered Quantum Systems** ([arXiv:2607.10347](https://arxiv.org/abs/2607.10347)).

As quantum technologies mature into systems that classical engineering must build, verify and maintain, their quantum domain models must be synchronised with the heterogeneous models created and owned by other communities.
Existing synchronisation approaches are insufficient for engineered quantum systems.
A model transformation could remove superposition and entanglement undetected while every structural check passes.
The paper presents the Quantum Systems Model Management (QSysMM) Framework, which guides the construction and synchronisation of the models of a quantum system into a digital single source of truth.
The framework addresses four concerns, ontological, abstraction, composition and exposure, and within it proposes QSysML, a Quantum Systems Modelling Language on the SysML v2 technology stack.

## Repository structure

- [`QSysML_Core_Library/`](QSysML_Core_Library) holds the core QSysML v2 library packages and the `pytools` engine.

## Core library

The core library packages import only the SysML v2 and KerML standard libraries, plus each other in the order shown below.

| Package | File | Contents |
|---|---|---|
| `QMetadata` | [`QMetadata.sysml`](QSysML_Core_Library/QMetadata.sysml) | Metadata keywords for the relations between Ontology terms (`<actOn>`, `<spans>`, `<encodedIn>`, ...). |
| `Ontology` | [`Ontology.sysml`](QSysML_Core_Library/Ontology.sysml) | The terms of ISO/IEC 4879:2024 clauses 3.2 and 3.3 as abstract definitions (Hilbert space, quantum state, entanglement, measurement, qubit, qudit, logical qubit, ...). |
| `ComplexLinearAlgebra` | [`ComplexLinearAlgebra.sysml`](QSysML_Core_Library/ComplexLinearAlgebra.sysml) | `Vector` and `Matrix` built on KerML `Array`, the matrix kinds (`SquareMatrix`, `UnitaryMatrix`, `HermitianMatrix`, `ProjectorMatrix`) and the linear algebra calculations (products, adjoint, trace, inner product, norm, `isUnitary`, `isNormalised`, ...). |
| `QStates` | [`QStates.sysml`](QSysML_Core_Library/QStates.sysml) | `Basis`, `TensorBasis`, `QuantumState` and `JointQuantumState`, with state calculations (distance, angle, orthogonality, transition probability, change of basis, superposition and entanglement checks). |
| `Operators` | [`Operators.sysml`](QSysML_Core_Library/Operators.sysml) | `QuantumOperator` and `UnitaryOperator`, the named gates as explicit matrices (Pauli, H, S, T, √X, CNOT, CZ, SWAP, iSWAP, √SWAP, Toffoli, Fredkin), the Z, X and Y basis projectors, and the amplitude damping channel. |
| `Operations` | [`Operations.sysml`](QSysML_Core_Library/Operations.sysml) | The action families `ApplyQuantumOperator`, `ApplyUnitary`, `TensorStates`, `Measurement` and `SelectiveMeasurement`. |
| `Utility` | [`Utility.sysml`](QSysML_Core_Library/Utility.sysml) | A façade layer for modellers: named states, named gate operations (`UnitaryH`, `UnitaryCNOT`, ...), `QuantumOperationFlow`, and named measurements (`MeasureZ`, `MeasureX`, `MeasureY` and their post-measurement forms). The core packages never refer back to `Utility`. |

The calculation definitions in the model are signatures and constraints only.
The computation itself is done by `pytools`.

### Package dependencies

<!-- Placeholder: package dependency diagram to be added, e.g.
![Package dependencies of the core library](QSysML_Core_Library/Package_Dependencies.png) -->
_Package dependency diagram to be added._

### Ontology

The `Ontology` package follows ISO/IEC 4879:2024 (*Information technology - Quantum computing - Vocabulary*).
Each term carries its clause number and definition, and each relation stated by a definition is a dependency with a `QMetadata` keyword.

![Ontological view of the core library](QSysML_Core_Library/Ontological_View.png)

### pytools

[`QSysML_Core_Library/pytools/`](QSysML_Core_Library/pytools) is the model-to-model (M2M) realisation engine.
The model states each contract, and the Python kernel realises the linear algebra, verifies every asserted constraint and completes scenario calculations.

```bash
cd QSysML_Core_Library
python3 pytools/kernel.py                      # kernel self-test
python3 pytools/m2m.py ComplexLinearAlgebra.sysml QStates.sysml \
    Operators.sysml Operations.sysml Utility.sysml          # report only
python3 pytools/m2m.py ... MyScenarios.sysml --apply        # complete and write back
```

Details are in the [pytools README](QSysML_Core_Library/pytools/README.md).

## License

This repository is licensed under the [MIT License](LICENSE).
Copyright (c) 2026 Loughborough Quantum Systems Engineering
