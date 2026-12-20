"""HCI_QSysML kernel: the Python-side semantic algebra realizing the
kernel-realized calcs and constraints of the HCI_QSysML library.

Mapping: model Complex = NATIVE python complex; rect/polar mirror the
standard functions (KerML 9.4.8). Kernel values:
    Vector  = tuple of complex          (E-coordinates)
    Matrix  = namedtuple(columns)       columns = tuple of Vectors
                                        (the model stores matrices row-major;
                                        model_reader converts to columns)
    Basis   = namedtuple(dimension, elements, factors)
                                        factors = the factor bases of a
                                        TensorBasis, in Kronecker order
    State   = namedtuple(basis, coefficients)   coefficient i <-> elements[i]
    Operator= namedtuple(matrix, factors)       factors = subsystemDimensions

Layering: the model STATES each property (assert constraints); this
kernel REALIZES it; the verification suite (../tools/) CHECKS it.
Comparisons are tolerance-based (ULP discipline): the model writes
ideal math (cos(pi/8) + i sin(pi/8)), floats are its evaluation.
"""
import math
from collections import namedtuple

Matrix = namedtuple("Matrix", "columns")
Basis = namedtuple("Basis", "dimension elements factors",
                   defaults=(None,))
State = namedtuple("State", "basis coefficients")
Operator = namedtuple("Operator", "matrix factors", defaults=(None,))

TOL = 1e-12          # absolute tolerance for algebraic identities


# ---- the standard complex constructors (mirror KerML 9.4.8) ----

def rect(re, im):
    return complex(re, im)


def polar(magnitude, angle):
    return magnitude * complex(math.cos(angle), math.sin(angle))


def product(xs):
    out = 1
    for x in xs:
        out *= x
    return out


# ---- algebra (the column convention) ----

def apply_matrix(U, V):
    """W = U . V = SUM_k U.columns[k] * V.c[k]."""
    rows = len(U[0])
    W = []
    for i in range(rows):
        acc = 0 + 0j
        for k in range(len(U)):
            acc += U[k][i] * V[k]
        W.append(acc)
    return tuple(W)


def frame_to_E(coefficients, elements):
    """psi_E = SUM_i coefficients[i] . elements[i] -- the coordinate map
    INTO the standard basis E."""
    return apply_matrix(elements, coefficients)


def reexpress(vector_E, elements):
    """coefficients in the basis whose columns are `elements`:
    c_i = <element_i | v_E> (conjugate-linear first argument). Valid
    because Basis.orthonormal guarantees the elements are an orthonormal
    set, so M^-1 = conjugate transpose."""
    c = []
    for col in elements:
        acc = 0 + 0j
        for r in range(len(col)):
            acc += col[r].conjugate() * vector_E[r]
        c.append(acc)
    return tuple(c)


def vector_tensor_product(vectors):
    """v1 (x) v2 (x) ... (x) vn, Kronecker order (last index fastest)."""
    out = (1 + 0j,)
    for v in vectors:
        out = tuple(x * y for x in out for y in v)
    return out


def formulate_tensor_basis(factors):
    """Composite basis (TensorBasis) of an ordered list of factor
    bases, subsystem 1 leftmost: member p is the tensor product of one
    member of each factor, the last factor's index running fastest.
    The factors are carried on the result, so every subsystem cut is
    queryable."""
    factors = tuple(factors)
    elements = [(1 + 0j,)]
    for f in factors:
        elements = [tuple(x * y for x in e for y in m)
                    for e in elements for m in f.elements]
    return Basis(product(f.dimension for f in factors), tuple(elements),
                 factors)


def norm_squared(xs):
    return sum(z.real * z.real + z.imag * z.imag for z in xs)


def _inner(a, b):
    return sum(a[r].conjugate() * b[r] for r in range(len(a)))


def identity(n):
    return tuple(tuple(1 + 0j if i == j else 0j for j in range(n))
                 for i in range(n))


def matrices_sum(mats):
    n, m = len(mats[0]), len(mats[0][0])
    return tuple(tuple(sum(mat[i][j] for mat in mats)
                       for j in range(m)) for i in range(n))


