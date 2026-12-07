// Named quantum states: the element vectors, the bases they form, and
// the states written in those bases. Standalone library package --
// every reference is fully qualified inline.
//
// Representation (see Quantum and ComplexLinearAlgebraFunctions): a Vector is
// its coordinates in the standard basis E; a Basis is an ordered
// sequence of orthonormal elements; a QuantumState pairs a basis with
// exactly one coefficient per element (coefficient i pairs with
// elements[i], 1-based natively). Every state below is normalised and
// canonical (first nonzero coefficient real-positive), as the
// QuantumState type laws require.
//
// A basis-element state (|0>, |+>, ...) is written in its OWN basis,
// where it is a single element -- hence coefficients like (1, 0). Its
// computational-basis coordinates are the element vector itself
// ('|+>').c for plusState, say).
//
// Multi-qubit order: first qubit leftmost, Kronecker order
// (|00>, |01>, |10>, |11>, ...) -- the order
// ComplexLinearAlgebraFunctions::tensorBasis defines.
//
// Naming: where several names are in use for one state, the most
// general one is the identifier; the others are listed in the doc.

library package QuantumStatesCollection {

    // ---------- one qubit: element vectors ------------------------------
    // Coordinates in E of the computational-, Hadamard- and
    // circular-basis elements.

    attribute '|0>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |0> as a coordinate vector: (1, 0) in E. Element 1 of
                zBasis; as a state, see zeroState. */
        :>> c = (ComplexFunctions::rect(1.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|1>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |1> as a coordinate vector: (0, 1) in E. Element 2 of
                zBasis; as a state, see oneState. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(1.0, 0.0));
    }

    attribute '|+>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |+> = ( |0> + |1> ) / sqrt(2) as a coordinate vector:
                (1 / sqrt(2), 1 / sqrt(2)) in E -- the +1 eigenvector of
                the Pauli X operator. Element 1 of xBasis; as a state,
                see plusState. */
        :>> c = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0),
                 ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0));
    }

    attribute '|->' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |-> = ( |0> - |1> ) / sqrt(2) as a coordinate vector:
                (1 / sqrt(2), -1 / sqrt(2)) in E -- the -1 eigenvector of
                the Pauli X operator. Element 2 of xBasis; as a state,
                see minusState. */
        :>> c = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0),
                 ComplexFunctions::rect(-1 / RealFunctions::sqrt(2), 0.0));
    }

    attribute '|+i>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |+i> = ( |0> + i|1> ) / sqrt(2) as a coordinate vector:
                (1 / sqrt(2), i / sqrt(2)) in E -- the +1 eigenvector of
                the Pauli Y operator. Element 1 of yBasis; as a state,
                see plusIState. */
        :>> c = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0),
                 ComplexFunctions::rect(0.0, 1 / RealFunctions::sqrt(2)));
    }

    attribute '|-i>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |-i> = ( |0> - i|1> ) / sqrt(2) as a coordinate vector:
                (1 / sqrt(2), -i / sqrt(2)) in E -- the -1 eigenvector of
                the Pauli Y operator. Element 2 of yBasis; as a state,
                see minusIState. */
        :>> c = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0),
                 ComplexFunctions::rect(0.0, -1 / RealFunctions::sqrt(2)));
    }

    // ---------- one qubit: bases ---------------------------------------

    attribute zBasis : QuantumSystemsBase::Basis {
        doc /* Computational basis: ('|0>', '|1>') = { |0>, |1> } -- the
                eigenbasis of the Pauli Z operator (eigenvalues +1, -1).
                Its elements are the standard basis E itself, so zBasis
                coordinates equal E-coordinates. Also known as: standard
                basis, Z basis, sigma_z eigenbasis, rectilinear basis
                (photon polarisation |H>, |V>). Source: Nielsen-Chuang
                sec 1.2. */
        :>> dimension = 2;
        :>> members = ('|0>', '|1>');
    }

    attribute xBasis : QuantumSystemsBase::Basis {
        doc /* Hadamard basis: ('|+>', '|->') = { |+>, |-> } -- the eigenbasis
                of the Pauli X operator (eigenvalues +1, -1). Also known
                as: diagonal basis, X basis, sigma_x eigenbasis, diagonal
                polarisation basis (photon |D>, |A>). */
        :>> dimension = 2;
        :>> members = ('|+>', '|->');
    }

    attribute yBasis : QuantumSystemsBase::Basis {
        doc /* Circular basis: ('|+i>', '|-i>') = { |+i>, |-i> } -- the
                eigenbasis of the Pauli Y operator (eigenvalues +1, -1).
                Also known as: Y basis, sigma_y eigenbasis, circular
                polarisation basis (photon |R>, |L> -- which is which
                depends on convention). */
        :>> dimension = 2;
        :>> members = ('|+i>', '|-i>');
    }

    // ---------- one qubit: states --------------------------------------
    // Each is an element of the basis it names as its own.

    attribute zeroState : QuantumSystemsBase::QuantumState {
        doc /* |0>: the 0 computational state -- a computational-basis
                measurement returns 0 with certainty; north pole of the
                Bloch sphere. Element 1 of zBasis. Also known as:
                computational basis state |0>, ket 0; spin-up in a
                spin-1/2 reading, ground state |g> where |0> is the
                lowest energy level, logical 0 when it encodes a
                classical bit. Source: Nielsen-Chuang sec 1.2. */
        :>> basis = zBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute oneState : QuantumSystemsBase::QuantumState {
        doc /* |1>: the 1 computational state -- a computational-basis
                measurement returns 1 with certainty; south pole of the
                Bloch sphere. Element 2 of zBasis. Also known as:
                computational basis state |1>, ket 1; spin-down in a
                spin-1/2 reading, excited state |e> where |1> is the
                higher energy level, logical 1 when it encodes a
                classical bit. Source: Nielsen-Chuang sec 1.2. */
        :>> basis = zBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }

    attribute plusState : QuantumSystemsBase::QuantumState {
        doc /* |+> = ( |0> + |1> ) / sqrt(2): the equal superposition of
                the two computational states with no relative phase, +1
                eigenstate of the Pauli X operator (an xBasis measurement
                returns + with certainty, a computational one 0 or 1 with
                equal probability); positive x axis of the Bloch sphere.
                Element 1 of xBasis, in which it is written here; in
                zBasis its coefficients are ('|+>').c. Also known as: plus
                state, X-basis '+' state, diagonal state |D> (photon).
                Source: Nielsen-Chuang sec 1.2. */
        :>> basis = xBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute minusState : QuantumSystemsBase::QuantumState {
        doc /* |-> = ( |0> - |1> ) / sqrt(2): the equal superposition
                with relative phase pi, -1 eigenstate of the Pauli X
                operator (an xBasis measurement returns - with
                certainty); negative x axis of the Bloch sphere. Element 2
                of xBasis, in which it is written here; in zBasis its
                coefficients are ('|->').c. Also known as: minus state, X-basis
                '-' state, anti-diagonal state |A> (photon). Source:
                Nielsen-Chuang sec 1.2. */
        :>> basis = xBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }

    attribute plusIState : QuantumSystemsBase::QuantumState {
        doc /* |+i> = ( |0> + i|1> ) / sqrt(2): the equal superposition
                with relative phase +pi/2, +1 eigenstate of the Pauli Y
                operator (a yBasis measurement returns +i with
                certainty); positive y axis of the Bloch sphere. Element 1
                of yBasis, in which it is written here; in zBasis its
                coefficients are ('|+i>').c. Also known as: +i state, |i> state,
                Y-basis '+' state, circular state |R> or |L> (photon, by
                convention). Source: Nielsen-Chuang sec 1.2. */
        :>> basis = yBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute minusIState : QuantumSystemsBase::QuantumState {
        doc /* |-i> = ( |0> - i|1> ) / sqrt(2): the equal superposition
                with relative phase -pi/2, -1 eigenstate of the Pauli Y
                operator (a yBasis measurement returns -i with
                certainty); negative y axis of the Bloch sphere. Element 2
                of yBasis, in which it is written here; in zBasis its
                coefficients are ('|-i>').c. Also known as: -i state, Y-basis
                '-' state, circular state |R> or |L> (photon, by
                convention). Source: Nielsen-Chuang sec 1.2. */
        :>> basis = yBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }

    // ---------- two qubits: element vectors -----------------------------
    // |ij> = |i> tensor |j> -- first qubit in state i, second in state j
    // -- in Kronecker order.

    attribute '|00>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |00> = |0> tensor |0>: (1, 0, 0, 0) in E. Element 1 of
                zzBasis; as a state, see zeroZeroState. */
        :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|01>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |01> = |0> tensor |1>: (0, 1, 0, 0) in E. Element 2 of
                zzBasis; as a state, see zeroOneState. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|10>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |10> = |1> tensor |0>: (0, 0, 1, 0) in E. Element 3 of
                zzBasis; as a state, see oneZeroState. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|11>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |11> = |1> tensor |1>: (0, 0, 0, 1) in E. Element 4 of
                zzBasis; as a state, see oneOneState. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }

    // ---------- two qubits: bases --------------------------------------

    attribute zzBasis : QuantumSystemsBase::TensorBasis {
        doc /* Computational basis of two qubits: ('|00>', '|01>', '|10>', '|11>')
                = { |00>, |01>, |10>, |11> } in Kronecker order -- the
                tensor product of zBasis with itself (left = first
                qubit, right = second). The frame of every two-qubit
                state below. Also known as: standard basis, Z tensor Z
                basis. Source: Nielsen-Chuang sec 1.3.5 (composite
                systems). */
        :>> dimension = 4;
        :>> left = zBasis;
        :>> right = zBasis;
        :>> members = ('|00>', '|01>', '|10>', '|11>');
    }

    // ---------- two qubits: product (separable) states -----------------
    // Each is an element of zzBasis.

    attribute zeroZeroState : QuantumSystemsBase::QuantumState {
        doc /* |00> = |0> tensor |0>: both qubits in the 0 state -- the
                usual initial state of a two-qubit register. A product
                (separable) state. Also known as: computational basis
                state |00>, the all-zero state. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute zeroOneState : QuantumSystemsBase::QuantumState {
        doc /* |01> = |0> tensor |1>: first qubit 0, second qubit 1. A
                product (separable) state. Also known as: computational
                basis state |01>. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute oneZeroState : QuantumSystemsBase::QuantumState {
        doc /* |10> = |1> tensor |0>: first qubit 1, second qubit 0. A
                product (separable) state. Also known as: computational
                basis state |10>. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                            ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute oneOneState : QuantumSystemsBase::QuantumState {
        doc /* |11> = |1> tensor |1>: both qubits in the 1 state. A
                product (separable) state. Also known as: computational
                basis state |11>, the all-one state. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }

    // ---------- two qubits: Bell states --------------------------------
    // The four maximally entangled two-qubit states; together they
    // form the Bell basis. Written in zzBasis (computational
    // coordinates) -- the form their correlations are read in.

    attribute phiPlusState : QuantumSystemsBase::QuantumState {
        doc /* |Phi+> = ( |00> + |11> ) / sqrt(2): maximally entangled;
                the two qubits always read alike (perfect correlation in
                the computational basis). Prepared from |00> by a Hadamard
                on the first qubit and a CNOT. Also known as: Bell state
                (the archetype), beta_00 (Nielsen-Chuang), EPR state, EPR
                pair, maximally entangled state, the two-qubit GHZ (cat)
                state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0),
                            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0));
    }

    attribute phiMinusState : QuantumSystemsBase::QuantumState {
        doc /* |Phi-> = ( |00> - |11> ) / sqrt(2): maximally entangled;
                perfect correlation in the computational basis with
                relative phase pi between the |00> and |11> branches.
                |Phi+> under a Pauli Z on either qubit. Also known as:
                Bell state, beta_11 (Nielsen-Chuang), EPR state,
                maximally entangled state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0),
                            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(-1 / RealFunctions::sqrt(2), 0.0));
    }

    attribute psiPlusState : QuantumSystemsBase::QuantumState {
        doc /* |Psi+> = ( |01> + |10> ) / sqrt(2): maximally entangled;
                the two qubits always read differently (perfect
                anti-correlation in the computational basis) -- a single
                1 shared by the pair. |Phi+> under a Pauli X on either
                qubit. Also known as: Bell state, beta_01
                (Nielsen-Chuang), EPR state, maximally entangled state,
                the two-qubit W state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0),
                            ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute psiMinusState : QuantumSystemsBase::QuantumState {
        doc /* |Psi-> = ( |01> - |10> ) / sqrt(2): maximally entangled;
                perfect anti-correlation in the computational basis with
                relative phase pi. The singlet state: the same state, up
                to global phase, in every basis --
                (U tensor U) |Psi-> = det(U) |Psi-> (zero total spin).
                |Phi+> under a Pauli Y on either qubit, up to global
                phase. Also known as: Bell state, beta_10
                (Nielsen-Chuang), singlet state, Bohm's EPR state (the
                spin version of the EPR paradox), maximally entangled
                state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0),
                            ComplexFunctions::rect(-1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    // ---------- three qubits: element vectors ---------------------------
    // |ijk> = |i> tensor |j> tensor |k>, Kronecker order.

    attribute '|000>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |000>: (1, 0, 0, 0, 0, 0, 0, 0) in E. Element 1 of
                zzzBasis. */
        :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|001>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |001>: (0, 1, 0, 0, 0, 0, 0, 0) in E. Element 2 of
                zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|010>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |010>: (0, 0, 1, 0, 0, 0, 0, 0) in E. Element 3 of
                zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|011>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |011>: (0, 0, 0, 1, 0, 0, 0, 0) in E. Element 4 of
                zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|100>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |100>: (0, 0, 0, 0, 1, 0, 0, 0) in E. Element 5 of
                zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|101>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |101>: (0, 0, 0, 0, 0, 1, 0, 0) in E. Element 6 of
                zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|110>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |110>: (0, 0, 0, 0, 0, 0, 1, 0) in E. Element 7 of
                zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    attribute '|111>' : ComplexLinearAlgebraFunctions::Vector {
        doc /* |111>: (0, 0, 0, 0, 0, 0, 0, 1) in E. Element 8 of
                zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }

    // ---------- three qubits: bases ------------------------------------

    attribute zzzBasis : QuantumSystemsBase::TensorBasis {
        doc /* Computational basis of three qubits: ('|000>', '|001>', '|010>',
                '|011>', '|100>', '|101>', '|110>', '|111>') -- zBasis tensored with
                itself twice (left = the first two qubits, right = the
                third). The frame of the three-qubit states below. Also
                known as: standard basis. */
        :>> dimension = 8;
        :>> left = zzBasis;
        :>> right = zBasis;
        :>> members = ('|000>', '|001>', '|010>', '|011>', '|100>', '|101>', '|110>', '|111>');
    }

    // ---------- three qubits: states -----------------------------------
    // The two inequivalent classes of genuine tripartite entanglement,
    // one prototype each. Written in zzzBasis.

    attribute ghzState : QuantumSystemsBase::QuantumState {
        doc /* |GHZ> = ( |000> + |111> ) / sqrt(2): the
                Greenberger-Horne-Zeilinger state -- genuine tripartite
                entanglement with perfect three-way correlation (all
                three qubits read alike). Also known as: GHZ state,
                Schrodinger cat state (quantum-computing usage), the
                three-qubit member of the n-qubit GHZ family. Named after
                Greenberger, Horne and Zeilinger. */
        :>> basis = zzzBasis;
        :>> coefficients = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0),
                            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0));
    }

    attribute wState : QuantumSystemsBase::QuantumState {
        doc /* |W> = ( |001> + |010> + |100> ) / sqrt(3): one excitation
                shared among three qubits -- genuine tripartite
                entanglement of the W class, inequivalent to the GHZ
                state: tracing out one qubit leaves the other two
                entangled (a mixture of |00> and |Psi+>), whereas a GHZ
                state does not. Also known as: W state (named by Dür,
                Cirac and Tarrach, who introduced the class). */
        :>> basis = zzzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(3), 0.0),
                            ComplexFunctions::rect(1 / RealFunctions::sqrt(3), 0.0), ComplexFunctions::rect(0.0, 0.0),
                            ComplexFunctions::rect(1 / RealFunctions::sqrt(3), 0.0), ComplexFunctions::rect(0.0, 0.0),
                            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

}
