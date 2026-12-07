"""HCI_QSysML kernel: the Python-side semantic algebra realizing the
kernel-realized calcs and constraints of the HCI_QSysML library.

Mapping: model Complex = NATIVE python complex; rect/polar mirror the
standard functions (KerML 9.4.8). Kernel values:
    Vector  = tuple of complex          (E-coordinates)
    Matrix  = namedtuple(columns)       columns = tuple of Vectors
    Basis   = namedtuple(dimension, elements, left, right)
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
Basis = namedtuple("Basis", "dimension elements left right",
                   defaults=(None, None))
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


def tensor_basis(left, right):
    """Composite basis (TensorBasis): Kronecker element order, position
    p (1-based) = (i-1)*right.dimension + j -- element i of left
    tensored with element j of right. The subsystem cut is queryable
    via left/right (carried on the result)."""
    elements = []
    for a in left.elements:
        for b in right.elements:
            elements.append(tuple(x * y for x in a for y in b))
    return Basis(left.dimension * right.dimension, tuple(elements),
                 left, right)


def compose_basis(bases):
    """Fold tensor_basis over an ordered sequence of factor bases
    (subsystem 1 leftmost)."""
    out = bases[0]
    for b in bases[1:]:
        out = tensor_basis(out, b)
    return out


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
    basis = compose_basis([s.basis for s in states])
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
    basis = compose_basis([s.basis for s in states])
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
    ZEROxZ = Basis(4, tuple(a for m in zBasis.elements for a in (
        tuple(x * y for x in m for y in zBasis.elements[0]),
        tuple(x * y for x in m for y in zBasis.elements[1]))))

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
                   basis.dimension == 4 and basis.left is xBasis))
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

    ok = True
    for label, passed in checks:
        print(("PASS  " if passed else "FAIL  ") + label)
        ok = ok and passed
    print("kernel goldens:", "ALL PASS" if ok else "FAILURES")
    return ok


if __name__ == "__main__":
    raise SystemExit(0 if _goldens() else 1)