def matrix_from_rows(row_count, column_count, elements):
    """Row-major model storage -> kernel columns:
    entry (i, k) is elements[i * column_count + k]."""
    return tuple(tuple(elements[i * column_count + k]
                       for i in range(row_count))
                 for k in range(column_count))


def matrix_from_columns(columns):
    """matrixFromColumns: the columns ARE the kernel form."""
    return tuple(tuple(c) for c in columns)


def adjoint(A):
    """A-dagger in column form: column j of A-dagger is the conjugated
    row j of A."""
    rows = len(A[0])
    return tuple(tuple(A[i][j].conjugate() for i in range(len(A)))
                 for j in range(rows))


def matrix_multiplication(matrices):
    """M1 M2 ... Mn in list order."""
    out = matrices[0]
    for B in matrices[1:]:
        out = tuple(apply_matrix(out, col) for col in B)
    return out


def matrices_close(A, B, tol=TOL):
    return (len(A) == len(B) and all(
        len(a) == len(b) and all(abs(x - y) <= tol for x, y in zip(a, b))
        for a, b in zip(A, B)))


def basis_matrix(basis):
    """B = [b_1 ... b_n]: the basis members as columns."""
    return matrix_from_columns(basis.elements)


def in_basis(M, basis):
    """B-dagger M B: M (standard coordinates) in the basis's coordinates."""
    B = basis_matrix(basis)
    return matrix_multiplication((adjoint(B), M, B))


def outer_product(ket, bra):
    """|v><w|: column k is v * conj(w_k)."""
    return tuple(tuple(x * w.conjugate() for x in ket) for w in bra)


# ---- the realized predicates (assert-constraint acceptance) ----

def is_unitary(theColumns, tol=TOL):
    """U . Ut = I in column form: columns pairwise orthonormal."""
    n = len(theColumns)
    for j in range(n):
        if abs(norm_squared(theColumns[j]) - 1.0) > tol:
            return False
        for k in range(j + 1, n):
            if abs(_inner(theColumns[j], theColumns[k])) > tol:
                return False
    return True


def is_orthonormal(theElements, tol=TOL):
    """<e_j|e_k> = delta_jk for all pairs."""
    return is_unitary(theElements, tol)


def is_normalised(theCoefficients, tol=TOL):
    """SUM_i |c_i|^2 == 1 (no square root)."""
    return abs(norm_squared(theCoefficients) - 1.0) <= tol


def norms_equal(firstVector, secondVector, tol=TOL):
    return abs(norm_squared(firstVector) - norm_squared(secondVector)) <= tol


def state_norms_equal(firstState, secondState, tol=TOL):
    return norms_equal(firstState.coefficients, secondState.coefficients, tol)


def is_canonical(theCoefficients, tol=TOL):
    """The FIRST nonzero coefficient has im == 0 and re > 0. Every ray
    has exactly one canonical writing, so physical-state equality
    becomes plain structural equality; relative phases preserved."""
    for z in theCoefficients:
        if abs(z) > tol:
            return abs(z.imag) <= tol and z.real > 0
    return True


def canonicalize(theCoefficients, tol=TOL):
    """Rotate the global phase so the first nonzero coefficient is
    real-positive, then snap residue."""
    first = next((z for z in theCoefficients if abs(z) > tol), None)
    if first is None:
        return tuple(theCoefficients)
    if first.imag == 0.0 and first.real > 0:
        return tuple(theCoefficients)
    rot = first.conjugate() / abs(first)          # e^{-i arg(first)}
    out = []
    for z in theCoefficients:
        w = z * rot
        if abs(w.imag) <= tol:
            w = complex(w.real, 0.0)
        if abs(w) <= tol:
            w = complex(0.0, 0.0)
        out.append(w)
    return tuple(out)


def is_hermitian(A, tol=TOL):
    """A-dagger == A."""
    return len(A) == len(A[0]) and matrices_close(adjoint(A), A, tol)


def is_projector(P, tol=TOL):
    """P-dagger == P and P P == P."""
    return is_hermitian(P, tol) and matrices_close(
        matrix_multiplication((P, P)), P, tol)


def is_superposition(theCoefficients, tol=TOL):
    """at least two nonzero coefficients (basis-relative)."""
    return sum(1 for z in theCoefficients if abs(z) > tol) >= 2


