// The utility layer: the actions of quantum operators on quantum
// states, generalised. Standalone library package -- every reference
// is fully qualified inline.
//
// Layering (top to bottom):
//   QuantumSystemsBase::ApplyQuantumOperator   the most general action (it lives in
//                       the Quantum core): operation is ANY
//                       QuantumSystemsBase::QuantumOperator -- unitary or not. Only
//                       the space match (domainCoherent) is asserted.
//   QuantumSystemsBase::ApplyUnitary :> ApplyQuantumOperator
//                       narrows the operator (attribute :>> operation :
//                       QuantumSystemsBase::UnitaryOperator) and adds the norm/frame
//                       contract (sameFrame, normPreserved).
//   UnitaryI ... UnitaryFredkin
//                       the series: one def per QuantumOperatorsCollection unitary,
//                       each binding exactly one instance.
//   TensorStates
//                       the combining primitive (decision #108,
//                       HQS-037): the tensor product of two or more
//                       states into ONE joint state. The utility
//                       layer's input convention is a SINGLE
//                       QuantumState per calc -- multi-subsystem
//                       inputs combine FIRST, then any utility
//                       applies. (The fused combine-and-apply form
//                       ApplyUnitaryOnSubsystems, HQS-034, is
//                       retired.)
//   Measurement, SelectiveMeasurement
//                       siblings of the unitary branch, NOT refinements
//                       of it: their operators are the plain-matrix
//                       projectors (see QuantumOperatorsCollection), and the norm
//                       DROP they cause IS the Born probability -- so the
//                       unitary contract must not be inherited.
//                       Measurement returns the probability of the
//                       observed outcome; SelectiveMeasurement returns
//                       the post-measurement state (Lueders rule).
//   MeasureZ/X/Y (+ ...Post)
//                       the series: the z, x and y projector sets.
//   QuantumOperationFlow
//                       the composite layer: a sequential composition
//                       of utility steps over ONE QuantumState at a
//                       time (decision #110, HQS-039) --
//                       GenerateBellState is the first concrete flow.
//
// Custom calcs bind any operator through the matching base, always by
// REDEFINITION (attribute :>> ... = ...), never redeclaration:
//
//     calc def MyGate :> QuantumSystemsBase::ApplyUnitary {  // custom UNITARY calc def
//         attribute :>> operation = myOperator;
//     }
//     calc myGateOn : QuantumSystemsBase::ApplyUnitary {     // custom UNITARY calc use
//         attribute :>> operation = myOperator;
//     }
//     calc def MyNoise :> QuantumSystemsBase::ApplyQuantumOperator { // NON-unitary:
//         attribute :>> operation = myK;          // any QuantumSystemsBase::QuantumOperator
//     }
//     calc pair : TensorStates {              // combine FIRST: two
//         in subsystemStates = (plusState, zeroState);   // states in,
//     }                                          // ONE joint state out
//     -- the operator itself is a def specializing QuantumOperator (its
//     -- operatorMatrix : ComplexLinearAlgebraFunctions::Matrix is inherited):
//     attribute def MyKraus :> QuantumSystemsBase::QuantumOperator;
//     attribute myK : MyKraus { :>> operatorMatrix = myKMatrix; }
//
//     calc def MyMeas :> Measurement {         // custom measurement
//         attribute :>> projectors = (p1, p2);
//     }
//
// CONSTRAINT LAYERING (see ComplexLinearAlgebraFunctions): the model STATES the
// contract, Python (pytools/kernel.py, via the M2M binding) owns the
// linear algebra and realizes each calc.
//
// Multi-qubit order (see QuantumOperatorsCollection): the first qubit(s) are
// the control(s), the last one the target; Kronecker order
// |00>, |01>, |10>, |11>, ...

