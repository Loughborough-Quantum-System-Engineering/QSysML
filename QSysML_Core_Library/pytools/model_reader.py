"""model_reader: the minimal front-end of the HCI_QSysML M2M.

Reads ONLY what the M2M needs from the library packages:
  - value usages with bodies:  attribute N : T { :>> feature = expr; ...
                               attribute sub : T2 { ... } }   (nested ok)
  - scenario usages:           calc N : <scenario type> { in k = v; ... }
Everything else (constraint bodies, calc DEF signatures, docs) is NOT
read: the kernel owns the algebra, and the binding tables in m2m.py own
the correspondence.

The expression sublanguage evaluated here is exactly what the library
uses: numbers, names, attribute chains (h.columns), :: qualification
(flattened -- the namespace merges across files), rect/polar/sqrt/calls,
+ - * /, unary minus, parenthesized sequences (a, b), named-argument
constructor invocations, and the `as` narrowing suffix (parsed, then
ignored -- the value is already evaluated).
"""
import math
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kernel import Matrix, Basis, State, Operator, rect, polar, \
    formulate_tensor_basis, matrix_from_rows


def _matrix(**kw):
    """Matrix values: the model stores entries ROW-MAJOR in `elements`
    with `dimension` (square kinds) or `rowCount`/`columnCount`; the
    kernel works in columns. A legacy `columns` binding is still read."""
    if "columns" in kw:
        return Matrix(tuple(kw["columns"]))
    elements = tuple(kw["elements"])
    if "dimension" in kw:
        rows = cols = int(kw["dimension"])
    else:
        rows, cols = int(kw["rowCount"]), int(kw["columnCount"])
    return Matrix(matrix_from_rows(rows, cols, elements))


def _tensor_basis(**kw):
    """TensorBasis values: factors + members (+ dimension). The members
    are read as written; Kronecker order is CHECKED by m2m, not assumed."""
    factors = kw["factors"]
    factors = tuple(factors) if not isinstance(factors, Basis) else (factors,)
    return Basis(int(kw["dimension"]), tuple(kw["members"]), factors)

# value constructors (by SHORT type name; named-argument form)
_CTORS = {
    "Vector": lambda **kw: tuple(kw["c"]),
    "Matrix": _matrix,
    "SquareMatrix": _matrix,
    "UnitaryMatrix": _matrix,
    "HermitianMatrix": _matrix,
    "ProjectorMatrix": _matrix,
    "Basis": lambda **kw: Basis(int(kw["dimension"]), tuple(kw["members"] if "members" in kw else kw["elements"])),
    "TensorBasis": _tensor_basis,
    "QuantumState": lambda **kw: State(kw["basis"], tuple(kw["coefficients"])),
    "JointQuantumState": lambda **kw: State(kw["basis"], tuple(kw["coefficients"])),
    "QuantumOperator": lambda **kw: Operator(kw["operatorMatrix"]),
    "UnitaryOperator": lambda **kw: Operator(
        kw["operatorMatrix"],
        _as_factors(kw.get("subsystemDimensions"))),
}
# positional functions used by the model
_FUNCS = {"rect": rect, "polar": polar, "sqrt": math.sqrt,
          "cos": math.cos, "sin": math.sin,
          "formulateTensorBasis": formulate_tensor_basis, "size": len,
          "product": lambda xs: math.prod(xs)}

# `(2)` parses as the scalar 2.0 (a single-element paren sequence has
# no trailing comma in the model), so a factors binding may arrive as
# a scalar -- normalize to a 1-tuple.
def _as_factors(value):
    if value is None:
        return None
    return tuple(value) if isinstance(value, tuple) else (value,)
_CONSTS = {"pi": math.pi}

_VALHEAD_RE = re.compile(r"\battribute\s+('(?:[^']|'')*'|\w+)\s*:\s*([\w:]+)\s*")
_BLOCK_RE = re.compile(r"(?:\battribute\s+|:>>\s*)('(?:[^']|'')*'|\w+)\s*:\s*"
                       r"([\w:]+)\s*\{")
