# 03 — Types, Pointers, Memory

Canonical: spec §"Declaring Types & the Type System" (grep headings).
Examples: `pointers.idk`, `ownership.idk`, `heap.idk`, `endi_test.idk`,
`literal_address.idk`, `address_cast.idk`, `packet.idk`, `packing.idk` in `examples/`.

## Primitive types (spec end-matter)

| Type | Range/meaning |
|---|---|
| `bool` | `true`/`false` (comparison results are `bool`) |
| `byte`, `char` | 0–255 (`'x'` char literal) |
| `int` / `uint` | −2³¹…2³¹−1 / 0…2³²−1 |
| `long` / `ulong` | −2⁶³… / 0…2⁶⁴−1 |
| `float`, `double` | floating point (32/64-bit) |
| `f80` | 80-bit x87 extended — parser/codegen real (`DataType.F80`, 16-byte memory value), literal-inferred past 17 decimal places; **missing from spec primitive table (drift D2), no dedicated test found** `[EVOLVING]` |
| `void` | 0-valued; `(void)expr;` discards/releases (see ownership below) |
| `enum`, `union`, `struct`, `object` | aggregate kinds — [`05`](05-objects-interfaces-templates.md) |

Aliases via `as`: `unsigned data{32} as u32;` (keyword reference). stdint-style
names (`u32`, `i64`, `size_t`) are aliases, not separate magic types.

## `data{}` — exact-width types with alignment & endianness

```idk
data{32:64} as u32_a64;   // 32-bit value, 64-bit alignment requirement
```
- `data{N}` = N-bit primitive; `data{N:M}` adds alignment; endianness is part
  of the type family: `be32`, `le16`, `be64`, `u64`, `le64`…
- **Endianness converts only when assigning across an endianness boundary** —
  bytes swap then, and only then. Within one family, assignment is plain.
- **Integer→bytes without shift/mask loops** (the AEAD/SHA idiom):
  ```idk
  len_block[0..7]  = (byte[8])(u64)aad_bits;   // u64/le64: low byte first
  hash[0..31] = (byte[32])(be32)ctx.state[0..7]; // be32 asked for explicitly
  ```
  Cast chains apply right-to-left: `(byte[8])(u64)x` = cast to `u64`, then to bytes.
- Built-ins: `typeof(x)`, `sizeof(T)`, `alignof(T)` (returns alignment **in bits**
  per keyword reference), `endianof(T)`. Use them to verify layout assumptions.
- Mixing signed/unsigned in expressions has defined spec rules — grep
  §"Mixing Signed/Unsigned"; don't assume C promotion.

## Pointers — `@` is address-of (never `&x`)

```idk
uint x, y = 10, 0;
uint* px, py = @x, @y;
u64 kx = px;            // pointer → integer (address is a number)
py = (@)kx;             // (@) address-cast: integer → pointer; py now points at x
if (*py == x) { … };    // *p dereferences (read or write)
q @= x;                 // @= address-assign: rebind q to &x instead of writing *q
```
- `(@)` is the address-cast operator; `(T*)`/`(byte*)` etc. are ordinary casts.
  Address-of also takes function addresses. Literal addresses exist
  (`examples/literal_address.idk`) — grep spec §Advanced pointer manipulation.
