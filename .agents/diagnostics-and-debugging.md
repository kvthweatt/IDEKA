# Diagnostics & Debugging — Error Catalog and Workflow

All compiler diagnostics render through one renderer (`ierrors.idk`:
severity `Error:`/`Warning:`, source line, caret, suggestion) with positions
from `isrcmap.idk`. This catalog quotes **exact strings extracted from
source** — grep the cited file for the live text (wording evolves).

## Lexer errors (`ilexer.idk` `error_message`, LexError codes)

| Code | Exact message | Cause → fix |
|---|---|---|
| `FSTRING_UNTERMINATED` | `unterminated f-string interpolation, } expected` | `{` in `f"…"` never closed → close the interpolation brace |
| `ALLOC_FAILED` | `lexer allocation failed` | OOM in lexer arena → reduce input / machine memory; not a source bug |
| `EXPONENT_RANGE` | `numeric literal exponent out of range` | scientific literal exponent overflow → shrink exponent |
| `NON_ASCII` | `non-ASCII character is only valid inside string literals` | non-ASCII byte outside a string (identifier/code) → move it into a string literal; identifiers are ASCII |

## Loader errors (`iloader.idk` `LoadError`: NONE, SYNTAX, NOT_FOUND, IO, ALLOC, LEX, STOP, UNSUPPORTED)

- **NOT_FOUND** — `#import`/`#package` target not resolved: check `<…>` =
  stdlib/`#dir` search vs `"…"` = relative to the importing file; `IDEKA_SRCDIR`
  set; segment selector names exist in the target (`#segment` defined once,
  closed). Selector errors (spec L388): unknown segment, empty selector/term,
  second `:` in an entry, `!^`/`^!`/`!!`/`^^` combos → fix the selector.
- **STOP** — `#stop "…"` fired, including through `#def` constants
  ("Compilation failed, preprocessor stopped by constant", `iloader.idk`
  L1537): find the `#stop` (often in a guard for wrong platform/version).
- **LEX** — wraps a lexer error above with `lex_code/lex_line/lex_col`.
- **SYNTAX/IO/ALLOC/UNSUPPORTED** — directive syntax / file IO / memory /
  unsupported directive form: isolate with `-E`/`--lex` on a minimal file.

## Parser errors (selected exact `this.error(g"…")` strings, `iparser.idk`)

| Pattern (exact core text) | Root cause → fix |
|---|---|
| `Assignment is not allowed inside a condition; use '==' to compare` | `=`/compound in `if/while` condition (`cond_expression` L9967) → compare with `==`, assign before |
| `Assignment is not allowed inside a condition; '!=' assigns the negation, use '!==' for not-equals` | `!=` used as comparison → `!==` |
| `'emitideka' is only valid inside a 'comptime' block` / `'idkvm' is only valid inside a 'comptime' block` | wrap in `comptime {…}` |
| `A function with a body takes its tags after the closing brace: '} # effect { .. };'. Tags before the body are only for a prototype ending in ';'` | move `# effect/# attenuate/#<Tag>` after `}` (definitions) or make it a prototype |
| `'export' requires a full definition, not a prototype` | give the exported function a body |
| `A trait must be declared 'object trait Name'. A bare 'trait Name' is not allowed.` | use `object trait` (required-methods form) or union form `U trait {…}` (D7) |
| `A module can only be declared at the top level, not inside a function, namespace, or another module` | move `module` out |
| `'from' is not allowed inside a module body: declare 'module Name from "file.idk";' before the module and list Name in '#[requires]'` | declare the module-from-file **before** the module, reference it via `#[requires]` (exact string, `iparser.idk` L18101) |
| `Chain arrow requires function call on left side` | `<-` LHS must be a call: `f() <- x;` |
| `Cannot call function on complex expression` | call only names/members/pointers, not computed expressions |
| `Bare '...' (argument count) is only available inside a variadic operator body` | bare `...` value only valid there; in variadic *functions* use `...[i]` |
| Ditto family: `Ditto in argument list: previous call was to a different function` / `…previous statement is not a function call` / `in assignment… no preceding statement to repeat` | `#"` needs the matching preceding call/assignment shape — restructure or spell out |
| `'goto' cannot jump into a loop: its label is inside a loop and is only reachable from inside that loop` | label reachable only from inside → move label/goto into same loop |
| `#, #[function_stub_bytes] must be at least 14, the size of a detour patch` / `takes an integer` | detour stub attribute value — set integer ≥ 14 |
| `Expected '+' after '!' in a build entry ('!+' locks the setting)` / `Expected ',' or '}' after a build entry` / `Expected 'build' after '#' following a module body` | `# build {…}` syntax — see root entry tails for the shape |
| `A function pointer parameter needs a name, '{}* name(types) -> type'` | name every function-pointer parameter |
| `Comma-separated names are only allowed for prototypes (forward declarations)` | multi-name form is prototype-only |

