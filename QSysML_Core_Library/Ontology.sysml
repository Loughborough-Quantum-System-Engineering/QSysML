library package Ontology {
    private import QMetadata::*;
    doc
    /* Ontology Package has the terms of ISO/IEC 4879:2024, clauses 3.2 and 3.3.
     * doc used in the terms as a reference: clause number, then the definition exactly as in the standard.
     * A relation stated by the definition is a dependency with a keyword. */
    /* ---------------- 3.2 Quantum physics background ---------------- */
    abstract attribute def HilbertSpace {
        doc
        /* 3.2.1
         * vector space equipped with an inner product operation which allows
         * distances, angles and vector norms to be defined */
    }
    abstract attribute def Operator {
        doc
        /* 3.2.2
         * mathematical entity that transforms the elements of an input space
         * to the elements of an output space */
    }
    abstract attribute def QuantumPhysics {
        doc
        /* 3.2.3
         * fundamental theory of physics, in which physical properties of
         * systems are completely determined by vectors in a complex Hilbert
         * space (3.2.1) whose dynamics are determined by specific types of
         * linear transformations on that space */
    }
    alias QuantumMechanics for QuantumPhysics;
    abstract item def QuantumSystem {
        doc
        /* 3.2.6
         * system whose properties are determined by the laws of quantum physics
         * (3.2.3), and cannot be completely described by just the laws of
         * classical physics. The stateSpace: "the Hilbert space of a quantum system" (3.2.9).
         * The quantumState: "the state of a quantum system" (3.2.7). */
        attribute quantumState : QuantumState [1];
    }
    #determined dependency DeterminedBy from QuantumSystem to QuantumPhysics;
    abstract attribute def QuantumState {
        doc
        /* 3.2.7
         * description of the state of a quantum system (3.2.6) defining the
         * probability distribution of possible outcomes of any measurement
         * upon it */
        attribute <P> ProbabilityDistribution : ScalarValues::Real [1..*] ordered nonunique;
        assert constraint validProbabilityDistribution {
            P >= 0.0 and P <= 1.0 and NumericalFunctions::sum(P) == 1.0
        }
    }
    #describesStateOf dependency DescribesStateOf from QuantumState to QuantumSystem;
    #representedIn dependency RepresentedIn from QuantumState to HilbertSpace;
    abstract attribute def WaveFunction {
        doc
        /* 3.2.7
         * Note 2 to entry: A quantum (3.2.4) wave-function is the mathematical
         * representation of a quantum state in a particular basis of the
         * Hilbert space. */
    }
    #mathematicallyRepresents dependency MathematicallyRepresents from WaveFunction to QuantumState;
    abstract attribute def QuantumSuperposition {
        doc
        /* 3.2.8
         * complex linear combination of two or more different quantum states
         * (3.2.7) */
        attribute combinedStates : QuantumState [2..*];
    }
    #combines dependency Combines from QuantumSuperposition to QuantumState;
    abstract attribute def SuperpositionedState :> QuantumState;
    abstract attribute def BasisState :> QuantumState {
        doc
        /* 3.2.9
         * members of a set of quantum states (3.2.7) which span the Hilbert
         * space (3.2.1) of a quantum system (3.2.6) */
        doc
        /* 3.2.9
         * Note 2 to entry: A set of basis states is often chosen to be
         * complete and orthonormal. That is, the set spans the entire
         * Hilbert space, and individual elements are orthogonal and
         * normalised to length 1. */
        /* Kind of QuantumState: a member of a set of quantum states is a
         * quantum state. */
    }
    abstract attribute def Basis {
        /* It is the "a set of basis states" in Note 2. */
    }
    #spans dependency SpansIn from Basis to HilbertSpace;
    abstract attribute def QuantumEntanglement {
        doc
        /* 3.2.10
         * property of a quantum state (3.2.7) within a joint quantum system
         * (3.2.6), consisting of at least two subsystems, for which the quantum
         * state cannot be described in terms of independent characteristics of
         * its individual constituents */
    }
    #propertyOf dependency PropertyOf from QuantumEntanglement to QuantumState;
    #describedIn dependency DescribedInJointSystemAs from QuantumState to EntangledState;
    abstract attribute def EntangledState :> QuantumState {
        attribute entanglement : QuantumEntanglement;
    }
    abstract item def JointQuantumSystem :> QuantumSystem {
        doc
        /* "a joint quantum system (3.2.6), consisting of at least two subsystems,  
         * for which the quantum state cannot be described in terms of independent characteristics of
         * its individual constituents */
        ref item subsystems : QuantumSystem [2..*];
    }
    abstract attribute def QuantumOperator :> Operator {
        doc
        /* 3.2.11
         * operator (3.2.2) that acts on quantum states (3.2.7) in Hilbert space
         * (3.2.1) */
    }
    #actsOn dependency quantumOperatorActsOn from QuantumOperator to QuantumState;
    abstract attribute def Hamiltonian :> QuantumOperator {
        doc
        /* 3.2.12
         * <quantum physics>quantum operator (3.2.11) which determines the
         * coherent evolution of a quantum system (3.2.6) */
    }
    #determinesEvolutionOf dependency hamiltonianDeterminesEvolutionOf from Hamiltonian to QuantumSystem;
    abstract attribute def Eigenstate :> QuantumState {
        doc
        /* 3.2.13
         * <quantum physics>quantum state (3.2.7) left unchanged by the action of
         * a quantum operator (3.2.11), except for a complex scaling factor */
    }
    #leftUnchangedBy dependency eigenstateLeftUnchangedBy from Eigenstate to QuantumOperator;
    abstract attribute def Eigenvalue {
        doc
        /* 3.2.14
         * <quantum physics>complex scaling factor corresponding to the
         * eigenstate (3.2.13) of a quantum operator (3.2.11) */
    }
    #correspondingTo dependency eigenvalueCorrespondingTo from Eigenvalue to Eigenstate;
    abstract attribute def Eigenspace :> HilbertSpace {
        doc
        /* 3.2.15
         * <quantum physics>Hilbert space (3.2.1) spanned by a set of eigenstates
         * (3.2.13) that share the same eigenvalue (3.2.14) */
    }
    #spannedBy dependency eigenspaceSpannedBy from Eigenspace to Eigenstate;
    abstract action def QuantumMeasurement {
        doc
        /* 3.2.16
         * process that outputs a physical property of a quantum state (3.2.7) */
        /* physicalProperty: "outputs a physical property".
         * meterSystem: Note 1 to entry, "usually", hence [0..1].
         * measuredSystem: from the earlier model, not in the definition. */
        in item measuredSystem : QuantumSystem [1];
        out attribute physicalProperty [1];
        ref item meterSystem [0..1];
    }
    action def ProjectiveMeasurement :> QuantumMeasurement;
    #outputsPropertyOf dependency quantumMeasurementOutputsPropertyOf from QuantumMeasurement to QuantumState;
    abstract attribute def QuantumCoherence {
        doc
        /* 3.2.18
         * existence or extent of unambiguous phase relationships between
         * possible states of a quantum system (3.2.6) */
    }
    #characterises dependency quantumCoherenceCharacterises from QuantumCoherence to QuantumSystem;
    abstract attribute def QuantumInformation {
        doc
        /* 3.3.1
         * information contained or encoded in a quantum state (3.2.7). */
    }
    #containedIn dependency quantumInformationContainedIn from QuantumInformation to QuantumState;
    abstract action def QuantumEncoding {
        doc
        /* 3.3.2
         * representation of information in states of a quantum system (3.2.6) */
    }
    #representsInformationIn dependency quantumEncodingRepresentsInformationIn from QuantumEncoding to QuantumSystem;
    abstract item def Qudit :> QuantumSystem {
        doc
        /* 3.3.4
         * quantum system (3.2.6) with d basis states (3.2.9) where d is an
         * integer greater than or equal to two */
        /* d and basisStates carry "with d basis states": a number needs a
         * feature. The letter d is to be confirmed against the original. */
        constant attribute d : ScalarValues::Integer [1];
        constant attribute basisStates : BasisState [2..*];
        assert constraint dAtLeastTwo {
            d >= 2
        }
        assert constraint dBasisStates {
            SequenceFunctions::size(basisStates) == d
        }
    }
    abstract item def Qubit :> Qudit {
        doc
        /* 3.3.3
         * quantum system (3.2.6) with two basis states (3.2.9) */
        /* Kind of Qudit: 3.3.4, Note 5 to entry. */
        constant attribute :>> d = 2;
        constant attribute :>> basisStates [2];
    }
    abstract item def PhysicalQubit :> Qubit {
        doc
        /* 3.3.5
         * individual tangible quantum system (3.2.6) that is used to encode the
         * two basis states (3.2.9) of a qubit (3.3.3), or one qubit of quantum
         * information (3.3.1) */
    }
    #usedToEncode dependency physicalQubitUsedToEncode from PhysicalQubit to BasisState, Qubit, QuantumInformation;
    abstract item def PhysicalQudit :> Qudit {
        doc
        /* 3.3.6
         * individual tangible quantum system (3.2.6) that is used to encode the
         * multiple (d) basis states (3.2.9) of a qudit (3.3.4) or one qudit of
         * quantum information (3.3.1) */
    }
    #usedToEncode dependency physicalQuditUsedToEncode from PhysicalQudit to BasisState, Qudit, QuantumInformation;
    abstract item def LogicalQubit :> Qubit {
        doc
        /* 3.3.7
         * qubit (3.3.3) encoded in a joint two-dimensional eigenspace (3.2.15)
         * of one or more symmetry operators (3.2.2) defined with a larger
         * physical Hilbert space (3.2.1) */
    }
    #encodedIn dependency logicalQubitEncodedIn from LogicalQubit to Eigenspace;
    abstract item def LogicalQudit :> Qudit {
        doc
        /* 3.3.8
         * qudit (3.3.4) encoded in a joint d-dimensional eigenspace (3.2.15) of
         * one or more symmetry operators (3.2.2) defined within a larger
         * physical Hilbert space (3.2.1) */
    }
    #encodedIn dependency logicalQuditEncodedIn from LogicalQudit to Eigenspace;
    abstract attribute def LogicalOperator :> QuantumOperator {
        doc
        /* 3.3.9
         * <quantum computing>canonical quantum operator (3.2.11) defined
         * relative to logical qubit (3.3.7) or logical qudit (3.3.8) basis
         * states (3.2.9) */
    }
    #definedRelativeTo dependency logicalOperatorDefinedRelativeTo from LogicalOperator to LogicalQubit, LogicalQudit, BasisState;
}
package OntologyViews {
    private import StandardViewDefinitions::*;
    view termsAndRelations : GeneralView {
        expose Ontology::*;
    }
}
