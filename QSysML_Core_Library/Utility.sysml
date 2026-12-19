library package Utility {
    /* ---------------- Workspace ---------------- */
    attribute quantumStates : QStates::QuantumState [0..*] nonunique;

    /* ---------------- Named states  ---------------- */
    // Single qubit (bases: QStates::zBasis, xBasis, yBasis)
    attribute zeroState : QStates::QuantumState {
        doc
        /* |0>: the 0 computational state -- a computational-basis
         * measurement returns 0 with certainty; north pole of the
         * Bloch sphere. Element 1 of zBasis. Also known as:
         * computational basis state |0>, ket 0; spin-up in a
         * spin-1/2 reading, ground state |g> where |0> is the
         * lowest energy level, logical 0 when it encodes a
         * classical bit. Source: Nielsen-Chuang sec 1.2. */
        :>> basis = QStates::zBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute oneState : QStates::QuantumState {
        doc
        /* |1>: the 1 computational state -- a computational-basis
         * measurement returns 1 with certainty; south pole of the
         * Bloch sphere. Element 2 of zBasis. Also known as:
         * computational basis state |1>, ket 1; spin-down in a
         * spin-1/2 reading, excited state |e> where |1> is the
         * higher energy level, logical 1 when it encodes a
         * classical bit. Source: Nielsen-Chuang sec 1.2. */
        :>> basis = QStates::zBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    attribute plusState : QStates::QuantumState {
        doc
        /* |+> = ( |0> + |1> ) / sqrt(2): the equal superposition of
         * the two computational states with no relative phase, +1
         * eigenstate of the Pauli X operator (an xBasis measurement
         * returns + with certainty, a computational one 0 or 1 with
         * equal probability); positive x axis of the Bloch sphere.
         * Element 1 of xBasis, in which it is written here; in
         * zBasis its coefficients are ('|+>').c. Also known as: plus
         * state, X-basis '+' state, diagonal state |D> (photon).
         * Source: Nielsen-Chuang sec 1.2. */
        :>> basis = QStates::xBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute minusState : QStates::QuantumState {
        doc
        /* |-> = ( |0> - |1> ) / sqrt(2): the equal superposition
         * with relative phase pi, -1 eigenstate of the Pauli X
         * operator (an xBasis measurement returns - with
         * certainty); negative x axis of the Bloch sphere. Element 2
         * of xBasis, in which it is written here; in zBasis its
         * coefficients are ('|->').c. Also known as: minus state, X-basis
         * '-' state, anti-diagonal state |A> (photon). Source:
         * Nielsen-Chuang sec 1.2. */
        :>> basis = QStates::xBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    attribute plusIState : QStates::QuantumState {
        doc
        /* |+i> = ( |0> + i|1> ) / sqrt(2): the equal superposition
         * with relative phase +pi/2, +1 eigenstate of the Pauli Y
         * operator (a yBasis measurement returns +i with
         * certainty); positive y axis of the Bloch sphere. Element 1
         * of yBasis, in which it is written here; in zBasis its
         * coefficients are ('|+i>').c. Also known as: +i state, |i> state,
         * Y-basis '+' state, circular state |R> or |L> (photon, by
         * convention). Source: Nielsen-Chuang sec 1.2. */
        :>> basis = QStates::yBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute minusIState : QStates::QuantumState {
        doc
        /* |-i> = ( |0> - i|1> ) / sqrt(2): the equal superposition
         * with relative phase -pi/2, -1 eigenstate of the Pauli Y
         * operator (a yBasis measurement returns -i with
         * certainty); negative y axis of the Bloch sphere. Element 2
         * of yBasis, in which it is written here; in zBasis its
         * coefficients are ('|-i>').c. Also known as: -i state, Y-basis
         * '-' state, circular state |R> or |L> (photon, by
         * convention). Source: Nielsen-Chuang sec 1.2. */
        :>> basis = QStates::yBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    // Two qubits (basis: QStates::zzBasis)
    attribute zeroZeroState : QStates::QuantumState {
        doc
        /* |00> = |0> tensor |0>: both qubits in the 0 state -- the
         * usual initial state of a two-qubit register. A product
         * (separable) state. Also known as: computational basis
         * state |00>, the all-zero state. */
        :>> basis = QStates::zzBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute zeroOneState : QStates::QuantumState {
        doc
        /* |01> = |0> tensor |1>: first qubit 0, second qubit 1. A
         * product (separable) state. Also known as: computational
         * basis state |01>. */
        :>> basis = QStates::zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute oneZeroState : QStates::QuantumState {
        doc
        /* |10> = |1> tensor |0>: first qubit 1, second qubit 0. A
         * product (separable) state. Also known as: computational
         * basis state |10>. */
        :>> basis = QStates::zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute oneOneState : QStates::QuantumState {
        doc
        /* |11> = |1> tensor |1>: both qubits in the 1 state. A
         * product (separable) state. Also known as: computational
         * basis state |11>, the all-one state. */
        :>> basis = QStates::zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    attribute phiPlusState : QStates::JointQuantumState {
        doc
        /* |Phi+> = ( |00> + |11> ) / sqrt(2): maximally entangled;
         * the two qubits always read alike (perfect correlation in
         * the computational basis). Prepared from |00> by a Hadamard
         * on the first qubit and a CNOT. Also known as: Bell state
         * (the archetype), beta_00 (Nielsen-Chuang), EPR state, EPR
         * pair, maximally entangled state, the two-qubit GHZ (cat)
         * state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = QStates::zzBasis;
        :>> coefficients = (ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(2), 0.0));
    }
    attribute phiMinusState : QStates::JointQuantumState {
        doc
        /* |Phi-> = ( |00> - |11> ) / sqrt(2): maximally entangled;
         * perfect correlation in the computational basis with
         * relative phase pi between the |00> and |11> branches.
         * |Phi+> under a Pauli Z on either qubit. Also known as:
         * Bell state, beta_11 (Nielsen-Chuang), EPR state,
         * maximally entangled state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = QStates::zzBasis;
        :>> coefficients = (ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(-1 /
                           RealFunctions::sqrt(2), 0.0));
    }
    attribute psiPlusState : QStates::JointQuantumState {
        doc
        /* |Psi+> = ( |01> + |10> ) / sqrt(2): maximally entangled;
         * the two qubits always read differently (perfect
         * anti-correlation in the computational basis) -- a single
         * 1 shared by the pair. |Phi+> under a Pauli X on either
         * qubit. Also known as: Bell state, beta_01
         * (Nielsen-Chuang), EPR state, maximally entangled state,
         * the two-qubit W state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = QStates::zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute psiMinusState : QStates::JointQuantumState {
        doc
        /* |Psi-> = ( |01> - |10> ) / sqrt(2): maximally entangled;
         * perfect anti-correlation in the computational basis with
         * relative phase pi. The singlet state: the same state, up
         * to global phase, in every basis --
         * (U tensor U) |Psi-> = det(U) |Psi-> (zero total spin).
         * |Phi+> under a Pauli Y on either qubit, up to global
         * phase. Also known as: Bell state, beta_10
         * (Nielsen-Chuang), singlet state, Bohm's EPR state (the
         * spin version of the EPR paradox), maximally entangled
         * state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = QStates::zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(-1 /
                           RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    // Three qubits (basis: QStates::zzzBasis)
    attribute ghzState : QStates::JointQuantumState {
        doc
        /* |GHZ> = ( |000> + |111> ) / sqrt(2): the
         * Greenberger-Horne-Zeilinger state -- genuine tripartite
         * entanglement with perfect three-way correlation (all
         * three qubits read alike). Also known as: GHZ state,
         * Schrodinger cat state (quantum-computing usage), the
         * three-qubit member of the n-qubit GHZ family. Named after
         * Greenberger, Horne and Zeilinger. */
        :>> basis = QStates::zzzBasis;
        :>> coefficients = (ComplexFunctions::rect(1 /
                                               RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                                               ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                                               ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0));
    }
    attribute wState : QStates::JointQuantumState {
        doc
        /* |W> = ( |001> + |010> + |100> ) / sqrt(3): one excitation
         * shared among three qubits -- genuine tripartite
         * entanglement of the W class, inequivalent to the GHZ
         * state: tracing out one qubit leaves the other two
         * entangled (a mixture of |00> and |Psi+>), whereas a GHZ
         * state does not. Also known as: W state (named by Dür,
         * Cirac and Tarrach, who introduced the class). */
        :>> basis = QStates::zzzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(3), 0.0), ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(3), 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(3), 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    /* ---------------- Named unitary actions  ---------------- */
    calc def UnitaryI :> Operations::ApplyUnitary {
        doc
        /* the identity action: outputState IS
         * inputState (I . psi = psi) -- the neutral
         * action of the series. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::identity;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryX :> Operations::ApplyUnitary {
        doc
        /* the Pauli X action -- the bit flip: |0> -> |1>,
         * |1> -> |0>; |+> and |-> are its eigenstates (eigenvalues
         * +1, -1). */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::pauliX;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryY :> Operations::ApplyUnitary {
        doc
        /* the Pauli Y action -- the bit flip with a phase:
         * |0> -> i|1>, |1> -> -i|0> (the bit flip up to a global
         * phase); |+i> and |-i> are its eigenstates (eigenvalues
         * +1, -1). */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::pauliY;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryZ :> Operations::ApplyUnitary {
        doc
        /* the Pauli Z action -- the phase flip: |0> -> |0>,
         * |1> -> -|1>; swaps plusState and minusState. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::pauliZ;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryH :> Operations::ApplyUnitary {
        doc
        /* the Hadamard action: |0> -> |+>, |1> -> |->,
         * |+> -> |0>, |-> -> |1> -- interchanges the z and x basis
         * views (QuantumStates::zeroState ->
         * QuantumStates::plusState). */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::hadamard;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryS :> Operations::ApplyUnitary {
        doc
        /* the phase action: |1> gains phase pi/2 (|0> fixed):
         * |+> -> |+i>, |-> -> |-i>. S . S is the Pauli Z action. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::phase;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryT :> Operations::ApplyUnitary {
        doc
        /* the pi/8 action: |1> gains phase pi/4 (|0> fixed).
         * T . T is the phase action; the Clifford gates plus T are
         * universal for quantum computation. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::piOverEight;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitarySqrtX :> Operations::ApplyUnitary {
        doc
        /* the square root of NOT: applied twice, the Pauli X
         * action. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::sqrtX;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryCNOT :> Operations::ApplyUnitary {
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
    calc def UnitaryCZ :> Operations::ApplyUnitary {
        doc
        /* the controlled-Z action, control = first qubit:
         * |11> -> -|11>, the other computational states fixed;
         * symmetric in its two qubits. inputState is a
         * two-qubit state. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::cz;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitarySWAP :> Operations::ApplyUnitary {
        doc
        /* the exchange action: |01> -> |10>, |10> -> |01>,
         * |00> and |11> fixed. inputState is a two-qubit
         * state. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::swap;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryISWAP :> Operations::ApplyUnitary {
        doc
        /* the swap-with-phase action: |01> -> i|10>,
         * |10> -> i|01>, |00> and |11> fixed.
         * inputState is a two-qubit state. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::iswap;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitarySqrtSWAP :> Operations::ApplyUnitary {
        doc
        /* the square root of the exchange: applied twice, the
         * swap action. inputState is a two-qubit state. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::sqrtSwap;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryToffoli :> Operations::ApplyUnitary {
        doc
        /* the controlled-controlled-NOT action, controls = the
         * first two qubits: |110> -> |111>, |111> -> |110>, the
         * six other computational states fixed.
         * inputState is a three-qubit state (e.g. written
         * in QuantumStates::zzzBasis). */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::toffoli;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def UnitaryFredkin :> Operations::ApplyUnitary {
        doc
        /* the controlled exchange action, control = first qubit:
         * |101> -> |110>, |110> -> |101>, the six other
         * computational states fixed. inputState is a
         * three-qubit state. */
        in attribute :>> operatorMatrix : Operators::UnitaryOperator = Operators::fredkin;
        in attribute :>> inputState : QStates::QuantumState;
    }

    /* ---------------- Operation flow (from Operations) ---------------- */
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

    /* ---------------- Named measurements (from Operations) ---------------- */
    calc def MeasureZ :> Operations::Measurement {
        doc
        /* computational-basis measurement: outcome 1 reads |0>,
         * outcome 2 reads |1>. */
        attribute :>> outcomeProjectors = (Operators::zeroProjector, Operators::oneProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def MeasureX :> Operations::Measurement {
        doc
        /* Hadamard-basis measurement: outcome 1 reads |+>,
         * outcome 2 reads |->. */
        attribute :>> outcomeProjectors = (Operators::plusProjector, Operators::minusProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def MeasureY :> Operations::Measurement {
        doc
        /* circular-basis measurement: outcome 1 reads |+i>,
         * outcome 2 reads |-i>. */
        attribute :>> outcomeProjectors = (Operators::plusIProjector, Operators::minusIProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def MeasureZPost :> Operations::SelectiveMeasurement {
        doc
        /* computational-basis measurement, selective form: the
         * post-measurement state after reading outcome 1 (|0>) or
         * outcome 2 (|1>). */
        attribute :>> outcomeProjectors = (Operators::zeroProjector, Operators::oneProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def MeasureXPost :> Operations::SelectiveMeasurement {
        doc /* Hadamard-basis measurement, selective form. */
        attribute :>> outcomeProjectors = (Operators::plusProjector, Operators::minusProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
    calc def MeasureYPost :> Operations::SelectiveMeasurement {
        doc /* circular-basis measurement, selective form. */
        attribute :>> outcomeProjectors = (Operators::plusIProjector, Operators::minusIProjector);
        in attribute :>> outcomeIndex : ScalarValues::Integer;
        in attribute :>> inputState : QStates::QuantumState;
    }
}
