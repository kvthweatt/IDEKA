# 02 — Language Core: Program Shape & Syntax

Canonical: spec (grep the section named). Examples named per topic are the
fastest correct reference. Operators/keywords summary: [`04`](04-keywords-operators.md);
traps: [`10`](10-do-dont-pitfalls.md).

## Anatomy of a program

```idk
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    println("Hello World!");
    -> 0;
};
```
(`examples/helloworld.idk` verbatim.) Rules visible here:

- **File order:** `#import`s first → `using` directives → declarations → code
  (style guide codifies this; see [`11`](11-style.md)). Include guards
  (`#ifndef NAME` / `#def NAME 1;` … `#endif;`) wrap re-importable files.
- **Statements end with `;`**; blocks `{ … };` also take the trailing `;`.
  Braces on their own lines (Allman) in stdlib/examples style.
- **Entry point** is `main` (startup `FRTStartup` calls it; borrowcheck's
  default walk starts there). `-> 0;` is the return-arrow form; `return 0;`
  also appears throughout the tree — both are used, don't "fix" one to other.
- **Comments:** `//` line comments everywhere; banner section comments in
  larger files (see style). Verify block-comment support in spec/lexer before
  assuming `/* */` in new code you write for the compiler itself.
- **Declarations are type-first**, multiple declarators allowed:
  `int x, y = 10, 0;` · `uint* px, py = @x, @y;` (`examples/pointers.idk`).
  Assignment is **not permitted inside conditional contexts** (spec intro).

## Preprocessor directives (loader-resolved — drift D1)

Implementation since commit `6e18700`: there is **no separate textual
preprocessor pass** in the native compiler. The loader (`iloader.idk`) lexes
each file with directives on (`PP_*` tokens), follows imports itself, and
replaces each import with a `PP_UNIT` token that the parser turns into an
`IMPORT_FILE` AST node (one token unit per file, unit 0 = root). User-visible
semantics below are unchanged (include-once per path+selector, segments,
line-by-line diagnostics via `isrcmap`); the `-E` flag still exists but its
exact post-change output is `[UNVERIFIED]`. Full audit:
[`grammar-and-syntax.md`](grammar-and-syntax.md) §Modules, [`status-and-drift.md`](status-and-drift.md) D1.

| Directive | Meaning |
|---|---|
| `#import <name.idk>;` / `#import "rel/path.idk";` | `<…>` = stdlib/library search (incl. `#dir` paths), `"…"` = relative to source file. Multiple comma-separated, processed left→right. `#import` includes **once** |
| `#import "file.idk" :Seg1, Seg2;` | Segment selector — import only named `#segment` ranges |
| `#package name;` | Import an IPM/FPM package by name |
| `#def NAME value;` | Text-substitution constant (`#def X 0;` = undefined-style sentinel semantics per spec) |
| `#psub NAME(params) … ;` | Parameterized substitution (spec §Parameterized Substitution) |
| `#ifdef / #ifndef / #elif NAME`, `#else`, `#endif;` | Conditionals; `#ifpsub/#ifnpsub` test `#psub` definitions. Platform guards: `__WINDOWS__`, `__LINUX__` seen in-tree |
| `#segment NAME` … `#endsegment NAME;` / `#endsegment;` | Named/overlapping line ranges in a file; directive lines never reach output; duplicate/unclosed = error |
| `#dir "path";` | Add a directory to preprocessor search paths |
| `#warn "msg";` / `#stop "msg";` | Warn-and-continue / stop compilation with message |

Loader behaviour (current): `iloader.idk` lexes each file with directives on
(`PP_*` tokens) and walks imports — errors still report original file/line
(incl. through segment imports).

## Imports & namespaces

- `#import <standard.idk>;` pulls the runtime (`src/stdlib/runtime/runtime.idk`)
  unless `IDEKA_RUNTIME` is `#def`'d 0. `standard.idk` header says **Do not modify**.
- `using standard::io::console;` brings `println` etc. into scope; several
  `using`s may be comma-chained. `::` is the scope operator (`ns::name`).
- `namespace ns { … };` declares a namespace; `!using`/`not using` eliminates
  a namespace (spec §Namespace elimination). Deprecation: `deprecate` keyword.
- Compiler sources import each other by relative path:
  `#import "src/compiler/ilexer.idk";` then `using IDEKA::lexer;` etc. (see `idkc.idk`).

## Functions (summary — details in spec §Functions)

