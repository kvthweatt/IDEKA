# Type System, Memory, Ownership & Effects

Truth: `src/compiler/itypesys.idk` (DataType text/widths), `iast.idk`
(DataType/StorageClass/SymbolKind enums ~L244), `iparser.idk` (literal &
expression typing ~L13778+), `icodegen.idk` (layout), `ieffects_table.idk`
(registered effects — quoted below), `iborrow.idk` (12,821 lines), spec §§.
Status tags per [`README.md`](README.md).

## Primitive types (exact: `itypesys.idk` `datatype_text`/`builtin_bit_width`)

| Type | Bits | Signed | Notes (verified) |
|---|---|---|---|
| `bool` | **1** | — | `true/false`; comparison results |
| `byte`, `char` | 8 | unsigned range 0–255 | `'x'` char literal; numeric-char `97c` grammar file |
| `int` (`SINT`) | 32 | ✓ | |
| `uint` | 32 | unsigned | |
| `long` (`SLONG`) | 64 | ✓ | |
| `ulong` | 64 | unsigned | |
| `float` | 32 | ✓ | |
| `double` | 64 | ✓ | |
| `f80` | 80 | ✓ | x87 extended: parser/codegen hold it as **16-byte memory value** (`t_f80` = two i64s, `icodegen.idk` L647); literal inference: >17 decimal places ⇒ f80. **Missing from spec primitive table (D2)** `[EVOLVING]` — no dedicated test/example found |
| `void` | 0 | — | `(void)expr;` discards/releases |
| `data{N[:A]}` | N (any width) | via `signed/unsigned` prefix forms | exact-width custom primitive (below) |
| `dict` | — | — | dictionary type (`DataType.DICT`, `d{}` literals) |
| `def{}*` | ptr | — | function-pointer type (`DataType.FUNC_PTR`) |
| `struct/enum/union/object/this` | — | — | aggregate kinds; `this` parameter type |

Zero/default: stack slots are *uninitialized* unless initialized — the borrow
checker has a `use_uninitialized` violation kind, and `noinit` declares
without init. Array bounds/lengths are compile-time where `byte[NAME_MAX]`
style `#def` sizes are used (stdlib idiom).

## Endianness, alignment, exact layout `[STABLE]` (`cstruct` `[EVOLVING]`, D3)

- `data{32:64} as u32_a64;` = 32-bit width, 64-bit alignment (parser fields
  `bit_width/alignment/endianness`, `iparser.idk` ~L9615). Endianness is a
  *type* property: `u64`/`le64` low-byte-first, `be64` high-byte-first,
  explicit `be32`/`le16` spellings in spec/readme idioms; byte conversion only
  swaps on assignment **across** an endianness boundary.
- Int→bytes is a cast chain, right-to-left: `(byte[8])(u64)x`,
  `hash[0..31] = (byte[32])(be32)ctx.state[0..7];` — no shift/mask loops
  (readme AEAD example; `examples/endian.idk`, `endi_test.idk`, `endcast.idk`).
- Verify layout, don't assume: `sizeof(T)`, `alignof(T)` (**bits**, per
  keyword reference), `endianof(T)`, `typeof(x)`.
- `struct` layout is exactly-as-written (no hidden padding inserted —
  readme); `cstruct` opts into C padding/alignment (spec L1384; codegen
  alignment rule `icodegen.idk` L1967). Bit access in place: `[a``b]` bit
  slices (bit 0 = MSB), bit indexing/iteration/pointers, struct recast `from`
  — spec §§Bit Slices etc.; `examples/packing.idk`, `packet.idk`.
- ABI guarantee surface is the backend/assembler/linker matrix in
  [`compiler-and-vm-internals.md`](compiler-and-vm-internals.md) +
  [`toolchain-cli-and-interop.md`](toolchain-cli-and-interop.md) (calling
  conventions `cdecl/stdcall/fastcall/thiscall/vectorcall`, parser L993).

## Composite & algebraic types `[STABLE]`

- **Arrays** `T[N]`; slices `a[lo..hi]` (inclusive); comprehension
  `[f(x) for (T x in lo..hi)]`; membership `x in arr`; pointers to arrays.
  Dynamic-length idiom is pointer+length / stdlib containers (`collections`,
  `containers` — stdlib reference) — there is no separate slice *type* in
  DataType enum `[UNVERIFIED]` beyond spec slice expressions.
- **Structs** `{x=..}` / positional `{..}` init, block init/assign, `from`
  recast. **Unions** plain + **tagged**: `union U {…} EnumName;`, tag via
  `._` (`examples/enum_demo.idk`); algebraic-type guidance in
  `docs/algebraic_types.md`.