## Effect-checker violations (`ieffects.idk` `EVio`, `ev_kind_name`)

Kinds: `0/5 exclusion`, `1 boundary`, `2 attenuation`, `3 conflict`,
`4 interface violation`, `6 undefined effect`. Canonical shape (readme.md
example output): `[effect error] exclusion — Function checksum excludes
effect IO but calls function println which introduces it / caller checksum
declared effect !IO / callee println declared effect IO.Console`.
- **exclusion** → offending callee (transitively) introduces an excluded
  label: attenuate at the boundary (`# attenuate {…}`), restructure, or
  drop the exclusion. Inspect `--egraph` to find the introducing leaf.
- **undefined effect** → label never registered/declared: declare it
  (`effect Name {…};`), use a registered builtin (`ieffects_table.idk` —
  remember D5: `Mem.*`, not `Alloc.*`), or it's a typo.
- **conflict** → `^|` exactly-one or `<->` implication unsatisfied in the
  annotation algebra → fix the declaring effect expression.
- **attenuation/boundary** → an effect that must not weaken (`!@`, e.g.
  `Unsafe` family is `er_perm`) is being stripped at a boundary → remove
  the attenuation or move the unsafe operation out.

## Borrow-checker violations (`iborrow.idk` kind strings)

Kinds in source: `use_after_free`, `maybe_use_after_free`, `double_free`,
`heap_leak`, `owned_member_leak`, `mutable_alias`, `use_after_move`,
`maybe_use_after_move`, `use_after_theft`, `use_after_scope`,
`use_uninitialized`, plus concurrent-alias data-race reports. Worked
expectations: `tests/fbc_test.idk` header comments per case (run
`--borrowcheck`). Fix ladder: release on all paths (`defer ffree(…)`,
`(void)owned;`) → add tie `~` at the real transfer → tie owning struct
members → teach the checker your allocator via
`# effect {*Mem.Heap.Allocator}` / `{*Mem.Heap.Deallocator}` on *its*
definition (both = realloc). `--borrowcheck-warn` first to list all sites;
never ship `-warn` as the fix ([`12-playbooks.md`](12-playbooks.md) P7).

## Comptime / VM runtime errors (`idkvm.idk` exact strings)

| Message | Cause → fix |
|---|---|
| `unknown opcode N` | `.ivm` from a different VM version / corrupt image → regenerate with `compiler.idkvm.dump` or convert with current `idkvm` |
| `value stack allocation failed` / `handler stack allocation failed` | comptime program exhausted VM stack/heap → shrink generation loops/state |
| `stack pointer: the frame is gone` / `stack pointer: index …` | corrupted frame pointer in raw `idkvm {…}` blocks → audit hand-written VM text |
| `a pointer to a stack variable cannot be passed to native code` | `loadlib` FFI boundary: stack addresses aren't stable for native callees → heap-allocate (`Mem.Heap`) the buffer |

## Debugging workflow (stage isolation — the primary technique)

```bash
./idkc f.idk -E          # 1 what do imports/directives expand to? (flag retained, D1)
./idkc f.idk --lex       # 2 tokenisation blame?
./idkc f.idk --parse     # 3 grammar blame?
./idkc f.idk --dump      # 4 AST shape blame?
./idkc f.idk --check     # 5 symbol/type blame? (bootstrap typer — icheck/ityper headers)
./idkc f.idk --egraph    # 6 effect blame: which leaf introduces the label?
./idkc f.idk --borrowcheck-warn   # 7 list every borrow violation, fix, then --borrowcheck
./idkc f.idk --pedantic  # 8 warnings-as-errors + style; --pedantic-rwx N for suggested rewrites
```
Shrink to a single-feature repro (copy the nearest `tests/*.idk` shape)
before touching the compiler; compiler fixes go through the 3-stage
bootstrap fixed point ([`compiler-and-vm-internals.md`](compiler-and-vm-internals.md)).
