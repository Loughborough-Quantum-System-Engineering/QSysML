This is a use case of QSysML on Quantum Computer

The diagram below shows the quantum computing concepts of the concept model: quantum operations, quantum algorithm, quantum gates and gate sets, computational models (analogue: adiabatic, quantum annealing; digital: gate-based, measurement-based, topological) and quantum circuits.
This use case is specifically focused on the superconductive qubit but concept model is general to quantum computing.

![Quantum Computing concept diagram](../docs/images/Quantum_Computing.png)

## Model organization

- [`../QSysML_Library`](../QSysML_Library) — the QSysML library packages this use case builds on:
  - `ComplexLinearAlgebraFunctions.sysml` — `Vector`, `Matrix`, `UnitaryMatrix`, and the kernel-realized predicates `isUnitary`, `isCanonical`, `isSuperposition`, ...;
  - `QuantumSystemsBase.sysml` — quantum system, basis, tensor basis, quantum state, quantum/unitary operator, and the action families `ApplyQuantumOperator` / `ApplyUnitary`;
  - `QuantumStatesCollection.sysml` — named bases and states (z/x/y bases, two- and three-qubit computational bases, the Bell states, GHZ and W states);
  - `QuantumOperatorsCollection.sysml` — named unitaries as explicit matrices (Pauli, H, S, T, √X, CNOT, CZ, SWAP, iSWAP, Toffoli, ...);
  - `QuantumOperatorsFunctions.sysml` (package `QuantumOperatorsCollectionFunctions`) — the realized utility layer: `Unitary*` flows, `TensorStates`, `Measurement` / `SelectiveMeasurement`.
- `QuantumComputing.sysml` — the quantum-computing layer: physical-layer and logical-layer definitions and ISO/IEC 4879 terms (logical qubit, quantum operation, quantum gate, gate sets).
- `SuperconductiveQubit.sysml`, `Transmon.sysml`, `DirectCapacitiveCoupling.sysml`, `SuperconductingCommon.sysml`, `CommonInstruments.sysml`, `ConventionalClassicalInterface.sysml` — the superconducting hardware layer (circuit, coupling, cryogenic control and readout interface).
- `TransmonGateOperations.sysml` — control-level realizations of H and T on the fixed-frequency transmon (drive pulses and frame changes).
- `example.sysml` — the certified gate scenarios over the library (completed by the M2M).

## Tooling

[`QSysML_Library/pytools/`](../QSysML_Library/pytools) is the M2M realization engine: the model STATES each contract, Python (`kernel.py`) REALIZES the linear algebra, and `m2m.py` (via `model_reader.py`) binds the library's action families to kernel realizations, verifies every asserted constraint, and completes the scenario flows in `example.sysml` (UPDATE-not-append — re-running is a no-op):

```bash
# from the repository root
python3 QSysML_Library/pytools/kernel.py        # kernel goldens
python3 QSysML_Library/pytools/m2m.py \
    QSysML_Library/ComplexLinearAlgebraFunctions.sysml \
    QSysML_Library/QuantumSystemsBase.sysml \
    QSysML_Library/QuantumStatesCollection.sysml \
    QSysML_Library/QuantumOperatorsCollection.sysml \
    QSysML_Library/QuantumOperatorsFunctions.sysml \
    Use_Case_QC/example.sysml                   # report only
python3 QSysML_Library/pytools/m2m.py ... --apply
                                                # complete + write back
```