- **Enums** type `int` by default, ordinals assigned; typed enums
  `u64 enum E { A = 0x… };` (spec §Enumerated Lists). Members accessed
  `E.A`/`obj.A` — note `tests/reflect.f` `[LEGACY-FLUX]` uses `$Colors.RED`
  against members `Red/Green/Blue`, a stale artifact, not the idiom.
- **Aliases vs distinct:** `as` creates aliases (`data{8}[] as noopstr;` in
  `types.idk` L16 — the stdlib string-ish byte-array type); distinctness
  comes from `data{}` width/alignment/endianness identity, not nominal newtypes.
- **No tuples** (no token/node) — multi-value = dual-return `T ^| E`, structs.

## Generics, traits, interfaces `[STABLE-cov]` / `[EVOLVING]` edges

- **Templates + constraints:** `constraint` declarations, relationship
  operators, type functions (`TYPE_FUNC_DEF/CALL`), functionless types
  (NodeKinds `CONSTRA_DEF/CONSTRA_RELATION/TYPE_TRAIT_*` in `iast.idk`).
  Evidence scale: `scripts/gen_tests.idk` generates **46,080** template-
  constraint programs (T×U over 4 int types × atomic forms × bodies ×
  relations) — specialization is per-instantiation. Syntax is spec
  §Templates — never C++ `template<>`.
- **Two trait systems (D7):** union type-traits
  `MyUnion trait { foo(MyUnion,) -> T; };` (wildcard param slots, existence
  pre-DCE + use post-DCE checks, `itypetrait.idk` header) and object traits
  `object trait Name { def m(…) -> R; };` (required methods; parser rejects
  bare `trait`). Free-function and type-function (`MyUnion.foo(_)` receiver-
  first) satisfiers; identical name+signature from both = ambiguity error.
- **Interfaces = protocols:** `A : B` call, `B(A)` pass-into, `A -> B`
  return-to permissions (`INTERFACE_DEF/PROTOCOL`, `ProtocolKind`);
  attachment rules + precedence in `docs/interface_reference.md` (1,058 ℓ)
  and spec §Interfaces. Enforcement surfaces as effect kind 4
  "interface violation" (`ieffects.idk` `ev_kind_name`). A vtable/fat-pointer
  dispatch mechanism was **not found** in the audited spec/code — protocol
  checking is static; treat dynamic-dispatch claims as `[UNVERIFIED]`.

## Inference, conversions, overflow

- **Literal typing:** `infer_int_width` (`itypesys.idk` L87): 32-bit unless
  the value needs 64. Float precision ladder → float/double/f80 (above).
  `auto` = smallest-fit inference (char-scale for `5`) — `[EVOLVING]`/avoid.
- **Conversions are explicit casts** `(T)expr` (chains bind tightest);
  numeric conversions via `(float)x` etc. Signed/unsigned mixing rules:
  spec §Mixing Signed/Unsigned — read it before arithmetic refactors.
- **Overflow semantics: `[UNVERIFIED]`** — a text search for "overflow" in
  the spec found no wrap/trap/UB rule in this audit. Do not rely on overflow
  behavior in either direction; check codegen if it matters.

## Memory model & ownership `[STABLE]` (checker), `[EVOLVING]` (edge interactions)

- **Stack-first:** everything stack unless `heap`/allocator. Loop-body
  declarations allocate per iteration; hoist or `singinit`.
  Heap: `heap int score = 1500;` (`examples/heap.idk`, release `(void)score;`),
  `fmalloc`/`ffree`, threaded `standard::allocators::threaded::tfmalloc()`.
- **Borrow checker (IBC)** — `iborrow.idk`, opt-in `--borrowcheck`
  (errors) / `--borrowcheck-warn` / `--pedantic`; walks from `FRTStartup`
  over DCE-pruned AST; violations collected, never raised. Violation kinds
  extracted from source strings: `use_after_free`, `maybe_use_after_free`,
  `double_free`, `heap_leak`, `owned_member_leak`, `mutable_alias`,
  `use_after_move`, `maybe_use_after_move`, `use_after_theft`,
  `use_after_scope`, `use_uninitialized`, concurrent-alias data-race reports.
  Allocator recognition bits: `BC_AC_ALLOC/FREE/VIRT` (L1343) — a function
  whose effect set includes `*Mem.Heap.Allocator`/`Deallocator` (or Virtual
  pair) is treated as alloc/free **even if user-written** (`ieffects.idk`
  L4152) — that is how custom allocators are taught to the checker.
