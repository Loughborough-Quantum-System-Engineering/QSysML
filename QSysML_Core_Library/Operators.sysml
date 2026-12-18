library package Operators {

    attribute def QuantumOperator :> Ontology::QuantumOperator {
        doc /* Quantum operator (3.2.11). Operator acting on quantum states in Hilbert space. */
        attribute operatorMatrix : ComplexLinearAlgebra::Matrix [1];
    }

    attribute def UnitaryOperator :> QuantumOperator {
        attribute :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix;
        attribute subsystemDimensions : ScalarValues::Positive [1..*] ordered;
        /* the factor structure: subsystem k's Hilbert-space dimension,
         * subsystem 1 leftmost in the Kronecker order. One entry = the
         * operator acts on one subsystem jointly (no cut recorded);
         * (2, 2) = two qubit subsystems; (3, 2) = qutrit control,
         * qubit target. Dimension is multiplicative over the tensor
         * product, so the product is the operator's dimension. */
        assert constraint factorsSpanTheSpace {
            IntegerFunctions::product(subsystemDimensions) == operatorMatrix.dimension
        }
    }

    attribute identity : UnitaryOperator {
        doc
        /* I = [[1, 0], [0, 1]] -- columns (|0>, |1>): every state is
         * its own image; the neutral element of composition
         * (I . U = U . I = U). The n-fold tensor product
         * I (x) ... (x) I is the n-qubit identity. Also known as:
         * identity operator, unit matrix, Pauli I (sigma_0),
         * no-operation ('nop') gate. */
        :>> subsystemDimensions = 2;
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 2;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
        }
    }
    attribute pauliX : UnitaryOperator {
        doc
        /* X = [[0, 1], [1, 0]] -- columns (|1>, |0>): |0> -> |1>,
         * |1> -> |0>, the bit flip. Hermitian (an observable),
         * unitary and its own inverse (X . X = I); eigenvectors |+>
         * (+1) and |-> (-1). With pauliY and pauliZ: X . Y = iZ,
         * Y . Z = iX, Z . X = iY, and any two distinct Paulis
         * anticommute. Also known as: Pauli operator sigma_x
         * (sigma_1), NOT gate, bit-flip gate, X gate. */
        :>> subsystemDimensions = 2;
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 2;
            :>> elements = (
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
        }
    }
    attribute pauliY : UnitaryOperator {
        doc
        /* Y = [[0, -i], [i, 0]] -- columns (i |1>, -i |0>): |0> -> i |1>,
         * |1> -> -i |0>, a bit flip with a phase flip. Hermitian,
         * unitary and its own inverse; eigenvectors |+i> (+1) and
         * |-i> (-1). Also known as: Pauli operator sigma_y (sigma_2),
         * Y gate. */
        :>> subsystemDimensions = 2;
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 2;
            :>> elements = (
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, -1.0),
                ComplexFunctions::rect(0.0, 1.0), ComplexFunctions::rect(0.0, 0.0));
        }
    }
    attribute pauliZ : UnitaryOperator {
        doc
        /* Z = [[1, 0], [0, -1]] -- columns (|0>, -|1>): |0> -> |0>,
         * |1> -> -|1>, the phase flip. Hermitian, unitary and its own
         * inverse; eigenbasis zBasis. Also known as: Pauli operator
         * sigma_z (sigma_3), phase-flip gate, Z gate. */
        :>> subsystemDimensions = 2;
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 2;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(-1.0, 0.0));
        }
    }
    attribute hadamard : UnitaryOperator {
        doc
        /* H = (1/sqrt(2)) [[1, 1], [1, -1]] -- columns (|+>, |->):
         * |0> -> |+>, |1> -> |->. Interchanges the z and x basis views
         * (H Z H = X, H X H = Z, H Y H = -Y). Hermitian and its own
         * inverse (H . H = I); the 1-qubit quantum Fourier
         * transform; the single-qubit Clifford generator. Also known
         * as: Hadamard gate, Hadamard transform, H gate. */
        :>> subsystemDimensions = 2;
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 2;
            :>> elements = (
                ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0),
                ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0), ComplexFunctions::rect(-1 / RealFunctions::sqrt(2), 0.0));
        }
    }
    attribute phase : UnitaryOperator {
        doc
        /* S = [[1, 0], [0, i]] -- columns (|0>, i |1>): |1> -> i |1>, a
         * pi/2 phase shift of the 1 state. S . S = Z; its inverse is
         * the conjugate transpose (the 'S-dagger'). Also known as: S
         * gate, phase gate, phase-shift gate, square root of Z,
         * P(pi/2). */
        :>> subsystemDimensions = 2;
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 2;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 1.0));
        }
    }
    attribute piOverEight : UnitaryOperator {
        doc
        /* T = [[1, 0], [0, e^{i pi/4}]] -- columns (|0>,
         * e^{i pi/4} |1>): |1> -> e^{i pi/4} |1>, a pi/4 phase shift of
         * the 1 state. T . T = S; its inverse is the conjugate
         * transpose (the 'T-dagger'). The Clifford gates plus T form
         * a universal gate set. Also known as: T gate, pi/8 gate,
         * P(pi/4), square root of S. */
        :>> subsystemDimensions = 2;
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 2;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::polar(1.0, TrigFunctions::pi / 4.0));
        }
    }
    attribute sqrtX : UnitaryOperator {
        doc
        /* sqrt(X) = 1/2 [[1 + i, 1 - i], [1 - i, 1 + i]] -- columns
         * ((1 + i, 1 - i) / 2, (1 - i, 1 + i) / 2). Its own square is
         * the Pauli X operator; a Clifford operator. Also known as:
         * SX, square-root of NOT. */
        :>> subsystemDimensions = 2;
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 2;
            :>> elements = (
                ComplexFunctions::rect(0.5, 0.5), ComplexFunctions::rect(0.5, -0.5),
                ComplexFunctions::rect(0.5, -0.5), ComplexFunctions::rect(0.5, 0.5));
        }
    }
    attribute cnot : UnitaryOperator {
        doc
        /* Controlled-NOT, control = first qubit, target = second:
         * |00> -> |00>, |01> -> |01>, |10> -> |11>, |11> -> |10> --
         * columns (|00>, |01>, |11>, |10>). Entangling: after a Hadamard
         * on the first qubit it turns |00> into the Bell state
         * |Phi+>. Its own inverse. Also known as: controlled-NOT, CX,
         * controlled-X, CNOT gate, Feynman gate (reversible
         * computing). */
        :>> subsystemDimensions = (2, 2);
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 4;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
        }
    }
    attribute cz : UnitaryOperator {
        doc
        /* Controlled-Z, control = first qubit: |11> -> -|11>, the
         * three other basis states fixed -- columns (|00>, |01>, |10>,
         * -|11>). Symmetric in its two qubits; its own inverse. A
         * Hadamard on the target before and after turns it into the
         * CNOT. Also known as: controlled-Z, CZ, controlled-Pauli-Z,
         * controlled-phase gate CP(pi). */
        :>> subsystemDimensions = (2, 2);
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 4;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(-1.0, 0.0));
        }
    }
    attribute swap : UnitaryOperator {
        doc
        /* SWAP: |01> -> |10>, |10> -> |01>, |00> and |11> fixed --
         * columns (|00>, |10>, |01>, |11>). Exchanges the two qubits.
         * Its own inverse. Never entangles a product state, but
         * moves entanglement: swapping with a qubit's entangled
         * partner hands the entanglement over. Three CNOTs with
         * alternating control compose to it. Also known as: SWAP,
         * exchange operator, swap gate. */
        :>> subsystemDimensions = (2, 2);
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 4;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
        }
    }
    attribute iswap : UnitaryOperator {
        doc
        /* iSWAP: |01> -> i|10>, |10> -> i|01>, |00> and |11> fixed
         * -- columns (|00>, i |10>, i |01>, |11>). The swap up to a
         * phase: exp(i pi/4 (X (x) X + Y (x) Y)). Its inverse is the
         * conjugate transpose (the 'iSWAP-dagger'). Also known as:
         * iSWAP, imaginary swap, iSWAP gate. */
        :>> subsystemDimensions = (2, 2);
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 4;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 1.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 1.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
        }
    }
    attribute sqrtSwap : UnitaryOperator {
        doc
        /* sqrt(SWAP): the identity on |00> and |11>; on the |01>,
         * |10> subspace the block 1/2 [[1 + i, 1 - i], [1 - i, 1 + i]]
         * -- columns (|00>, ((1 + i) |01> + (1 - i) |10>) / 2,
         * ((1 - i) |01> + (1 + i) |10>) / 2, |11>). Its own square is
         * the swap (sqrtSwap . sqrtSwap = swap). Also known as:
         * square root of SWAP, sqrt-SWAP gate. */
        :>> subsystemDimensions = (2, 2);
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 4;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.5, 0.5), ComplexFunctions::rect(0.5, -0.5), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.5, -0.5), ComplexFunctions::rect(0.5, 0.5), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
        }
    }
    attribute toffoli : UnitaryOperator {
        doc
        /* Controlled-controlled-NOT, controls = first two qubits,
         * target = third: |110> -> |111>, |111> -> |110>, the six
         * other basis states fixed -- columns (|000>, |001>, |010>,
         * |011>, |100>, |101>, |111>, |110>). Its own inverse. Universal
         * for classical reversible computation; with the Hadamard,
         * universal for quantum computation. Also known as: Toffoli,
         * CCNOT, CCX, controlled-controlled-X, Toffoli gate. */
        :>> subsystemDimensions = (2, 2, 2);
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 8;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
        }
    }
    attribute fredkin : UnitaryOperator {
        doc
        /* Controlled swap, control = first qubit, swapping the
         * second and third: |101> -> |110>, |110> -> |101>, the six
         * other basis states fixed -- columns (|000>, |001>, |010>,
         * |011>, |100>, |110>, |101>, |111>). Its own inverse;
         * conservative (it preserves the number of 1s). Also known
         * as: Fredkin, CSWAP, controlled-SWAP, Fredkin gate. */
        :>> subsystemDimensions = (2, 2, 2);
        :>> operatorMatrix : ComplexLinearAlgebra::UnitaryMatrix {
            :>> dimension = 8;
            :>> elements = (
                ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
        }
    }
    attribute zeroProjector : ComplexLinearAlgebra::ProjectorMatrix {
        doc
        /* P0 = |0><0| = [[1, 0], [0, 0]] -- columns ((1, 0), (0, 0)):
         * the projector onto the 0 state, i.e. the measurement
         * operator of outcome 0 in a computational-basis (zBasis)
         * measurement. Hermitian and idempotent (P0 . P0 = P0);
         * zeroProjector + oneProjector = I (completeness). Not
         * unitary, hence a ProjectorMatrix and not a
         * Ontology::UnitaryOperator. Also known as: projection
         * operator onto |0>, |0><0|, measurement operator M0. */
        :>> dimension = 2;
        :>> elements = (
            ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute oneProjector : ComplexLinearAlgebra::ProjectorMatrix {
        doc
        /* P1 = |1><1| = [[0, 0], [0, 1]] -- columns ((0, 0), (0, 1)):
         * the projector onto the 1 state, i.e. the measurement
         * operator of outcome 1 in a computational-basis (zBasis)
         * measurement. Hermitian and idempotent. Not unitary, hence
         * a HermitianMatrix and not a Ontology::UnitaryOperator. Also
         * known as: projection operator onto |1>, |1><1|, measurement
         * operator M1. */
        :>> dimension = 2;
        :>> elements = (
            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
    }
    attribute plusProjector : ComplexLinearAlgebra::ProjectorMatrix {
        doc
        /* P+ = |+><+| = 1/2 [[1, 1], [1, 1]] -- columns (|+> / sqrt(2),
         * |+> / sqrt(2)): the projector onto |+>, i.e. the measurement
         * operator of outcome + in an xBasis (Hadamard-basis)
         * measurement; hadamard . zeroProjector . hadamard. Hermitian
         * and idempotent; plusProjector + minusProjector = I. Not
         * unitary, hence a ProjectorMatrix and not a
         * Ontology::UnitaryOperator. Also known as: projection
         * operator onto |+>, |+><+|. */
        :>> dimension = 2;
        :>> elements = (
            ComplexFunctions::rect(0.5, 0.0), ComplexFunctions::rect(0.5, 0.0),
            ComplexFunctions::rect(0.5, 0.0), ComplexFunctions::rect(0.5, 0.0));
    }
    attribute minusProjector : ComplexLinearAlgebra::ProjectorMatrix {
        doc
        /* P- = |-><-| = 1/2 [[1, -1], [-1, 1]] -- columns
         * (|-> / sqrt(2), -|-> / sqrt(2)): the projector onto |->,
         * i.e. the measurement operator of outcome - in an xBasis
         * measurement; hadamard . oneProjector . hadamard. Hermitian
         * and idempotent. Not unitary, hence a ProjectorMatrix and not
         * a Ontology::UnitaryOperator. Also known as: projection
         * operator onto |->, |-><-|. */
        :>> dimension = 2;
        :>> elements = (
            ComplexFunctions::rect(0.5, 0.0), ComplexFunctions::rect(-0.5, 0.0),
            ComplexFunctions::rect(-0.5, 0.0), ComplexFunctions::rect(0.5, 0.0));
    }
    attribute plusIProjector : ComplexLinearAlgebra::ProjectorMatrix {
        doc
        /* P+i = |+i><+i| = 1/2 [[1, -i], [i, 1]] -- columns
         * (|+i> / sqrt(2), -i |+i> / sqrt(2)): the projector onto |+i>,
         * i.e. the measurement operator of outcome +i in a yBasis
         * (circular-basis) measurement. Hermitian and idempotent;
         * plusIProjector + minusIProjector = I (completeness). Not
         * unitary, hence a ProjectorMatrix and not a
         * Ontology::UnitaryOperator. Also known as: projection
         * operator onto |+i>, |+i><+i|. */
        :>> dimension = 2;
        :>> elements = (
            ComplexFunctions::rect(0.5, 0.0), ComplexFunctions::rect(0.0, -0.5),
            ComplexFunctions::rect(0.0, 0.5), ComplexFunctions::rect(0.5, 0.0));
    }
    attribute minusIProjector : ComplexLinearAlgebra::ProjectorMatrix {
        doc
        /* P-i = |-i><-i| = 1/2 [[1, i], [-i, 1]] -- columns
         * (|-i> / sqrt(2), i |-i> / sqrt(2)): the projector onto |-i>,
         * i.e. the measurement operator of outcome -i in a yBasis
         * measurement. Hermitian and idempotent. Not unitary,
         * hence a ProjectorMatrix and not a Ontology::UnitaryOperator.
         * Also known as: projection operator onto |-i>, |-i><-i|. */
        :>> dimension = 2;
        :>> elements = (
            ComplexFunctions::rect(0.5, 0.0), ComplexFunctions::rect(0.0, 0.5),
            ComplexFunctions::rect(0.0, -0.5), ComplexFunctions::rect(0.5, 0.0));
    }
    attribute sigmaMinus : ComplexLinearAlgebra::SquareMatrix {
        doc
        /* sigma_- = |0><1| = [[0, 1], [0, 0]] -- columns (0, |0>):
         * the lowering operator: sigma_- |1> = |0>, sigma_- |0> = 0
         * (annihilates). Neither unitary nor Hermitian (its adjoint
         * is sigmaPlus); sigma_- = (X + i Y) / 2, and
         * sigma_- . sigmaPlus = zeroProjector. sqrt(damping)
         * sigma_- is the jump operator K1 of amplitude damping.
         * Also known as: lowering operator, decay operator, jump
         * operator L (Lindblad), annihilation-style lowering. */
        :>> dimension = 2;
        :>> elements = (
            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    attribute sigmaPlus : ComplexLinearAlgebra::SquareMatrix {
        doc
        /* sigma_+ = |1><0| = [[0, 0], [1, 0]] -- columns (|1>, 0):
         * the raising operator: sigma_+ |0> = |1>, sigma_+ |1> = 0
         * (annihilates). Neither unitary nor Hermitian (its adjoint
         * is sigmaMinus); sigma_+ = (X - i Y) / 2, and
         * sigma_+ . sigmaMinus = oneProjector. Also known as:
         * raising operator, excitation operator, sigma_+. */
        :>> dimension = 2;
        :>> elements = (
            ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
            ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
    }
    calc def amplitudeDampingK0 {
        doc
        /* K0(damping) = [[1, 0], [0, sqrt(1 - damping)]] -- with
         * K1, the Kraus pair of the amplitude-damping channel:
         * K0' K0 + K1' K1 = I (trace preservation), describing the
         * decay |1> -> |0> with probability damping.
         * Kernel-realized at any damping in [0, 1]. Source:
         * Nielsen-Chuang sec 8.3.5. */
        in damping : ScalarValues::Real;
        return result : ComplexLinearAlgebra::SquareMatrix;
        assert constraint range {
            doc /* damping in [0, 1]. */
            damping >= 0.0 and damping <= 1.0
        }
    }
    calc def amplitudeDampingK1 {
        doc
        /* K1(damping) = [[0, sqrt(damping)], [0, 0]] =
         * sqrt(damping) sigmaMinus -- with K0, the Kraus pair of
         * the amplitude-damping channel. Kernel-realized at any
         * damping in [0, 1]. Source: Nielsen-Chuang sec 8.3.5. */
        in damping : ScalarValues::Real;
        return result : ComplexLinearAlgebra::SquareMatrix;
        assert constraint range {
            doc /* damping in [0, 1]. */
            damping >= 0.0 and damping <= 1.0
        }
    }

    /* ---------------- Consistency checks ---------------- */
    calc def amplitudeDampingIsTracePreserving {
        doc
        /* K0-dagger K0 + K1-dagger K1 == I: the amplitude-damping
         * Kraus pair is a trace-preserving channel. */
        in damping : ScalarValues::Real;
        return result : ScalarValues::Boolean = ComplexLinearAlgebra::matrixAddition((
            ComplexLinearAlgebra::matrixMultiplication((ComplexLinearAlgebra::adjoint(amplitudeDampingK0(damping)), amplitudeDampingK0(damping))),
            ComplexLinearAlgebra::matrixMultiplication((ComplexLinearAlgebra::adjoint(amplitudeDampingK1(damping)), amplitudeDampingK1(damping)))))
            == ComplexLinearAlgebra::identityMatrix(2);
    }
    assert constraint pauliAlgebra {
        doc /* X Y == i Z. Catches typos in the literal matrices. */
        ComplexLinearAlgebra::matrixMultiplication((pauliX.operatorMatrix, pauliY.operatorMatrix)) ==
            ComplexLinearAlgebra::scalarMatrixMultiplication(ComplexFunctions::rect(0.0, 1.0), pauliZ.operatorMatrix)
    }
    assert constraint hadamardConjugatesXToZ {
        doc /* H X H == Z. */
        ComplexLinearAlgebra::matrixMultiplication((hadamard.operatorMatrix, pauliX.operatorMatrix,
            hadamard.operatorMatrix)) == pauliZ.operatorMatrix
    }
    assert constraint zeroProjectorIsOuterProduct {
        doc /* P0 == |0><0|. */
        zeroProjector == ComplexLinearAlgebra::outerProduct(QStates::'|0>', QStates::'|0>')
    }
}
