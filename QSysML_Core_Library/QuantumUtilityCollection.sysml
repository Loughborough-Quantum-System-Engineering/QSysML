library package QuantumUtilityCollection {
    public import QuantumSystemsBase::**;
    abstract attribute def PureState :> QuantumState {
        doc
        /* Pure state, represented by a complex vector (3.2.7 Note 1, 3.2.11 Note 1).
         * The state is known exactly and is one single state vector. */
    }
    abstract attribute def MixedState :> QuantumState {
        doc
        /* Non-pure, or mixed, state (3.2.7 Note 1, 3.2.11 Note 1). Statistical mixture of distinct pure states that cannot be written
         * as a single state vector, so it can only be represented by a density operator in the complex Hilbert space. */
    }
    abstract part def JointQuantumSystem :> QuantumSystem {
        ref part subsystems : QuantumSystem [2..*];
        attribute entanglement : QuantumEntanglement [0..1];
        constraint {
            quantumState.basis.dimension == IntegerFunctions::product(subsystems.quantumState.basis.dimension)
        }
    }
    attribute def CompositeQuantumState :> QuantumState {
        doc /* Quantum state with tensor basis or multi qubits basis */
        attribute :>> basis : TensorBasis;
        attribute EntangledState = ComplexLinearAlgebraFunctions::isEntangledState(theCoefficients = coefficients, theCut = basis);
    }
    attribute def UnitaryOperator :> QuantumOperator {
        attribute :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix;
        attribute subsystemDimensions : ScalarValues::Positive [1..*] ordered;
        /* the factor structure: subsystem k's Hilbert-space dimension,
         * subsystem 1 leftmost in the Kronecker order. One entry = the
         * operator acts on one subsystem jointly (no cut recorded);
         * (2, 2) = two qubit subsystems; (3, 2) = qutrit control,
         * qubit target. Dimension is multiplicative over the tensor
         * product, so the product is the operator's dimension. */
        assert constraint factorsSpanTheSpace {
            IntegerFunctions::product(subsystemDimensions) == SequenceFunctions::size(operatorMatrix.columns)
        }
    }
    abstract calc def ApplyUnitary :> ApplyQuantumOperator {
        doc
        /* the unitary refinement: op is a
         * UnitaryOperator, so the state's norm is
         * preserved and -- by the contract default -- the result
         * is expressed in the input state's own frame. Adds
         * sameFrame and normPreserved to the inherited
         * domainCoherent. Kernel-realized. */
        in attribute :>> operatorMatrix : UnitaryOperator;
        assert constraint normPreserved {
            doc
            /* the evolution postulate, stated explicitly; implied
             * by the QuantumState type laws on both ends, but
             * asserted here as the utility's own physics claim.
             * Algebraic check is kernel-realized. */
            ComplexLinearAlgebraFunctions::stateNormsEqual(outputState, inputState)
        }
    }
    item def Qubit :> Qudit {
        doc /* Qubit (3.3.3). Two basis states, smallest unit of quantum information. */
        constant attribute :>> d = 2;
        constant attribute :>> basisStates [2];
        constraint {
            ComplexLinearAlgebraFunctions::isNormalised(quantumState.coefficients)
        }
    }
    item def Qutrit :> Qudit {
        doc /* Qutrit. No entry of its own, named in a Note to 3.3.4. */
        constant attribute :>> d = 3;
        constant attribute :>> basisStates [3];
        constraint {
            ComplexLinearAlgebraFunctions::isNormalised(quantumState.coefficients)
        }
    }
    attribute def TensorBasis :> Basis {
        doc
        /* a basis PROVEN to be the tensor product of two factor
         * bases -- the subsystem cut is queryable data, not a
         * convention. Position p (1-based) = (i-1) *
         * right.dimension + j: element i of left tensored with
         * element j of right. Produced by
         * ComplexLinearAlgebraFunctions::tensorBasis. */
        attribute left : Basis;
        attribute right : Basis;
        assert constraint dimensionLaw {
            dimension == left.dimension * right.dimension
        }
    }
    attribute def PolarisationSpace :> HilbertSpace;
    attribute def MeasurementBasis :> Basis {
        doc /* Basis in which a measurement is performed, eigenbasis of a non-degenerate observable. */
    }
    attribute def Observable :> QuantumOperator {
        doc /* Its eigenvalues, which are real (ISO/IEC 4879:2024, 3.2.14 Note 1), are the possible measurement outcomes. A measurement asks the question that an observable represents*/
    }
    attribute def LogicalOperator :> QuantumOperator {
        doc
        /* quantum operator (3.2.11) defined relative to logical qubit or
         * logical qudit basis states
         * Note 1: For example, standard logical operators for a single qubit (3.3.3) are the logical X (bit-flip) and logical Z (phase-flip) quantum gates (3.4.2).*/
        attribute logicalBasis : Basis [1];
    }
    attribute def BipartiteEntanglement :> QuantumEntanglement {
        attribute targetBellState : BellState [0..1] {
            doc /* The ideal two-qubit entangled state aimed at. */
        }
        attribute fidelity : ScalarValues::Real [0..1] {
            doc /* Closeness to the target state, from 0 to 1. */
        }
        attribute bellParameter : ScalarValues::Real [0..1] {
            doc /* CHSH value S: above 2 shows entanglement, at most about 2.83. */
        }
    }
    part def EntangledPhotonPair :> JointQuantumSystem {
        ref part :>> subsystems [2];
        attribute :>> entanglement : BipartiteEntanglement;
    }
    enum def BellState {
        phiPlus;
        phiMinus;
        psiPlus;
        psiMinus;
    }
    item quantumSystems : QuantumSystem [0..*] nonunique;
    item qudits : Qudit [0..*] nonunique;
    item qubits : Qubit [0..*] nonunique;
    item physicalQudits : PhysicalQudit [0..*] nonunique;
    item physicalQubits : PhysicalQubit [0..*] nonunique;
    attribute quantumStates : QuantumState [0..*] nonunique;
    attribute quantumOperators : QuantumOperator [0..*] nonunique;
    attribute observables : Observable [0..*] nonunique;
    attribute logicalOperators : LogicalOperator [0..*] nonunique;
    action quantumMeasurements : QuantumMeasurement [0..*] nonunique;
}
