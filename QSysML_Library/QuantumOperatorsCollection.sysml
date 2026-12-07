// Well-known quantum operators as explicit matrices. Standalone
// library package -- every reference is fully qualified inline.
//
// Representation: an operator is a QuantumSystemsBase::UnitaryOperator whose
// operatorMatrix is a ComplexLinearAlgebraFunctions::UnitaryMatrix. A matrix is
// its ordered COLUMNS, each a named Vector of standard-basis (E)
// coordinates -- column k is the image of basis element e_k (M . v =
// SUM_k columns[k] * v.c[k]). One qubit: computational (z) basis
// coordinates. Several qubits: Kronecker order (|00>, |01>, |10>,
// |11>, ...), first qubit leftmost.
//
// Controlled operators: the FIRST qubit(s) are the control(s) and the
// last one the target. Another control/target ordering gives a
// different, locally equivalent matrix.
//
// Non-unitary coverage: the measurement projectors (the z, x and y
// sets), the ladder operators sigmaPlus/sigmaMinus, and the
// parameterized amplitude-damping Kraus pair (calc defs, realized by
// the kernel at any damping in [0, 1]). None of these are
// QuantumSystemsBase::UnitaryOperator. Each unitary declares its
// subsystemDimensions factor structure -- (2), (2, 2) or (2, 2, 2) --
// see QuantumSystemsBase::UnitaryOperator.
//
// Naming: the most general name in use is the identifier; the others
// are listed in the doc.

