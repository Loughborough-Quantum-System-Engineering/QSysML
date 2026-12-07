// Example.sysml -- the certified gate scenarios over the QSysML library
// packages (../QSysML_Library), which now own the whole vocabulary.
//
// Where things live (old quantum.sysml and GateOperations.sysml are
// superseded -- recoverable from git history):
//   ComplexLinearAlgebraFunctions.sysml  Vector, Matrix, UnitaryMatrix,
//                                        kernel-realized predicates
//   QuantumSystemsBase.sysml             QuantumSystem, Basis, TensorBasis,
//                                        QuantumState, ApplyQuantumOperator,
//                                        ApplyUnitary
//   QuantumStatesCollection.sysml        named bases and states: zBasis, xBasis,
//                                        zzBasis, zeroState, oneState, plusState,
//                                        minusState, zeroZeroState, ..., the Bell
//                                        states, ghzState, wState
//   QuantumOperatorsCollection.sysml     named unitaries: hadamard, piOverEight,
//                                        cnot, ...
//   QuantumOperatorsFunctions.sysml      realized action families: UnitaryH,
//                                        TensorStates, Measurement, ...
//                                        (package QuantumOperatorsCollectionFunctions)
//
// This file keeps only what the library LACKS:
//   bellBasis  the Bell basis itself -- the library provides the Bell
//              STATES over zzBasis, not the basis they form;
//   phiPlus    Phi+ written in ITS OWN basis (bellBasis);
//   plusZero   the |+>|0> product seed of bellPrep.
// Everything else is referenced from QuantumStatesCollection directly:
// the basis-relativity demonstrations (one ray, different numbers) live
// in QuantumStatesCollection.sysml now.
//
// The gate flows are completed by the M2M (kernel.py + m2m.py): the
// kernel computes each flow, ray-matches the result against named
// library states (anonymous construction otherwise), and writes the
// return binding back -- UPDATE-not-append, so re-running is a no-op.
// To add a flow: declare it WITHOUT the return binding, then run from
// the repository root
//   python3 QSysML_Library/pytools/m2m.py \
//       QSysML_Library/ComplexLinearAlgebraFunctions.sysml \
//       QSysML_Library/QuantumSystemsBase.sysml \
//       QSysML_Library/QuantumStatesCollection.sysml \
//       QSysML_Library/QuantumOperatorsCollection.sysml \
//       QSysML_Library/QuantumOperatorsFunctions.sysml \
//       Use_Case_QC/example.sysml --apply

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
    // kernel-verified. The members are NAMED vectors (the QuantumStatesCollection
    // idiom) -- anonymous Type(arguments) constructor calls do not
    // validate (the pilot accepts behavior invocations only).
    attribute phiPlusElement : ComplexLinearAlgebraFunctions::Vector {
        :>> c =
            (rect(1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0),
             rect(0.0, 0.0), rect(1.0 / sqrt(2.0), 0.0));            // = Phi+
    }
    attribute phiMinusElement : ComplexLinearAlgebraFunctions::Vector {
        :>> c =
            (rect(1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0),
             rect(0.0, 0.0), rect(-1.0 / sqrt(2.0), 0.0));           // = Phi-
    }
    attribute psiPlusElement : ComplexLinearAlgebraFunctions::Vector {
        :>> c =
            (rect(0.0, 0.0), rect(1.0 / sqrt(2.0), 0.0),
             rect(1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0));            // = Psi+
    }
    attribute psiMinusElement : ComplexLinearAlgebraFunctions::Vector {
        :>> c =
            (rect(0.0, 0.0), rect(1.0 / sqrt(2.0), 0.0),
             rect(-1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0));           // = Psi-
    }

    attribute bellBasis : QuantumSystemsBase::Basis {
        :>> dimension = 4;
        :>> members =
            (phiPlusElement, phiMinusElement, psiPlusElement, psiMinusElement);
    }

    // ONE of the Bell states -- Phi+, written in ITS OWN basis:
    // position 1 carries the whole description (coefficient 1), the
    // rest zero -- canonical by construction. The SAME physical state
    // over the two-qubit computational basis is the library's
    // QuantumStatesCollection::phiPlusState -- one ray, two writings.
    attribute phiPlus : QuantumSystemsBase::QuantumState {
        :>> basis = bellBasis;
        :>> coefficients =
            (rect(1.0, 0.0), rect(0.0, 0.0),
             rect(0.0, 0.0), rect(0.0, 0.0));
    }

    // the entanglement seed: |+>|0> -- a PRODUCT state (one writing)
    attribute plusZero : QuantumSystemsBase::QuantumState {
        :>> basis = QuantumStatesCollection::zzBasis;
        :>> coefficients =
            (rect(1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0),
             rect(1.0 / sqrt(2.0), 0.0), rect(0.0, 0.0));
    }

    // T|+> in the xBasis frame: (cos(pi/8), -i sin(pi/8)) -- named
    // (see the tOnStatePlus note below) and kernel-verified.
    attribute tOnPlusResult : QuantumSystemsBase::QuantumState {
        :>> basis = QuantumStatesCollection::xBasis;
        :>> coefficients =
            (rect(cos(pi / 8.0), 0.0), rect(0.0, -sin(pi / 8.0)));
    }

    // ═══ gate flows (COMPLETED by the M2M) ══════════════════════════
    // One flow, one calc usage specializing the library's
    // QuantumSystemsBase::ApplyUnitary; the operation binds a QuantumOperatorsCollection
    // unitary, the inputs/outputs bind QuantumStatesCollection named states (the
    // kernel ray-matches across frames). Declared directly in this
    // package -- no per-flow wrapper packages.

    calc hOnZero : QuantumSystemsBase::ApplyUnitary {
        in attribute :>> operation = QuantumOperatorsCollection::hadamard;
        in :>> InitialQuantumState = QuantumStatesCollection::zeroState;
        return OutputQuantumState = QuantumStatesCollection::plusState;
    }

    calc hOnMinus : QuantumSystemsBase::ApplyUnitary {
        in attribute :>> operation = QuantumOperatorsCollection::hadamard;
        in :>> InitialQuantumState = QuantumStatesCollection::minusState;
        return OutputQuantumState = QuantumStatesCollection::oneState;
    }

    calc tOnStatePlus : QuantumSystemsBase::ApplyUnitary {
        in attribute :>> operation = QuantumOperatorsCollection::piOverEight;
        in :>> InitialQuantumState = QuantumStatesCollection::plusState;
        // T|+> has no named library state: this named state is the
        // result in the input state's own frame (xBasis) per sameFrame
        // -- named, because anonymous Type(arguments) constructions do
        // not validate (the pilot accepts behavior invocations only).
        return OutputQuantumState = tOnPlusResult;
    }

    calc tOnOne : QuantumSystemsBase::ApplyUnitary {
        in attribute :>> operation = QuantumOperatorsCollection::piOverEight;
        in :>> InitialQuantumState = QuantumStatesCollection::oneState;
        // T|1> = e^{i pi/4} |1> -- the same ray, canonicalized back
        // to the named state.
        return OutputQuantumState = QuantumStatesCollection::oneState;
    }

    calc cnotOnTen : QuantumSystemsBase::ApplyUnitary {
        in attribute :>> operation = QuantumOperatorsCollection::cnot;
        in :>> InitialQuantumState = QuantumStatesCollection::oneZeroState;
        return OutputQuantumState = QuantumStatesCollection::oneOneState;
    }

    calc cnotOnEleven : QuantumSystemsBase::ApplyUnitary {
        in attribute :>> operation = QuantumOperatorsCollection::cnot;
        in :>> InitialQuantumState = QuantumStatesCollection::oneOneState;
        return OutputQuantumState = QuantumStatesCollection::oneZeroState;
    }

    calc bellPrep : QuantumSystemsBase::ApplyUnitary {
        in attribute :>> operation = QuantumOperatorsCollection::cnot;
        in :>> InitialQuantumState = plusZero;
        return OutputQuantumState = phiPlus;
    }
}