def is_superposition_in(state, basis, tol=TOL):
    """isSuperpositionIn: re-express the state in `basis`
    (B_new-dagger B_old c), then isSuperposition."""
    change = matrix_multiplication((adjoint(basis_matrix(basis)),
                                    basis_matrix(state.basis)))
    return is_superposition(apply_matrix(change, state.coefficients), tol)


def _rank(rows, tol=1e-10):
    """Rank of a small complex matrix (list of rows) by Gaussian
    elimination with partial pivoting."""
    m = [list(r) for r in rows]
    rank, ncols = 0, len(m[0]) if m else 0
    for col in range(ncols):
        pivot = max(range(rank, len(m)), key=lambda r: abs(m[r][col]),
                    default=None)
        if pivot is None or abs(m[pivot][col]) <= tol:
            continue
        m[rank], m[pivot] = m[pivot], m[rank]
        for r in range(len(m)):
            if r != rank and abs(m[r][col]) > 0:
                f = m[r][col] / m[rank][col]
                m[r] = [a - f * b for a, b in zip(m[r], m[rank])]
        rank += 1
    return rank


def schmidt_rank(coefficients, dimensions, subsystems):
    """Schmidt rank of a pure state across the split
    "subsystems (1-based factor positions) | the rest". Coefficients
    are in the Kronecker order of the factors (first factor most
    significant). A change of basis within each factor does not change
    the rank, so the factor bases need not be the standard ones."""
    n = len(dimensions)
    side_a = sorted(set(subsystems))
    side_b = [k for k in range(1, n + 1) if k not in side_a]
    rows_a = product(dimensions[k - 1] for k in side_a)
    rows_b = product(dimensions[k - 1] for k in side_b)
    M = [[0j] * rows_b for _ in range(rows_a)]
    for p, z in enumerate(coefficients):
        digits, rest = [], p
        for d in reversed(dimensions):
            digits.append(rest % d)
            rest //= d
        digits.reverse()                      # digits[k-1] = index of factor k
        ia = ib = 0
        for k in side_a:
            ia = ia * dimensions[k - 1] + digits[k - 1]
        for k in side_b:
            ib = ib * dimensions[k - 1] + digits[k - 1]
        M[ia][ib] = z
    return _rank(M)


def is_entangled_across(state, subsystems):
    """isEntangledAcross: Schmidt rank > 1 across the split."""
    dims = [f.dimension for f in state.basis.factors]
    return schmidt_rank(state.coefficients, dims, subsystems) > 1


def entanglement_groups(state):
    """entanglementGroups: one label per factor, first-appearance
    numbering. A split with Schmidt rank 1 is a product split, and
    both of its sides are unions of groups; the group of factor i is
    the intersection of every product-split side that holds i."""
    n = len(state.basis.factors)
    every = frozenset(range(1, n + 1))
    sides = []
    for mask in range(1, 2 ** n - 1):
        side = frozenset(k + 1 for k in range(n) if mask >> k & 1)
        if not is_entangled_across(state, sorted(side)):
            sides.append(side)
    labels, groups = {}, []
    for i in range(1, n + 1):
        g = every
        for side in sides:
            if i in side:
                g = g & side
        if g not in labels:
            labels[g] = len(labels) + 1
        groups.append(labels[g])
    return tuple(groups)


def completes_identity(projectors, tol=TOL):
    """SUM_i projectors[i] == I -- measurement completeness."""
    n = len(projectors[0])
    return matrices_sum(projectors) == identity(n) or all(
        abs(matrices_sum(projectors)[i][j] - (1 + 0j if i == j else 0j)) <= tol
        for i in range(n) for j in range(n))


# ---- the realized action contracts ---------------------------------------

def apply_operator(matrix, psi):
    """phi = operation . psi: frame -> apply -> re-express ->
    canonicalize. The result stays in psi's own frame (sameFrame
    contract default). For a NON-unitary operation the norm is NOT
    guaranteed -- the caller gates on normalisation before writing."""
    psi_E = frame_to_E(psi.coefficients, psi.basis.elements)
    phi_E = apply_matrix(matrix, psi_E)
    phi_c = reexpress(phi_E, psi.basis.elements)
    return canonicalize(phi_c)