- `const` + pointers: spec §"const and pointers" (read before const-correctness
  refactors; don't import C++ `const T*` vs `T const*` reasoning blindly).
- `void*` is the generic pointer (`fopen` handle idiom in compiler sources).
- Null tests: pointer `!?` postfix (`if (p!?)`), `??` coalesce, `?=` assign-if-null.
- Effect note: raw deref/casts are `Unsafe.*` primitives — tag functions
  `# effect {!Unsafe.Ptr}` only when truly pointer-free (§06).

## Arrays, ranges, slices, bit-slices

| Form | Meaning |
|---|---|
| `T[N] name = …;` | Fixed array; pointer-to-array exists (spec §) |
| `a[lo .. hi]` / `arr[0..7] = …` | Inclusive range slice (array elements) |
| `[x*x for (int x in 1..4)]` | Static array comprehension (`..` range is inclusive both ends; operands are full additive exprs) |
| `v[28``31]` | **Bit slice**: bits 28–31, **bit 0 = MSB** (spec example: low 4 bits of a 32-bit `0xFF` → 15) |
| bit indexing / iteration / bit pointers | Spec §§Bit Indexing/Iteration/Pointers — read before use; struct bit-slices and slice-of-slice exist |
| `x in arr` | Membership test (`in` doubles as comparison word) |

Struct memory: layout is exactly-as-written (no hidden padding inserted by
the compiler — readme); pull fields/bits out in place instead of memcpy-style
parsing (`examples/packet.idk`, `packing.idk`). Confirm sizes with `sizeof`.

## Storage classes & qualifiers

| Keyword | Meaning (spec §Storage Classes) |
|---|---|
| *(default)* | **Stack-static per declaration execution** — a declaration inside a loop body allocates a separate slot each iteration. Hoist outside the loop or use `singinit` for reuse |
| `heap T x = …;` | Heap storage via declaration (`heap int score = 1500; *score` reads it; `(void)score;` releases — `examples/heap.idk`) |
| `fmalloc(n)` / `ffree(p)` | Stdlib allocators (explicit). Thread-safe: `standard::allocators::threaded::tfmalloc()`. *Your* allocator must be effect-tagged for borrowcheck (§06) |
| `global` / `local` | Storage-scope qualifiers on declarations |
| `singinit` | Single-initialized variable (singleton-style; reuses one slot) |
| `noinit` | Declare without initialization |
| `const` | Constant value (`const byte* NAME = g"…";` pattern in `version.idk`) |
| `volatile` | Don't-touch semantics (vars/functions/asm) |
| `auto` | Infer from initializer — ⚠ infers **smallest** width (`auto x = 5;` ⇒ `char`-width logic). Avoid unless intended (keyword ref says "not recommended") |
| `register`, `stack` | Placement/storage hints (grep spec headings) |

## Structs (data) — see also [`05`](05-objects-interfaces-templates.md)

- `struct S { int x; float y; };` then `S y = {10, 3.14};` (member-order) or
  `{x = 10, y = 20}` (named, small cases). Block init `{}` and block assignment exist.
- Recast a struct over other storage with `from` (spec §Struct recast) — the
  packet-parsing idiom. C-compatible structs are a spec topic; verify layout
  with `sizeof/alignof` rather than assuming a C ABI.

## Ownership tie `~` (opt-in, sharpens the borrow checker)

```idk
def bar(~int y) -> ~int { return ~y; };   // tied param + tied return: moves ownership
~int x, y, z;  int w = 5;
x = bar(~y);   z = ~w;                    // ~ on an expression = move/transfer
```
(`examples/ownership.idk` — note it also redeclares `int w` later; treat the
file as a *feature demo*, copy the tie idioms, not the whole file blindly.)
- `~` on declarations/params/members/returns/arguments becomes part of the
  type the checker reads: single-owner, moves tracked, use-after-move proven.
- Tied struct member ⇒ struct **owns** what the member holds; overwrite/leak
  of that member is found. `(void)owning_struct;` explicitly releases members.
- `defer ffree((byte*)~buf);` = release on every scope-exit path.
- `-> ~T` on a method's `this` ⇒ calls consume the receiver (a move).
- **Nothing tied is still checked** (alias/leak/free/scope from code as-written)
  — ties remove the checker's blind spots; don't sprinkle `~` cargo-cult style.
  Full model: `docs/borrow_checker.md` §"more you say, the more it proves".
- Atomic flavour: `~@int x;` tied-atomic (one token); `T@*` atomic pointer,
  `@int*` pointer-to-atomic — [`04`](04-keywords-operators.md) atomic row.

## Dictionaries & collections (pointers)

Inline dict literals use `d{…}` (spec §Dictionaries). General containers are
stdlib objects (`collections.idk`, `containers.idk` — namespaces
`standard::collections` / `standard::containers`) — [`08`](08-stdlib-map.md), don't hand-roll before grepping.