library package QuantumOperatorsCollection {

    // ---------- one qubit: 2 x 2 ----------------------------------------
    // Nielsen-Chuang ch. 1 (single-qubit gates) and ch. 4.

    attribute identity : QuantumSystemsBase::UnitaryOperator {
        doc /* I = [[1, 0], [0, 1]] -- columns (|0>, |1>): every state is
                its own image; the neutral element of composition
                (I . U = U . I = U). The n-fold tensor product
                I (x) ... (x) I is the n-qubit identity. Also known as:
                identity operator, unit matrix, Pauli I (sigma_0),
                no-operation ('nop') gate. */
        :>> subsystemDimensions = (2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0));
            }
            :>> columns = (column1, column2);
        }
    }

    attribute pauliX : QuantumSystemsBase::UnitaryOperator {
        doc /* X = [[0, 1], [1, 0]] -- columns (|1>, |0>): |0> -> |1>,
                |1> -> |0>, the bit flip. Hermitian (an observable),
                unitary and its own inverse (X . X = I); eigenvectors |+>
                (+1) and |-> (-1). With pauliY and pauliZ: X . Y = iZ,
                Y . Z = iX, Z . X = iY, and any two distinct Paulis
                anticommute. Also known as: Pauli operator sigma_x
                (sigma_1), NOT gate, bit-flip gate, X gate. */
        :>> subsystemDimensions = (2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0));
            }
            :>> columns = (column1, column2);
        }
    }

    attribute pauliY : QuantumSystemsBase::UnitaryOperator {
        doc /* Y = [[0, -i], [i, 0]] -- columns (i |1>, -i |0>): |0> -> i |1>,
                |1> -> -i |0>, a bit flip with a phase flip. Hermitian,
                unitary and its own inverse; eigenvectors |+i> (+1) and
                |-i> (-1). Also known as: Pauli operator sigma_y (sigma_2),
                Y gate. */
        :>> subsystemDimensions = (2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 1.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, -1.0),
                         ComplexFunctions::rect(0.0, 0.0));
            }
            :>> columns = (column1, column2);
        }
    }

    attribute pauliZ : QuantumSystemsBase::UnitaryOperator {
        doc /* Z = [[1, 0], [0, -1]] -- columns (|0>, -|1>): |0> -> |0>,
                |1> -> -|1>, the phase flip. Hermitian, unitary and its own
                inverse; eigenbasis zBasis. Also known as: Pauli operator
                sigma_z (sigma_3), phase-flip gate, Z gate. */
        :>> subsystemDimensions = (2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(-1.0, 0.0));
            }
            :>> columns = (column1, column2);
        }
    }

    attribute hadamard : QuantumSystemsBase::UnitaryOperator {
        doc /* H = (1/sqrt(2)) [[1, 1], [1, -1]] -- columns (|+>, |->):
                |0> -> |+>, |1> -> |->. Interchanges the z and x basis views
                (H Z H = X, H X H = Z, H Y H = -Y). Hermitian and its own
                inverse (H . H = I); the 1-qubit quantum Fourier
                transform; the single-qubit Clifford generator. Also known
                as: Hadamard gate, Hadamard transform, H gate. */
        :>> subsystemDimensions = (2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0),
                         ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1 / RealFunctions::sqrt(2), 0.0),
                         ComplexFunctions::rect(-1 / RealFunctions::sqrt(2), 0.0));
            }
            :>> columns = (column1, column2);
        }
    }

    attribute phase : QuantumSystemsBase::UnitaryOperator {
        doc /* S = [[1, 0], [0, i]] -- columns (|0>, i |1>): |1> -> i |1>, a
                pi/2 phase shift of the 1 state. S . S = Z; its inverse is
                the conjugate transpose (the 'S-dagger'). Also known as: S
                gate, phase gate, phase-shift gate, square root of Z,
                P(pi/2). */
        :>> subsystemDimensions = (2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 1.0));
            }
            :>> columns = (column1, column2);
        }
    }

    attribute piOverEight : QuantumSystemsBase::UnitaryOperator {
        doc /* T = [[1, 0], [0, e^{i pi/4}]] -- columns (|0>,
                e^{i pi/4} |1>): |1> -> e^{i pi/4} |1>, a pi/4 phase shift of
                the 1 state. T . T = S; its inverse is the conjugate
                transpose (the 'T-dagger'). The Clifford gates plus T form
                a universal gate set. Also known as: T gate, pi/8 gate,
                P(pi/4), square root of S. */
        :>> subsystemDimensions = (2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::polar(1.0, TrigFunctions::pi / 4.0));
            }
            :>> columns = (column1, column2);
        }
    }

    attribute sqrtX : QuantumSystemsBase::UnitaryOperator {
        doc /* sqrt(X) = 1/2 [[1 + i, 1 - i], [1 - i, 1 + i]] -- columns
                ((1 + i, 1 - i) / 2, (1 - i, 1 + i) / 2). Its own square is
                the Pauli X operator; a Clifford operator. Also known as:
                SX, square-root of NOT. */
        :>> subsystemDimensions = (2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.5, 0.5),
                         ComplexFunctions::rect(0.5, -0.5));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.5, -0.5),
                         ComplexFunctions::rect(0.5, 0.5));
            }
            :>> columns = (column1, column2);
        }
    }

    // ---------- two qubits: 4 x 4 ---------------------------------------
    // Nielsen-Chuang ch. 1 (multiple qubit gates) and ch. 4.

    attribute cnot : QuantumSystemsBase::UnitaryOperator {
        doc /* Controlled-NOT, control = first qubit, target = second:
                |00> -> |00>, |01> -> |01>, |10> -> |11>, |11> -> |10> --
                columns (|00>, |01>, |11>, |10>). Entangling: after a Hadamard
                on the first qubit it turns |00> into the Bell state
                |Phi+>. Its own inverse. Also known as: controlled-NOT, CX,
                controlled-X, CNOT gate, Feynman gate (reversible
                computing). */
        :>> subsystemDimensions = (2, 2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column3 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
            }
            attribute column4 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            :>> columns = (column1, column2, column3, column4);
        }
    }

    attribute cz : QuantumSystemsBase::UnitaryOperator {
        doc /* Controlled-Z, control = first qubit: |11> -> -|11>, the
                three other basis states fixed -- columns (|00>, |01>, |10>,
                -|11>). Symmetric in its two qubits; its own inverse. A
                Hadamard on the target before and after turns it into the
                CNOT. Also known as: controlled-Z, CZ, controlled-Pauli-Z,
                controlled-phase gate CP(pi). */
        :>> subsystemDimensions = (2, 2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column3 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column4 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(-1.0, 0.0));
            }
            :>> columns = (column1, column2, column3, column4);
        }
    }

    attribute swap : QuantumSystemsBase::UnitaryOperator {
        doc /* SWAP: |01> -> |10>, |10> -> |01>, |00> and |11> fixed --
                columns (|00>, |10>, |01>, |11>). Exchanges the two qubits.
                Its own inverse. Never entangles a product state, but
                moves entanglement: swapping with a qubit's entangled
                partner hands the entanglement over. Three CNOTs with
                alternating control compose to it. Also known as: SWAP,
                exchange operator, swap gate. */
        :>> subsystemDimensions = (2, 2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column3 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column4 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
            }
            :>> columns = (column1, column2, column3, column4);
        }
    }

    attribute iswap : QuantumSystemsBase::UnitaryOperator {
        doc /* iSWAP: |01> -> i|10>, |10> -> i|01>, |00> and |11> fixed
                -- columns (|00>, i |10>, i |01>, |11>). The swap up to a
                phase: exp(i pi/4 (X (x) X + Y (x) Y)). Its inverse is the
                conjugate transpose (the 'iSWAP-dagger'). Also known as:
                iSWAP, imaginary swap, iSWAP gate. */
        :>> subsystemDimensions = (2, 2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 1.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column3 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 1.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column4 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
            }
            :>> columns = (column1, column2, column3, column4);
        }
    }

    attribute sqrtSwap : QuantumSystemsBase::UnitaryOperator {
        doc /* sqrt(SWAP): the identity on |00> and |11>; on the |01>,
                |10> subspace the block 1/2 [[1 + i, 1 - i], [1 - i, 1 + i]]
                -- columns (|00>, ((1 + i) |01> + (1 - i) |10>) / 2,
                ((1 - i) |01> + (1 + i) |10>) / 2, |11>). Its own square is
                the swap (sqrtSwap . sqrtSwap = swap). Also known as:
                square root of SWAP, sqrt-SWAP gate. */
        :>> subsystemDimensions = (2, 2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.5, 0.5),
                         ComplexFunctions::rect(0.5, -0.5), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column3 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.5, -0.5),
                         ComplexFunctions::rect(0.5, 0.5), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column4 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
            }
            :>> columns = (column1, column2, column3, column4);
        }
    }

    // ---------- three qubits: 8 x 8 -------------------------------------

    attribute toffoli : QuantumSystemsBase::UnitaryOperator {
        doc /* Controlled-controlled-NOT, controls = first two qubits,
                target = third: |110> -> |111>, |111> -> |110>, the six
                other basis states fixed -- columns (|000>, |001>, |010>,
                |011>, |100>, |101>, |111>, |110>). Its own inverse. Universal
                for classical reversible computation; with the Hadamard,
                universal for quantum computation. Also known as: Toffoli,
                CCNOT, CCX, controlled-controlled-X, Toffoli gate. */
        :>> subsystemDimensions = (2, 2, 2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column3 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column4 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column5 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column6 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column7 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
            }
            attribute column8 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            :>> columns = (column1, column2, column3, column4,
                           column5, column6, column7, column8);
        }
    }

    attribute fredkin : QuantumSystemsBase::UnitaryOperator {
        doc /* Controlled swap, control = first qubit, swapping the
                second and third: |101> -> |110>, |110> -> |101>, the six
                other basis states fixed -- columns (|000>, |001>, |010>,
                |011>, |100>, |110>, |101>, |111>). Its own inverse;
                conservative (it preserves the number of 1s). Also known
                as: Fredkin, CSWAP, controlled-SWAP, Fredkin gate. */
        :>> subsystemDimensions = (2, 2, 2);
        :>> operatorMatrix : ComplexLinearAlgebraFunctions::UnitaryMatrix {
            attribute column1 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column2 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column3 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column4 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column5 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column6 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(1.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column7 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0));
            }
            attribute column8 : ComplexLinearAlgebraFunctions::Vector {
                :>> c = (ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(0.0, 0.0),
                         ComplexFunctions::rect(0.0, 0.0), ComplexFunctions::rect(1.0, 0.0));
            }
            :>> columns = (column1, column2, column3, column4,
                           column5, column6, column7, column8);
        }
    }

    // ---------- measurement: projectors, 2 x 2, NOT unitary -------------
    // Nielsen-Chuang sec 2.2.3 (Postulate 3: quantum measurements).

    attribute zeroProjector : ComplexLinearAlgebraFunctions::Matrix {
        doc /* P0 = |0><0| = [[1, 0], [0, 0]] -- columns ((1, 0), (0, 0)):
                the projector onto the 0 state, i.e. the measurement
                operator of outcome 0 in a computational-basis (zBasis)
                measurement. Hermitian and idempotent (P0 . P0 = P0);
                zeroProjector + oneProjector = I (completeness). Not
                unitary, hence a plain Matrix and not a
                QuantumSystemsBase::UnitaryOperator. Also known as: projection
                operator onto |0>, |0><0|, measurement operator M0. */
        attribute column1 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(1.0, 0.0),
                     ComplexFunctions::rect(0.0, 0.0));
        }
        attribute column2 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.0, 0.0),
                     ComplexFunctions::rect(0.0, 0.0));
        }
        :>> columns = (column1, column2);
    }

    attribute oneProjector : ComplexLinearAlgebraFunctions::Matrix {
        doc /* P1 = |1><1| = [[0, 0], [0, 1]] -- columns ((0, 0), (0, 1)):
                the projector onto the 1 state, i.e. the measurement
                operator of outcome 1 in a computational-basis (zBasis)
                measurement. Hermitian and idempotent. Not unitary, hence
                a plain Matrix and not a QuantumSystemsBase::UnitaryOperator. Also
                known as: projection operator onto |1>, |1><1|, measurement
                operator M1. */
        attribute column1 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.0, 0.0),
                     ComplexFunctions::rect(0.0, 0.0));
        }
        attribute column2 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.0, 0.0),
                     ComplexFunctions::rect(1.0, 0.0));
        }
        :>> columns = (column1, column2);
    }

    attribute plusProjector : ComplexLinearAlgebraFunctions::Matrix {
        doc /* P+ = |+><+| = 1/2 [[1, 1], [1, 1]] -- columns (|+> / sqrt(2),
                |+> / sqrt(2)): the projector onto |+>, i.e. the measurement
                operator of outcome + in an xBasis (Hadamard-basis)
                measurement; hadamard . zeroProjector . hadamard. Hermitian
                and idempotent; plusProjector + minusProjector = I. Not
                unitary, hence a plain Matrix and not a
                QuantumSystemsBase::UnitaryOperator. Also known as: projection
                operator onto |+>, |+><+|. */
        attribute column1 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.5, 0.0),
                     ComplexFunctions::rect(0.5, 0.0));
        }
        attribute column2 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.5, 0.0),
                     ComplexFunctions::rect(0.5, 0.0));
        }
        :>> columns = (column1, column2);
    }

    attribute minusProjector : ComplexLinearAlgebraFunctions::Matrix {
        doc /* P- = |-><-| = 1/2 [[1, -1], [-1, 1]] -- columns
                (|-> / sqrt(2), -|-> / sqrt(2)): the projector onto |->,
                i.e. the measurement operator of outcome - in an xBasis
                measurement; hadamard . oneProjector . hadamard. Hermitian
                and idempotent. Not unitary, hence a plain Matrix and not
                a QuantumSystemsBase::UnitaryOperator. Also known as: projection
                operator onto |->, |-><-|. */
        attribute column1 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.5, 0.0),
                     ComplexFunctions::rect(-0.5, 0.0));
        }
        attribute column2 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(-0.5, 0.0),
                     ComplexFunctions::rect(0.5, 0.0));
        }
        :>> columns = (column1, column2);
    }

    attribute plusIProjector : ComplexLinearAlgebraFunctions::Matrix {
        doc /* P+i = |+i><+i| = 1/2 [[1, -i], [i, 1]] -- columns
                (|+i> / sqrt(2), -i |+i> / sqrt(2)): the projector onto |+i>,
                i.e. the measurement operator of outcome +i in a yBasis
                (circular-basis) measurement. Hermitian and idempotent;
                plusIProjector + minusIProjector = I (completeness). Not
                unitary, hence a plain Matrix and not a
                QuantumSystemsBase::UnitaryOperator. Also known as: projection
                operator onto |+i>, |+i><+i|. */
        attribute column1 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.5, 0.0),
                     ComplexFunctions::rect(0.0, 0.5));
        }
        attribute column2 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.0, -0.5),
                     ComplexFunctions::rect(0.5, 0.0));
        }
        :>> columns = (column1, column2);
    }

    attribute minusIProjector : ComplexLinearAlgebraFunctions::Matrix {
        doc /* P-i = |-i><-i| = 1/2 [[1, i], [-i, 1]] -- columns
                (|-i> / sqrt(2), i |-i> / sqrt(2)): the projector onto |-i>,
                i.e. the measurement operator of outcome -i in a yBasis
                measurement. Hermitian and idempotent. Not unitary,
                hence a plain Matrix and not a QuantumSystemsBase::UnitaryOperator.
                Also known as: projection operator onto |-i>, |-i><-i|. */
        attribute column1 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.5, 0.0),
                     ComplexFunctions::rect(0.0, -0.5));
        }
        attribute column2 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.0, 0.5),
                     ComplexFunctions::rect(0.5, 0.0));
        }
        :>> columns = (column1, column2);
    }

    // ---------- ladder operators: lowering / raising --------------------
    // Neither unitary nor Hermitian -- the operators the amplitude-
    // damping and jump (Lindblad) vocabulary is built from.

    attribute sigmaMinus : ComplexLinearAlgebraFunctions::Matrix {
        doc /* sigma_- = |0><1| = [[0, 1], [0, 0]] -- columns (0, |0>):
                the lowering operator: sigma_- |1> = |0>, sigma_- |0> = 0
                (annihilates). Neither unitary nor Hermitian (its adjoint
                is sigmaPlus); sigma_- = (X + i Y) / 2, and
                sigma_- . sigmaPlus = zeroProjector. sqrt(damping)
                sigma_- is the jump operator K1 of amplitude damping.
                Also known as: lowering operator, decay operator, jump
                operator L (Lindblad), annihilation-style lowering. */
        attribute column1 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.0, 0.0),
                     ComplexFunctions::rect(0.0, 0.0));
        }
        attribute column2 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(1.0, 0.0),
                     ComplexFunctions::rect(0.0, 0.0));
        }
        :>> columns = (column1, column2);
    }

    attribute sigmaPlus : ComplexLinearAlgebraFunctions::Matrix {
        doc /* sigma_+ = |1><0| = [[0, 0], [1, 0]] -- columns (|1>, 0):
                the raising operator: sigma_+ |0> = |1>, sigma_+ |1> = 0
                (annihilates). Neither unitary nor Hermitian (its adjoint
                is sigmaMinus); sigma_+ = (X - i Y) / 2, and
                sigma_+ . sigmaMinus = oneProjector. Also known as:
                raising operator, excitation operator, sigma_+. */
        attribute column1 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.0, 0.0),
                     ComplexFunctions::rect(1.0, 0.0));
        }
        attribute column2 : ComplexLinearAlgebraFunctions::Vector {
            :>> c = (ComplexFunctions::rect(0.0, 0.0),
                     ComplexFunctions::rect(0.0, 0.0));
        }
        :>> columns = (column1, column2);
    }

    // ---------- parameterized family: amplitude damping ------------------
    // The Kraus operators of the amplitude-damping channel. A calc def
    // per operator of the pair -- the family is parameterized by the
    // damping, so the kernel realizes the matrix at any damping in
    // [0, 1]; there is deliberately no single fixed-lambda instance.

    calc def amplitudeDampingK0 {
        doc /* K0(damping) = [[1, 0], [0, sqrt(1 - damping)]] -- with
                K1, the Kraus pair of the amplitude-damping channel:
                K0' K0 + K1' K1 = I (trace preservation), describing the
                decay |1> -> |0> with probability damping.
                Kernel-realized at any damping in [0, 1]. Source:
                Nielsen-Chuang sec 8.3.5. */
        in damping : ScalarValues::Real;
        return result : ComplexLinearAlgebraFunctions::Matrix;
        assert constraint range {
            doc /* damping in [0, 1]. */
            damping >= 0.0 and damping <= 1.0
        }
    }

    calc def amplitudeDampingK1 {
        doc /* K1(damping) = [[0, sqrt(damping)], [0, 0]] =
                sqrt(damping) sigmaMinus -- with K0, the Kraus pair of
                the amplitude-damping channel. Kernel-realized at any
                damping in [0, 1]. Source: Nielsen-Chuang sec 8.3.5. */
        in damping : ScalarValues::Real;
        return result : ComplexLinearAlgebraFunctions::Matrix;
        assert constraint range {
            doc /* damping in [0, 1]. */
            damping >= 0.0 and damping <= 1.0
        }
    }

}