```idk
def add(int a, int b) -> int { -> a + b; };          // return-arrow body form in spec examples
def isum(int a, int b) -> int ;                      // prototype (forward declaration)
async fill(i32* t, i32 lo, i32 hi) -> void { … };    // async: colourless, no await → §06
def variadic(int x, ...) -> void { … …[0] … };       // variadic; extras via ...[i]
extern def !!GetTickCount() -> DWORD;                // FFI single-line; !! = no-mangle (examples/)
extern { def foo() -> void; };                       // block form also exists; lext = compiler-defined extern (spec §External Functions)
```

- Signature: `def NAME(params) -> RetType` then body `{…}` + optional trailing
  annotations (`# effect {…}`, async tags) + `;`. Shorthand `main()->int {…}` occurs.
- Calling conventions are keywords in the signature slot: `cdecl`, `stdcall`,
  `fastcall`, `thiscall`, `vectorcall` (spec §Calling Conventions).
- `inline`, `noreturn`, `volatile` (functions), `export`, `contract` (+ `# binding`)
  exist — grep spec headings; don't guess their syntax from C++.
- Function pointers: `def{}* fp(int) -> int = @callme;` (spec operator table) —
  `@` also takes a function's address. Callbacks are ordinary function pointers.
- Recursion: plain, plus strict tail recursion `<~` (musttail, zero stack
  growth; `escape` exits it) — spec §Recursion. Chaining: `twice() <- inc(3);`
  passes RHS into the LHS call (chain arrow `<-`).
- `macro` named expressions, ditto `#"` (repeat previous statement/expression,
  incl. parameterized ditto in calls) — spec §Ditto / §macro. These are
  *language* constructs, not text macros.

## Control flow & statements

| Construct | Notes (verify in spec section) |
|---|---|
| `if (c) {…} elif (c) {…} else {…};` | Word forms; if-*expression* also exists: `int y = x if (x == 5) else 2;` (`examples/if_expr.idk`) |
| `while (c) {…};` · `do {…} while (c);` | Standard shapes; `do` keyword listed |
| `for (init; cond; step) {…};` | C-like form occurs in-tree |
| `for (x in range)`, comprehensions | `int[4] sq = [x*x for (int x in 1..4)];` · struct biteration `` for (`x in y) `` (`examples/struct_biteration.idk`) · `in` also = membership test |
| `switch (v) { case (K) {…} default {…}; };` | Parenthesised case labels; tagged-union switching on `._` (`examples/enum_demo.idk`) |
| `break` / `continue` | incl. nested-loop forms (spec edge cases) |
| `goto label;` / `label:` · `jump` | Labelled jumps exist; prefer structured flow, match surrounding code |
| `return expr;` / `-> expr;` / `->;` · `noreturn` | Both return spellings in-tree; `->;` = void return idiom in helpers |
| `try {…} catch (…) {…}` + `throw` | Exception handling (spec §try/throw/catch); dual-return/`error` idiom also documented there |
| `assert(cond);` | Halts compile-or-run per context; introduces `Assertion` effect (compiler `--pedantic`/effects interplay — §06) |
| `defer stmt;` | Runs at scope exit — object cleanup + `defer ffree(…)` borrow idiom (§06) |
| `asm { … } : inputs : outputs : clobbers;` · `volatile asm` | AT&T-style inline asm; `volatile` = compiler must not touch/optimise. ACE raw-bytecode + code-smuggling are spec §s — read before use |

## Strings & literals (observed in-tree)

- Plain: `"text\n\0"` — strings in examples frequently carry explicit `\0`
  ("null terminated" idiom; `println` with/without newline variants exist).
- Interpolated **f-strings**: `println(f"heap value is {*score}");`,
  `f"{trees--} left!"`. **i-strings** are the other string form (spec §i-Strings).
- `g"3.0.6"` global-string literal used for `const byte*` constants (`version.idk`) — check spec/lexer before inventing uses.
- Char literals `'x'`; numeric suffix seen: `0f` float literal (`docs/keyword_reference.md` examples).
- `true`/`false` bools; `void` value is 0/false-ish (`examples/void_is_false.idk` — read it before relying on void conditions).

## Errors, contracts, templates (pointers — syntax lives in spec)

- `try/throw/catch`, `assert`, dual-return error idiom, `error` statement → spec §Error handling / §error-returns.
- `contract` with `# binding` (pre/post conditions, forward-declared contracts, specific compiler errors) → spec §contract; also on custom operators.
- Templates with `constraint` + relationship operators; defining type functions; functionless types → spec §Templates. Do **not** import C++ `template<>` syntax.
- Custom operators: `operator` declarations register new grammar (fixed precedence tier between `+-` and `*/%^`, left-assoc; built-in-symbol overloads resolve at codegen; ≥1 non-built-in param required — `int+int` overload is a compile error). → spec §Custom Operators; examples `cust_oper.idk`, `triple_plus_operator.idk`.