- **Ownership tie `~`:** on decl/param/member/return/arg (`~int`, `-> ~T`,
  `__init` consuming `this`); tied struct member ⇒ owning struct;
  `(void)owning;` releases members; `defer ffree((byte*)~buf);` releases on
  all paths. Unannotated code is still checked (alias/leak/free/scope);
  annotations only sharpen. Full model: `docs/borrow_checker.md`.
- **Raw pointers** `@/*/@=/(@)` (grammar file); deref/casts/FFI/asm are
  `Unsafe.*` effect primitives — fence them with `# effect {!Unsafe.Ptr}`
  boundaries where a guarantee is wanted.

## Effect system (registered truth: `ieffects_table.idk` `er_register_builtins`)

```idk
effect ShadowStack { *Hook & !@Unsafe & !Alloc };   // declaration (examples/effect.idk L14) — Alloc caveat D5
def checksum(int a, int b) -> int { println("x"); return a + b; } # effect {!IO};  // exclusion violation (readme.md)
```
Registered families (verbatim from `er_register_builtins`): `IO{,.Console{,.Input,.Output},.File,.Socket,.Pipe,.Device,.Serial,.USB,.GPU}` ·
`Unsafe{,.Ptr,.Cast,.ASM,.FFI,.AlienPtr,.Uninit}` (all `er_perm` = `!@`
non-strippable) · `Mem{,.Read{,.Process,.Kernel,.Mapped},.Write{,.Process,.Kernel,.Exec,.Mapped},.Exec{,.JIT,.Shellcode},.Volatile,.Heap{,.Allocator,.Deallocator},.Pool,.Stack{,.Allocator,.Deallocator},.Virtual{,.Allocator,.Deallocator},.Shared}` ·
`Sync{,.Lock,.Atomic,.Signal,.Wait,.Disjoint{,.Partition}}` ·
`Control{,.Jump,.Branch{,.Direct,.Indirect},.Loop{,.For,.While,.Switch},.JumpTable,.Diverge}` ·
`State.Global{,.Read,.Write}` · `Crypto{,.Hash,.Encrypt,.Decrypt,.Random,.Key}` ·
`Process{,.Spawn,.Kill,.Inject,.Suspend,.Token}` · `Hook{,.Detour,.IAT,.SSDT,.Vtable,.Exception}` ·
`Privilege{,.Elevate,.Drop,.Check}` · `Time{,.RealTime,.Sleep,.Timer}` ·
standalones `Pure Throw Deferral Assertion Inline Deprecated`.
Implications registered: `Hook.Detour ⇒ Hook+Unsafe+Mem.Write.Exec`,
`Hook.SSDT ⇒ Hook+Privilege+Mem.Write.Kernel+Unsafe`, `Process.Inject ⇒
Process+Mem.Virtual+Mem.Write.Exec+Hook+Unsafe`, `Crypto.Key ⇒ Crypto`, etc.
Primitive tagging (`er_register_tags`): inline asm⇒`Unsafe.ASM+Unsafe`,
`defer`⇒`Deferral`, if/ternary/??⇒`Control.Branch.Direct`, fn-ptr call⇒
`…Indirect`, loops/switch/goto/assert⇒corresponding Control/`Assertion`
seeds; operator-dependent rules stay as code in `ef_kw_scan` (`ieffects.idk`).
Violation kinds (`ev_kind_name`): 0/5 exclusion, 1 boundary, 2 attenuation,
3 conflict (`^|` exactly-one, `<->` implication), 4 interface violation,
6 undefined effect. Propagation is whole-call-graph, erased pre-codegen
(zero runtime cost); inspect with `--egraph`. **D5 caveat:** `examples/
effect.idk`'s `Alloc.*` family is *not* in this registry — use `Mem.*`.
Async×effects interaction has explicitly undecided cases (D10) `[EVOLVING]`.

## Error handling `[STABLE]`

- `try {…} catch {…}` + `throw` (NodeKinds `TRY_BLOCK/CATCH_CLAUSE/
  THROW_STATEMENT`; `Throw` is a registered standalone effect — a function
  that can throw carries it through the effect graph).
- Dual-return `T ^| E` + `error` statement = the typed error-return idiom
  (spec §error-returns; `examples/error_union.idk`).
- `assert(cond)` halts (compile or run per context) and seeds `Assertion`.
- `runtime/exceptions.idk` exists in stdlib; unwinding model details are in
  spec §try/throw/catch — no `panic` keyword exists (verified absence).
