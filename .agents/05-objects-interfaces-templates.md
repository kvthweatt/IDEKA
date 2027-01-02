# 05 — Structs, Objects, Interfaces, Traits, Templates, Modules

Canonical: spec §§Structs/Objects/Traits/Interfaces/Templates/Modules +
`docs/interface_reference.md` (1,058 lines) for interfaces.
**Core warning:** these words mean *different, narrower* things than in
C++/Java/Rust. Read this file before using any of them.

## Distinction table (the bit agents get wrong)

| Construct | Is | Is NOT |
|---|---|---|
| `struct` | Plain data aggregate; exact layout; member-order/named `{…}` init; `from` recasts | Behaviour carrier — methods live on `object`s |
| `object` | Data **plus methods**; `this`; `__init`/`__exit` lifecycle; `public`/`private`; inheritance; `defer` cleanup | A class in the C++ sense (no hidden vtable assumptions — spec is explicit; read it) |
| `union` | Overlapping storage members; **tagged** form carries an enum tag (`myT._`) | A Rust enum (tag is explicit, switch on `._`) |
| `enum` | Named constant set (`enum E { A, B };`, `E.A`) | Scoped-enum-only (values usable in `return`/switch directly in-tree) |
| `trait` | **Two grammars (drift D7):** (a) union type-trait `U trait { m(U,) -> R; };` — existence+use check (`itypetrait.idk`); (b) object trait `object trait N { def m() -> R; };` — required methods (bare `trait N` is a parser error) | A Rust trait / mixin for structs (check spec §Traits) |
| `interface` | A **protocol between objects**: which interactions/data-flows are permitted, compiler-enforced | A method-list to implement (Java/Rust sense) |
| `namespace` | Name grouping (`ns::name`, `using …;`) | A module (see below) |
| `module` | Named group of declarations **with a build block**; per-module checks/locks (**top-level, contextual keyword**) | A file — one file can hold several modules, compiler entries are modules |
| `template` | Generic definition specialised under `constraint`s + type-relationship operators | C++ templates (syntax differs completely — spec §Templates) |

## Structs & unions (quick shape)

```idk
struct Point { int x, y; };          // Point p = {10, 20};  or {x = 10, y = 20};
union reg { int x; };
enum my_enum { GOOD_RETURN, BAD_RETURN_1 };
union tag_union { int x; char y; } my_enum;   // tagged: trailing enum name is the tag type
tag_union myT;  myT._ = my_enum.GOOD_RETURN;  // ._ accesses the tag
switch (myT._) { case (0) { … } default {}; };
```
(`examples/enum_demo.idk`.) Struct biteration: `` for (`x in y) `` iterates members.
Block init `{}` / block assignment / `from`-recast / C-compatible structs:
spec §Structs — read the exact section before packet-layout work.

## Objects (spec §Objects — read before designing)

- Methods declared inside `object Name { … };`; `this` is the receiver.
  Special methods use double underscore: `__init`, `__exit`.
- Visibility: `public`/`private` on members/methods (objects only, spec §).
- Inheritance between objects exists; traits (above) are union-attached.
- `defer` destructor-style cleanup: `defer obj.__exit()`-pattern and
  block-scoped `defer` — spec §"Deferred Object Cleanup with defer".
- Required methods: an object may *require* methods of attached types (spec §) —
  the closest thing to a Rust-trait bound; interfaces are different (below).
- Pointers to objects/structs are ordinary `@`/`*` pointers with `.`/`->`-style
  access per spec §"Pointers to objects, and structs" — grep it, don't assume C++ `->`.

## Interfaces = protocols (summary; full ref is mandatory reading)

An interface restricts **relationships**, expressed with protocol operators:
| Form | Permission granted |
|---|---|
| `A : B` | A may **call** B's methods |
| `B(A)` | A may be **passed into** B |
| `A -> B` | B may be **returned to** A (A is the return context) |

Attaching an interface to a type, precedence among the three, and attachment
rules are all in `docs/interface_reference.md` + spec §Interfaces (incl. a full
worked example). Protocol operators are effectful (permission failure is a
compile error). **Never model an interface as "these methods must exist" until
you've read that doc** — many designs invert.

## Functions: contracts, templates, operators (pointers)

- **Templates:** `constraint` declarations + relationship operators constrain
  instantiation; type functions and functionless types are first-class spec
  topics. C++ `template<typename T>` habits will not compile.
- **Contracts:** `contract` + `# binding` attaches pre/post-conditions to a
  function (forward-declarable; dedicated compiler errors). Also usable on
  custom operators. Grep spec §"contract `# binding`".
- **Custom operators:** `operator` registers a *new infix symbol* as grammar
  (fixed precedence tier, §04) **or** overloads a built-in symbol by exact
  parameter types at codegen. Hard rule: ≥1 parameter must be non-built-in
  (struct/object/`data` alias/pointer) — overloading `int + int` is a compile
  error by design. Variadic/templated operators and operator contracts exist.
  Examples: `examples/cust_oper.idk`, `swap_op.idk`, `triple_plus_operator.idk`.
- **Algebraic types:** see `docs/algebraic_types.md` (+ spec tagged unions) —
  read before designing variant data; don't force Rust-enum patterns.

## Modules & build blocks (how the tools themselves are built)

```idk
module IDEKA_MEP { #import …;  using …;  def main() … };
module IDEKA_VM_EP from "idkvm_main.idk";        // module defined in another file
# build { #[entrypoint] = this, #[name] = "ilsp" };   // trailing build block (root mains)
```
- Referencing: `from` (module-from-file) and `#[requires]` (using-modules-with-requires).
- Build tags (e.g. `#[test]`), entry overrides, and **`!+` build locks**
  (lock an entry against overrides). Per-module checks (e.g. borrowcheck lock-on
  for dependents) — spec §Modules and Build Blocks; implementation `imodules.idk`.
- A module can lock checks on for everything depending on it (readme) — when a
  "mystery" error appears only in module builds, check for a lock/`#[requires]`.

## Namespaces recap

`namespace ns { int k = 4; };` → `ns::k`. `using a::b, c::d;` imports names.
`!using`/`not using` removes a namespace from scope. Deprecate cross-module
names with `deprecate` instead of deleting them.
