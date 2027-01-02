# Grammar & Syntax — Exhaustive Reference

Truth order: `src/compiler/ilexer.idk` (TokenType enum L36+, `keyword_type`
L416–1108) → `src/compiler/iparser.idk` (28,566 lines; expression entry
`expression()` L9964) → `src/compiler/iast.idk` (NodeKind enum L244, **136
node kinds**) → spec. Status tags per [`README.md`](README.md) methodology.
Quick tables: [`04-keywords-operators.md`](04-keywords-operators.md).

## Source encoding & lexical structure `[STABLE]`

- **Encoding UTF-8.** A UTF-8 BOM is skipped (`ilexer.idk` L1421). Columns
  count characters, not bytes (tab = 4 columns; UTF-8 continuation bytes add
  no column, L1524). Non-ASCII **outside** string literals records
  `LexError.NON_ASCII` — "non-ASCII character is only valid inside string
  literals" (`error_message`, L1113); i.e. identifiers/content are ASCII,
  string/char content is UTF-8.
- **Comments — exactly two forms** (`skip_whitespace`, L1569): `//` to end of
  line, and `///` … next `///` which **may span lines**. There is no `/* */`
  comment in the lexer; `/*` lexes as operator tokens. (Banner comments in
  stdlib use `///` blocks — that's why.)
- **Whitespace/newlines:** blanks/newlines separate tokens; a `NEWLINE` token
  type exists in the enum and directives end with `PP_EOL`. Statement
  termination in all in-tree code is `;` (blocks also take `;`). The precise
  set of positions where newline tokens are significant to the parser was not
  isolated in this audit `[UNVERIFIED]` beyond directives.
- **Identifiers:** read by `read_identifier` (L2598), then classified by
  `keyword_type`; non-match → `IDENTIFIER`. Keywords are reserved and illegal
  as identifiers (`int data;` illegal — `docs/keyword_reference.md`).

## Complete keyword table (from the lexer, authoritative)

96 keyword literals extracted from `keyword_type` (`ilexer.idk` L416–1108).
Spelling → token notes mark the non-obvious ones; everything here is tokenized
as a keyword even where parser use is narrow (see `vector`, `idkvm`).

```
idkvm, emitideka, lext                       (specials, see below)
as, do, if, in, is, or                       (2-char)
f80, and, asm, def, for, has, int, not, try, xor   (3-char; int->SINT)
auto, bool, byte, case, char, data, dict, elif, else, enum, from, goto,
  heap, jump, long, this, true, uint, void
break, catch, const, defer, macro, false, float, label, local, ulong,
  stack, throw, trait, union, using, while
cdecl, async, assert, double, effect, escape, export, extern, global,
  inline, noinit, object, public, return, signed, sizeof, struct, switch, typeof
vector, alignof, default, private, stdcall
continue, contract, endianof, noreturn, operator, register, singinit,
  unsigned, volatile
fastcall, thiscall, comptime, deprecate, interface, namespace, constraint, vectorcall
```
Special mappings (verified in `keyword_type` + parser):
- `cstruct` → `TokenType.STRUCT`, but parser sets flag `NF_CSTRUCT` when the
  spelling is `cstruct` (`iparser.idk` L20873) — C-layout semantics, D3 `[EVOLVING]`.
- `idkvm` → `TokenType.IDEKAVM`; parser: "'idkvm' is only valid inside a
  'comptime' block" (error string) — NodeKind `IDEKAVM_BLOCK` `[STABLE-cov]`.
- `vector` → `TokenType.VECTOR` with **no parser consumer found** — `[UNVERIFIED]`, don't use (D4). `vectorcall` is the calling convention (`is_calling_conv`, L993).
- `module` is **not** a lexer keyword: contextual at top level only (spec keyword list note; parser: "A module can only be declared at the top level…"). `build` after `#` is likewise contextual (`# build {…}` tails). Tag words after `#` — `effect`, `attenuate`, `deprecate`, `naked`, `<Tag>` — are contextual (parser error: "Expected 'deprecate', 'effect', 'attenuate', 'naked' or '<Tag>' after '#'").

Verified **absences** (no token in the extracted table → cannot be written):
`await`, `loop`, `errdefer`, `lambda`, `fn`, `let`, `var`, `mut`, `pub`,
`class`, `impl`, `match`, `tuple`, `panic`, `null`, `nil`, `none`, `async`'s
counterpart keywords from other languages generally. Alternatives for each
absence are named in the sections below.

## Literals `[STABLE]` (token forms in `ilexer.idk`; typing in `iparser.idk`)

| Form | Syntax (verified) | Evidence |
|---|---|---|
| Decimal ints | `42`, `-7` (unary) | `SINT_LITERAL/UINT_LITERAL/SLONG_LITERAL/ULONG_LITERAL` tokens |
| Radix-prefixed | `0x…` hex, `0o…` octal, `0d…` decimal, `0b…` binary (`finish_prefixed`, L2098) | lexer L2354ff `read_number` |
| Int suffixes | `u` → uint, `ul` → ulong, `l` → slong, `b` → byte (byte suffix only where `allow_byte`, L2098–2130) e.g. `0x7F800000u` (`math.idk`) | `finish_prefixed` |
| Scientific/float | `1.5`, `1.5f` (suffix seen `0f`, `3.14f` in-tree), exponent `e/E [±] digits` → `RAW_NUM_LIT` with `sci` field (L308); parser types plain decimals by precision: ≤5 dp float, ≤17 dp double, else f80 (`iparser.idk` ~L13778) | lexer + parser |
| Numeric char | `` 97c `` — decimal codepoint char literal (`numeric_char` token field comment, L305) | lexer Token struct comment |
| Char | `'x'` (`read_string(39)` path, L3664); escapes as strings | lexer |
| Bool | `true`, `false` (keyword tokens) | keyword table |
| String | `"…"` `STRING_LITERAL`; escapes in `read_string` (L1892): `\n \t \r \0 \\ \"` + `\x` hex escape. Embedded `\0` allowed — token values carry explicit length (`vlen`) because of it (lexer header L21-23) | lexer |
| f-string | `f"……{expr}……"` `F_STRING`; `{…}` interpolations copied verbatim, brace-depth tracked; unterminated → `FSTRING_UNTERMINATED` "unterminated f-string interpolation, } expected…" | `read_f_string` ~L1960; error_message |
| i-string | `i"text {}"` optionally `:{ stmt; stmt; }` — placeholders are filled in statement order from the block (`read_i_string` L2048; spec §i-Strings and f-Strings L1663; spec's own example contains an undeclared `x =` line — copy the `println(i"Hello {} {}" : {bar() + "!"; "test";});` shape, not that line) | lexer + spec |
| g-string | `g"…"` `G_STRING` — used for `const byte*` globals (`version.idk`: `g"3.0.6"`); compiler sources use `g"literal\0"` pervasively as the null-terminated literal form | lexer L3635; `version.idk` |
| s-string | `s` prefix = marker token `STD_STRING`, "the literal after it is lexed as usual" (L3594) | lexer |
| Compound/array | `{1, 2, 3}` init lists; `[x*x for (int x in 1..4)]` comprehension (`ARRAY_COMPREHENSION`); `d{…}` dict literal (`DICT_LITERAL` token + `DICT_LITERAL_EXPR` node; 1 top-level test file uses `d{`) | iast; spec §Arrays/§Dictionaries |
| `void`/null-ish | No `null`/`nil`/`none` literal exists. Null is numeric 0 for pointers; test with `!?`, coalesce `??`, assign-if-null `?=` | keyword absences; spec §Pointer operators |

## Operators & precedence `[STABLE]`

Token inventory is the `TokenType` enum tail (`ilexer.idk`): arithmetic
(`PLUS MINUS MULTIPLY DIVIDE MODULO EXPONENT INCREMENT DECREMENT`), logical
(`LOGICAL_AND/OR NAND_OP NOR_OP XOR_OP`), comparison (`EQUAL NOT_EQUAL`
=`!==`, `LESS_THAN`…), assignment family (incl. `NOT_ASSIGN`=`!=`,
`BITNOT_ASSIGN`, all `` `&= ``-style BIT*_ASSIGN, `ADDRESS_ASSIGN`,
`TERNARY_ASSIGN`), bitwise (`BACKTICK BITSTAR BITNOT_OP BITAND_OP BITOR_OP
BITNAND_OP BITNOR_OP BITXOR_OP BITXNOT BITXNAND BITXNOR`), shifts, atomics
(`ATOMIC_*` incl. `ATOMIC_SWAP`, `TIED_ATOMIC`), `ADDRESS_OF RANGE ELLIPSIS
SCOPE QUESTION NULL_COALESCE NOT_NULL COLON TIE RETURN_ARROW CHAIN_ARROW
RECURSE_ARROW NO_MANGLE FUNCTION_POINTER ATOMIC_FUNC_PTR ADDRESS_CAST
RETURN_ADDRESS STRINGIFY CODIFY BITSLICE DITTO EMIT_CLOSE EMIT_EXIT
DICT_LITERAL TAG`), punctuation. Word operators `and or not xor is in has`
are keywords above. Full semantic tables + examples:
[`04-keywords-operators.md`](04-keywords-operators.md) (mirrors spec
§Operators + end-matter operator list).

**Precedence (spec table, loosest→tightest):** assignments (right) → `?:` →
`??` → `or` → `and` → `xor` → bitwise-or family → bitwise-and family →
bitwise-xor family → `== !== is in` → `<-` → relational → shifts → `..` →
`+ -` → user operators → `* / % ^` → casts → unary → postfix. Parser
structure corroborates the spine: `expression() → assignment_expression() →
ternary_expression() → null_coalesce_expression() → … → postfix_expression()
→ primary_expression()` (`iparser.idk` L9964–12682), plus
`custom_op_expression()` (L25070) as the fixed user-operator tier. The three
surprises that matter: `^` (power) binds **at `*` level**; bitwise binds
**tighter than comparison**; casts bind tighter than every binary op and
chain right-to-left. Assignment in conditions is *rejected by the parser*:
`cond_expression()` (L9967) errors "Assignment is not allowed inside a
condition; use '==' to compare" — and for `!=` specifically: "'!=' assigns
the negation, use '!==' for not-equals" (exact strings, `iparser.idk`).

## Declarations, scoping, storage `[STABLE]` except as noted

- Type-first declarations, comma declarators: `int x, y = 10, 0;`
  (`examples/pointers.idk`). Storage classes (enum `StorageClass`, `iast.idk`):
  `AUTO STACK HEAP GLOBAL LOCAL REGISTER SINGINIT`; qualifiers `const`,
  `volatile`, `noinit`, `heap` (keyword), `singinit` singleton idiom.
  Default = stack, and **loop-body declarations get a fresh slot per
  iteration** (spec §Memory L276; `singinit` is the reuse idiom, spec L2232).
- `auto` infers the *smallest* fitting type — `auto x = 5;` ⇒ char-width
  (keyword reference: "Not recommended"). Declare exact types instead.
- Aliases: `data{32} as u32;` / `unsigned data{32} as u32;` (`as` keyword).
- Shadowing/redeclaration rules: **not isolated in this audit** `[UNVERIFIED]`
  — note `examples/ownership.idk` redeclares `int w` twice in one block,
  which is either legal shadowing or a stale demo; test before relying.
  Hoisting: prototypes forward-declare functions (comma-prototype errors in
  parser strings delimit where multi-name prototypes are legal).

## Functions `[STABLE]` (details in spec §Functions; examples cited)

```idk
def add(int a, int b) -> int { return a + b; };        // canonical form
main() -> int { -> 0; };                               // shorthand (def omitted) in-tree
def foo(int x = 5, int y = 2) -> int { return x + y; };// default params (examples/default_params.idk)
def variadic(int x, ...) -> void { … …[0] … };          // variadic; bare ... = arg count ONLY in variadic operator bodies (parser error)
async fill(i32* t, i32 lo, i32 hi) -> void { … };       // async prefix position (before calling-conv slot)
extern def !!GetTickCount() -> DWORD;                  // FFI single-line; !! = no-mangle (examples/burning_ship.idk:147)
extern { def foo() -> void; };                         // extern block form (spec §External Functions)
```

- **Returns:** `return expr;` and `-> expr;` both in-tree; `->;` void return.
  **Dual return** `T ^| E` (success ^| error) is the error-return idiom
  (NodeKinds `DUAL_ASSIGN_DECLARATION`, `ERROR_RETURN_STATEMENT`; spec
  §error-returns). No named returns, no tuples — dual-return/struct is the way.
- **Closures/lambdas: absent** (no token/node). Capture via explicit context
  params + function pointers: `def{}* fp(int) -> int = @callme;`, call `fp(4)`
  (spec operator table example).
- **Recursion:** plain + strict `<~` (tail-call must, `escape` exits;
  NodeKind `ESCAPE_STATEMENT`).
- **Calling conventions** (parser `is_calling_conv` L993): `cdecl stdcall
  fastcall thiscall vectorcall`. `inline`, `export` (requires full definition,
  not prototype — parser error), `noreturn`, `volatile` function modifiers exist.
- **Tags position rule (parser-enforced):** "A function with a body takes its
  tags after the closing brace: '} # effect { … };'. Tags before the body are
  only for a prototype ending in ';'" — `# effect {…}`, `# attenuate {…}`,
  async `#<Tag>(…)` all follow it (prototypes like `leaf_console(…) -> void
  # effect {*IO.Console};` in `examples/effect.idk`).
- **Custom operators:** `operator` declarations register new infix grammar at
  a fixed tier (between `+-` and `*/%^`, left-assoc) or overload built-ins by
  exact types; ≥1 non-built-in parameter required (spec §Custom Operators;
  `examples/cust_oper.idk`, `triple_plus_operator.idk`).

## Control flow `[STABLE]`

NodeKinds (`iast.idk` L244) are the checklist: `IF_STATEMENT IF_EXPRESSION
TERNARY_OP WHILE_LOOP DO_LOOP DO_WHILE_LOOP FOR_LOOP FOR_IN_LOOP
SWITCH_LOOP SWITCH_STATEMENT SWITCH_ON_CASE CASE BREAK_SWITCH_STATEMENT
RETURN_STATEMENT ERROR_RETURN_STATEMENT BREAK_STATEMENT CONTINUE_STATEMENT
DEFER_STATEMENT NORETURN_STATEMENT ESCAPE_STATEMENT LABEL_STATEMENT
GOTO_STATEMENT JUMP_STATEMENT CATCH_CLAUSE TRY_BLOCK THROW_STATEMENT
ASSERT_STATEMENT`.
- `if/elif/else` statements **and** if-expressions (`int y = x if (x == 5) else 2;`, `examples/if_expr.idk`).
- Loops: `while`, `do…while` family (both `DO_LOOP`/`DO_WHILE_LOOP` nodes exist — spec §Loops is authoritative for the two spellings), C-style `for(;;)`, `for (x in …)` + ranges/comprehensions, struct biteration `` for (`x in y) `` (`examples/struct_biteration.idk`). **No `loop` keyword.**
- `switch (v) { case (K) {…} default {…}; };` — parenthesized cases; switch counts as a loop for break nesting (`BREAK_SWITCH_STATEMENT`); fallthrough/nesting rules in spec §Switching + edge cases. Tagged-union switch on `._` (`examples/enum_demo.idk`).
- `goto label;` / `label:` / `jump` — jumping *into* a loop from outside is a parser error (exact message in diagnostics file).
- `defer` (cleanup + `defer ffree(…)`, seeds `Deferral` effect). **`errdefer` absent** — defer in catch/error paths manually.
- `try/throw/catch`, `assert(cond);` (seeds `Assertion`), `error` statement for dual-return (spec §error-returns).

## Modules, imports, visibility `[STABLE]` (loader model — drift D1)

Current implementation (`iloader.idk` header, load-bearing): *every file is
lexed on its own with directives on; the loader walks `PP_*` tokens, follows
imports, and leaves one token unit per file; an import is a single `PP_UNIT`
token in the importing file; `PP_UNIT` becomes an `IMPORT_FILE` AST node in
the parser; unit 0 is the root file.* User-visible semantics:

- `#import <name.idk>;` stdlib/library search (incl. `#dir` paths);
  `#import "rel.idk";` relative. Include **once per (path, selector)** —
  "Importing a whole file and also one of its segments reads those lines
  twice" (spec L390). Circular/self-import fixtures: `tests/loader/selfdef.idk`.
- **Segment selectors** (spec L363-392, fixture `tests/loader/seg_root.idk`):
  `#import "seg.idk : A";`, `: B + !A`, `: ^A`. `NAME`/`+`/`&` = union of
  segment lines; `!NAME` drops NAME + every partly-overlapping segment;
  `^NAME` drops NAME but keeps shared lines; lone `!` drops all segment
  lines; `!^ ^! !! ^^`, unknown names, empty selectors, second `:` are errors.
  Dropped lines become empty lines (line numbers preserved).
- `#package name;` — package import (`.ipm` store now; spec's `.fpm\packages`
  text is drift D6). Fixture: `tests/loader/pkg.idk` (`#package lp;`).
- `#def NAME value;`, `#psub NAME(params) body;`, `#ifdef/#ifndef/#ifpsub/#ifnpsub/#elif/#else/#endif;`, `#warn`, `#stop`, `#dir "path";`, `#segment NAME` / `#endsegment [NAME];` (full directive table: spec end-matter; tokens `PP_*` in lexer L270-290).
- `module Name { … };` top-level only; `module Name from "file.idk";`
  (root mains pattern, e.g. `idkc.idk`/`idkvm_main.idk`); `#[requires]`;
  closing `# build { #[entrypoint] = this, #[name] = "ilsp" };` blocks.
- Visibility: `public`/`private` on object members (spec §Objects); namespaces
  via `namespace` + `using a::b;`, removal via `!using`/`not using`.

## Attributes, tags, directives (complete inventory)

| Form | Where | Effect |
|---|---|---|
| `#import/#package/#def/#psub/#ifdef…#endif/#dir/#warn/#stop/#segment/#endsegment` | line-initial directives (PP_*) | loader resolution (`iloader.idk`) |
| `# effect {…}` / `# attenuate {…}` | after fn body `}` or on prototype `;` | effect annotation (`ieffects.idk`) — type-system file |
| `#<Tag>(…)` after async fn body | async tag use (`ASYNC_TAG_USE`) | footprint relations (`iasync.idk`, `iborrow.idk`) |
| `# naked` | fn tag | naked function (spec §Tags) `[UNVERIFIED]` test coverage in this audit |
| `# binding` (contract) | contract decls | `# binding` contracts (spec) |
| `#[entrypoint]`, `#[name]`, `#[test]`, `#[requires]`, `!+` lock | `# build {…};` + module entries | build blocks (`imodules.idk`); `!+` locks entry vs override (parser: "Expected '+' after '!' in a build entry") |
| `#[function_stub_bytes] N` | detour-related | parser requires integer ≥14 ("size of a detour patch") — grep-exact in diagnostics |
| `#" ` ditto | expressions/statements | repeat previous (parser error strings enumerate ditto contexts: statement, assignment, call args, assignment target) |
| `emitideka` / `idkvm` blocks | inside `comptime` only | metaprogramming file |
| `asm {…} : in : out : clobber;`, `volatile asm` | statements | inline asm (AT&T); seeds `Unsafe.ASM` |
