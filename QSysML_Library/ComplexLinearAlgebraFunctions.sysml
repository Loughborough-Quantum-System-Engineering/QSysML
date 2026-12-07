library package ComplexLinearAlgebraFunctions {
    
        attribute def Vector :> VectorValues::NumericalVectorValue {
                doc /* raw coordinates in the standard basis E -- the fixed
                    point of the coordinate map: coordinates in E are the
                    vector. Specialises the KerML NumericalVectorValue
                    (one-dimensional Array of NumericalValue); elements are
                    redefined as Complex under the project name c. */
                attribute c :>> elements : ScalarValues::Complex[2..*] ordered;
                attribute :>> dimension = SequenceFunctions::size(c) as ScalarValues::Positive;
            }

        attribute def Matrix {
            doc /* a matrix as its ordered COLUMNS, each a Vector of
                 standard-basis coordinates. column k = image of e_k;
                 M . v = SUM_k columns[k] * v.c[k]. The order is
                 load-bearing: column k corresponds to basis index k. */
            attribute columns : Vector[2..*] ordered nonunique;
            assert constraint uniformShape {
                /* every column carries the same coordinate count */
                columns->ControlFunctions::forAll { in col : Vector;
                    SequenceFunctions::size(col.c) == SequenceFunctions::size((columns#(1)).c) }
            }
        }

        abstract attribute def QuantumOperator {
            doc /* Mathematical description of a quantum operator.
                 Source: Quantum Conceptual Model (BS ISO/IEC 4879). */
        }

        attribute def UnitaryMatrix :> Matrix, QuantumOperator {
            doc /* a square matrix that preserves inner products:
                 U . Ut = I. Its columns ARE an orthonormal basis --
                 every unitary is also a change of basis. Supersedes
                 QuantumBase::UnitaryOperator (the ISO 4879 concept, kept as
                 a specialization). */
            attribute dimension : ScalarValues::Positive =
                SequenceFunctions::size(columns) as ScalarValues::Positive;
                /* the dimension d of the space this unitary acts on
                   (U in U(d): a unitary is an endomorphism of one
                   d-dimensional space, so squareness lets one number
                   carry both the row and the column count). Equal to
                   size(columns) by construction; constraints on
                   operators use size(operatorMatrix.columns), which
                   chains through the inherited Matrix typing. */
            assert constraint square {
                /* row count == column count */
                SequenceFunctions::size(columns) == SequenceFunctions::size((columns#(1)).c)
            }
            assert constraint unitary {
                /* U . Ut = I -- in column form: the columns are
                   pairwise orthonormal. Algebraic check is
                   kernel-realized (Python owns the linear algebra). */
                isUnitary(columns)
            }
        }

        // ---------- kernel-realized predicates --------------------------
        // CONSTRAINT LAYERING: structural checks (sizes, ranges, frame
        // identity) are model-expressed inline; LINEAR-ALGEBRAIC checks
        // are delegated to these predicates -- the model states the
        // property, Python (pytools/kernel.py, via the M2M binding)
        // owns the math, and the contract suite verifies each
        // realization on the goldens.

        calc def isUnitary {
            doc /* true iff U . Ut = I: columns pairwise orthonormal
                 (diagonal <c_j|c_j> = 1; off-diagonal <c_j|c_k> = 0,
                 both parts). */
            in theColumns : Vector[2..*] ordered nonunique;
            return result : ScalarValues::Boolean;
        }

        calc def isOrthonormal {
            doc /* true iff <m_j|m_k> = delta_jk for all pairs. */
            in theElements : Vector[2..*] ordered nonunique;
            return result : ScalarValues::Boolean;
        }

        calc def isNormalised {
            doc /* true iff SUM_i |theCoefficients[i]|^2 == 1
                 (no square root -- exactness-friendly). */
            in theCoefficients : ScalarValues::Complex[2..*] ordered nonunique;
            return result : ScalarValues::Boolean;
        }

        calc def normsEqual {
            doc /* true iff ||firstVector||^2 == ||secondVector||^2 --
                 unitarity's norm preservation on arbitrary
                 (unnormalized) vectors. */
            in firstVector : Vector ordered nonunique;
            in secondVector : Vector ordered nonunique;
            return result : ScalarValues::Boolean;
        }

        calc def stateNormsEqual {
            doc /* true iff the two states carry equal coefficient
                 norms -- frame-invariant (basis change preserves it). */
            in firstState : QuantumSystemsBase::QuantumState;
            in secondState : QuantumSystemsBase::QuantumState;
            return result : ScalarValues::Boolean;
        }

        calc def isCanonical {
            doc /* true iff the FIRST nonzero coefficient (in position
                 order) has re > 0 and im == 0 -- the ray convention
                 that makes state writing deterministic. Every ray has
                 exactly one canonical writing, so physical-state
                 equality becomes plain structural equality. Relative
                 phases are preserved (only the unobservable global
                 phase is fixed). */
            in theCoefficients : ScalarValues::Complex[2..*] ordered nonunique;
            return result : ScalarValues::Boolean;
        }

        calc def tensorBasis {
            doc /* the composite basis of two factor bases: dimension =
                 left.dimension * right.dimension; elements ordered
                 Kronecker-style, position p (1-based) = (i-1) *
                 right.dimension + j -- element i of left tensored with
                 element j of right. Kernel-realized; the result is an
                 QuantumBase::TensorBasis, so the subsystem cut is queryable. */
            in left : QuantumSystemsBase::Basis;
            in right : QuantumSystemsBase::Basis;
            return b : QuantumSystemsBase::TensorBasis;
        }

                // ---------- superposition, entanglement, state-space membership ----

        // see if it can be done within SysML
        calc def isSuperposition {
            doc /* true iff at least TWO coefficients are nonzero, i.e. the
                 state is not a single element of the frame its coefficients
                 are written in. BASIS-RELATIVE: theCoefficients MUST be
                 coordinates in the basis of interest (e.g. the measurement
                 basis). Zero test follows the kernel exactness convention
                 (see isCanonical). Kernel-realized. */
            in theCoefficients : ScalarValues::Complex[1..*] ordered nonunique;
            return result : ScalarValues::Boolean;
        }

        calc def isSuperpositionIn {
            doc /* frame-aware form: true iff theState, re-expressed in
                 theBasis, satisfies isSuperposition. Kernel performs the
                 change of basis first. Kernel-realized. */
            in theState : QuantumSystemsBase::QuantumState;
            in theBasis : QuantumSystemsBase::Basis;
            return result : ScalarValues::Boolean;
        }

        calc def isEntangledState {
            doc /* true iff the pure bipartite state is NOT a product across
                 the cut carried by theCut (Schmidt rank > 1). Coefficients
                 in the Kronecker order of tensorBasis. Invariant under basis
                 change WITHIN each factor; depends only on the cut.
                 SCOPE: pure states, one bipartite cut. Mixed-state
                 separability is NOT decided here. Multipartite: evaluate
                 once per cut of interest. Precondition: pair with
                 isInHilbertSpace(theCoefficients, theCut).
                 Kernel-realized. */
            in theCoefficients : ScalarValues::Complex[2..*] ordered nonunique;
            in theCut : QuantumSystemsBase::TensorBasis;
            return result : ScalarValues::Boolean;
        }

        calc def isInHilbertSpace {
            doc /* true iff theCoefficients describe a valid PURE state of
                 the space spanned by theBasis: (1) coordinate count equals
                 theBasis.dimension (structural, model-expressed),
                 (2) normalised (delegated via isNormalised). Global phase
                 is NOT checked; pair with isCanonical where deterministic
                 writing is required. */
            in theCoefficients : ScalarValues::Complex[2..*] ordered nonunique;
            in theBasis : QuantumSystemsBase::Basis;
            return result : ScalarValues::Boolean =
                SequenceFunctions::size(theCoefficients) == theBasis.dimension
                and isNormalised(theCoefficients);
        }

        calc def completesToIdentity {
            doc /* true iff SUM_i theProjectors[i] == I -- the completeness
                 of a measurement's outcome set (the projectors of a
                 projective measurement sum to the identity). Algebraic
                 check is kernel-realized. */
            in theProjectors : Matrix[2..*] ordered nonunique;
            return result : ScalarValues::Boolean;
        }
}
