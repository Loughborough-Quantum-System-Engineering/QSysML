This is a use case of QSysML on Quantum Computer

The diagram below shows the quantum computing concepts of the concept model: quantum operations, quantum algorithm, quantum gates and gate sets, computational models (analogue: adiabatic, quantum annealing; digital: gate-based, measurement-based, topological) and quantum circuits.
This use case is specifically focused on the superconductive qubit but concept model is general to quantum computing.

![Quantum Computing concept diagram](../docs/images/Quantum_Computing.png)

## Model organization

- [`Quantum/`](Quantum) — the QSysML library packages this use case builds on:
  - `QuantumCore.sysml` — `ComplexLinearAlgebra` (`Vector`, `Matrix`, `UnitaryMatrix`, and the kernel-realized predicates `isUnitary`, `isCanonical`, `isSuperposition`, ...) and `Quantum` (quantum system, basis, tensor basis, quantum state, quantum/unitary operator, and the action families `ApplyQuantumOperator` / `ApplyUnitary`) — one file, because the two packages are mutually dependent and cross-file cycles do not resolve in load order;
  - `QuantumStates.sysml` — named bases and states (z/x/y bases, two- and three-qubit computational bases, the Bell states, GHZ and W states);
  - `QuantumOperators.sysml` — named unitaries as explicit matrices (Pauli, H, S, T, √X, CNOT, CZ, SWAP, iSWAP, Toffoli, ...);
  - `QuantumUtility.sysml` — the realized utility layer: `Unitary*` flows, `TensorStates`, `Measurement` / `SelectiveMeasurement`.
- `QuantumComputing.sysml` — the quantum-computing layer: physical-layer and logical-layer definitions and ISO/IEC 4879 terms (logical qubit, quantum operation, quantum gate, gate sets).
- `SuperconductiveQubit.sysml`, `Transmon.sysml`, `DirectCapacitiveCoupling.sysml`, `SuperconductingCommon.sysml`, `CommonInstruments.sysml`, `ConventionalClassicalInterface.sysml` — the superconducting hardware layer (circuit, coupling, cryogenic control and readout interface).
- `TransmonGateOperations.sysml` — control-level realizations of H and T on the fixed-frequency transmon (drive pulses and frame changes).
- `example.sysml` — the certified gate scenarios over the library (completed by the M2M).

## Tooling

[`pytools/`](pytools) is the M2M realization engine: the model STATES each contract, Python (`kernel.py`) REALIZES the linear algebra, and `m2m.py` (via `model_reader.py`) binds the library's action families to kernel realizations, verifies every asserted constraint, and completes the scenario flows in `example.sysml` (UPDATE-not-append — re-running is a no-op):

```bash
python3 pytools/kernel.py                       # kernel goldens
python3 pytools/m2m.py Quantum/QuantumCore.sysml \
    Quantum/QuantumStates.sysml \
    Quantum/QuantumOperators.sysml \
    Quantum/QuantumUtility.sysml                # report only
python3 pytools/m2m.py ... example.sysml --apply
                                                # complete + write back
```
