"""m2m: the correspondence engine for the QSysML library packages
(Use_Case_QC/Quantum/).

  get     : read the library's value usages -> kernel values
  bind    : the action-family calc defs -> kernel realizations
  compute : complete scenario calcs (bound inputs -> realized outputs)
  enforce : render the output binding (exact twins first, named states
            first) and write it back into the scenario body, by usage
            identity, UPDATE-not-append. Re-running a completed scenario
            changes nothing.

Usage: python m2m.py <model.sysml> [...] [--apply]
Without --apply: report only (check semantics; nothing written).

The scenario families and their realizations:
  ApplyQuantumOperator      operation + InitialQuantumState
                            -> OutputQuantumState (kernel: frame ->
                               apply -> re-express -> canonicalize;
                               the result MUST be normalised -- a
                               non-unitary operation whose result is
                               not normalised refuses the write)
  ApplyUnitary              same, + normPreserved / sameFrame gates
  TensorStates             subsystemStates (two or more) -> the joint
                            state (frames composed Kronecker-style via
                            tensorBasis; combination only, no
                            operation -- decision #108/HQS-037)
  Measurement               projectors + outcome + InitialQuantumState
                            -> MeasurementProbability (Born)
  SelectiveMeasurement      same inputs -> OutputQuantumState (Lueders)
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import kernel
from model_reader import load

# the correspondence specification: scenario family -> realization
SCENARIOS = {
    "ApplyQuantumOperator": {
        "ins": ("operation", "InitialQuantumState"),
        "out": "OutputQuantumState", "kind": "state", "unitary": False},
    "ApplyUnitary": {
        "ins": ("operation", "InitialQuantumState"),
        "out": "OutputQuantumState", "kind": "state", "unitary": True},
    "TensorStates": {
        "ins": ("subsystemStates",),
        "out": "JointQuantumState", "kind": "combine"},
    "Measurement": {
        "ins": ("projectors", "outcome", "InitialQuantumState"),
        "out": "MeasurementProbability", "kind": "real"},
    "SelectiveMeasurement": {
        "ins": ("projectors", "outcome", "InitialQuantumState"),
        "out": "OutputQuantumState", "kind": "select"},
}

# the kernel realizations bound to the LIBRARY's calc DEF signatures
BINDINGS = {
    "ApplyQuantumOperator": kernel.apply_operator,
    "ApplyUnitary": kernel.apply_operator,
    "TensorStates": kernel.tensor_states,
    "Measurement": kernel.born_probability,
    "SelectiveMeasurement": kernel.select,
    "isUnitary": kernel.is_unitary,
    "isOrthonormal": kernel.is_orthonormal,
    "isNormalised": kernel.is_normalised,
    "normsEqual": kernel.norms_equal,
    "stateNormsEqual": kernel.state_norms_equal,
    "isCanonical": kernel.is_canonical,
    "isSuperposition": lambda c: sum(1 for z in c if abs(z) > 1e-12) >= 2,
    "completesToIdentity": kernel.completes_identity,
    "tensorBasis": kernel.tensor_basis,
}

# asserted-constraint realizations: the library's `assert constraint`s
# verified against EVERY value of the owning type, PASS/FAIL printed.
CONSTRAINTS = {
    "Matrix": [
        ("uniformShape", lambda v: all(len(col) == len(v.columns[0])
                                       for col in v.columns)),
    ],
    "UnitaryMatrix": [
        ("square", lambda v: len(v.columns) == len(v.columns[0])),
        ("unitary", lambda v: kernel.is_unitary(v.columns)),
    ],
    "Basis": [
        ("dimensionMatch", lambda v: len(v.elements) == v.dimension),
        ("memberCoherent", lambda v: all(len(m) == v.dimension
                                         for m in v.elements)),
        ("orthonormal", lambda v: kernel.is_orthonormal(v.elements)),
    ],
    # TensorBasis :> Basis -- inherits the Basis constraints
    "TensorBasis": [
        ("dimensionMatch", lambda v: len(v.elements) == v.dimension),
        ("memberCoherent", lambda v: all(len(m) == v.dimension
                                         for m in v.elements)),
        ("orthonormal", lambda v: kernel.is_orthonormal(v.elements)),
        ("dimensionLaw",
         lambda v: v.left.dimension * v.right.dimension == v.dimension),
        ("elementsInKroneckerOrder",
         lambda v: v.elements == kernel.tensor_basis(
             v.left, v.right).elements),
    ],
    "QuantumState": [
        ("hilbertSpace", lambda v: len(v.coefficients) == v.basis.dimension
         and kernel.is_normalised(v.coefficients)),
        ("canonical", lambda v: kernel.is_canonical(v.coefficients)),
    ],
    "UnitaryOperator": [
        ("factorsSpanTheSpace",
         lambda v: v.factors is None or
         kernel.product(v.factors) == len(v.matrix.columns)),
    ],
}


def _short(ref):
    """QuantumStates::plusState -> plusState (the reader's namespace is
    flattened)."""
    return ref.split("::")[-1]


def _resolve(r, expr, values):
    """Resolve a bound input: a numeric literal, a (possibly qualified)
    name into the value table, or any other expression (a parenthesized
    sequence of names, a constructor call) through the reader's own
    evaluator."""
    e = expr.strip()
    if re.fullmatch(r"\d+", e):
        return float(e)
    if re.fullmatch(r"[\w:]+", e):
        return values[_short(e)]
    return r._eval(e)


def _flow_args(expr, scope, values):
    """Flow argument resolution: a name (step scope first, then the
    value table) or a parenthesized, top-level-comma sequence of
    names -- the TensorStates form."""
    e = expr.strip()
    if e.startswith("(") and e.endswith(")"):
        parts = [p.strip() for p in e[1:-1].split(",")]
        if any(not p for p in parts):
            raise ValueError(f"unsupported flow argument: {e!r}")
        return [_flow_args(p, scope, values) for p in parts]
    if re.fullmatch(r"[\w:]+", e):
        if e in scope:
            return scope[e]
        return values[_short(e)]
    raise ValueError(f"unsupported flow argument: {e!r}")


def realize_flow(scen, r, values):
    """Sequential realization of an invocation-chain scenario (the
    demo style, decision #109): each step binds
    name = Library::Def(arg) over a known action family; results feed
    later steps. v1 realizes the unitary wrappers (pre-bound
    operators) and TensorStates. Returns (out_param, frame, phi,
    gates)."""
    scope = {}
    for nm, expr in scen.get("plain", {}).items():
        if nm not in {s[0] for s in scen["steps"]}:
            scope[nm] = _resolve(r, expr, values)
    frame = phi = None
    gates = []
    for name, callee, fam, arg_expr in scen["steps"]:
        try:
            argv = _flow_args(arg_expr, scope, values)
        except (ValueError, KeyError) as exc:
            gates.append(("argumentResolvable", False))
            print(f"step     : {name} = {callee}({arg_expr})  "
                  f"REFUSED ({exc})")
            break
        if fam == "TensorStates":
            sts = argv if isinstance(argv, list) else [argv]
            if any(not hasattr(x, "coefficients") for x in sts):
                gates.append(("inputsAreStates", False))
                break
            frame, phi = kernel.tensor_states(sts)
            gates.append(("inputsNormalised",
                          all(kernel.is_normalised(x.coefficients)
                              for x in sts)))
            gates.append(("dimensionProduct",
                          kernel.product([x.basis.dimension for x in sts])
                          == len(phi)))
        elif fam in ("ApplyUnitary", "ApplyQuantumOperator"):
            op_expr = r.calc_defs.get(callee, {}).get("bindings", {}) \
                .get("operation")
            if op_expr is None:
                gates.append(("operationPreBound", False))
                break
            opv = values[_short(op_expr)]
            matrix = (opv.matrix.columns if hasattr(opv, "matrix")
                      else opv.columns)
            psi = argv
            if not hasattr(psi, "coefficients"):
                gates.append(("inputIsAState", False))
                break
            frame = psi.basis
            phi = kernel.apply_operator(matrix, psi)
            gates.append(("domainCoherent",
                          len(matrix) == psi.basis.dimension))
            gates.append(("resultNormalised", kernel.is_normalised(phi)))
        else:
            gates.append((fam + "NotSupportedInFlowsV1", False))
            break
        print(f"step     : {name} = {callee}(...)  ->  "
              f"State[{len(phi)}] @ {frame.dimension}-d frame")
        scope[name] = kernel.State(frame, phi)
    return scen.get("out"), frame, phi, gates


def _qual(r, name, scen_pkg):
    """Qualifier for a model-defined name relative to the scenario's
    own package chain: same chain -> bare name; otherwise the FULL
    defining package path (QuantumStates::plusState)."""
    d = r.def_pkg.get(name)
    if d is None or tuple(d) == tuple(scen_pkg):
        return ""
    return "::".join(d) + "::"


def _twins(values):
    """Exact-twin candidates: the trig lattice the library writes."""
    import math
    twins = {1.0: "1.0", 0.0: "0.0", 0.5: "0.5"}
    for expr, ang in [("TrigFunctions::pi / 8.0", math.pi / 8),
                      ("TrigFunctions::pi / 4.0", math.pi / 4),
                      ("TrigFunctions::pi / 2.0", math.pi / 2)]:
        twins[math.cos(ang)] = f"TrigFunctions::cos({expr})"
        twins[math.sin(ang)] = f"TrigFunctions::sin({expr})"
        twins[-math.sin(ang)] = f"-TrigFunctions::sin({expr})"
    return twins


def _render_complex(z, twins):
    def part(x):
        for v, expr in twins.items():
            if abs(v - x) <= 1e-12:
                return expr
        return repr(x)
    if z.imag == 0.0:
        return f"ComplexFunctions::rect({part(z.real)}, 0.0)"
    return f"ComplexFunctions::rect({part(z.real)}, {part(z.imag)})"


def _render_probability(p, twins):
    for v, expr in twins.items():
        if abs(v - p) <= 1e-12:
            return expr
    return repr(float(p))


def _render_state(r, scen_pkg, basis, coefficients, named_bases, twins):
    """Named basis first; then an anonymous `new` construction against
    the NAMED basis of the result frame. Returns (rendered, note);
    rendered is None when the frame has no named basis (refuse)."""
    parts = ", ".join(_render_complex(z, twins) for z in coefficients)
    for name, b in named_bases.items():
        if b.elements == basis.elements and b.dimension == basis.dimension:
            rendered = (f"new Quantum::QuantumState("
                        f"basis = {_qual(r, name, scen_pkg) + name}, "
                        f"coefficients = ({parts}))")
            return rendered, "anonymous bind (named basis)"
    return None, "no named basis for the result frame -- refuse (v1)"


def _write_return(text, name, out_param, rendered):
    """Write the flow's output binding UPDATE-not-append: an existing
    `return <out> = ...;` member has its RHS REPLACED -- with the
    previous version preserved as a `// was: ...` comment line placed
    ABOVE the rewritten binding, so the model shows what happened
    (Kyon directive; the demo's own layout) -- otherwise the binding
    is inserted before the closing brace. The binding indent is
    measured from the scenario declaration's own line (+4)."""
    m = re.search(r"calc\s+(?:def\s+)?" + name + r"\s*(?::[^{]*)?\{",
                  text)
    if not m:
        raise RuntimeError(f"scenario '{name}' not found")
    decl_line = text.rfind("\n", 0, m.start()) + 1
    decl_indent = re.match(r"[ \t]*", text[decl_line:m.start()]).group(0)
    bind_indent = decl_indent + "    "
    end = _brace_end(text, m.end() - 1)
    body = text[m.end() - 1:end]
    rm = re.search(r"\breturn\s+" + out_param + r"\s*=\s*", body)
    if rm:
        semi = body.index(";", rm.end())
        prev = body[rm.end():semi].strip()
        line_start = body.rfind("\n", 0, rm.start()) + 1
        ret_indent = re.match(r"[ \t]*", body[line_start:]).group(0)
        new_body = (body[:line_start] +
                    (f"{ret_indent}// was: {prev}\n" if prev else "") +
                    body[line_start:rm.end()] + rendered + ";" +
                    body[semi + 1:])
        return text[:m.end() - 1] + new_body + text[end:]
    close_line = text.rfind("\n", 0, end - 1) + 1
    return text[:close_line] + \
        f"{bind_indent}return {out_param} = {rendered};\n" + \
        text[close_line:]


def _brace_end(text, open_idx):
    depth, i = 0, open_idx
    while True:
        ch = text[i]
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1


def _insert_binding(text, name, out_param, rendered):
    """Locate the scenario by name in the CURRENT text, brace-match to
    its closing brace, insert the return binding just before it. The
    binding indent is measured from the usage declaration's own line
    (+4) -- depth-agnostic."""
    m = re.search(r"calc\s+(?:def\s+)?" + name + r"\s*(?::[^{]*)?\{",
                  text)
    if not m:
        raise RuntimeError(f"scenario '{name}' not found")
    decl_line = text.rfind("\n", 0, m.start()) + 1
    decl_indent = re.match(r"[ \t]*", text[decl_line:m.start()]).group(0)
    bind_indent = decl_indent + "    "
    end = _brace_end(text, m.end() - 1)
    close_line = text.rfind("\n", 0, end - 1) + 1
    return text[:close_line] + \
        f"{bind_indent}return {out_param} = {rendered};\n" + \
        text[close_line:]


def main():
    paths = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not paths:
        raise SystemExit("usage: python m2m.py <model.sysml> [...] [--apply]")
    apply = "--apply" in sys.argv

    r, values, states, named_E, named_bases = load(paths)

    print("-- correspondence (bindings) --")
    for sysml_name, fn in BINDINGS.items():
        print(f"bind     : {sysml_name} -> kernel.{fn.__name__}")

    run_failed = False

    print("-- values (get) --")
    for name, v in values.items():
        print(f"value    : {name} [{type(v).__name__}]")

    # ---- verify: every asserted constraint against every value -------
    print("-- constraints (verify) --")
    n_checked = n_failed = 0
    failed_checks = []
    for name, v in values.items():
        short = r.defs[name][0]
        for cname, check in CONSTRAINTS.get(short, []):
            try:
                passed = bool(check(v))
            except Exception:
                passed = False
            n_checked += 1
            if passed:
                print(f"PASS  {short}.{cname} : {name}")
            else:
                n_failed += 1
                failed_checks.append(f"{short}.{cname} ({name})")
                print(f"FAIL  {short}.{cname} : {name}")
    print(f"-- constraints: {n_checked} checked, {n_failed} failed --")
    if failed_checks:
        print("-- constraint failures: " + ", ".join(failed_checks))
        run_failed = True

    twins = _twins(values)
    changed = False
    for scen in r.scenarios:
        label = scen["name"]
        family = scen["family"]
        if family == "flow":
            print(f"-- flow {label} --")
            if scen["completed"]:
                print("flow     : already complete (UPDATE-not-append: no-op)")
                continue
            if scen.get("out") is None:
                print("REFUSED : flow has no return binding target -- "
                      "nothing to write")
                run_failed = True
                continue
            out_param, frame, phi, gates = realize_flow(scen, r, values)
            gate = True
            for cname, ok in gates:
                print(f"{'PASS  ' if ok else 'FAIL  '}{cname} : {label}")
                gate = gate and ok
            if not gate or phi is None:
                print(f"REFUSED : scenario '{label}' failed its contract "
                      f"-- nothing written")
                run_failed = True
                continue
            scen_pkg = scen["pkg"]
            phi_E = kernel.frame_to_E(phi, frame.elements)
            nm = kernel.name_of(phi_E, named_E)
            if nm is not None:
                rendered = _qual(r, nm, scen_pkg) + nm
                print(f"naming    : ray match -> {rendered}")
            else:
                rendered, note = _render_state(r, scen_pkg, frame, phi,
                                               named_bases, twins)
                if rendered is None:
                    print(f"REFUSED : {note}")
                    run_failed = True
                    continue
                print(f"naming    : {note}")
            print(f"render   : return {out_param} = {rendered}")
            if apply:
                target = Path(scen["file"])
                target.write_text(_write_return(
                    target.read_text(), label, out_param, rendered))
                print(f"written  : {target} ({label})")
                changed = True
            else:
                print("(report only; pass --apply to write back)")
            continue
        spec = SCENARIOS[family]
        print(f"-- {family} {label} --")
        if apply:
            # fresh load per write: a file may have shifted underneath
            r2, values2, states2, named_E2, named_bases2 = load(paths)
            scen = next(s for s in r2.scenarios if s["name"] == label)
            values, named_E, named_bases = values2, named_E2, named_bases2
            twins = _twins(values)
        if scen["completed"]:
            print("flow     : already complete (UPDATE-not-append: no-op)")
            continue
        missing = [k for k in spec["ins"] if k not in scen["bindings"]]
        if missing:
            raise SystemExit(
                f"scenario '{label}' ({Path(scen['file']).name}): missing "
                f"in-bindings -- expected {spec['ins']}; missing {missing}")
        ins = {k: _resolve(r, scen["bindings"][k], values)
               for k in spec["ins"]}

        kind = spec["kind"]
        frame = None
        if kind == "state":
            opv = ins["operation"]
            matrix = (opv.matrix.columns if hasattr(opv, "matrix")
                      else opv.columns)
            psi = ins["InitialQuantumState"]
            phi = kernel.apply_operator(matrix, psi)
            frame = psi.basis
            gates = [
                ("domainCoherent",
                 len(matrix) == psi.basis.dimension),
                ("normPreserved" if spec.get("unitary")
                 else "resultNormalised", kernel.is_normalised(phi)),
            ]
        elif kind == "combine":
            sts = list(ins["subsystemStates"])
            frame, phi = kernel.tensor_states(sts)
            gates = [
                ("inputsNormalised",
                 all(kernel.is_normalised(s.coefficients) for s in sts)),
                ("dimensionProduct",
                 kernel.product([x.basis.dimension for x in sts])
                 == len(phi)),
            ]
        elif kind == "subsystems":
            opv = ins["operation"]
            matrix = (opv.matrix.columns if hasattr(opv, "matrix")
                      else opv.columns)
            sts = list(ins["subsystemStates"])
            frame, phi = kernel.apply_on_subsystems(matrix, sts)
            gates = [
                ("domainCoherent",
                 kernel.product([x.basis.dimension for x in sts])
                 == len(matrix)),
                ("subsystemCoherent",
                 opv.factors is None or len(sts) == len(opv.factors)),
                ("normPreserved",
                 abs(kernel.norm_squared(phi) - 1.0) <= 1e-12),
            ]
        elif kind == "real":
            Ps = list(ins["projectors"])
            o = int(ins["outcome"])
            psi = ins["InitialQuantumState"]
            ok_range = 1 <= o <= len(Ps)
            ok_dom = all(len(P.columns) == psi.basis.dimension for P in Ps)
            ok_complete = kernel.completes_identity(
                [P.columns for P in Ps])
            gates = [("outcomeInRange", ok_range),
                     ("domainCoherent", ok_dom),
                     ("complete", ok_complete)]
            phi = kernel.born_probability(
                Ps[o - 1].columns,
                kernel.frame_to_E(psi.coefficients, psi.basis.elements)) \
                if (ok_range and ok_dom) else None
        else:  # selective
            Ps = list(ins["projectors"])
            o = int(ins["outcome"])
            psi = ins["InitialQuantumState"]
            ok_range = 1 <= o <= len(Ps)
            ok_dom = all(len(P.columns) == psi.basis.dimension for P in Ps)
            ok_complete = kernel.completes_identity(
                [P.columns for P in Ps])
            gates = [("outcomeInRange", ok_range),
                     ("domainCoherent", ok_dom),
                     ("complete", ok_complete)]
            frame = psi.basis
            if ok_range and ok_dom:
                p = kernel.born_probability(
                    Ps[o - 1].columns,
                    kernel.frame_to_E(psi.coefficients, psi.basis.elements))
                phi = kernel.select(
                    Ps[o - 1].columns,
                    kernel.frame_to_E(psi.coefficients, psi.basis.elements),
                    p) if p > 1e-12 else None
                if phi is None:
                    gates.append(("outcomePossible", False))
            else:
                phi = None

        gate = True
        for cname, ok in gates:
            print(f"{'PASS  ' if ok else 'FAIL  '}{cname} : {label}")
            gate = gate and ok
        if not gate:
            print(f"REFUSED : scenario '{label}' failed its contract -- "
                  f"nothing written")
            run_failed = True
            continue

        scen_pkg = scen["pkg"]
        if kind == "real":
            rendered = _render_probability(float(phi), twins)
            print(f"render   : return {spec['out']} = {rendered}")
        else:
            # the selective result arrives ALREADY in E-frame; the other
            # families arrive in the result frame (psi's own, or the
            # composite) -- match rays in E, render in the result frame
            if kind == "select":
                frame_phi = kernel.reexpress(phi, frame.elements)
                phi_E = phi
            else:
                frame_phi = phi
                phi_E = kernel.frame_to_E(phi, frame.elements)
            nm = kernel.name_of(phi_E, named_E)
            if nm is not None:
                rendered = _qual(r, nm, scen_pkg) + nm
                print(f"naming    : ray match -> {rendered}")
            else:
                rendered, note = _render_state(r, scen_pkg, frame,
                                               frame_phi, named_bases, twins)
                if rendered is None:
                    print(f"REFUSED : {note}")
                    run_failed = True
                    continue
                print(f"naming    : {note}")
            print(f"render   : return {spec['out']} = {rendered}")

        if apply:
            target = Path(scen["file"])
            target.write_text(_insert_binding(
                target.read_text(), label, spec["out"], rendered))
            print(f"written  : {target} ({label})")
            changed = True
        else:
            print("(report only; pass --apply to write back)")

    if not apply:
        print("-- check pass complete (no writes) --")
    elif not changed:
        print("-- nothing to write: all scenarios complete (idempotent) --")
    if run_failed:
        sys.exit(1)


if __name__ == "__main__":
    main()
