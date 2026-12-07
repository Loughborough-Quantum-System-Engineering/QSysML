// Example.sysml -- the certified gate scenarios over the QSysML library
// packages (Quantum/), which now own the whole vocabulary.
//
// Where things live since the library move (old quantum.sysml and
// GateOperations.sysml are superseded -- recoverable from git history):
//   Quantum/QuantumCore.sysml        ComplexLinearAlgebra (Vector, Matrix,
//                                    UnitaryMatrix, kernel-realized
//                                    predicates) + Quantum (QuantumSystem,
//                                    Basis, TensorBasis, QuantumState,
//                                    ApplyQuantumOperator, ApplyUnitary)
//                                    -- ONE file, the packages are mutually
//                                    dependent and cross-file cycles do
//                                    not resolve in load order;
//   Quantum/QuantumStates.sysml      named bases and states: zBasis, xBasis,
//                                    zzBasis, zeroState, oneState, plusState,
//                                    minusState, zeroZeroState, ..., the Bell
//                                    states, ghzState, wState
//   Quantum/QuantumOperators.sysml   named unitaries: hadamard, piOverEight,
//                                    cnot, ...
//   Quantum/QuantumUtility.sysml     realized action families: UnitaryH,
//                                    TensorStates, Measurement, ...
//
// This file keeps only what the library LACKS:
//   bellBasis  the Bell basis itself -- the library provides the Bell
//              STATES over zzBasis, not the basis they form;
//   phiPlus    Phi+ written in ITS OWN basis (bellBasis);
//   plusZero   the |+>|0> product seed of bellPrep.
// Everything else is referenced from QuantumStates directly: the
// basis-relativity demonstrations (one ray, different numbers) live
// in QuantumStates.sysml now.
//
// The gate flows are completed by the M2M (kernel.py + m2m.py): the
// kernel computes each flow, ray-matches the result against named
// library states (anonymous construction otherwise), and writes the
// return binding back -- UPDATE-not-append, so re-running is a no-op.
// To add a flow: declare it WITHOUT the return binding, then run
//   python3 pytools/m2m.py Quantum/QuantumCore.sysml \
//       Quantum/QuantumStates.sysml Quantum/QuantumOperators.sysml \
//       Quantum/QuantumUtility.sysml example.sysml --apply

