library package Operations {

    calc def ApplyQuantumOperator {
        in attribute operatorMatrix : Operators::QuantumOperator [1];
        in attribute inputState : QStates::QuantumState [1];
        return outputState : QStates::QuantumState [1];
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
        return jointState : QStates::JointQuantumState;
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
        return outputState : QStates::QuantumState;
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
}
