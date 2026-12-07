library package QuantumSystemsBase {
    // private import ScalarValues::*;         // Boolean (predicate results)
    // private import CollectionFunctions::*;  // product() (CompositeQuantumSystem)
    // private import SequenceFunctions::*;    // size() (Qubit/Qutrit laws)
    // private import VectorValues::*;         // NumericalVectorValue (KerML 9.3.4)

    abstract part def QuantumSystem {
        doc
        /* Quantum system (3.2.6). System whose properties are determined by the laws of quantum physics and cannot be completely
         * described by just the laws of classical physics. */
        /* The multiplicity [1] therefore means exactly one quantum state per snapshot of the system. */
        attribute quantumState : QuantumState [1];
    }

    abstract attribute def Operator {
        doc
        /* operator: mathematical entity that transforms the elements of an input space to the elements of an output space
         * Note 1 to entry: In quantum physics (3.2.3), simple operators can be mathematically represented by a matrix that 
         * acts via matrix multiplication on vectors in a Hilbert space (3.2.1). */
        /* The operator stays an attribute def, and the gate (action def) takes it as an input. */
    }

    abstract attribute def QuantumOperator :> Operator {
        doc /* Quantum operator (3.2.11). Operator acting on quantum states in Hilbert space. */
        attribute operatorMatrix : ComplexLinearAlgebraFunctions::Matrix [1];
    }

    attribute def UnitaryOperator :> QuantumOperator {
        attribute ::> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix;
        attribute subsystemDimensions : ScalarValues::Positive[1..*] ordered;
        /* the factor structure: subsystem k's Hilbert-space dimension,
           subsystem 1 leftmost in the Kronecker order. One entry = the
           operator acts on one subsystem jointly (no cut recorded);
           (2, 2) = two qubit subsystems; (3, 2) = qutrit control,
           qubit target. Dimension is multiplicative over the tensor
           product, so the product is the operator's dimension. */
        assert constraint factorsSpanTheSpace {
            IntegerFunctions::product(subsystemDimensions)
                == SequenceFunctions::size(operatorMatrix.columns)
        }
    }

    item def CompositeQuantumSystem :> QuantumSystem {
        doc /* A quantum system that names its subsystems: a composite
               system whose joint description lives on the composite,
               with subsystems referencing the parts wherever they sit
               in the containment tree.
               Source: Nielsen-Chuang sec 1.3.5, composite systems;
               Quantum Conceptual Model (BS ISO/IEC 4879), quantum system. */
        ref item subsystem : QuantumSystem[2..*] ordered;
        // dimension law: a composite system's basis dimension is the
        // product of its subsystems' basis dimensions
        constraint { quantumState.basis.dimension == IntegerFunctions::product(subsystem.quantumState.basis.dimension) }
    }

    item def Qubit :> QuantumSystem {
        // dimension law: a qubit's basis is 2-dimensional
        constraint { quantumState.basis.dimension == 2 }
        constraint { SequenceFunctions::size(quantumState.coefficients) == 2 }
        // Born normalization (C5) -- kernel-realized (ULP tolerance)
        constraint { ComplexLinearAlgebraFunctions::isNormalised(quantumState.coefficients) }
    }

    item def Qutrit :> QuantumSystem {
        // dimension law: a qutrit's basis is 3-dimensional
        constraint { quantumState.basis.dimension == 3 }
        constraint { SequenceFunctions::size(quantumState.coefficients) == 3 }
        constraint { ComplexLinearAlgebraFunctions::isNormalised(quantumState.coefficients) }
    }
   
    // ---------- A: the quantum application types ----------------------

    // private import ScalarValues::*;         // Complex
    // private import ComplexFunctions::*;     // rect (9.4.8)
    // private import SequenceFunctions::*;    // size() on sequences
    // private import ControlFunctions::*;     // ->forAll iterators

    attribute def Basis {
        doc /* the frame for interpreting QuantumState.coefficients:
                the coefficient at position i pairs with elements[i].
                Linear-algebraically: an ordered set of element vectors
                spanning the state space; orthonormality is the quantum
                refinement (asserted -- measurement/Born requires it). */
        attribute dimension : ScalarValues::Integer;
        attribute members : ComplexLinearAlgebraFunctions::Vector[2..*] ordered;
        assert constraint dimensionMatch {
            doc /* size(elements) == dimension -- a basis that
                    disagrees with its own declared dimension is
                    invalid. */
            SequenceFunctions::size(members) == dimension
        }
        assert constraint memberCoherent {
            doc /* every element actually lives in the declared
                    dimension. */
            members->ControlFunctions::forAll { in m : ComplexLinearAlgebraFunctions::Vector;
                SequenceFunctions::size(m.c) == dimension }
        }
        assert constraint orthonormal {
            /* <m_j|m_k> = delta_jk (orthonormality implies linear
                independence, so no separate det check). Algebraic
                check is kernel-realized. */
            ComplexLinearAlgebraFunctions::isOrthonormal(members)
        }
    }

    attribute def TensorBasis :> Basis {
        doc /* a basis PROVEN to be the tensor product of two factor
                bases -- the subsystem cut is queryable data, not a
                convention. Position p (1-based) = (i-1) *
                right.dimension + j: element i of left tensored with
                element j of right. Produced by
                ComplexLinearAlgebraFunctions::tensorBasis. */
        attribute left : Basis;
        attribute right : Basis;
        assert constraint dimensionLaw {
            dimension == left.dimension * right.dimension
        }
    }

    attribute def QuantumState {
        doc /* psi = SUM_i coefficients[i] . basis.elements[i] -- the
                coefficient at position i pairs with basis.elements[i]
                (1-based natively on both sides); dense form: every
                element carries a coefficient, zeros explicit. Identity
                is the RAY convention (see
                ComplexLinearAlgebraFunctions::isCanonical): two writings of one
                state are equal up to global phase. Source:
                Nielsen-Chuang sec 1.2. */
        attribute basis : Basis;
        attribute coefficients : ScalarValues::Complex[1..*] ordered;
        attribute superposition = ComplexLinearAlgebraFunctions::isSuperposition(coefficients);
        assert constraint hilbertSpace {
            ComplexLinearAlgebraFunctions::isInHilbertSpace(coefficients, basis)
        }

        assert constraint canonical {
            /* first nonzero coefficient real-positive (ray
                convention) -- positional logic is kernel-realized. */
            ComplexLinearAlgebraFunctions::isCanonical(coefficients)
        }
    }

    attribute def CompositeQuantumState :> QuantumState {
        doc /*Quantum state with tensor basis or multi qubits basis */
        attribute :>> basis : TensorBasis;
        attribute EntangledState = ComplexLinearAlgebraFunctions::isEntangledState(theCoefficients=coefficients, theCut=basis);
    }

    abstract calc def ApplyQuantumOperator {
        doc /* the most general action: OutputQuantumState = operation
                applied to InitialQuantumState (phi = operation . psi in
                E-coordinates). `operation` is ANY QuantumSystemsBase::QuantumOperator
                -- unitary or not -- and is the customization point:
                bind it in a specializing calc def or in a calc use,
                always via attribute :>> operation = .... Only the space
                match is asserted here; unitary-specific contracts live
                in Unitary. Kernel-realized. */
        in attribute operation : QuantumSystemsBase::QuantumOperator;
        in InitialQuantumState : QuantumSystemsBase::QuantumState;
        return OutputQuantumState : QuantumSystemsBase::QuantumState; // create a new cal to perform MxV and MxM computation
        // return OutputQuantumState = operation * InitialQuantumState;
        assert constraint domainCoherent {
            doc /* the operator acts on exactly the state's space. */
            SequenceFunctions::size(operation.operatorMatrix.columns) == InitialQuantumState.basis.dimension
        }
    }

    abstract calc def ApplyUnitary :> ApplyQuantumOperator {
        doc /* the unitary refinement: operation is a
                QuantumSystemsBase::UnitaryOperator, so the state's norm is
                preserved and -- by the contract default -- the result
                is expressed in the input state's own frame. Adds
                sameFrame and normPreserved to the inherited
                domainCoherent. Kernel-realized. */
        in attribute :>> operation : QuantumSystemsBase::UnitaryOperator;
        assert constraint sameFrame {
            doc /* the contract default: the result is expressed in the
                 input state's own frame. */
            OutputQuantumState.basis == InitialQuantumState.basis
        }
        assert constraint normPreserved {
            doc /* the evolution postulate, stated explicitly; implied
                 by the QuantumState type laws on both ends, but
                 asserted here as the utility's own physics claim.
                 Algebraic check is kernel-realized. */
            ComplexLinearAlgebraFunctions::stateNormsEqual(OutputQuantumState, InitialQuantumState)
        }
    }
}