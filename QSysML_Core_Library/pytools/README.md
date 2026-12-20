# pytools — the M2M realization engine for the HCI_QSysML library

Port of the QSysML-v2 project's Python M2M tool (pytools in
`QSysML-v2/Use_Case_QC`), adapted to the standalone HCI_QSysML packages.

## What it does

The library STATES every contract (signatures, assert constraints);
this tool REALIZES the algebra and completes scenario calcs:

- **kernel.py** — the semantic algebra: complex vectors/matrices in the
  column convention (the model stores matrices row-major; the reader
  converts), bases (with `formulate_tensor_basis` over an ordered list
  of factors), states, basis change (`basis_matrix`, `in_basis`),
  entanglement (`schmidt_rank`, `is_entangled_across`,
  `entanglement_groups`),
  operators (with `subsystemDimensions` factors), the realized
  predicates (`is_unitary`, `is_normalised`, `is_canonical`, …), the
  action realizations (`apply_operator`, `apply_on_subsystems`,
  `born_probability`, `select`), ray-matching against named states, and
  a golden self-test. Run: `python3 pytools/kernel.py` → ALL PASS.
- **model_reader.py** — the front-end: reads ONLY value usages with
  bodies (`attribute N : T { :>> … }`, nested typed blocks included;
  attribute features inside a `def` body are skipped)
  and scenario calcs (`calc N : <action family> { in k = v; … }`).
  Handles `::` qualification (namespace merges across files), the
  `as` narrowing suffix, and expression arithmetic.
- **m2m.py** — the engine: binds each action family to its kernel
  realization, verifies every asserted constraint against every value,
  computes incomplete scenarios, ray-matches results against named
  states (anonymous `new`-construction otherwise, tied to a named
  basis), and writes the output binding back into the scenario body —
  UPDATE-not-append, idempotent.

Usage from the library root (QSysML_Core_Library):

```bash
python3 pytools/kernel.py                       # kernel goldens
python3 pytools/m2m.py ComplexLinearAlgebra.sysml QStates.sysml \
    Operators.sysml Operations.sysml                 # report only
python3 pytools/m2m.py ... MyScenarios.sysml --apply
                                                # complete + write back
```

The report checks every asserted constraint of every value, the
package-level checks of Operators and Operations, and prints the
derived attributes of each state (superposition; for a
JointQuantumState its entanglement groups). Scenarios bind inputs by
redefinition, e.g.

```
calc hadamardOnZero : Operations::ApplyUnitary {
    in :>> operatorMatrix = Operators::hadamard;
    in :>> inputState = QStates::zeroState;
}
```

and `--apply` writes `return :>> outputState = QStates::plusState;`
(Measurement: `assert constraint pytoolsResult { ... }`, since its
return already carries the Born body). Re-running is a no-op.

## Scenario families realized

| family | inputs | output |
|---|---|---|
| `ApplyQuantumOperator` | operatorMatrix, inputState | outputState (must be normalised, else the write is refused) |
| `ApplyUnitary` | same | same + normPreserved gate |
| `TensorStates` | subsystemStates | jointState (basis formulated from the factors, Kronecker order) |
| `Measurement` | outcomeProjectors, outcomeIndex, inputState | outcomeProbability (Born), written as an assertion |
| `SelectiveMeasurement` | same | outputState (Lueders) |

A scenario may specialize a WRAPPER calc def (e.g. `Operations::UnitaryH`,
which pre-binds `operatorMatrix`); the reader walks the specialization
chain. Note: the OMG Pilot currently rejects `in :>> inputState = ...`
on a usage of such a wrapper ("Cannot override a binding feature
value"); use `ApplyUnitary` with both inputs bound, or the invocation
form `Operations::UnitaryH(inputState = x)` inside a flow.

## Verification layers

1. `tools/check_model.py` — every literal checked against independent
   constructions (445 checks).
2. `tools/check_utility.py` — the layering/structure checks (207).
3. `pytools/kernel.py` goldens — the kernel's own realizations (22).
4. `pytools/m2m.py` report pass — constraint realizations over every
   library value plus the Operators/Operations checks (115) + scenario
   acceptance gates.
5. The OMG Pilot — 0 diagnostics across the library + realized demo.