_BIND_RE = re.compile(r":>>\s*(\w+)(?:\s*:\s*[\w:]+)?\s*=")
_SCEN_RE = re.compile(r"calc\s+(\w+)\s*:\s*([\w:]+)\s*\{")
_CALCDEF_RE = re.compile(r"calc\s+def\s+(\w+)([^{]*)\{")
# any definition body (attribute def, calc def, constraint def, ...):
# attribute usages INSIDE one are features of the definition, not values
_DEF_RE = re.compile(r"\bdef\s+('(?:[^']|'')*'|\w+)[^{;]*\{")


def _def_spans(text):
    spans = []
    for m in _DEF_RE.finditer(text):
        spans.append((m.end() - 1, _brace_match(text, m.end() - 1)))
    return spans

# scenario kinds the M2M realizes (short names of the specializing
# calc defs); extend here when the library grows a new action family
SCENARIO_KINDS = {"ApplyQuantumOperator", "ApplyUnitary",
                  "TensorStates", "Measurement",
                  "SelectiveMeasurement"}


def _strip_comments(text):
    """Remove /* */ block comments and // line comments -- comment text
    must never reach the tokenizer or the def scanner."""
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.DOTALL)
    return re.sub(r"//[^\n]*", "", text)


def _brace_match(text, open_idx):
    """Index just past the '}' matching the '{' at open_idx."""
    depth, i, n = 0, open_idx, len(text)
    while i < n:
        if text[i] == "{":
            depth += 1
        elif text[i] == "}":
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    raise ValueError("unterminated body")


def _body_of(text, pos):
    """(inner_text, index_after_closing_brace) for the first balanced
    { ... } starting at/after pos."""
    brace = text.index("{", pos)
    end = _brace_match(text, brace)
    return text[brace + 1:end - 1], end


def _pkg_spans(text):
    """[(name, decl_start, close_end)] for every package declaration."""
    spans = []
    for m in re.finditer(r"\bpackage\s+(\w+)", text):
        try:
            brace = text.index("{", m.end())
        except ValueError:
            continue
        end = _brace_match(text, brace)
        spans.append((m.group(1), m.start(), end))
    return spans


def _pkg_chain(spans, text, pos):
    """The chain of packages containing pos, outermost first."""
    return tuple(name for name, start, end in spans
                 if start <= pos <= end)


def _capture_expr(text, pos):
    """The expression after '=': balanced-paren scan, stopping at ';'
    or a body-opening '{' at depth 0."""
    depth, i, n = 0, pos, len(text)
    while i < n:
        ch = text[i]
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        elif depth == 0 and ch in ";{":
            return text[pos:i].strip(), i
        i += 1
    return text[pos:n].strip(), n


def _members_of(body):
    """The ordered members of a usage body: typed child blocks first
    (constructed before use), then plain ':>> name = expr;' bindings.
    Children are top-level only; nested children belong to the child's
    own recursive parse. Returns [(name, kind, payload)]:
      ('name', 'child', (short_type, sub_members))
      ('name', 'binding', expr_source)
    """
    out, spans, pos = [], [], 0
    while True:
        m = _BLOCK_RE.search(body, pos)
        if not m:
            break
        end = _brace_match(body, m.end() - 1)
        spans.append((m.start(), end, m.group(1), m.group(2),
                      body[m.end():end - 1]))
        pos = end
    blank = body
    for start, end, _, _, _ in spans:
        blank = blank[:start] + " " * (end - start) + blank[end:]
    for start, end, name, typ, inner in spans:
        sub = _strip_comments(inner)
        out.append((name, "child", (typ.split("::")[-1],
                                    _members_of(sub))))
    for bm in _BIND_RE.finditer(blank):
        expr, _ = _capture_expr(blank, bm.end())
        out.append((bm.group(1), "binding", expr))
    return out


def _tokenize(src):
    # a quoted (special-character) name, e.g. '|0>', is one token
    return re.findall(r"'[^']*'|\d+\.\d+|\d+|\w+|[(),+\-*/.=:]", src)