def apply_on_subsystems(matrix, states):
    """Subsystem-wise application: compose the joint frame (Kronecker,
    subsystem 1 leftmost), form the joint input amplitudes (Kronecker
    product of the coefficient sequences), apply, re-express in the
    composite frame, canonicalize. The output is NECESSARILY composite
    when the operator entangles."""
    basis = formulate_tensor_basis([s.basis for s in states])
    joint_c = [1 + 0j]
    for s in states:
        joint_c = [x * y for x in joint_c for y in s.coefficients]
    psi_E = frame_to_E(tuple(joint_c), basis.elements)
    phi_E = apply_matrix(matrix, psi_E)
    phi_c = reexpress(phi_E, basis.elements)
    return basis, canonicalize(phi_c)


def tensor_states(states):
    """Combination only (HQS-037, decision #108): compose the joint
    frame (Kronecker, subsystem 1 leftmost) and form the joint
    amplitudes (Kronecker product of the coefficient sequences),
    canonicalize. NO operation is applied -- the utility layer applies
    operators separately, to the single joint state this returns. The
    result is NECESSARILY composite when the factors are entangled by
    a later application."""
    basis = formulate_tensor_basis([s.basis for s in states])
    joint_c = [1 + 0j]
    for s in states:
        joint_c = [x * y for x in joint_c for y in s.coefficients]
    return basis, canonicalize(tuple(joint_c))


def born_probability(projector, psi_E):
    """p = || P . psi_E ||^2 -- the norm the projection drops."""
    return norm_squared(apply_matrix(projector, psi_E))


def select(projector, psi_E, p):
    """Lueders rule: psi' = P . psi_E / sqrt(p)."""
    PE = apply_matrix(projector, psi_E)
    return tuple(z / math.sqrt(p) for z in PE)


def name_of(vector_E, named, tol=TOL):
    """Ray-match a canonical E-frame vector against named writings.
    Returns the name, or None (anonymous bind -- never force a name)."""
    for name, ref in named.items():
        if len(ref) == len(vector_E) and all(
                abs(a - b) <= tol for a, b in zip(vector_E, ref)):
            return name
    return None


# ---- goldens: the contract suite's kernel layer (self-check) ----