package Example {
    private import ScalarValues::*;
    private import ComplexFunctions::*;     // rect (9.4.8)
    private import RealFunctions::*;        // sqrt (9.4.9)
    private import TrigFunctions::*;        // cos, sin, pi

    // ═══ the BELL basis (library gap) ═══════════════════════════════
    // The four Bell members, in computational (E) coordinates:
    //   Phi+ = (|00> + |11>)/sqrt(2)
    //   Phi- = (|00> - |11>)/sqrt(2)
    //   Psi+ = (|01> + |10>)/sqrt(2)
    //   Psi- = (|01> - |10>)/sqrt(2)
    // Every member is ENTANGLED across the q1|q2 cut -- the basis does
    // NOT factor, which is why it is declared a plain Basis, not a
    // TensorBasis. Orthonormality is asserted on Basis and
    // kernel-verified. The members are NAMED vectors (the QuantumStates
    // idiom) -- anonymous Type(arguments) constructor calls do not
    // validate (the pilot accepts behavior invocations only).
    attribute phiPlusElement : ComplexLinearAlgebra::Vector {
        :>> c =
            (rect(1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0),
             rect(0.0, 0.0), rect(1.0 / sqrt(2.0), 0.0));            // = Phi+
    }
    attribute phiMinusElement : ComplexLinearAlgebra::Vector {
        :>> c =
            (rect(1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0),
             rect(0.0, 0.0), rect(-1.0 / sqrt(2.0), 0.0));           // = Phi-
    }
    attribute psiPlusElement : ComplexLinearAlgebra::Vector {
        :>> c =
            (rect(0.0, 0.0), rect(1.0 / sqrt(2.0), 0.0),
             rect(1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0));            // = Psi+
    }
    attribute psiMinusElement : ComplexLinearAlgebra::Vector {
        :>> c =
            (rect(0.0, 0.0), rect(1.0 / sqrt(2.0), 0.0),
             rect(-1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0));           // = Psi-
    }

    attribute bellBasis : Quantum::Basis {
        :>> dimension = 4;
        :>> elements =
            (phiPlusElement, phiMinusElement, psiPlusElement, psiMinusElement);
    }

    // ONE of the Bell states -- Phi+, written in ITS OWN basis:
    // position 1 carries the whole description (coefficient 1), the
    // rest zero -- canonical by construction. The SAME physical state
    // over the two-qubit computational basis is the library's
    // QuantumStates::phiPlusState -- one ray, two writings.
    attribute phiPlus : Quantum::QuantumState {
        :>> basis = bellBasis;
        :>> coefficients =
            (rect(1.0, 0.0), rect(0.0, 0.0),
             rect(0.0, 0.0), rect(0.0, 0.0));
    }

    // the entanglement seed: |+>|0> -- a PRODUCT state (one writing)
    attribute plusZero : Quantum::QuantumState {
        :>> basis = QuantumStates::zzBasis;
        :>> coefficients =
            (rect(1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0),
             rect(1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0));
    }

    // T|+> in the xBasis frame: (cos(pi/8), -i sin(pi/8)) -- named
    // (see the tOnStatePlus note below) and kernel-verified.
    attribute tOnPlusResult : Quantum::QuantumState {
        :>> basis = QuantumStates::xBasis;
        :>> coefficients =
            (rect(cos(pi / 8.0), 0.0), rect(0.0, -sin(pi / 8.0)));
    }

    // ═══ gate flows (COMPLETED by the M2M) ══════════════════════════
    // One flow, one calc usage specializing the library's
    // Quantum::ApplyUnitary; the operation binds a QuantumOperators
    // unitary, the inputs/outputs bind QuantumStates named states (the
    // kernel ray-matches across frames). Declared directly in this
    // package -- no per-flow wrapper packages.

    calc hOnZero : Quantum::ApplyUnitary {
        attribute :>> operation = QuantumOperators::hadamard;
        in InitialQuantumState = QuantumStates::zeroState;
        return OutputQuantumState = QuantumStates::plusState;
    }

    calc hOnMinus : Quantum::ApplyUnitary {
        attribute :>> operation = QuantumOperators::hadamard;
        in InitialQuantumState = QuantumStates::minusState;
        return OutputQuantumState = QuantumStates::oneState;
    }

    calc tOnStatePlus : Quantum::ApplyUnitary {
        attribute :>> operation = QuantumOperators::piOverEight;
        in InitialQuantumState = QuantumStates::plusState;
        // T|+> has no named library state: this named state is the
        // result in the input state's own frame (xBasis) per sameFrame
        // -- named, because anonymous Type(arguments) constructions do
        // not validate (the pilot accepts behavior invocations only).
        return OutputQuantumState = tOnPlusResult;
    }

    calc tOnOne : Quantum::ApplyUnitary {
        attribute :>> operation = QuantumOperators::piOverEight;
        in InitialQuantumState = QuantumStates::oneState;
        // T|1> = e^{i pi/4} |1> -- the same ray, canonicalized back
        // to the named state.
        return OutputQuantumState = QuantumStates::oneState;
    }

    calc cnotOnTen : Quantum::ApplyUnitary {
        attribute :>> operation = QuantumOperators::cnot;
        in InitialQuantumState = QuantumStates::oneZeroState;
        return OutputQuantumState = QuantumStates::oneOneState;
    }

    calc cnotOnEleven : Quantum::ApplyUnitary {
        attribute :>> operation = QuantumOperators::cnot;
        in InitialQuantumState = QuantumStates::oneOneState;
        return OutputQuantumState = QuantumStates::oneZeroState;
    }

    calc bellPrep : Quantum::ApplyUnitary {
        attribute :>> operation = QuantumOperators::cnot;
        in InitialQuantumState = plusZero;
        return OutputQuantumState = phiPlus;
    }
}
