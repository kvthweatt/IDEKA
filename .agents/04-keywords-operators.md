# 04 — Keywords & Operators (complete cheat tables)

Canonical: spec end-matter "Keyword list" + "Operator list" + precedence table
(also `docs/keyword_reference.md`, `docs/operator_reference.md`). Keywords are
**reserved — illegal as identifiers** (`int data;` is illegal).

## Keyword list (verbatim from spec; lexer additions below)

> **Lexer additions not in the spec list (authoritative spelling = `ilexer.idk`
> `keyword_type`):** `f80` (primitive type keyword), `cstruct` (→ STRUCT token
> + `NF_CSTRUCT` flag, drift D3), `idkvm` (→ IDEKAVM token, comptime-only),
> `vector` (→ VECTOR token, **no parser consumer found** — `[UNVERIFIED]`,
> drift D4; don't write it). `module` is contextual top-level only, not a
> lexer keyword. Full extracted table: [`grammar-and-syntax.md`](grammar-and-syntax.md).

```
and, as, asm, assert, async, auto, bool, break, byte, case, catch,
cdecl, char, comptime, const, constraint, continue, contract, data, def, default, defer,
deprecate, dict, do, double, effect, elif, else, emitideka, enum, error, escape, export, extern,
false, fastcall, float, for, from, global, goto, has, heap, if, in, inline, int, interface, is,
jump, label, lext, local, long, macro, module (contextual, top level only), namespace, noinit, noreturn, not, object,
operator, or, private, public, register, return, signed, singinit,
stack, stdcall, struct, switch, this, thiscall, throw, trait, true,
try, uint, ulong, union, unsigned, using, vectorcall, void,
volatile, while, xor
```
One-line roles for the less obvious: `as`=type alias · `data`=exact-width type ·
`heap/stack/global/local/noinit/singinit`=storage (§03) · `tie` is the `~`
operator, not a keyword · `comptime/emitideka`=build-time VM code (§06) ·
`constraint/contract`=template/contract system (§05) · `lext`=compiler-defined
extern symbol · `jump/label/goto`=labelled control flow · `has/is/in`=comparison
words · `dict`=dictionary literal/type · `effect`=effect annotation keyword ·
`module`=contextual (top-level only).

## Operators — the tables that prevent 90% of AI errors

### Arithmetic & comparison
`+ - * / %` · `^` = **power** (**not** XOR) · `++ --` pre/post ·
`==` equal · **`!==` NOT equal** (`!=` is *not-assign*, below!) · `< <= > >=` ·
words `is`, `in`, `has` are comparisons/membership too.

### Logical (plain symbols + words; short-circuit `&`/`|`)
| Symbol | Word | Meaning |
|---|---|---|
| `&` | `and` | logical AND (RHS skipped when LHS false) |
| `\|` | `or` | logical OR (RHS skipped when LHS true) |
| `!` | `not` | logical NOT |
| `!&` / `!\|` | — | NAND / NOR |
| `^|` | `xor` | logical XOR (exactly one true) |

### Bitwise — every one starts with a backtick `` ` ``
`` `& `` AND · `` `| `` OR · `` `^| `` XOR · `` `! `` NOT (prefix) ·
`` `!& `` NAND · `` `!| `` NOR · `` `^!| `` XNOR · `` `^|! `` XNOT ·
`` `^|!& `` XNAND (nand-then-xor-RHS). Mnemonic: *b*acktick = *b*itwise.

### Assignment (note the traps)
`= += -= *= /= %= ^=` (power-assign) · `&= |= ^=|` logical compounds ·
`` `&= `|= `^|= `` bitwise compounds (+ `` `!&= `!|= `^!|= `` negated forms) ·
`<<= >>=` shifts · **`!=` not-assign**: `x != y;` ≡ `x = !y;` ·
`` `!= `` bitwise not-assign (`` x `!= y `` ≡ `` x = `!y ``) ·
`@=` address-assign (rebind pointer) · `?=` assign-if-null (only when LHS is 0/null).

### Pointers, ternary/null, arrows, scope/slices, string/code, type/ownership
| Op | Meaning |
|---|---|
| `@x` / `*p` / `(@)n` | address-of / dereference / address-cast (int→pointer) |
| `c ? a : b` · `a ?? b` · `p!?` | ternary · null-coalesce · postfix not-null test (`if (p!?)`) |
| `->` | return type in signature; return value in body (`-> expr;`, `->;`) |
| `<-` | chain: `twice() <- inc(3);` ≡ `twice(inc(3))` |
| `<~` | strict recursion (tail-call must; `escape` exits) |
| `::` · `.` · `[i]` | namespace/type scope · member · index |
| `a..b` · `arr[a:b]` · `v[a``b]` | inclusive range · array slice · **bit slice (bit 0 = MSB)** |
| `$name` · `~$text` · `#"` | stringify identifier → its text · codify text → code · ditto (repeat prev stmt/expr) |
| `(T)expr` · `(void)expr` | cast (chains right-to-left) · discard/release |
| `~` · `~@T` · `T@*` | tie/ownership move · tied-atomic type · atomic pointer |
| `@+ @- @* @/ @%` `@++ @--` `@><` `@*p` · `` `@& `` family | atomics: ops, inc/dec, swap, atomic load; backtick forms are atomic-bitwise (bind like their plain counterparts; `@><` binds loosest of all binary ops) |
| `!!` (between `def` and name) | no-mangle (FFI export name) |
| `{}*` | function-pointer type marker (`def{}* fp(int)->int`) |
| `...` | variadic (`...[i]` accesses pass-through args) |

Full token spellings (incl. every atomic/bitwise compound-assign) are in spec
"Operator list" — grep it there rather than guessing a compound spelling.

## Precedence (loosest → tightest; assignments & ternary at the loose end)

`=`-family (right) → `?:` → `??` → `or/| ` → `and/&` → `xor/^|` →
`` `| `` `` `!| `` → `` `& `` `` `!& `` → `` `^| `` family → `== !== is in` →
`<-` → `< <= > >=` → `<< >>` → `..` → `+ -` → **user `operator`s** →
`* / % ^` → `(T)` cast → unary (`- * @ ++ -- ` `! not`) →
postfix (`[i]`, slices, `.field`, `++/--`).

Surprises to internalise (spec calls these out explicitly):
1. **`^` binds at `*` level, left-associative:** `2 * 3 ^ 2` = `(2*3)^2`. Parenthesise for maths-class readings.
2. **Bitwise binds tighter than comparison** (opposite of C): `a == b `& c` means `a == (b `& c)`.
3. **Custom operators** always sit between `+-` and `*/%^`, always left-assoc, whatever the symbol looks like — parenthesise at call sites.
4. **Casts bind tighter than every binary op** and chain: `(byte[8])(u64)x`.
5. Ranges wrap additive exprs (`1+2 .. 3+4` valid) but can't be a bare shift/relational operand without parens.

## Compiler built-ins (expressions, not keywords)

`typeof(x)` · `sizeof(T)` · `alignof(T)` (alignment **in bits**) ·
`endianof(T)` · plus the `compiler.*` namespace inside `comptime`
(`compiler.io.console.print`, `compiler.io.file.readall/write`,
`compiler.import.stdlib/local`, `compiler.idkvm.*`, `compiler.symbol_table`,
`compiler.target{arch,os,abi,ptr_width,endian,…}` — table in spec §Compiler
Built-Ins / [`06`](06-effects-borrow-async-comptime.md)).

Effect-system operators (`!`, `.` families, `^|`, `<->`, attenuation `!@`…)
and async-tag relations (`# ~ ! >` inside `async Tag(…) {}`) live in their own
sections — [`06`](06-effects-borrow-async-comptime.md), not repeated here.