def _goldens():
    s = 1.0 / math.sqrt(2.0)
    H = Matrix(columns=((rect(s, 0), rect(s, 0)),
                        (rect(s, 0), rect(-s, 0))))
    X = Matrix(columns=((rect(0, 0), rect(1, 0)),
                        (rect(1, 0), rect(0, 0))))
    CNOT = Matrix(columns=((1, 0, 0, 0), (0, 1, 0, 0),
                           (0, 0, 0, 1), (0, 0, 1, 0)))
    P0 = Matrix(columns=((1, 0), (0, 0)))
    P1 = Matrix(columns=((0, 0), (0, 1)))
    zBasis = Basis(2, ((rect(1, 0), rect(0, 0)), (rect(0, 0), rect(1, 0))))
    xBasis = Basis(2, H.columns)
    PLUS = State(xBasis, (rect(1, 0), rect(0, 0)))
    ZERO = State(zBasis, (rect(1, 0), rect(0, 0)))

    checks = [
        ("H, X, CNOT unitary", all(is_unitary(m.columns)
                                   for m in (H, X, CNOT))),
        ("derived dimension == column count (square)",
             all(len(m.columns) == len(m.columns[0]) for m in (H, X, CNOT))),
        ("product((2, 2)) == 4", product((2, 2)) == 4),
        ("P0 + P1 == I (completes identity)",
             completes_identity([P0.columns, P1.columns])),
    ]
    basis, phi = apply_on_subsystems(CNOT.columns, [PLUS, ZERO])
    checks.append(("OnSubsystems composes xBasis (x) zBasis",
                   basis.dimension == 4 and basis.factors == (xBasis, zBasis)))
    phi_E = frame_to_E(phi, basis.elements)
    phiplus_E = (s, 0, 0, s)
    checks.append(("CNOT(|+>|0>) == |Phi+> (ray, E-frame)",
                   all(abs(a - b) <= TOL for a, b in zip(phi_E, phiplus_E))))
    p = born_probability(P0.columns, frame_to_E(PLUS.coefficients,
                                                PLUS.basis.elements))
    checks.append(("Born P0 on |+> == 0.5", abs(p - 0.5) <= TOL))
    post = select(P0.columns, frame_to_E(PLUS.coefficients,
                                         PLUS.basis.elements), p)
    checks.append(("Lueders: post-select 0 on |+> == |0> (E-frame)",
                   all(abs(a - b) <= TOL for a, b in zip(post, (1, 0)))))

    # T|+> exact twin check (the doc's tOnPlus scenario)
    T = Matrix(columns=((rect(1, 0), rect(0, 0)),
                        (rect(0, 0), polar(1.0, math.pi / 4.0))))
    phi = apply_operator(T.columns, PLUS)
    c8, s8 = math.cos(math.pi / 8.0), math.sin(math.pi / 8.0)
    checks.append(("T|+> == (cos(pi/8), -i sin(pi/8)) in |+>'s frame",
                   all(abs(a - b) <= TOL for a, b in
                       zip(phi, (complex(c8, 0.0), complex(0.0, -s8))))))

    # row-major storage and the new matrix algebra
    checks.append(("row-major (1,2,3,4) -> columns ((1,3),(2,4))",
                   matrix_from_rows(2, 2, (1, 2, 3, 4)) == ((1, 3), (2, 4))))
    Y = matrix_from_rows(2, 2, (0, -1j, 1j, 0))
    Z = matrix_from_rows(2, 2, (1, 0, 0, -1))
    checks.append(("X Y == i Z", matrices_close(
        matrix_multiplication((X.columns, Y)),
        tuple(tuple(1j * z for z in c) for c in Z))))
    checks.append(("H X H == Z", matrices_close(
        matrix_multiplication((H.columns, X.columns, H.columns)), Z)))
    checks.append(("P0 projector, H not", is_projector(P0.columns)
                   and not is_projector(H.columns)))
    checks.append(("P0 == |0><0|", matrices_close(
        outer_product((1, 0), (1, 0)), P0.columns)))
    checks.append(("inBasis(Z, xBasis) == X",
                   matrices_close(in_basis(Z, xBasis), X.columns)))
    checks.append(("|+> superposition in zBasis, not in xBasis",
                   is_superposition_in(PLUS, zBasis)
                   and not is_superposition_in(PLUS, xBasis)))

    # entanglement
    zz = formulate_tensor_basis((zBasis, zBasis))
    zzz = formulate_tensor_basis((zBasis, zBasis, zBasis))
    BELL = State(zz, (s, 0, 0, s))
    PROD = State(zz, (s, s, 0, 0))                     # |0> (x) |+>
    # Bell pair on qubits 1 and 3, |0> on qubit 2: (|000> + |101>)/sqrt2
    SPLIT = State(zzz, (s, 0, 0, 0, 0, s, 0, 0))
    GHZ = State(zzz, (s, 0, 0, 0, 0, 0, 0, s))
    checks.append(("zzBasis dimension 4, factors kept",
                   zz.dimension == 4 and zz.factors == (zBasis, zBasis)))
    checks.append(("Bell entangled across (1)", is_entangled_across(BELL, [1])))
    checks.append(("|0>|+> not entangled across (1)",
                   not is_entangled_across(PROD, [1])))
    checks.append(("split state: (2) product, (1) entangled",
                   not is_entangled_across(SPLIT, [2])
                   and is_entangled_across(SPLIT, [1])))
    checks.append(("groups: Bell (1,1), product (1,2)",
                   entanglement_groups(BELL) == (1, 1)
                   and entanglement_groups(PROD) == (1, 2)))
    checks.append(("groups: split (1,2,1), GHZ (1,1,1)",
                   entanglement_groups(SPLIT) == (1, 2, 1)
                   and entanglement_groups(GHZ) == (1, 1, 1)))

    ok = True
    for label, passed in checks:
        print(("PASS  " if passed else "FAIL  ") + label)
        ok = ok and passed
    print("kernel goldens:", "ALL PASS" if ok else "FAILURES")
    return ok


if __name__ == "__main__":
    raise SystemExit(0 if _goldens() else 1)
