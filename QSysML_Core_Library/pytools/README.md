# pytools — the M2M realization engine for the HCI_QSysML library

Port of the QSysML-v2 project's Python M2M tool (pytools in
`QSysML-v2/Use_Case_QC`), adapted to the standalone HCI_QSysML packages.

## What it does

The library STATES every contract (signatures, assert constraints);
this tool REALIZES the algebra and completes scenario calcs:

- **kernel.py** — the semantic algebra: complex vectors/matrices in the
  column convention, bases (with `tensor_basis` composition), states,
  operators (with `subsystemDimensions` factors), the realized
  predicates (`is_unitary`, `is_normalised`, `is_canonical`, …), the
  action realizations (`apply_operator`, `apply_on_subsystems`,
  `born_probability`, `select`), ray-matching against named states, and
  a golden self-test. Run: `python3 pytools/kernel.py` → ALL PASS.
- **model_reader.py** — the front-end: reads ONLY value usages with
  bodies (`attribute N : T { :>> … }`, nested typed blocks included)
  and scenario calcs (`calc N : <action family> { in k = v; … }`).
  Handles `::` qualification (namespace merges across files), the
  `as` narrowing suffix, and expression arithmetic.
- **m2m.py** — the engine: binds each action family to its kernel
  realization, verifies every asserted constraint against every value,
  computes incomplete scenarios, ray-matches results against named
  states (anonymous `new`-construction otherwise, tied to a named
  basis), and writes the output binding back into the scenario body —
  UPDATE-not-append, idempotent.

Usage from the library root:

```bash
python3 pytools/kernel.py                       # kernel goldens
python3 pytools/m2m.py ComplexLinearAlgebra.sysml QuantumSystemsBase.sysml \
    QuantumStatesBase.sysml QuantumOperatorsFunctions.sysml \
    QuantumStatesCalculations.sysml                        # report only
python3 pytools/m2m.py ... DemoScenarios.sysml --apply
                                                # complete + write back
```

`DemoScenarios.sysml` ships incomplete on purpose (the six
scenarios from the documentation); after `--apply` it carries the
realized output bindings and re-running is a no-op.

## Scenario families realized

| family | inputs | output |
|---|---|---|
| `ApplyQuantumOperator` | operation, InitialQuantumState | joint-frame state (result must be normalised — non-unitary ops whose result is not normalised REFUSE the write) |
| `ApplyUnitary` | same | same + normPreserved/sameFrame gates |
| `ApplyUnitaryOnSubsystems` | operation, subsystemStates (one per declared factor) | the joint state (frames composed Kronecker-style) |
| `Measurement` | projectors, outcome, InitialQuantumState | MeasurementProbability (Born) |
| `SelectiveMeasurement` | same | OutputQuantumState (Lueders) |

A scenario may specialize a WRAPPER calc def (e.g.
`calc def ApplyHadamard :> QuantumSystemsBase::ApplyUnitary { attribute :>>
operation = …; }`) — the reader walks the specialization chain and
merges the wrapper's pre-bound operator with the usage's own bindings.
Bind inputs with `in k = v;` and/or `attribute :>> k = v;` — never a
bare redeclaration.

## Verification layers

1. `tools/check_model.py` — every literal checked against independent
   constructions (445 checks).
2. `tools/check_utility.py` — the layering/structure checks (207).
3. `pytools/kernel.py` goldens — the kernel's own realizations.
4. `pytools/m2m.py` report pass — constraint realizations over every
   library value (74) + scenario acceptance gates.
5. The OMG Pilot — 0 diagnostics across the library + realized demo.
