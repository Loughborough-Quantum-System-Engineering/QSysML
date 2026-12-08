library package QuantumSystemsBase {
    doc
    /* The quantum core concepts of ISO/IEC 4879:2024 are modeled in this package, clause 3.2 (quantum physics   background)
     * and clause 3.3 (quantum information), plus the part of clause 3.4 (quantum processing)*/
    /* Modelling Decisions are added to the paper: attribute def for descriptions, properties and mathematical
     * entities (SysML 7.7.1, KerML 7.4.2), item def for quantum systems (SysML 7.10.1), action def for
     * processes (SysML 7.17.1), allocation def for realisation by a carrier system (SysML 7.15.1).
     * All definitions are abstract, so instances also belong to a concrete specialising definition or usage (SysML 7.6.2). */
    // private import ScalarValues::*;         // Boolean (predicate results)
    // private import CollectionFunctions::*;  // product() (JointQuantumSystem)
    // private import SequenceFunctions::*;    // size() (Qubit/Qutrit laws)
    // private import VectorValues::*;         // NumericalVectorValue (KerML 9.3.4)

        abstract attribute def HilbertSpace {
            doc
            /* Hilbert space: vector space equipped with an inner product operation which allows distances, angles and vector norms to be defined,
             * the space of quantum states (3.2.7) of a quantum system (3.2.6) is described by a complex Hilbert space, referred to as the state space.
             * Note 2 to entry: All possible quantum states can be represented as operators (3.2.2) on the quantum system’s Hilbert space. */
        }
        abstract attribute def Operator {
            doc
            /* operator: mathematical entity that transforms the elements of an input space to the elements of an output space
             * Note 1 to entry: In quantum physics (3.2.3), simple operators can be mathematically represented by a matrix that
             * acts via matrix multiplication on vectors in a Hilbert space (3.2.1). */
            /* The operator stays an attribute def, and the gate (action def) takes it as an input. */
            attribute inputSpace [1];
            attribute outputSpace [1];
        }
        abstract attribute def QuantumState {
            doc
            /* description of the state of a quantum system (3.2.6) defining the probability distribution of possible outcomes of any measurement upon it.
             * A quantum state can be mathematically represented by a vector or,
             * more generally, a density operator (3.2.2) in the complex Hilbert space (3.2.1). */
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
        abstract attribute def QuantumSuperposition {
            doc
            /* Quantum superposition (3.2.8). Complex linear combination of two or more different quantum states.
             * Note 1 (3.2.9): Any quantum state can be written as a linear combination, or quantum superposition, of basis states */
            attribute componentStates : PureState [2..*] ordered;
            attribute amplitudes : ScalarValues::Complex [2..*] ordered nonunique;
            assert constraint oneAmplitudePerComponent {
                SequenceFunctions::size(amplitudes) == SequenceFunctions::size(componentStates)
            }
        }
        abstract attribute def Basis {
            doc
            /* Basis. Set of basis states spanning a Hilbert space, often complete and orthonormal (3.2.9 Note 2).
             * Basis states are Members of a set of quantum states which span the Hilbert space (3.2.9) of a quantum system */
            /* An example: H and V are basis states of the + basis. D and A are basis states of the × basis. */
            attribute basisStates : QuantumState [1..*];
            attribute spannedSpace : HilbertSpace [1];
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
        abstract attribute def QuantumEntanglement {
            doc
            /* Property of the quantum state within a joint quantum system, consisting of at least two subsystems,
             * for which the quantum state cannot be described by independent characteristics of its constituents (3.2.10). */
        }
        abstract attribute def QuantumOperator :> Operator {
            doc /* Quantum operator (3.2.11). Operator acting on quantum states in Hilbert space. */
            attribute :>> inputSpace : HilbertSpace;
            attribute operatorMatrix : ComplexLinearAlgebraFunctions::Matrix [1];
        }
        abstract attribute def Hamiltonian :> QuantumOperator {
            doc
            /* Hamiltonian (3.2.12). Quantum operator that governs the coherent evolution of a quantum system,
             * usually associated with its total energy. */
        }
        abstract attribute def Eigenspace :> HilbertSpace {
            doc
            /* Eigenspace (3.2.15). Hilbert space spanned by a set of eigenstates that share the same eigenvalue.
             * Eigenstate (3.2.13): quantum state left unchanged by the action of a quantum operator, except for a complex scaling factor */
        }
        abstract attribute def QuantumCoherence {
            doc /* Quantum coherence (3.2.18). Existence or extent of unambiguous phase relationships between possible states of a quantum system. */
        }
        abstract attribute def WaveFunction {
            doc
            /* A quantum (3.2.4) wave-function is the mathematical representation of a quantum state in a particular
             * basis of the Hilbert space. Wave-functions are often defined over continuous parameters, such as position,
             * momentum and phase. (3.2.7 Note 2) */
            attribute representedState : QuantumState [1];
            attribute basis : Basis [1];
        }

        abstract item def QuantumSystem {
            doc
            /* Quantum system (3.2.6). System whose properties are determined by the laws of quantum physics and cannot be completely
             * described by just the laws of classical physics. */
            /* An application can still specialise it with a part def, because every part definition is an item definition (SysML 7.11.1).
             * Any feature not marked constant can have a different value at each moment (SysML 7.9.2).
             * So each one describes the system at a point in time. Only stateSpace is fixed. */
            constant attribute stateSpace : HilbertSpace [1];
            attribute quantumState : QuantumState [1];
            attribute hamiltonian : Hamiltonian [0..1];
        }
        abstract part def JointQuantumSystem :> QuantumSystem {
            ref part subsystems : QuantumSystem [2..*];
            attribute entanglement : QuantumEntanglement [0..1];
            // dimension law: a composite system's basis dimension is the
            // product of its subsystems' basis dimensions
            constraint { quantumState.basis.dimension == IntegerFunctions::product(subsystems.quantumState.basis.dimension) }
        }

        abstract action def QuantumMeasurement {
            doc
            /* Quantum measurement (3.2.16). Process that outputs a physical property of a quantum state,
             * Quantum Measurement usually involves interaction with a meter system which encodes the output of the physical property. */
            in item measuredSystem : QuantumSystem [1];
            out attribute physicalProperty [1] {
                /* Type left open for applications to redefine. */
            }
            ref item meterSystem [0..1] {
                doc /* Meter system (Note 1). */
            }
        }

        abstract calc def ApplyQuantumOperator {
            in attribute op : QuantumOperator [1];
            in attribute inputState : QuantumState [1];
            return outputState : QuantumState [1]; // create a new cal to perform MxV and MxM computation
            // return outputState = op * inputState;
            assert constraint domainCoherent {
                doc /* the operator acts on exactly the state's space. */
                SequenceFunctions::size(op.operatorMatrix.columns) == inputState.basis.dimension
            }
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

    // private import ComplexFunctions::*;     // rect (9.4.8)
    // private import ControlFunctions::*;     // ->forAll iterators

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

        attribute def CompositeQuantumState :> QuantumState {
            doc /*Quantum state with tensor basis or multi qubits basis */
            attribute :>> basis : TensorBasis;
            attribute EntangledState = ComplexLinearAlgebraFunctions::isEntangledState(theCoefficients=coefficients, theCut=basis);
        }

        abstract calc def ApplyUnitary :> ApplyQuantumOperator {
            doc /* the unitary refinement: op is a
                    UnitaryOperator, so the state's norm is
                    preserved and -- by the contract default -- the result
                    is expressed in the input state's own frame. Adds
                    sameFrame and normPreserved to the inherited
                    domainCoherent. Kernel-realized. */
            in attribute :>> op : UnitaryOperator;
            assert constraint sameFrame {
                doc /* the contract default: the result is expressed in the
                     input state's own frame. */
                outputState.basis == inputState.basis
            }
            assert constraint normPreserved {
                doc /* the evolution postulate, stated explicitly; implied
                     by the QuantumState type laws on both ends, but
                     asserted here as the utility's own physics claim.
                     Algebraic check is kernel-realized. */
                ComplexLinearAlgebraFunctions::stateNormsEqual(outputState, inputState)
            }
        }
}