library package QuantumOperatorsCollectionFunctions {
    // ---------- one qubit ----------------------------------------------

    calc def UnitaryI :> QuantumSystemsBase::ApplyUnitary {
        doc /* the identity action: OutputQuantumState IS
                InitialQuantumState (I . psi = psi) -- the neutral
                action of the series. */
        in attribute :>> operation = QuantumOperatorsCollection::identity;
    }

    calc def UnitaryX :> QuantumSystemsBase::ApplyUnitary {
        doc /* the Pauli X action -- the bit flip: |0> -> |1>,
                |1> -> |0>; |+> and |-> are its eigenstates (eigenvalues
                +1, -1). */
        in attribute :>> operation = QuantumOperatorsCollection::pauliX;
    }

    calc def UnitaryY :> QuantumSystemsBase::ApplyUnitary {
        doc /* the Pauli Y action -- the bit flip with a phase:
                |0> -> i|1>, |1> -> -i|0> (the bit flip up to a global
                phase); |+i> and |-i> are its eigenstates (eigenvalues
                +1, -1). */
        in attribute :>> operation = QuantumOperatorsCollection::pauliY;
    }

    calc def UnitaryZ :> QuantumSystemsBase::ApplyUnitary {
        doc /* the Pauli Z action -- the phase flip: |0> -> |0>,
                |1> -> -|1>; swaps plusState and minusState. */
        in attribute :>> operation = QuantumOperatorsCollection::pauliZ;
    }

    calc def UnitaryH :> QuantumSystemsBase::ApplyUnitary {
        doc /* the Hadamard action: |0> -> |+>, |1> -> |->,
                |+> -> |0>, |-> -> |1> -- interchanges the z and x basis
                views (QuantumStates::zeroState ->
                QuantumStates::plusState). */
        in attribute :>> operation = QuantumOperatorsCollection::hadamard;
    }

    calc def UnitaryS :> QuantumSystemsBase::ApplyUnitary {
        doc /* the phase action: |1> gains phase pi/2 (|0> fixed):
                |+> -> |+i>, |-> -> |-i>. S . S is the Pauli Z action. */
        in attribute :>> operation = QuantumOperatorsCollection::phase;
    }

    calc def UnitaryT :> QuantumSystemsBase::ApplyUnitary {
        doc /* the pi/8 action: |1> gains phase pi/4 (|0> fixed).
                T . T is the phase action; the Clifford gates plus T are
                universal for quantum computation. */
        in attribute :>> operation = QuantumOperatorsCollection::piOverEight;
    }

    calc def UnitarySqrtX :> QuantumSystemsBase::ApplyUnitary {
        doc /* the square root of NOT: applied twice, the Pauli X
                action. */
        in attribute :>> operation = QuantumOperatorsCollection::sqrtX;
    }

    // ---------- two qubits ---------------------------------------------

    calc def UnitaryCNOT :> QuantumSystemsBase::ApplyUnitary {
        doc /* the controlled-NOT action, control = first qubit:
                |00> and |01> fixed, |10> -> |11>, |11> -> |10> --
                entangling: a Hadamard on the first qubit and then this
                action prepares phiPlusState from zeroZeroState.
                InitialQuantumState is a two-qubit state (e.g. written
                in QuantumStates::zzBasis). */
        in attribute :>> operation = QuantumOperatorsCollection::cnot;
    }

    calc def UnitaryCZ :> QuantumSystemsBase::ApplyUnitary {
        doc /* the controlled-Z action, control = first qubit:
                |11> -> -|11>, the other computational states fixed;
                symmetric in its two qubits. InitialQuantumState is a
                two-qubit state. */
        in attribute :>> operation = QuantumOperatorsCollection::cz;
    }

    calc def UnitarySWAP :> QuantumSystemsBase::ApplyUnitary {
        doc /* the exchange action: |01> -> |10>, |10> -> |01>,
                |00> and |11> fixed. InitialQuantumState is a two-qubit
                state. */
        in attribute :>> operation = QuantumOperatorsCollection::swap;
    }

    calc def UnitaryISWAP :> QuantumSystemsBase::ApplyUnitary {
        doc /* the swap-with-phase action: |01> -> i|10>,
                |10> -> i|01>, |00> and |11> fixed.
                InitialQuantumState is a two-qubit state. */
        in attribute :>> operation = QuantumOperatorsCollection::iswap;
    }

    calc def UnitarySqrtSWAP :> QuantumSystemsBase::ApplyUnitary {
        doc /* the square root of the exchange: applied twice, the
                swap action. InitialQuantumState is a two-qubit state. */
        in attribute :>> operation = QuantumOperatorsCollection::sqrtSwap;
    }

    // ---------- three qubits -------------------------------------------

    calc def UnitaryToffoli :> QuantumSystemsBase::ApplyUnitary {
        doc /* the controlled-controlled-NOT action, controls = the
                first two qubits: |110> -> |111>, |111> -> |110>, the
                six other computational states fixed.
                InitialQuantumState is a three-qubit state (e.g. written
                in QuantumStates::zzzBasis). */
        in attribute :>> operation = QuantumOperatorsCollection::toffoli;
    }

    calc def UnitaryFredkin :> QuantumSystemsBase::ApplyUnitary {
        doc /* the controlled exchange action, control = first qubit:
                |101> -> |110>, |110> -> |101>, the six other
                computational states fixed. InitialQuantumState is a
                three-qubit state. */
        in attribute :>> operation = QuantumOperatorsCollection::fredkin;
    }

    // ---------- combining states ----------------------------------------
    // Decision #108 (HQS-037): every utility consumes ONE QuantumState.
    // Multi-subsystem inputs enter through TensorStates; the fused
    // combine-and-apply form (ApplyUnitaryOnSubsystems, HQS-034) is
    // retired -- combine, then apply.

    calc def TensorStates {
        doc /* the tensor product: combines the participating states
                into ONE joint state -- subsystem k pairs with
                subsystemStates[k] (1-based, leftmost = first). The
                output frame is the composite of the input frames left
                to right (ComplexLinearAlgebraFunctions::tensorBasis), the
                Kronecker order pinned in QuantumOperatorsCollection. The output
                is generally NOT a product state -- combining
                plusState and zeroState yields exactly the input of
                the entangling CNOT action -- it is ONE QuantumState
                like any other, which is the point: every utility
                consumes a single InitialQuantumState.
                Kernel-realized. */
        in subsystemStates : QuantumSystemsBase::QuantumState[2..*] ordered;
        return JointQuantumState : QuantumSystemsBase::QuantumState;
        assert constraint dimensionProduct {
            doc /* dimension is multiplicative over the tensor
                 product. */
            IntegerFunctions::product(subsystemStates.basis.dimension)
                == JointQuantumState.basis.dimension }
        assert constraint inputsNormalised {
            doc /* each input satisfies the QuantumState law; the
                 joint norm is multiplicative. Algebraic check is
                 kernel-realized. */
            subsystemStates->ControlFunctions::forAll { in s : QuantumSystemsBase::QuantumState;
                ComplexLinearAlgebraFunctions::isNormalised(s.coefficients) } }
    }

    // ---------- composite actions (flows) -------------------------------
    // The layer above the action families: a flow is a SEQUENCE of
    // utility steps, one QuantumState at a time (decision #110,
    // HQS-039). Unlike the action families, a flow declares its OWN
    // named inputs -- it is a sibling layer, not a refinement
    // (HQS-034's lesson).

    abstract calc def QuantumOperationFlow {
        doc /* a sequential composition of utility actions: the body
                binds intermediate states step by step, each step a
                QuantumUtility call (UnitaryX, TensorStates, ...),
                until the flow's `return` binds the output. The step
                discipline: every step consumes ONE QuantumState and
                produces ONE QuantumState -- combine first, then apply
                (decision #108). Steps execute in the body's member
                order. The flow declares its own named inputs; the
                inherited return is the ONLY family member the body
                binds (SSM081). Each step is gated by its own family's
                contract; the flow adds the output law below.
                Engine-realized step by step (realize_flow,
                HQS-038). */
        return OutputQuantumState : QuantumSystemsBase::QuantumState;
        assert constraint outputNormalised {
            doc /* the flow's own physics claim: the output satisfies
                 the QuantumState law. Algebraic check is
                 kernel-realized (each step is gated by its family). */
            ComplexLinearAlgebraFunctions::isNormalised(OutputQuantumState.coefficients) }
    }

    // ---------- measurement --------------------------------------------
    // Siblings of the unitary branch: the projectors are plain matrices
    // and the norm drop is the Born probability, so the unitary
    // contract must not be inherited. Exactly one return per calc def
    // splits the two measurement semantics:
    //   Measurement          the Born probability of the observed outcome
    //   SelectiveMeasurement the post-measurement state (Lueders rule)

    abstract calc def Measurement {
        doc /* the Born probability of outcome: p_outcome =
                || P_outcome . InitialQuantumState ||^2 -- the norm the
                projection drops. `projectors` is the outcome set (an
                ordered set of complete projectors, outcome k pairs with
                projectors[k], 1-based); `outcome` names the observed
                one. The post-measurement state is the
                SelectiveMeasurement calc. Kernel-realized. */
        attribute projectors : ComplexLinearAlgebraFunctions::Matrix[2..*] ordered;
        in outcome : ScalarValues::Integer;
        in InitialQuantumState : QuantumSystemsBase::QuantumState;
        return MeasurementProbability : ScalarValues::Real;
        assert constraint domainCoherent {
            doc /* every projector of the set acts on exactly the
                 state's space. */
            projectors->ControlFunctions::forAll { in p : ComplexLinearAlgebraFunctions::Matrix;
                SequenceFunctions::size(p.columns) == InitialQuantumState.basis.dimension }
        }
        assert constraint outcomeInRange {
            doc /* the outcome names a projector of the set. */
            outcome >= 1 and outcome <= SequenceFunctions::size(projectors)
        }
        assert constraint complete {
            doc /* the outcome set is complete: the projectors sum to
                 the identity. Algebraic check is kernel-realized. */
            ComplexLinearAlgebraFunctions::completesToIdentity(projectors)
        }
    }

    abstract calc def SelectiveMeasurement {
        doc /* the selective form: the post-measurement state for the
                observed outcome -- the Lueders rule psi' =
                P_outcome . InitialQuantumState / sqrt(p_outcome),
                normalised as the QuantumState laws require (p_outcome
                is the Measurement calc's result). Same outcome set and
                contract as Measurement. Kernel-realized. */
        attribute projectors : ComplexLinearAlgebraFunctions::Matrix[2..*] ordered;
        in outcome : ScalarValues::Integer;
        in InitialQuantumState : QuantumSystemsBase::QuantumState;
        return OutputQuantumState : QuantumSystemsBase::QuantumState;
        assert constraint domainCoherent {
            doc /* every projector of the set acts on exactly the
                 state's space. */
            projectors->ControlFunctions::forAll { in p : ComplexLinearAlgebraFunctions::Matrix;
                SequenceFunctions::size(p.columns) == InitialQuantumState.basis.dimension }
        }
        assert constraint outcomeInRange {
            doc /* the outcome names a projector of the set. */
            outcome >= 1 and outcome <= SequenceFunctions::size(projectors)
        }
        assert constraint complete {
            doc /* the outcome set is complete: the projectors sum to
                 the identity. Algebraic check is kernel-realized. */
            ComplexLinearAlgebraFunctions::completesToIdentity(projectors)
        }
    }

    calc def MeasureZ :> Measurement {
        doc /* computational-basis measurement: outcome 1 reads |0>,
                outcome 2 reads |1>. */
        attribute :>> projectors = (QuantumOperatorsCollection::zeroProjector, QuantumOperatorsCollection::oneProjector);
    }

    calc def MeasureX :> Measurement {
        doc /* Hadamard-basis measurement: outcome 1 reads |+>,
                outcome 2 reads |->. */
        attribute :>> projectors = (QuantumOperatorsCollection::plusProjector, QuantumOperatorsCollection::minusProjector);
    }

    calc def MeasureY :> Measurement {
        doc /* circular-basis measurement: outcome 1 reads |+i>,
                outcome 2 reads |-i>. */
        attribute :>> projectors = (QuantumOperatorsCollection::plusIProjector, QuantumOperatorsCollection::minusIProjector);
    }

    calc def MeasureZPost :> SelectiveMeasurement {
        doc /* computational-basis measurement, selective form: the
                post-measurement state after reading outcome 1 (|0>) or
                outcome 2 (|1>). */
        attribute :>> projectors = (QuantumOperatorsCollection::zeroProjector, QuantumOperatorsCollection::oneProjector);
    }

    calc def MeasureXPost :> SelectiveMeasurement {
        doc /* Hadamard-basis measurement, selective form. */
        attribute :>> projectors = (QuantumOperatorsCollection::plusProjector, QuantumOperatorsCollection::minusProjector);
    }

    calc def MeasureYPost :> SelectiveMeasurement {
        doc /* circular-basis measurement, selective form. */
        attribute :>> projectors = (QuantumOperatorsCollection::plusIProjector, QuantumOperatorsCollection::minusIProjector);
    }

}
