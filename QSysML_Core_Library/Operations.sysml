library package Operations {

    calc def ApplyQuantumOperator {
        in attribute operatorMatrix : Operators::QuantumOperator [1];
        in attribute inputState : QStates::QuantumState [1];
        return outputState : QStates::QuantumState =
            new QStates::QuantumState(
                basis = inputState.basis,
                coefficients = ComplexLinearAlgebra::matrixVectorMultiplication(
                    QStates::inBasis(operatorMatrix.operatorMatrix as ComplexLinearAlgebra::SquareMatrix, inputState.basis),
                    inputState.stateVector).c);
                    
        assert constraint domainCoherent {
            doc /* the operator acts on the state's space. */
            operatorMatrix.operatorMatrix.rowCount == inputState.basis.dimension
        }
        assert constraint sameBasis {
            doc /* the result is written in the input state's basis. */
            outputState.basis == inputState.basis
        }
        assert constraint evolution {
            doc
            /* |psi'> = A |psi>, with A rewritten in the state's basis
             * (QStates::inBasis, B-dagger A B). */
            outputState.stateVector == ComplexLinearAlgebra::matrixVectorMultiplication(
                QStates::inBasis(operatorMatrix.operatorMatrix as ComplexLinearAlgebra::SquareMatrix, inputState.basis),
                inputState.stateVector)
        }
    }

    calc def stateNormsEqual {
        doc
        /* true iff the two states carry equal coefficient
         * norms -- frame-invariant (basis change preserves it).
         * Realised with normsEqual on the two state vectors. */
        in firstState : QStates::QuantumState;
        in secondState : QStates::QuantumState;
        return result : ScalarValues::Boolean =
            ComplexLinearAlgebra::normsEqual((firstState.stateVector, secondState.stateVector));
    }

    calc def ApplyUnitary :> ApplyQuantumOperator {
        doc
        /* the unitary refinement: op is a
         * UnitaryOperator, so the state's norm is
         * preserved and -- by the contract default -- the result
         * is expressed in the input state's own frame. Adds
         * sameFrame and normPreserved to the inherited
         * domainCoherent. Kernel-realized. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator;
        assert constraint normPreserved {
            doc
            /* the evolution postulate, stated explicitly; implied
             * by the QuantumState type laws on both ends, but
             * asserted here as the utility's own physics claim.
             * Algebraic check is kernel-realized. */
            stateNormsEqual(outputState, inputState)
        }
    }

    calc def UnitaryI :> ApplyUnitary {
        doc
        /* the identity action: outputState IS
         * inputState (I . psi = psi) -- the neutral
         * action of the series. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::identity;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryX :> ApplyUnitary {
        doc
        /* the Pauli X action -- the bit flip: |0> -> |1>,
         * |1> -> |0>; |+> and |-> are its eigenstates (eigenvalues
         * +1, -1). */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::pauliX;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryY :> ApplyUnitary {
        doc
        /* the Pauli Y action -- the bit flip with a phase:
         * |0> -> i|1>, |1> -> -i|0> (the bit flip up to a global
         * phase); |+i> and |-i> are its eigenstates (eigenvalues
         * +1, -1). */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::pauliY;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryZ :> ApplyUnitary {
        doc
        /* the Pauli Z action -- the phase flip: |0> -> |0>,
         * |1> -> -|1>; swaps plusState and minusState. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::pauliZ;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryH :> ApplyUnitary {
        doc
        /* the Hadamard action: |0> -> |+>, |1> -> |->,
         * |+> -> |0>, |-> -> |1> -- interchanges the z and x basis
         * views (QuantumStates::zeroState ->
         * QuantumStates::plusState). */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::hadamard;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryS :> ApplyUnitary {
        doc
        /* the phase action: |1> gains phase pi/2 (|0> fixed):
         * |+> -> |+i>, |-> -> |-i>. S . S is the Pauli Z action. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::phase;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryT :> ApplyUnitary {
        doc
        /* the pi/8 action: |1> gains phase pi/4 (|0> fixed).
         * T . T is the phase action; the Clifford gates plus T are
         * universal for quantum computation. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::piOverEight;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitarySqrtX :> ApplyUnitary {
        doc
        /* the square root of NOT: applied twice, the Pauli X
         * action. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::sqrtX;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryCNOT :> ApplyUnitary {
        doc
        /* the controlled-NOT action, control = first qubit:
         * |00> and |01> fixed, |10> -> |11>, |11> -> |10> --
         * entangling: a Hadamard on the first qubit and then this
         * action prepares phiPlusState from zeroZeroState.
         * inputState is a two-qubit state (e.g. written
         * in QuantumStates::zzBasis). */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::cnot;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryCZ :> ApplyUnitary {
        doc
        /* the controlled-Z action, control = first qubit:
         * |11> -> -|11>, the other computational states fixed;
         * symmetric in its two qubits. inputState is a
         * two-qubit state. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::cz;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitarySWAP :> ApplyUnitary {
        doc
        /* the exchange action: |01> -> |10>, |10> -> |01>,
         * |00> and |11> fixed. inputState is a two-qubit
         * state. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::swap;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryISWAP :> ApplyUnitary {
        doc
        /* the swap-with-phase action: |01> -> i|10>,
         * |10> -> i|01>, |00> and |11> fixed.
         * inputState is a two-qubit state. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::iswap;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitarySqrtSWAP :> ApplyUnitary {
        doc
        /* the square root of the exchange: applied twice, the
         * swap action. inputState is a two-qubit state. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::sqrtSwap;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryToffoli :> ApplyUnitary {
        doc
        /* the controlled-controlled-NOT action, controls = the
         * first two qubits: |110> -> |111>, |111> -> |110>, the
         * six other computational states fixed.
         * inputState is a three-qubit state (e.g. written
         * in QuantumStates::zzzBasis). */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::toffoli;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryFredkin :> ApplyUnitary {
        doc
        /* the controlled exchange action, control = first qubit:
         * |101> -> |110>, |110> -> |101>, the six other
         * computational states fixed. inputState is a
         * three-qubit state. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::fredkin;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def TensorStates {
        doc
        /* the tensor product: combines the participating states
         * into ONE joint state -- subsystem k pairs with
         * subsystemStates[k] (1-based, leftmost = first). The
         * output frame is the composite of the input frames left
         * to right (QStates::formulateTensorBasis), the
         * Kronecker order pinned in Operators. The output
         * is generally NOT a product state -- combining
         * plusState and zeroState yields exactly the input of
         * the entangling CNOT action -- it is ONE QuantumState
         * like any other, which is the point: every utility
         * consumes a single inputState.
         * Kernel-realized. */
        in subsystemStates : QStates::QuantumState [2..*] ordered;
        return jointState : QStates::JointQuantumState =
            new QStates::JointQuantumState(
                basis = QStates::formulateTensorBasis(subsystemStates.basis),
                coefficients = ComplexLinearAlgebra::vectorTensorProduct(subsystemStates.stateVector).c);
        assert constraint dimensionProduct {
            doc
            /* dimension is multiplicative over the tensor
             * product. */
            IntegerFunctions::product(subsystemStates.basis.dimension) == jointState.basis.dimension
        }
        assert constraint inputsNormalised {
            doc
            /* each input satisfies the QuantumState law; the
             * joint norm is multiplicative. Algebraic check is
             * kernel-realized. */
            subsystemStates->ControlFunctions::forAll {
                in s : QStates::QuantumState;
                QStates::isState(s.stateVector, s.basis)
            }
        }
        assert constraint factorsMatch {
            doc /* the joint basis is built from the input bases, in order. */
            jointState.basis.factors == subsystemStates.basis
        }
        assert constraint productVector {
            doc
            /* |psi_1> (x) ... (x) |psi_k>: the joint coefficients are
             * the Kronecker product of the inputs' coefficients. */
            jointState.stateVector == ComplexLinearAlgebra::vectorTensorProduct(subsystemStates.stateVector)
        }
    }
    abstract calc def QuantumOperationFlow {
        doc
        /* a sequential composition of utility actions: the body
         * binds intermediate states step by step, each step a
         * QuantumUtility call (UnitaryX, TensorStates, ...),
         * until the flow's `return` binds the output. The step
         * discipline: every step consumes ONE QuantumState and
         * produces ONE QuantumState -- combine first, then apply
         * (decision #108). Steps execute in the body's member
         * order. The flow declares its own named inputs; the
         * inherited return is the ONLY family member the body
         * binds (SSM081). Each step is gated by its own family's
         * contract; the flow adds the output law below.
         * Engine-realized step by step (realize_flow,
         * HQS-038). */
        return outputState : QStates::QuantumState;
        assert constraint outputNormalised {
            doc
            /* the flow's own physics claim: the output satisfies
             * the QuantumState law. Algebraic check is
             * kernel-realized (each step is gated by its family). */
            QStates::isState(outputState.stateVector, outputState.basis)
        }
    }
    abstract calc def Measurement {
        doc
        /* the Born probability of outcome: p_outcome =
         * || P_outcome . inputState ||^2 -- the norm the
         * projection drops. `outcomeProjectors` is the outcome set (an
         * ordered set of complete projectors, outcome k pairs with
         * outcomeProjectors[k], 1-based); `outcomeIndex` names the observed
         * one. The post-measurement state is the
         * SelectiveMeasurement calc. Kernel-realized. */
        attribute outcomeProjectors : ComplexLinearAlgebra::ProjectorMatrix [2..*] ordered;
        in outcomeIndex : ScalarValues::Integer;
        in inputState : QStates::QuantumState;
        return outcomeProbability : ScalarValues::Real = ComplexFunctions::re(
            ComplexLinearAlgebra::expectationValue(inputState.stateVector,
                QStates::inBasis(outcomeProjectors#(outcomeIndex) as ComplexLinearAlgebra::SquareMatrix, inputState.basis)));
        assert constraint domainCoherent {
            doc
            /* every projector of the set acts on exactly the
             * state's space. */
            outcomeProjectors->ControlFunctions::forAll {
                in p : ComplexLinearAlgebra::ProjectorMatrix;
                p.dimension == inputState.basis.dimension
            }
        }
        assert constraint outcomeInRange {
            doc /* the outcomeIndex names a projector of the set. */
            outcomeIndex >= 1 and outcomeIndex <= SequenceFunctions::size(outcomeProjectors)
        }
        assert constraint complete {
            doc
            /* the outcome set is complete: the projectors sum to
             * the identity. Algebraic check is kernel-realized. */
            ComplexLinearAlgebra::completesToIdentity(outcomeProjectors)
        }
    }
    abstract calc def SelectiveMeasurement {
        doc
        /* the selective form: the post-measurement state for the
         * observed outcome -- the Lueders rule psi' =
         * P_outcome . inputState / sqrt(p_outcome),
         * normalised as the QuantumState laws require (p_outcome
         * is the Measurement calc's result). Same outcome set and
         * contract as Measurement. Kernel-realized. */
        attribute outcomeProjectors : ComplexLinearAlgebra::ProjectorMatrix [2..*] ordered;
        in outcomeIndex : ScalarValues::Integer;
        in inputState : QStates::QuantumState;
        return outputState : QStates::QuantumState =
            new QStates::QuantumState(
                basis = inputState.basis,
                coefficients = ComplexLinearAlgebra::normalise(
                    ComplexLinearAlgebra::matrixVectorMultiplication(
                        QStates::inBasis(outcomeProjectors#(outcomeIndex) as ComplexLinearAlgebra::SquareMatrix, inputState.basis),
                        inputState.stateVector)).c);
        assert constraint luedersRule {
            doc
            /* |psi'> = P_outcome |psi> / ||P_outcome |psi>||, in the
             * input state's basis. */
            outputState.basis == inputState.basis and
            outputState.stateVector == ComplexLinearAlgebra::normalise(
                ComplexLinearAlgebra::matrixVectorMultiplication(
                    QStates::inBasis(outcomeProjectors#(outcomeIndex) as ComplexLinearAlgebra::SquareMatrix, inputState.basis),
                    inputState.stateVector))
        }
        assert constraint domainCoherent {
            doc
            /* every projector of the set acts on exactly the
             * state's space. */
            outcomeProjectors->ControlFunctions::forAll {
                in p : ComplexLinearAlgebra::ProjectorMatrix;
                p.dimension == inputState.basis.dimension
            }
        }
        assert constraint outcomeInRange {
            doc /* the outcomeIndex names a projector of the set. */
            outcomeIndex >= 1 and outcomeIndex <= SequenceFunctions::size(outcomeProjectors)
        }
        assert constraint complete {
            doc
            /* the outcome set is complete: the projectors sum to
             * the identity. Algebraic check is kernel-realized. */
            ComplexLinearAlgebra::completesToIdentity(outcomeProjectors)
        }
    }
    calc def MeasureZ :> Measurement {
        doc
        /* computational-basis measurement: outcome 1 reads |0>,
         * outcome 2 reads |1>. */
        attribute :>> outcomeProjectors = (Operators::zeroProjector, Operators::oneProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def MeasureX :> Measurement {
        doc
        /* Hadamard-basis measurement: outcome 1 reads |+>,
         * outcome 2 reads |->. */
        attribute :>> outcomeProjectors = (Operators::plusProjector, Operators::minusProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def MeasureY :> Measurement {
        doc
        /* circular-basis measurement: outcome 1 reads |+i>,
         * outcome 2 reads |-i>. */
        attribute :>> outcomeProjectors = (Operators::plusIProjector, Operators::minusIProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def MeasureZPost :> SelectiveMeasurement {
        doc
        /* computational-basis measurement, selective form: the
         * post-measurement state after reading outcome 1 (|0>) or
         * outcome 2 (|1>). */
        attribute :>> outcomeProjectors = (Operators::zeroProjector, Operators::oneProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def MeasureXPost :> SelectiveMeasurement {
        doc /* Hadamard-basis measurement, selective form. */
        attribute :>> outcomeProjectors = (Operators::plusProjector, Operators::minusProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def MeasureYPost :> SelectiveMeasurement {
        doc /* circular-basis measurement, selective form. */
        attribute :>> outcomeProjectors = (Operators::plusIProjector, Operators::minusIProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
}
