library package QuantumSystemsBase {
    doc
    /* The quantum core concepts of ISO/IEC 4879:2024 are modeled in this package, clause 3.2 (quantum physics   background)
     * and clause 3.3 (quantum information), plus the part of clause 3.4 (quantum processing)*/
    /* Modelling Decisions are added to the paper: attribute def for descriptions, properties and mathematical
     * entities (SysML 7.7.1, KerML 7.4.2), item def for quantum systems (SysML 7.10.1), action def for
     * processes (SysML 7.17.1), allocation def for realisation by a carrier system (SysML 7.15.1).
     * All definitions are abstract, so instances also belong to a concrete specialising definition or usage (SysML 7.6.2). */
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
        attribute coefficients : ScalarValues::Complex [1..*] ordered;
        attribute superposition = ComplexLinearAlgebraFunctions::isSuperposition(coefficients);
        assert constraint hilbertSpace {
            ComplexLinearAlgebraFunctions::isInHilbertSpace(coefficients, basis)
        }
        assert constraint canonical {
            /* first nonzero coefficient real-positive (ray
             * convention) -- positional logic is kernel-realized. */
            ComplexLinearAlgebraFunctions::isCanonical(coefficients)
        }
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
    abstract attribute def QuantumSuperposition {
        doc
        /* Quantum superposition (3.2.8). Complex linear combination of two or more different quantum states.
         * Note 1 (3.2.9): Any quantum state can be written as a linear combination, or quantum superposition, of basis states */
        attribute componentStates : QuantumUtilityCollection::PureState [2..*] ordered;
        attribute amplitudes : ScalarValues::Complex [2..*] ordered nonunique;
        assert constraint oneAmplitudePerComponent {
            SequenceFunctions::size(amplitudes) == SequenceFunctions::size(componentStates)
        }
    }
    abstract attribute def MeasurementBasis :> Basis {
        doc /* Basis in which a measurement is performed, eigenbasis of a non-degenerate observable. Not in ISO/IEC 4879. */
    }
    abstract attribute def Basis {
        doc
        /* Basis. Set of basis states spanning a Hilbert space, often complete and orthonormal (3.2.9 Note 2).
         * Basis states are Members of a set of quantum states which span the Hilbert space (3.2.9) of a quantum system */
        /* An example: H and V are basis states of the + basis. D and A are basis states of the × basis. */
        attribute basisStates : QuantumState [1..*];
        attribute spannedSpace : HilbertSpace [1];
        attribute dimension : ScalarValues::Integer;
        attribute members : ComplexLinearAlgebraFunctions::Vector [2..*] ordered;
        assert constraint dimensionMatch {
            doc
            /* size(elements) == dimension -- a basis that
             * disagrees with its own declared dimension is
             * invalid. */
            SequenceFunctions::size(members) == dimension
        }
        assert constraint memberCoherent {
            doc /* every element actually lives in the declared dimension. */
            members->ControlFunctions::forAll {
                in m : ComplexLinearAlgebraFunctions::Vector;
                SequenceFunctions::size(m.c) == dimension
            }
        }
        assert constraint orthonormal {
            doc
            /* <m_j|m_k> = delta_jk (orthonormality implies linear independence, so no separate det check). 
             * Algebraic check is kernel-realized. */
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
    abstract attribute def QuantumInformation {
        doc /* Quantum information (3.3.1). Information contained or encoded in a quantum state. */
        attribute carrierState : QuantumState [1];
    }
    abstract attribute def QuantumEncoding {
        doc /* Quantum encoding (3.3.2). Representation of information in states of a quantum system. */
        attribute information [1];
        attribute codeStates : QuantumState [1..*];
    }
    abstract attribute def LogicalOperator :> QuantumOperator {
        doc
        /* logical operator (3.3.9)
         * <quantum computing> canonical quantum operator (3.2.11) defined relative to logical qubit (3.3.7) or
         * logical qudit (3.3.8) basis states (3.2.9)
         * Note 1 to entry: For example, standard logical operators for a single qubit (3.3.3) are the logical X
         * (bit-flip) and logical Z (phase-flip) quantum gates (3.4.2). */
    }
    abstract item def Qudit :> QuantumSystem {
        doc /* Qudit (3.3.4). Quantum system with d basis states, d an integer of at least two. */
        /* d, constant and both constraints are modelling. Basis states typed PureState, since BasisState is a role of Basis. */
        constant attribute d : ScalarValues::Natural [1];
        constant attribute basisStates : QuantumUtilityCollection::PureState [2..*];
        assert constraint dAtLeastTwo {
            d >= 2
        }
        assert constraint dBasisStates {
            SequenceFunctions::size(basisStates) == d
        }
    }
    abstract item def PhysicalQudit :> QuantumSystem {
        doc /* Physical qudit (3.3.6). Individual tangible quantum system used to encode the d basis states of a qudit. */
    }
    abstract item def PhysicalQubit :> PhysicalQudit {
        doc /* Physical qubit (3.3.5). Tangible quantum system used to encode the two basis states of a qubit. */
    }
    allocation def PhysicalQuditEncoding {
        doc /* No ISO term. Realises "used to encode" in 3.3.6. */
        /* Allocation, since the physical qudit realises the qudit (SysML 7.15.1). Each physical qudit encodes at most one qudit. */
        end [0..1] item qudit : Qudit;
        end [0..1] item physicalQudit : PhysicalQudit;
    }
    abstract calc def ApplyQuantumOperator {
        in attribute operatorMatrix : QuantumOperator [1];
        in attribute inputState : QuantumState [1];
        return outputState;
    }
}
