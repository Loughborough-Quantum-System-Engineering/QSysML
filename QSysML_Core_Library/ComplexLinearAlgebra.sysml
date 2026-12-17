library package ComplexLinearAlgebra {
    attribute def Vector :> Collections::Array {
        doc
        /* raw coordinates in the standard basis E -- the fixed
         * point of the coordinate map: coordinates in E are the
         * vector. A one-dimensional KerML Array of Complex values;
         * elements are redefined as Complex under the project name c.
         * Specialises Collections::Array directly rather than
         * VectorValues::NumericalVectorValue: the latter redefines
         * elements without nonunique (unique by default, KerML
         * 7.3.4.4), which would forbid repeated coordinates such as
         * (1, 0, 0, 0), and a redefinition cannot relax it. */
        attribute c :>> elements : ScalarValues::Complex [2..*] ordered nonunique;
        attribute dimension : ScalarValues::Positive [1] :>> dimensions = SequenceFunctions::size(c) as ScalarValues::Positive;
    }

    attribute def Matrix :> Collections::Array {
        doc
        /* a matrix as a rank-2 KerML Array of Complex entries.
         * STORAGE: elements are row-major, as KerML requires for
         * every Array, so entry (i, j) is m#(i, j) =
         * elements#((i-1) * columnCount + j); write a matrix row by
         * row, exactly as on paper. MEANING: column k is the image
         * of e_k, M . v = SUM_k column(M, k) * v.c[k]. The shape is
         * structural: dimensions = (rowCount, columnCount), and the
         * inherited Array invariant flattenedSize == size(elements)
         * replaces the former uniformShape assertion. */
        attribute rowCount : ScalarValues::Positive;
        attribute columnCount : ScalarValues::Positive;
        attribute :>> dimensions = (rowCount, columnCount);
        attribute :>> elements : ScalarValues::Complex [1..*] ordered nonunique;
    }

    attribute def SquareMatrix :> Matrix {
        doc
        /* a square matrix: an endomorphism of one d-dimensional
         * space, so one number carries both the row and the column
         * count. */
        attribute dimension : ScalarValues::Positive;
        attribute :>> rowCount = dimension;
        attribute :>> columnCount = dimension;
    }

    // abstract attribute def QuantumOperator {
    //     doc
    //     /* Mathematical description of a quantum operator.
    //      * Source: Quantum Conceptual Model (BS ISO/IEC 4879). */
    // }

    attribute def UnitaryMatrix :> SquareMatrix {
        doc
        /* a square matrix that preserves inner products:
         * U . Ut = I. Its columns ARE an orthonormal basis --
         * every unitary is also a change of basis. dimension is
         * the d of U in U(d). */
        assert constraint unitary {
            /* U . Ut = I. `that` is the matrix value owning this
             * constraint (`self` would be the constraint itself).
             * Algebraic check is kernel-realized. */
            isUnitary(that)
        }
    }

    attribute def HermitianMatrix :> SquareMatrix {
        doc
        /* a self-adjoint matrix, A = At: observables, projectors
         * and density matrices. */
        assert constraint hermitian {
            /* m#(i, j) == complexConjugate(m#(j, i)) for all i, j.
             * Kernel-realized. */
            isHermitian(that)
        }
    }

    calc def column {
        doc
        /* column k of m as an ordered list of coordinates (the
         * image of e_k). Elements are row-major, so column k is
         * every columnCount-th element starting at position k
         * (the flat form of m#(i, k), written out for tool support). */
        in m : Matrix;
        in k : ScalarValues::Positive;
        return : ScalarValues::Complex [1..*] ordered nonunique =
            (1..m.rowCount)->ControlFunctions::collect { in i : ScalarValues::Integer; m.elements#((i - 1) * m.columnCount + k) };
    }

    // ===== PRIMITIVE OPERATIONS: signature only, realised by pytools =====

    // ---------- matrix (+) matrix ----------
    calc def matrixAddition {
        doc
        /* M1 + M2 + ... + Mn, entrywise; all matrices share one
         * shape. Kernel-realized. */
        in theMatrices : Matrix [2..*] ordered nonunique;
        return resultMatrix : Matrix;
        assert constraint sameShape {
            theMatrices->ControlFunctions::forAll { in m : Matrix;
                m.rowCount == (theMatrices#(1) as Matrix).rowCount and
                m.columnCount == (theMatrices#(1) as Matrix).columnCount }
        }
        assert constraint resultShape {
            resultMatrix.rowCount == (theMatrices#(1) as Matrix).rowCount and
            resultMatrix.columnCount == (theMatrices#(1) as Matrix).columnCount
        }
    }
    calc def matrixSubtraction {
        doc
        /* M1 - M2 - ... - Mn, evaluated left to right, i.e. the first
         * matrix minus the sum of the rest. Order is load-bearing:
         * only the first element is not negated. All matrices share
         * one shape. Kernel-realized. */
        in theMatrices : Matrix [2..*] ordered nonunique;
        return resultMatrix : Matrix;
        assert constraint sameShape {
            theMatrices->ControlFunctions::forAll { in m : Matrix;
                m.rowCount == (theMatrices#(1) as Matrix).rowCount and
                m.columnCount == (theMatrices#(1) as Matrix).columnCount }
        }
        assert constraint resultShape {
            resultMatrix.rowCount == (theMatrices#(1) as Matrix).rowCount and
            resultMatrix.columnCount == (theMatrices#(1) as Matrix).columnCount
        }
    }
    calc def scalarMatrixMultiplication {
        doc /* z A: every entry multiplied by the complex scalar z. Kernel-realized. */
        in factor : ScalarValues::Complex;
        in theMatrix : Matrix;
        return resultMatrix : Matrix;
        assert constraint resultShape {
            resultMatrix.rowCount == theMatrix.rowCount and resultMatrix.columnCount == theMatrix.columnCount
        }
    }
    calc def matrixMultiplication {
        doc
        /* M1 M2 ... Mn in list order, (AB)_ij = SUM_k A_ik B_kj.
         * Order is load-bearing: acting on a vector, the LAST matrix
         * acts first (M1 M2 v = M1 (M2 v)). Each neighbouring pair
         * must be conformable. Kernel-realized. */
        in theMatrices : Matrix [2..*] ordered nonunique;
        return resultMatrix : Matrix;
        assert constraint conformable {
            (1..SequenceFunctions::size(theMatrices) - 1)->ControlFunctions::forAll { in i : ScalarValues::Integer;
                (theMatrices#(i) as Matrix).columnCount == (theMatrices#(i + 1) as Matrix).rowCount }
        }
        assert constraint resultShape {
            resultMatrix.rowCount == (theMatrices#(1) as Matrix).rowCount and
            resultMatrix.columnCount == (SequenceFunctions::last(theMatrices) as Matrix).columnCount
        }
    }
    calc def matrixTensorProduct {
        doc
        /* M1 (x) M2 (x) ... (x) Mn, the tensor product of operators
         * in list order (subsystem 1 leftmost), realised in
         * coordinates as the Kronecker product: for two factors,
         * entry ((i-1) rows(M2) + k, (j-1) columns(M2) + l) =
         * (M1)_ij (M2)_kl. Same ordering as vectorTensorProduct, so
         * (A (x) B)(v (x) w) = (A v) (x) (B w). Kernel-realized. */
        in theMatrices : Matrix [2..*] ordered nonunique;
        return resultMatrix : Matrix;
        assert constraint resultShape {
            resultMatrix.rowCount == IntegerFunctions::product(theMatrices.rowCount) and
            resultMatrix.columnCount == IntegerFunctions::product(theMatrices.columnCount)
        }
    }

    // ---------- single-matrix operations ----------
    calc def transpose {
        doc /* A^T, (A^T)_ij = A_ji. Kernel-realized. */
        in theMatrix : Matrix;
        return resultMatrix : Matrix;
        assert constraint resultShape {
            resultMatrix.rowCount == theMatrix.columnCount and resultMatrix.columnCount == theMatrix.rowCount
        }
    }
    calc def adjoint {
        doc /* A-dagger, the conjugate transpose: (A+)_ij = complexConjugate(A_ji). Kernel-realized. */
        in theMatrix : Matrix;
        return resultMatrix : Matrix;
        assert constraint resultShape {
            resultMatrix.rowCount == theMatrix.columnCount and resultMatrix.columnCount == theMatrix.rowCount
        }
    }
    calc def trace {
        doc /* Tr A = SUM_i A_ii. Kernel-realized. */
        in theMatrix : SquareMatrix;
        return result : ScalarValues::Complex;
    }
    calc def identityMatrix {
        doc /* the d x d identity I_d. Kernel-realized. */
        in dimension : ScalarValues::Positive;
        return resultMatrix : UnitaryMatrix;
        assert constraint resultShape { resultMatrix.dimension == dimension }
    }

    // ---------- vector operations ----------
    calc def vectorAddition {
        doc /* v1 + v2 + ... + vn, componentwise. Kernel-realized. */
        in theVectors : Vector [2..*] ordered nonunique;
        return resultVector : Vector;
        assert constraint sameDimension {
            theVectors->ControlFunctions::forAll { in v : Vector;
                v.dimension == (theVectors#(1) as Vector).dimension }
        }
        assert constraint resultShape { resultVector.dimension == (theVectors#(1) as Vector).dimension }
    }
    calc def vectorSubtraction {
        doc
        /* v1 - v2 - ... - vn, evaluated left to right, i.e. the first
         * vector minus the sum of the rest. Kernel-realized. */
        in theVectors : Vector [2..*] ordered nonunique;
        return resultVector : Vector;
        assert constraint sameDimension {
            theVectors->ControlFunctions::forAll { in v : Vector;
                v.dimension == (theVectors#(1) as Vector).dimension }
        }
        assert constraint resultShape { resultVector.dimension == (theVectors#(1) as Vector).dimension }
    }
    calc def scalarVectorMultiplication {
        doc /* z v. Kernel-realized. */
        in factor : ScalarValues::Complex;
        in theVector : Vector;
        return resultVector : Vector;
        assert constraint resultShape { resultVector.dimension == theVector.dimension }
    }


    calc def vectorTensorProduct {
        doc
        /* v1 (x) v2 (x) ... (x) vn, the tensor product of vectors
         * in list order, realised in coordinates as the Kronecker
         * product: for two factors, component (i-1) dim(v2) + j =
         * (v1)_i (v2)_j. Kernel-realized. */
        in theVectors : Vector [2..*] ordered nonunique;
        return resultVector : Vector;
        assert constraint resultShape {
            resultVector.dimension == IntegerFunctions::product(theVectors.dimension)
        }
    }

    // ---------- matrix and vector ----------
    calc def matrixVectorMultiplication {
        doc /* M v, (Mv)_i = SUM_j M_ij v_j: applying an operator to a ket. Kernel-realized. */
        in theMatrix : Matrix;
        in theVector : Vector;
        return resultVector : Vector;
        assert constraint conformable { theMatrix.columnCount == theVector.dimension }
        assert constraint resultShape { resultVector.dimension == theMatrix.rowCount }
    }
    calc def vectorMatrixMultiplication {
        doc
        /* v-dagger M, the bra <v| acting from the left, returned as
         * the coordinates of the resulting bra:
         * (v+ M)_j = SUM_i complexConjugate(v_i) M_ij. Kernel-realized. */
        in theVector : Vector;
        in theMatrix : Matrix;
        return resultVector : Vector;
        assert constraint conformable { theVector.dimension == theMatrix.rowCount }
        assert constraint resultShape { resultVector.dimension == theMatrix.columnCount }
    }
    calc def outerProduct {
        doc /* |v><w|, entry (i, j) = v_i complexConjugate(w_j); e.g. a projector |v><v|. Kernel-realized. */
        in ket : Vector;
        in bra : Vector;
        return resultMatrix : Matrix;
        assert constraint resultShape {
            resultMatrix.rowCount == ket.dimension and resultMatrix.columnCount == bra.dimension
        }
    }

    // ---------- scalar and inner product ----------
    calc def complexConjugate {
        doc /* complex conjugate, re(z) - i im(z). Kernel-realized. */
        in theValue : ScalarValues::Complex;
        return result : ScalarValues::Complex;
    }

    calc def innerProduct {
        doc
        /* Hermitian inner product <v|w> = SUM_i complexConjugate(v_i) w_i,
         * antilinear in the first slot. Deliberately
         * NOT a specialisation of VectorFunctions::inner, whose
         * commutativity invariant holds only for real vectors.
         * Kernel-realized. */
        in bra : Vector;
        in ket : Vector;
        return result : ScalarValues::Complex;
        assert constraint sameDimension { bra.dimension == ket.dimension }
    }

    // ===== DERIVED CALCS: bodies written only with the primitives above =====

    calc def norm {
        doc /* ||v|| = sqrt(re <v|v>); <v|v> is real and non-negative. */
        in theVector : Vector;
        return result : ScalarValues::Real =
            RealFunctions::sqrt(ComplexFunctions::re(innerProduct(theVector, theVector)));
    }

    calc def normalise {
        doc /* v / ||v||; undefined for the zero vector. */
        in theVector : Vector;
        return resultVector : Vector =
            scalarVectorMultiplication(ComplexFunctions::rect(1.0 / norm(theVector), 0.0), theVector);
    }

    calc def expectationValue {
        doc /* <v|M|v> = innerProduct(v, M v); real when M is Hermitian. */
        in theVector : Vector;
        in theMatrix : SquareMatrix;
        return result : ScalarValues::Complex =
            innerProduct(theVector, matrixVectorMultiplication(theMatrix, theVector));
        assert constraint conformable { theMatrix.dimension == theVector.dimension }
    }

    calc def isUnitary {
        doc /* true iff U U-dagger == I. */
        in theMatrix : SquareMatrix;
        return result : ScalarValues::Boolean =
            matrixMultiplication((theMatrix, adjoint(theMatrix))) == identityMatrix(theMatrix.dimension);
    }

    calc def isHermitian {
        doc /* true iff A-dagger == A. */
        in theMatrix : SquareMatrix;
        return result : ScalarValues::Boolean = adjoint(theMatrix) == theMatrix;
    }

    calc def isOrthonormal {
        doc /* true iff <m_j|m_k> = delta_jk for every ordered pair (j, k). */
        in theVectors : Vector [2..*] ordered nonunique;
        return result : ScalarValues::Boolean =
            (1..SequenceFunctions::size(theVectors))->ControlFunctions::forAll { in j : ScalarValues::Integer;
                (1..SequenceFunctions::size(theVectors))->ControlFunctions::forAll { in k : ScalarValues::Integer;
                    innerProduct(theVectors#(j) as Vector, theVectors#(k) as Vector) ==
                        (if j == k ? ComplexFunctions::rect(1.0, 0.0) else ComplexFunctions::rect(0.0, 0.0)) } };
    }

    calc def isNormalised {
        doc
        /* true iff SUM_i |c_i|^2 == 1, written as
         * SUM_i complexConjugate(c_i) * c_i == 1 (no square root --
         * exactness-friendly). */
        in theCoefficients : ScalarValues::Complex [2..*] ordered nonunique;
        return result : ScalarValues::Boolean =
            ComplexFunctions::sum(theCoefficients->ControlFunctions::collect { in z : ScalarValues::Complex;
                complexConjugate(z) * z }) == ComplexFunctions::rect(1.0, 0.0);
    }

    calc def normsEqual {
        doc /* true iff <v|v> == <w|w>: norm preservation, without square roots. */
        in theVectors : Vector [2..*] ordered nonunique;
        return result : ScalarValues::Boolean =
            theVectors->ControlFunctions::forAll { in v : Vector;
                innerProduct(v, v) == innerProduct(theVectors#(1) as Vector, theVectors#(1) as Vector) };
    }

    calc def isCanonical {
        doc
        /* true iff the FIRST nonzero coefficient (in position order) has
         * re > 0 and im == 0: the ray convention that makes state writing
         * deterministic (only the unobservable global phase is fixed). */
        in theCoefficients : ScalarValues::Complex [2..*] ordered nonunique;
        private attribute firstNonzero : ScalarValues::Complex [0..1] =
            SequenceFunctions::head(theCoefficients->ControlFunctions::select { in z : ScalarValues::Complex;
                not ComplexFunctions::isZero(z) });
        return result : ScalarValues::Boolean =
            ComplexFunctions::re(firstNonzero) > 0.0 and ComplexFunctions::im(firstNonzero) == 0.0;
    }

    // calc def tensorBasis {
    //     doc
    //     /* the composite basis of two factor bases: dimension =
    //      * left.dimension * right.dimension; elements ordered
    //      * Kronecker-style, position p (1-based) = (i-1) *
    //      * right.dimension + j -- element i of left tensored with
    //      * element j of right. Kernel-realized; the result is an
    //      * QuantumBase::TensorBasis, so the subsystem cut is queryable.
    //      * Element p = vectorTensorProduct((left member i, right member j)). */
    //     in left : Ontology::Basis;
    //     in right : Ontology::Basis;
    //     return b : Utility::TensorBasis;
    // }

    calc def isSuperposition {
        doc
        /* true iff at least TWO coefficients are nonzero. BASIS-RELATIVE:
         * the coefficients must be coordinates in the basis of interest. */
        in theCoefficients : ScalarValues::Complex [1..*] ordered nonunique;
        return result : ScalarValues::Boolean =
            SequenceFunctions::size(theCoefficients->ControlFunctions::select { in z : ScalarValues::Complex;
                not ComplexFunctions::isZero(z) }) >= 2;
    }

    // calc def isSuperpositionIn {
    //     doc
    //     /* frame-aware form: true iff theState, re-expressed in
    //      * theBasis, satisfies isSuperposition. Kernel performs the
    //      * change of basis first. Kernel-realized. For an
    //      * orthonormal basis, coordinate i = innerProduct(member i, state). */
    //     in theState : Ontology::QuantumState;
    //     in theBasis : Ontology::Basis;
    //     return result : ScalarValues::Boolean;
    // }

    // calc def isEntangledState {
    //     doc
    //     /* true iff the pure bipartite state is NOT a product across
    //      * the cut carried by theCut (Schmidt rank > 1). Coefficients
    //      * in the Kronecker order of tensorBasis. Invariant under basis
    //      * change WITHIN each factor; depends only on the cut.
    //      * SCOPE: pure states, one bipartite cut. Mixed-state
    //      * separability is NOT decided here. Multipartite: evaluate
    //      * once per cut of interest. Precondition: pair with
    //      * isInHilbertSpace(theCoefficients, theCut).
    //      * Kernel-realized. */
    //     in theCoefficients : ScalarValues::Complex [2..*] ordered nonunique;
    //     in theCut : Utility::TensorBasis;
    //     return result : ScalarValues::Boolean;
    // }

    calc def completesToIdentity {
        doc
        /* true iff P1 + P2 + ... + Pn == I: the completeness of a
         * measurement's outcome set. */
        in theProjectors : SquareMatrix [2..*] ordered nonunique;
        return result : ScalarValues::Boolean =
            matrixAddition(theProjectors) == identityMatrix((theProjectors#(1) as SquareMatrix).dimension);
    }
}