class Reader:
    """Parsed model: value usages (evaluated on demand, memoized) and
    scenario usages. The namespace merges across files: value
    definitions resolve by name wherever they live."""

    def __init__(self, paths):
        if isinstance(paths, (str, Path)):
            paths = [paths]
        self.paths = [Path(p) for p in paths]
        self.def_pkg = {}       # value def -> declaring package chain
        self.defs = {}          # name -> (short_type, members list)
        self.env = {}           # name -> kernel value
        self._stack = set()
        self._toks = []         # parser state (re-entrant: saved/restored)
        self._i = 0
        self._locals = {}       # sequential binding scope (re-entrant too)
        self.value_names = {}   # id(value) -> model name
        self.calc_defs = {}     # calc def name -> {parent, bindings}
        self.scenarios = []     # [{'name', 'file', 'pkg', 'family',
        #                          'bindings', 'completed'}]
        self._scan()

    def _scan(self):
        for p in self.paths:
            text = _strip_comments(p.read_text())
            spans = _pkg_spans(text)
            def_spans = _def_spans(text)
            for m2 in _VALHEAD_RE.finditer(text):
                name, typ = m2.group(1), m2.group(2)
                if any(a < m2.start() < b for a, b in def_spans):
                    continue                     # a feature of a def
                rest = text[m2.end():].lstrip()
                if not rest.startswith("{"):
                    continue                     # declarations w/o bodies
                body, _ = _body_of(text, m2.end())
                members = _members_of(_strip_comments(body))
                if members:
                    self.defs[name] = (typ.split("::")[-1], members)
                    self.def_pkg[name] = _pkg_chain(spans, text, m2.start())
            text = _strip_comments(p.read_text())
            spans = _pkg_spans(text)
            # calc DEF declarations: name, specialization parent, and
            # the ':>>' bindings a wrapper carries (e.g. an operator
            # pre-bound into a gate-specific calc def)
            for m in _CALCDEF_RE.finditer(text):
                name, tail = m.group(1), m.group(2)
                body, _ = _body_of(text, m.end() - 1)
                body = _strip_comments(body)
                parent = None
                if ":>" in tail:
                    parent = tail.split(":>")[-1].strip().split("::")[-1]
                binds = {}
                for bm in _BIND_RE.finditer(body):
                    expr, _ = _capture_expr(body, bm.end())
                    binds[bm.group(1)] = expr
                self.calc_defs[name] = {"parent": parent, "bindings": binds}
            for m in _SCEN_RE.finditer(text):
                name = m.group(1)
                typ = m.group(2).split("::")[-1]
                body, _ = _body_of(text, m.end() - 1)
                body = _strip_comments(body)
                # a usage binds with `in k = v;` and/or `attribute :>>
                # k = v;` (the redefinition form); a wrapper-typed usage
                # inherits the wrapper def's own ':>>' bindings -- walk
                # the specialization chain up to a known action family
                binds = {}
                for im in re.finditer(
                        r"(?:\bin\s+|:>>\s*)(\w+)(?:\s*:\s*[\w:]+)?\s*=\s*", body):
                    expr, _ = _capture_expr(body, im.end())
                    binds[im.group(1)] = expr
                family = typ
                chain, seen = [], set()
                while family not in SCENARIO_KINDS:
                    if family in seen or family not in self.calc_defs:
                        break
                    seen.add(family)
                    d = self.calc_defs[family]
                    chain.append(d["bindings"])
                    family = d["parent"] or ""
                if family not in SCENARIO_KINDS:
                    continue                     # not an action we realize
                merged = {}
                for f in reversed(chain):        # deepest binding wins
                    merged.update(f)
                merged.update(binds)
                self.scenarios.append({
                    "name": name,
                    "file": str(p),
                    "pkg": _pkg_chain(spans, text, m.start()),
                    "family": family,
                    "bindings": merged,
                    "completed": ("return" in body
                                  or "pytoolsResult" in body),
                })
            # invocation-chain scenarios (HQS-038): plain calc
            # usages/defs whose members bind names to
            # Library::Def(args) calls over known action families --
            # sequential steps, the demo style (Kyon: "this is how i
            # intend to use this library"). The body's member order is
            # the execution order; a `return` member binds the flow's
            # output and its presence marks the flow complete (the
            # engine writes it, UPDATE-not-append).
            for fm in re.finditer(
                    r"\bcalc\s+(?:def\s+)?(\w+)\s*(?::[^{]*)?\{", text):
                fname = fm.group(1)
                fbody, _ = _body_of(text, fm.end() - 1)
                fbody_s = _strip_comments(fbody)
                steps, plain = [], {}
                for bm in re.finditer(
                        r"(?:\bin\s+|\battribute\s+|\breturn\s+|:>>\s*)"
                        r"(\w+)(?:\s*:\s*[\w:]+)?\s*=\s*", fbody_s):
                    nm = bm.group(1)
                    expr, _ = _capture_expr(fbody_s, bm.end())
                    cm = re.fullmatch(r"([\w:]+)\((.*)\)", expr, re.DOTALL)
                    if cm is None:
                        plain[nm] = expr
                        continue
                    callee = cm.group(1).split("::")[-1]
                    fam = callee
                    while fam not in SCENARIO_KINDS:
                        d = self.calc_defs.get(fam)
                        if d is None or not d["parent"]:
                            fam = None
                            break
                        fam = d["parent"]
                    if fam is None:
                        plain[nm] = expr         # a constructor or the like
                        continue
                    steps.append((nm, callee, fam, cm.group(2).strip()))
                if not steps or fname in {s["name"] for s in self.scenarios}:
                    continue
                ret = re.search(r"\breturn\s+(\w+)\s*=\s*", fbody_s)
                # complete = a return member exists whose value is NOT
                # itself an invocation (a `return x = Lib::Def(y);`
                # member is a step the engine must realize and rewrite)
                ret_is_step = ret is not None and any(
                    s[0] == ret.group(1) for s in steps)
                self.scenarios.append({
                    "name": fname,
                    "file": str(p),
                    "pkg": _pkg_chain(spans, text, fm.start()),
                    "family": "flow",
                    "bindings": {},
                    "completed": ret is not None and not ret_is_step,
                    "steps": steps,
                    "plain": plain,
                    "out": ret.group(1) if ret else None,
                })

    def _construct(self, short, members):
        """Build a kernel value from a parsed usage body: children are
        constructed first (and scoped for the binding expressions),
        then the ':>>' bindings are evaluated in order."""
        kwargs = {}
        saved = self._locals
        self._locals = dict(saved)               # inherit + isolate
        try:
            for nm, kind, payload in members:
                if kind == "child":
                    sub_short, sub_members = payload
                    v = self._construct(sub_short, sub_members)
                else:
                    v = self._eval(payload)
                self._locals[nm] = v
                kwargs[nm] = v
        finally:
            self._locals = saved
        return _CTORS[short](**kwargs)

    def value(self, name):
        if name in self.env:
            return self.env[name]
        if name not in self.defs:
            raise KeyError(f"no value definition for '{name}'")
        if name in self._stack:
            raise ValueError(f"cyclic definition: {name}")
        self._stack.add(name)
        short, members = self.defs[name]
        try:
            v = self._construct(short, members)
        finally:
            self._stack.discard(name)
        self.env[name] = v
        self.value_names[id(v)] = name
        return v

    # ---- the expression evaluator ----

    def _eval(self, src):
        src = re.sub(r"/\*.*?\*/", "", src, flags=re.DOTALL)
        src = re.sub(r"//[^\n]*", "", src)
        toks = _tokenize(src)
        # RE-ENTRANCY + SCOPE: a nested self.value(...) call (a feature
        # chain like h.columns evaluating another definition) must not
        # clobber this parse's token stream -- save and restore. The
        # sequential binding scope is INHERITED (copied, not wiped): a
        # binding may reference earlier members of the same usage
        # (columns = (column1, column2)), and the copy keeps expression-
        # internal state from leaking back.
        saved = (self._toks, self._i, self._locals)
        self._toks, self._i = toks, 0
        self._locals = dict(self._locals)
        try:
            return self._expr()
        finally:
            self._toks, self._i, self._locals = saved

    def _peek(self):
        return self._toks[self._i] if self._i < len(self._toks) else None

    def _next(self):
        tok = self._peek()
        self._i += 1
        return tok

    def _expr(self):
        v = self._term()
        while self._peek() in ("+", "-"):
            op = self._next()
            rhs = self._term()
            v = v + rhs if op == "+" else v - rhs
        return v

    def _term(self):
        v = self._unary()
        while self._peek() in ("*", "/"):
            op = self._next()
            rhs = self._unary()
            v = v * rhs if op == "*" else v / rhs
        return v

    def _unary(self):
        if self._peek() == "-":
            self._next()
            return -self._unary()
        return self._atom()

    def _atom(self):
        tok = self._next()
        if tok is None:
            raise SyntaxError("unexpected end of expression")
        # quoted (special-character) name, e.g. '|0>': resolves like any
        # other value-usage name
        if tok.startswith("'"):
            if tok in self._locals:
                return self._locals[tok]
            if tok in self.defs:
                return self.value(tok)
            raise KeyError(f"no value definition for {tok}")
        # inline namespace qualification (A::B): packages are flattened
        # in the reader, so resolve to the member name
        while (self._peek() == ":"
               and self._i + 1 < len(self._toks)
               and self._toks[self._i + 1] == ":"):
            self._next()
            self._next()
            tok = self._next()
        if re.match(r"^[\d.]", tok):
            return float(tok)
        if tok == "(":
            items = [self._expr()]
            while self._peek() == ",":
                self._next()
                items.append(self._expr())
            assert self._next() == ")", "missing ')'"
            return tuple(items) if len(items) > 1 else items[0]
        if re.match(r"^\w+$", tok):
            if tok in self._locals:
                return self._locals[tok]                # sequential binding
            if self._peek() == "(":                     # invocation
                self._next()
                args = []
                if self._peek() != ")":
                    while True:
                        key = None
                        if (re.match(r"^\w+$", self._peek() or "")
                                and self._toks[self._i + 1] == "="):
                            key = self._next()
                            self._next()
                        args.append((key, self._expr()))
                        if self._peek() == ",":
                            self._next()
                            continue
                        break
                assert self._next() == ")", "missing ')'"
                return self._call(tok, args)
            chain = [tok]
            while self._peek() == ".":                  # h.columns
                self._next()
                chain.append(self._next())
            base = self.value(chain[0]) if chain[0] in self.defs \
                else _CONSTS[chain[0]]
            for attr in chain[1:]:
                base = getattr(base, attr)
            return base
        # NOTE: a trailing `as ScalarValues::Positive` narrowing suffix
        # never reaches here -- _expr returns before it, and leftover
        # tokens are discarded on scope restore.
        raise SyntaxError(f"unexpected token {tok!r}")

    def _call(self, name, args):
        if name in _CTORS:                              # named-argument form
            kwargs = {k: v for k, v in args if k is not None}
            return _CTORS[name](**kwargs)
        if name in _FUNCS:                              # positional form
            assert all(k is None for k, _ in args), \
                f"{name} takes positional arguments"
            return _FUNCS[name](*[v for _, v in args])
        raise KeyError(f"unknown function or type '{name}'")


def load(paths):
    """Reader + the standard derived views the M2M works with.
    paths: a single .sysml path or a list (the namespace merges)."""
    import kernel as _k
    r = Reader(paths)
    values = {name: r.value(name) for name in r.defs}
    states = {n: v for n, v in values.items() if isinstance(v, State)}
    named_E = {n: _k.frame_to_E(v.coefficients, v.basis.elements)
               for n, v in states.items()}
    named_bases = {n: v for n, v in values.items()
                   if isinstance(v, Basis)}
    return r, values, states, named_E, named_bases
