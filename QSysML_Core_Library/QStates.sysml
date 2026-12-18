library package QStates {
    /* ---------------- Definitions ---------------- */
    attribute def Basis :> Ontology::Basis {
        doc
        /* Basis. Set of basis states spanning a Hilbert space, often complete and orthonormal (3.2.9 Note 2).
         * Basis states are Members of a set of quantum states which span the Hilbert space (3.2.9) of a quantum system */
        /* An example: H and V are basis states of the + basis. D and A are basis states of the × basis. */
        attribute dimension : ScalarValues::Integer;
        attribute members : ComplexLinearAlgebra::Vector[2..*] ordered;
        assert constraint dimensionMatch {
            doc /* size(elements) == dimension -- a basis that
                    disagrees with its own declared dimension is
                    invalid. */
            SequenceFunctions::size(members) == dimension
        }
        assert constraint memberCoherent {
            doc /* every element actually lives in the declared
                    dimension. */
            members->ControlFunctions::forAll { in m : ComplexLinearAlgebra::Vector;
                SequenceFunctions::size(m.c) == dimension }
        }
        assert constraint orthonormal {
            /* <m_j|m_k> = delta_jk (orthonormality implies linear
                independence, so no separate det check). Algebraic
                check is kernel-realized. */
            ComplexLinearAlgebra::isOrthonormal(members)
        }
    }

    attribute def TensorBasis :> Basis {
        doc
        /* a basis PROVEN to be the tensor product of its factor
         * bases -- the subsystem cut is queryable data, not a
         * convention. factors are in Kronecker order, subsystem 1
         * leftmost; the same basis may appear more than once
         * (e.g. zBasis, zBasis), hence nonunique. Member p
         * (1-based) is the tensor product of one member of each
         * factor, the last factor's index running fastest.
         * Produced by formulateTensorBasis. */
        attribute factors : Basis [2..*] ordered nonunique;
        assert constraint dimensionLaw {
            dimension == IntegerFunctions::product(factors.dimension)
        }
    }

    // Hilbert-space calcs: the space spanned by a Basis is C^n in
    // coordinates, n = basis.dimension (ISO/IEC 4879 3.2.1, 3.2.9).
    calc def isInHilbertSpace {
        doc
        /* Membership: true iff theVector is a vector of the Hilbert
         * space spanned by theBasis, i.e. it has theBasis.dimension
         * coordinates. Any vector qualifies (unnormalised, zero, a
         * difference); see isState for states. */
        in theVector : ComplexLinearAlgebra::Vector;
        in theBasis : Basis;
        return result : ScalarValues::Boolean = theVector.dimension == theBasis.dimension;
    }
    calc def isState {
        doc
        /* Postulate 1: true iff theVector is a state of the Hilbert
         * space spanned by theBasis -- a vector of that space with
         * unit norm. Exact form: <v|v> == 1 (no square root), via
         * ComplexLinearAlgebra::isNormalised. Global phase is not
         * checked; pair with isCanonical. */
        in theVector : ComplexLinearAlgebra::Vector;
        in theBasis : Basis;
        return result : ScalarValues::Boolean =
            isInHilbertSpace(theVector, theBasis) and
            ComplexLinearAlgebra::isNormalised(theVector.c);
    }
    calc def inSameHilbertSpace {
        doc
        /* true iff all theVectors have the same number of
         * coordinates, so that inner products, distances and angles
         * between them are defined. */
        in theVectors : ComplexLinearAlgebra::Vector [2..*] ordered nonunique;
        return result : ScalarValues::Boolean =
            theVectors->ControlFunctions::forAll { in v : ComplexLinearAlgebra::Vector;
                v.dimension == (theVectors#(1) as ComplexLinearAlgebra::Vector).dimension };
    }
    calc def distance {
        doc
        /* d(u, v) = ||u - v||: the distance the inner product
         * defines (3.2.1). theVectors = (u, v). */
        in theVectors : ComplexLinearAlgebra::Vector [2] ordered nonunique;
        return separation : ScalarValues::Real =
            ComplexLinearAlgebra::norm(ComplexLinearAlgebra::vectorSubtraction(theVectors));
        assert constraint sameSpace { inSameHilbertSpace(theVectors) }
    }
    calc def angle {
        doc
        /* arccos(|<u|v>| / (||u|| ||v||)), with
         * |z| = sqrt(re(complexConjugate(z) * z)): the angle the inner
         * product defines (3.2.1), for nonzero u and v. The
         * absolute value makes it blind to global phase, so two
         * representatives of one state have angle 0.
         * theVectors = (u, v). */
        in theVectors : ComplexLinearAlgebra::Vector [2] ordered nonunique;
        attribute amplitude : ScalarValues::Complex = ComplexLinearAlgebra::innerProduct(
            theVectors#(1) as ComplexLinearAlgebra::Vector, theVectors#(2) as ComplexLinearAlgebra::Vector);
        attribute overlap : ScalarValues::Real = RealFunctions::sqrt(
            ComplexFunctions::re(ComplexLinearAlgebra::complexConjugate(amplitude) * amplitude));
        attribute lengths : ScalarValues::Real =
            ComplexLinearAlgebra::norm(theVectors#(1) as ComplexLinearAlgebra::Vector) *
            ComplexLinearAlgebra::norm(theVectors#(2) as ComplexLinearAlgebra::Vector);
        return theta : ScalarValues::Real =
            TrigFunctions::arccos((overlap / lengths) as TrigFunctions::UnitBoundedReal);
        assert constraint sameSpace { inSameHilbertSpace(theVectors) }
    }
    calc def isOrthogonal {
        doc
        /* true iff <u|v> == 0: perfectly distinguishable states
         * (Nielsen-Chuang Box 2.3). theVectors = (u, v). */
        in theVectors : ComplexLinearAlgebra::Vector [2] ordered nonunique;
        return result : ScalarValues::Boolean =
            ComplexLinearAlgebra::innerProduct(
                theVectors#(1) as ComplexLinearAlgebra::Vector, theVectors#(2) as ComplexLinearAlgebra::Vector)
            == ComplexFunctions::rect(0.0, 0.0);
        assert constraint sameSpace { inSameHilbertSpace(theVectors) }
    }
    calc def transitionProbability {
        doc
        /* |<bra|ket>|^2 = re(complexConjugate(z) * z), z = <bra|ket>:
         * the Born probability that a system in state
         * ket is found in state bra by a projective measurement
         * that includes bra. Both are states of the same space. */
        in bra : ComplexLinearAlgebra::Vector;
        in ket : ComplexLinearAlgebra::Vector;
        attribute amplitude : ScalarValues::Complex = ComplexLinearAlgebra::innerProduct(bra, ket);
        return probability : ScalarValues::Real =
            ComplexFunctions::re(ComplexLinearAlgebra::complexConjugate(amplitude) * amplitude);
        assert constraint sameSpace { inSameHilbertSpace((bra, ket)) }
    }
    calc def basisMatrix {
        doc
        /* B = [b_1 ... b_n]: the matrix whose columns are the
         * basis members in standard coordinates. For coefficients
         * c in theBasis, the standard coordinates are B c. */
        in theBasis : Basis;
        return resultMatrix : ComplexLinearAlgebra::SquareMatrix =
            ComplexLinearAlgebra::matrixFromColumns(theBasis.members) as ComplexLinearAlgebra::SquareMatrix;
    }
    calc def inBasis {
        doc
        /* B-dagger M B: theMatrix, written in standard coordinates,
         * rewritten in the coordinates of theBasis (orthonormal, so
         * B-inverse = B-dagger). Gate and projector matrices in
         * Operators are in standard coordinates; a state's
         * coefficients are in its own basis. */
        in theMatrix : ComplexLinearAlgebra::SquareMatrix;
        in theBasis : Basis;
        return resultMatrix : ComplexLinearAlgebra::SquareMatrix =
            ComplexLinearAlgebra::matrixMultiplication((
                ComplexLinearAlgebra::adjoint(basisMatrix(theBasis)), theMatrix, basisMatrix(theBasis)))
            as ComplexLinearAlgebra::SquareMatrix;
        assert constraint sameDimension { theMatrix.dimension == theBasis.dimension }
    }
    calc def isSuperpositionIn {
        doc
        /* true iff theState, re-expressed in theBasis, has at least
         * two nonzero coordinates. Change of basis: B_new-dagger B_old c. */
        in theState : QuantumState;
        in theBasis : Basis;
        private attribute coordinates : ComplexLinearAlgebra::Vector =
            ComplexLinearAlgebra::matrixVectorMultiplication(
                ComplexLinearAlgebra::matrixMultiplication((
                    ComplexLinearAlgebra::adjoint(basisMatrix(theBasis)), basisMatrix(theState.basis))),
                theState.stateVector);
        return result : ScalarValues::Boolean = ComplexLinearAlgebra::isSuperposition(coordinates.c);
        assert constraint sameSpace { theState.basis.dimension == theBasis.dimension }
    }

    calc def formulateTensorBasis {
        doc
        /* the composite basis of theFactors, in Kronecker order
         * (subsystem 1 leftmost): member p is vectorTensorProduct of
         * one member of each factor, the last factor's index running
         * fastest. Kernel-realized. */
        in theFactors : Basis [2..*] ordered nonunique;
        return resultBasis : TensorBasis;
        assert constraint factorsKept { resultBasis.factors == theFactors }
    }
    calc def isEntangledAcross {
        doc
        /* true iff theState is NOT a product across the split
         * "theSubsystems | every other factor": the listed factor
         * positions (1-based, in basis.factors) form one side, the
         * rest the other. Schmidt rank > 1 across that split. Any
         * split is allowed, not only between neighbours. SCOPE: pure
         * states; mixed-state separability is not decided here.
         * Kernel-realized. */
        in theState : JointQuantumState;
        in theSubsystems : ScalarValues::Positive [1..*];
        return result : ScalarValues::Boolean;
        assert constraint properSplit {
            doc /* both sides are non-empty and every listed position is a factor. */
            SequenceFunctions::size(theSubsystems) < SequenceFunctions::size(theState.basis.factors) and
            theSubsystems->ControlFunctions::forAll { in p : ScalarValues::Positive;
                p <= SequenceFunctions::size(theState.basis.factors) }
        }
    }
    calc def entanglementGroups {
        doc
        /* the entanglement structure of theState: one group label per
         * factor of its TensorBasis, in factor order. Factors with the
         * same label are entangled together; different labels are in
         * product. This is the finest split of the state into product
         * pieces, which is unique for a pure state. Labels are numbered
         * in order of first appearance, so the result is canonical,
         * e.g. Bell pair on qubits 1 and 3 with |0> on qubit 2 gives
         * (1, 2, 1). Kernel-realized. */
        in theState : JointQuantumState;
        return groups : ScalarValues::Positive [2..*] ordered nonunique;
        assert constraint onePerFactor {
            SequenceFunctions::size(groups) == SequenceFunctions::size(theState.basis.factors)
        }
        assert constraint firstLabelIsOne { groups#(1) == 1 }
        assert constraint groupsAreProductPieces {
            doc /* each group, split from the rest, is not entangled
                    with it (isEntangledAcross is false). A group that
                    holds every factor has no rest and is skipped. */
            groups->ControlFunctions::forAll { in g : ScalarValues::Positive;
                SequenceFunctions::size(groups->ControlFunctions::select { in h : ScalarValues::Positive; h == g })
                    == SequenceFunctions::size(groups) or
                not isEntangledAcross(theState,
                    (1..SequenceFunctions::size(groups))->ControlFunctions::select { in i : ScalarValues::Integer;
                        groups#(i) == g } as ScalarValues::Positive) }
        }
    }

    attribute def QuantumState :> Ontology::QuantumState {
        doc
        /* description of the state of a quantum system (3.2.6) defining the probability distribution of possible outcomes of any measurement upon it.
         * A quantum state can be mathematically represented by a vector or,
         * more generally, a density operator (3.2.2) in the complex Hilbert space (3.2.1). */
        attribute basis : Basis;
        attribute coefficients : ScalarValues::Complex [1..*] ordered;
        attribute superposition : ScalarValues::Boolean = isSuperpositionIn(self as QuantumState, basis) {
            doc /* superposition in the state's own basis; for another
                    basis call isSuperpositionIn(state, otherBasis). */
        }
        attribute stateVector : ComplexLinearAlgebra::Vector {
            doc /* |psi> as a vector: the coefficients are its
                    coordinates in the orthonormal basis. */
            :>> c = coefficients;
        }
        assert constraint hilbertSpace {
            doc /* Postulate 1: the state is a unit vector of the
                    Hilbert space its basis spans. */
            isState(stateVector, basis)
        }
        assert constraint canonical {
            /* first nonzero coefficient real-positive (ray
             * convention) -- positional logic is kernel-realized. */
            ComplexLinearAlgebra::isCanonical(coefficients)
        }
    }

    attribute def JointQuantumState :> QuantumState {
        doc
        /* a quantum state of a composite system: its basis is a
         * TensorBasis, so the subsystem cuts are known. */
        attribute :>> basis : TensorBasis;
        attribute groups : ScalarValues::Positive [2..*] ordered nonunique =
            entanglementGroups(self as JointQuantumState) {
            doc /* entanglement structure, one label per factor. */
        }
        attribute fullyProduct : ScalarValues::Boolean =
            (1..SequenceFunctions::size(groups))->ControlFunctions::forAll { in i : ScalarValues::Integer;
                groups#(i) == i } {
            doc /* every factor in its own group: a full product state.
                    With first-appearance labels this means groups == (1, 2, ..., n). */
        }
        attribute entangled : ScalarValues::Boolean = not fullyProduct {
            doc /* at least two factors share a group. */
        }
        attribute genuinelyMultipartite : ScalarValues::Boolean =
            groups->ControlFunctions::forAll { in g : ScalarValues::Positive; g == 1 } {
            doc /* all factors in one group, e.g. GHZ and W states. */
        }
        assert constraint productBasis {
            doc /* the basis members really are the Kronecker products
                    of the factor members. */
            basis.members == formulateTensorBasis(basis.factors).members
        }
    }

    /* ---------------- Single qubit ---------------- */
    // Hilbert spaces
    // Coordinate vectors
    attribute '|0>' : ComplexLinearAlgebra::Vector {
        doc
        /* |0> as a coordinate vector: (1, 0) in E. Element 1 of
         * zBasis; as a state, see zeroState. */
        :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|1>' : ComplexLinearAlgebra::Vector {
        doc
        /* |1> as a coordinate vector: (0, 1) in E. Element 2 of
         * zBasis; as a state, see oneState. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    attribute '|+>' : ComplexLinearAlgebra::Vector {
        doc
        /* |+> = ( |0> + |1> ) / sqrt(2) as a coordinate vector:
         * (1 / sqrt(2), 1 / sqrt(2)) in E -- the +1 eigenvector of
         * the Pauli X operator. Element 1 of xBasis; as a state,
         * see plusState. */
        :>> c = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0));
    }
    attribute '|->' : ComplexLinearAlgebra::Vector {
        doc
        /* |-> = ( |0> - |1> ) / sqrt(2) as a coordinate vector:
         * (1 / sqrt(2), -1 / sqrt(2)) in E -- the -1 eigenvector of
         * the Pauli X operator. Element 2 of xBasis; as a state,
         * see minusState. */
        :>> c = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(-1 / RealFunctions::sqrt(2), 0.0));
    }
    attribute '|+i>' : ComplexLinearAlgebra::Vector {
        doc
        /* |+i> = ( |0> + i|1> ) / sqrt(2) as a coordinate vector:
         * (1 / sqrt(2), i / sqrt(2)) in E -- the +1 eigenvector of
         * the Pauli Y operator. Element 1 of yBasis; as a state,
         * see plusIState. */
        :>> c = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 1 / RealFunctions::sqrt(2)));
    }
    attribute '|-i>' : ComplexLinearAlgebra::Vector {
        doc
        /* |-i> = ( |0> - i|1> ) / sqrt(2) as a coordinate vector:
         * (1 / sqrt(2), -i / sqrt(2)) in E -- the -1 eigenvector of
         * the Pauli Y operator. Element 2 of yBasis; as a state,
         * see minusIState. */
        :>> c = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, -1 / RealFunctions::sqrt(2)));
    }

    // Bases
    attribute zBasis : Basis {
        doc
        /* Computational basis: ('|0>', '|1>') = { |0>, |1> } -- the
         * eigenbasis of the Pauli Z operator (eigenvalues +1, -1).
         * Its elements are the standard basis E itself, so zBasis
         * coordinates equal E-coordinates. Also known as: standard
         * basis, Z basis, sigma_z eigenbasis, rectilinear basis
         * (photon polarisation |H>, |V>). Source: Nielsen-Chuang
         * sec 1.2. */
        :>> dimension = 2;
        :>> members = ('|0>', '|1>');
    }
    attribute xBasis : Basis {
        doc
        /* Hadamard basis: ('|+>', '|->') = { |+>, |-> } -- the eigenbasis
         * of the Pauli X operator (eigenvalues +1, -1). Also known
         * as: diagonal basis, X basis, sigma_x eigenbasis, diagonal
         * polarisation basis (photon |D>, |A>). */
        :>> dimension = 2;
        :>> members = ('|+>', '|->');
    }
    attribute yBasis : Basis {
        doc
        /* Circular basis: ('|+i>', '|-i>') = { |+i>, |-i> } -- the
         * eigenbasis of the Pauli Y operator (eigenvalues +1, -1).
         * Also known as: Y basis, sigma_y eigenbasis, circular
         * polarisation basis (photon |R>, |L> -- which is which
         * depends on convention). */
        :>> dimension = 2;
        :>> members = ('|+i>', '|-i>');
    }

    // States
    attribute zeroState : QuantumState {
        doc
        /* |0>: the 0 computational state -- a computational-basis
         * measurement returns 0 with certainty; north pole of the
         * Bloch sphere. Element 1 of zBasis. Also known as:
         * computational basis state |0>, ket 0; spin-up in a
         * spin-1/2 reading, ground state |g> where |0> is the
         * lowest energy level, logical 0 when it encodes a
         * classical bit. Source: Nielsen-Chuang sec 1.2. */
        :>> basis = zBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute oneState : QuantumState {
        doc
        /* |1>: the 1 computational state -- a computational-basis
         * measurement returns 1 with certainty; south pole of the
         * Bloch sphere. Element 2 of zBasis. Also known as:
         * computational basis state |1>, ket 1; spin-down in a
         * spin-1/2 reading, excited state |e> where |1> is the
         * higher energy level, logical 1 when it encodes a
         * classical bit. Source: Nielsen-Chuang sec 1.2. */
        :>> basis = zBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    attribute plusState : QuantumState {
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
        :>> basis = xBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute minusState : QuantumState {
        doc
        /* |-> = ( |0> - |1> ) / sqrt(2): the equal superposition
         * with relative phase pi, -1 eigenstate of the Pauli X
         * operator (an xBasis measurement returns - with
         * certainty); negative x axis of the Bloch sphere. Element 2
         * of xBasis, in which it is written here; in zBasis its
         * coefficients are ('|->').c. Also known as: minus state, X-basis
         * '-' state, anti-diagonal state |A> (photon). Source:
         * Nielsen-Chuang sec 1.2. */
        :>> basis = xBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    attribute plusIState : QuantumState {
        doc
        /* |+i> = ( |0> + i|1> ) / sqrt(2): the equal superposition
         * with relative phase +pi/2, +1 eigenstate of the Pauli Y
         * operator (a yBasis measurement returns +i with
         * certainty); positive y axis of the Bloch sphere. Element 1
         * of yBasis, in which it is written here; in zBasis its
         * coefficients are ('|+i>').c. Also known as: +i state, |i> state,
         * Y-basis '+' state, circular state |R> or |L> (photon, by
         * convention). Source: Nielsen-Chuang sec 1.2. */
        :>> basis = yBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute minusIState : QuantumState {
        doc
        /* |-i> = ( |0> - i|1> ) / sqrt(2): the equal superposition
         * with relative phase -pi/2, -1 eigenstate of the Pauli Y
         * operator (a yBasis measurement returns -i with
         * certainty); negative y axis of the Bloch sphere. Element 2
         * of yBasis, in which it is written here; in zBasis its
         * coefficients are ('|-i>').c. Also known as: -i state, Y-basis
         * '-' state, circular state |R> or |L> (photon, by
         * convention). Source: Nielsen-Chuang sec 1.2. */
        :>> basis = yBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }

    /* ---------------- Two qubits ---------------- */
    // Hilbert spaces
    // Coordinate vectors
    attribute '|00>' : ComplexLinearAlgebra::Vector {
        doc
        /* |00> = |0> tensor |0>: (1, 0, 0, 0) in E. Element 1 of
         * zzBasis; as a state, see zeroZeroState. */
        :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|01>' : ComplexLinearAlgebra::Vector {
        doc
        /* |01> = |0> tensor |1>: (0, 1, 0, 0) in E. Element 2 of
         * zzBasis; as a state, see zeroOneState. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|10>' : ComplexLinearAlgebra::Vector {
        doc
        /* |10> = |1> tensor |0>: (0, 0, 1, 0) in E. Element 3 of
         * zzBasis; as a state, see oneZeroState. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|11>' : ComplexLinearAlgebra::Vector {
        doc
        /* |11> = |1> tensor |1>: (0, 0, 0, 1) in E. Element 4 of
         * zzBasis; as a state, see oneOneState. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    // Bases
    attribute zzBasis : TensorBasis {
        doc
        /* Computational basis of two qubits: ('|00>', '|01>', '|10>', '|11>')
         * = { |00>, |01>, |10>, |11> } in Kronecker order -- the
         * tensor product of zBasis with itself (factor k =
         * qubit k). The frame of every two-qubit
         * state below. Also known as: standard basis, Z tensor Z
         * basis. Source: Nielsen-Chuang sec 1.3.5 (composite
         * systems). */
        :>> dimension = 4;
        :>> factors = (zBasis, zBasis);
        :>> members = ('|00>', '|01>', '|10>', '|11>');
    }
    // States
    attribute zeroZeroState : QuantumState {
        doc
        /* |00> = |0> tensor |0>: both qubits in the 0 state -- the
         * usual initial state of a two-qubit register. A product
         * (separable) state. Also known as: computational basis
         * state |00>, the all-zero state. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute zeroOneState : QuantumState {
        doc
        /* |01> = |0> tensor |1>: first qubit 0, second qubit 1. A
         * product (separable) state. Also known as: computational
         * basis state |01>. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute oneZeroState : QuantumState {
        doc
        /* |10> = |1> tensor |0>: first qubit 1, second qubit 0. A
         * product (separable) state. Also known as: computational
         * basis state |10>. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute oneOneState : QuantumState {
        doc
        /* |11> = |1> tensor |1>: both qubits in the 1 state. A
         * product (separable) state. Also known as: computational
         * basis state |11>, the all-one state. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    attribute phiPlusState : JointQuantumState {
        doc
        /* |Phi+> = ( |00> + |11> ) / sqrt(2): maximally entangled;
         * the two qubits always read alike (perfect correlation in
         * the computational basis). Prepared from |00> by a Hadamard
         * on the first qubit and a CNOT. Also known as: Bell state
         * (the archetype), beta_00 (Nielsen-Chuang), EPR state, EPR
         * pair, maximally entangled state, the two-qubit GHZ (cat)
         * state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(2), 0.0));
    }
    attribute phiMinusState : JointQuantumState {
        doc
        /* |Phi-> = ( |00> - |11> ) / sqrt(2): maximally entangled;
         * perfect correlation in the computational basis with
         * relative phase pi between the |00> and |11> branches.
         * |Phi+> under a Pauli Z on either qubit. Also known as:
         * Bell state, beta_11 (Nielsen-Chuang), EPR state,
         * maximally entangled state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(-1 /
                           RealFunctions::sqrt(2), 0.0));
    }
    attribute psiPlusState : JointQuantumState {
        doc
        /* |Psi+> = ( |01> + |10> ) / sqrt(2): maximally entangled;
         * the two qubits always read differently (perfect
         * anti-correlation in the computational basis) -- a single
         * 1 shared by the pair. |Phi+> under a Pauli X on either
         * qubit. Also known as: Bell state, beta_01
         * (Nielsen-Chuang), EPR state, maximally entangled state,
         * the two-qubit W state. Source: Nielsen-Chuang ch. 1. */
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute psiMinusState : JointQuantumState {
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
        :>> basis = zzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(-1 /
                           RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0));
    }

    /* ---------------- Three qubits ---------------- */
    // Hilbert spaces
    // Coordinate vectors
    attribute '|000>' : ComplexLinearAlgebra::Vector {
        doc
        /* |000>: (1, 0, 0, 0, 0, 0, 0, 0) in E. Element 1 of
         * zzzBasis. */
        :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|001>' : ComplexLinearAlgebra::Vector {
        doc
        /* |001>: (0, 1, 0, 0, 0, 0, 0, 0) in E. Element 2 of
         * zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|010>' : ComplexLinearAlgebra::Vector {
        doc
        /* |010>: (0, 0, 1, 0, 0, 0, 0, 0) in E. Element 3 of
         * zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|011>' : ComplexLinearAlgebra::Vector {
        doc
        /* |011>: (0, 0, 0, 1, 0, 0, 0, 0) in E. Element 4 of
         * zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|100>' : ComplexLinearAlgebra::Vector {
        doc
        /* |100>: (0, 0, 0, 0, 1, 0, 0, 0) in E. Element 5 of
         * zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|101>' : ComplexLinearAlgebra::Vector {
        doc
        /* |101>: (0, 0, 0, 0, 0, 1, 0, 0) in E. Element 6 of
         * zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|110>' : ComplexLinearAlgebra::Vector {
        doc
        /* |110>: (0, 0, 0, 0, 0, 0, 1, 0) in E. Element 7 of
         * zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute '|111>' : ComplexLinearAlgebra::Vector {
        doc
        /* |111>: (0, 0, 0, 0, 0, 0, 0, 1) in E. Element 8 of
         * zzzBasis. */
        :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                 ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    // Bases
    attribute zzzBasis : TensorBasis {
        doc
        /* Computational basis of three qubits: ('|000>', '|001>', '|010>',
         * '|011>', '|100>', '|101>', '|110>', '|111>') -- zBasis tensored with
         * itself three times (factor k = qubit k). The frame of the
         * three-qubit states below. Also
         * known as: standard basis. */
        :>> dimension = 8;
        :>> factors = (zBasis, zBasis, zBasis);
        :>> members = ('|000>', '|001>', '|010>', '|011>', '|100>', '|101>', '|110>', '|111>');
    }
    // States
    attribute ghzState : JointQuantumState {
        doc
        /* |GHZ> = ( |000> + |111> ) / sqrt(2): the
         * Greenberger-Horne-Zeilinger state -- genuine tripartite
         * entanglement with perfect three-way correlation (all
         * three qubits read alike). Also known as: GHZ state,
         * Schrodinger cat state (quantum-computing usage), the
         * three-qubit member of the n-qubit GHZ family. Named after
         * Greenberger, Horne and Zeilinger. */
        :>> basis = zzzBasis;
        :>> coefficients = (ComplexFunctions::rect(1 /
                                               RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                                               ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                                               ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0));
    }
    attribute wState : JointQuantumState {
        doc
        /* |W> = ( |001> + |010> + |100> ) / sqrt(3): one excitation
         * shared among three qubits -- genuine tripartite
         * entanglement of the W class, inequivalent to the GHZ
         * state: tracing out one qubit leaves the other two
         * entangled (a mixture of |00> and |Psi+>), whereas a GHZ
         * state does not. Also known as: W state (named by Dür,
         * Cirac and Tarrach, who introduced the class). */
        :>> basis = zzzBasis;
        :>> coefficients = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(3), 0.0), ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(3), 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1 /
                           RealFunctions::sqrt(3), 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
}
