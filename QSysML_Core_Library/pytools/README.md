# pytools: the M2M realisation engine for the QSysML core library

The core library states every contract (calculation signatures and assert constraints).
pytools realises the linear algebra in Python, checks every asserted constraint against the library's values, and completes scenario calculations by writing their results back into the model.

## Files

- **kernel.py** is the semantic algebra.
  It works on complex vectors and matrices in the column convention (the model stores matrices row-major, and the reader converts them).
  It covers bases (with `formulate_tensor_basis` over an ordered list of factors), states, change of basis (`basis_matrix`, `in_basis`), entanglement (`schmidt_rank`, `is_entangled_across`, `entanglement_groups`), operators with `subsystemDimensions` factors, the realised predicates (`is_unitary`, `is_normalised`, `is_canonical`, ...), the action realisations (`apply_operator`, `apply_on_subsystems`, `tensor_states`, `born_probability`, `select`), ray matching against named states, and a golden self-test.
- **model_reader.py** is the front end.
  It reads only value usages with bodies (`attribute N : T { :>> ... }`, nested typed blocks included, attribute features inside a `def` body skipped), scenario calcs (`calc N : <action family> { in ... }`) and flow calc defs.
  It handles `::` qualification (namespaces merged across files), the `as` narrowing suffix and expression arithmetic.
- **m2m.py** is the engine.
  It binds each action family and each kernel-realised calc to its kernel function, verifies every asserted constraint against every value, runs the package-level checks of `Operators` and the measurement wrappers, computes incomplete scenarios, ray-matches results against named states (falling back to an anonymous `new` construction tied to a named basis), and writes the output binding back into the scenario body.
  Writing back is UPDATE-not-append, so re-running a completed scenario changes nothing.

## Usage

Run from the library folder (`QSysML_Core_Library`).
Include `Utility.sysml`, because the named states live there.

```bash
cd QSysML_Core_Library
python3 pytools/kernel.py                       # kernel self-test: 22 goldens, ALL PASS
python3 pytools/m2m.py ComplexLinearAlgebra.sysml QStates.sysml \
    Operators.sysml Operations.sysml Utility.sysml          # report only: 115 checks
python3 pytools/m2m.py ... MyScenarios.sysml --apply        # complete and write back
```

The report lists every asserted constraint of every value, the package-level checks, and the derived attributes of each state (superposition, and for a `JointQuantumState` its entanglement groups).
Without `--apply` nothing is written.

## Scenarios

A scenario binds its inputs by redefinition, for example

```
calc hadamardOnZero : Operations::ApplyUnitary {
    in :>> operatorMatrix = Operators::hadamard;
    in :>> inputState = Utility::zeroState;
}
```

and `--apply` adds `return :>> outputState = Utility::plusState;`.
A scenario may also use a `Utility` wrapper that pre-binds the operator or projectors, such as `Utility::MeasureZ`.
For a measurement, `--apply` writes `assert constraint pytoolsResult { outcomeProbability == 0.5 }`, because the `Measurement` return already carries the Born body.

### Scenario families realised

| Family | Inputs | Output |
|---|---|---|
| `ApplyQuantumOperator` | operatorMatrix, inputState | outputState (must be normalised, otherwise the write is refused) |
| `ApplyUnitary` | same | same, plus the norm-preserved gate |
| `TensorStates` | subsystemStates | jointState (basis formulated from the factors, Kronecker order) |
| `Measurement` | outcomeProjectors, outcomeIndex, inputState | outcomeProbability (Born), written as an assertion |
| `SelectiveMeasurement` | same | outputState (Lüders) |

### Flows

A flow is a `calc def` whose body binds intermediate states step by step, each step an invocation of a known family or `Utility` wrapper, until its `return` binds the output.

```
calc def bellPreparation {
    attribute joint = Operations::TensorStates((Utility::plusState, Utility::zeroState));
    return outputState = Utility::UnitaryCNOT(inputState = joint);
}
```

pytools realises the steps in order and, with `--apply`, replaces the return expression with the result (`Utility::phiPlusState` here), keeping the original call as a `// was:` comment.
Flow steps currently support `TensorStates` and the unitary wrappers.

### Note on wrapper usages

The OMG Pilot Implementation rejects `in :>> inputState = ...` on a usage of a wrapper that pre-binds `operatorMatrix`, such as `Utility::UnitaryH` ("Cannot override a binding feature value").
Use `Operations::ApplyUnitary` with both inputs bound, or the invocation form `Utility::UnitaryH(inputState = x)` inside a flow.

## Verification

1. `pytools/kernel.py` goldens check the kernel's own realisations (22).
2. The `pytools/m2m.py` report checks the constraint realisations over every library value plus the `Operators` and measurement-wrapper checks (115), and each scenario's acceptance gates.
3. The OMG Pilot Implementation validates the library and the completed scenarios.
