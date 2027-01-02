# Agent Playbook — Operational Rules for IDEKA Work

Companion task recipes (P1–P9): [`12-playbooks.md`](12-playbooks.md).
This file is the *discipline*: how to write, verify, and not hallucinate.

## Strict workflow for new `.idk` code

1. **Check `.agents/` first** for the topic (router in `AGENTS.md`), then the
   canonical source it names (spec heading / compiler file / stdlib header).
2. **Find the nearest living example** (`examples/`, `tests/`, stdlib) and
   copy its skeleton — guard/import/`using` order, naming, banner style.
3. **Declare exact types** (`data{}/be32/le64/ulong`); heap only via `heap`
   keyword/allocators; release visibly (`defer ffree((byte*)~p);`, `(void)p;`).
4. **Compile in stages:** `./idkc f.idk --check` → full chain → run binary.
   Memory involved → `--borrowcheck`. Compiler/stdlib work → `--pedantic` clean.
5. **Update the record** in the same change: spec/topic doc if behaviour
   changed, `tests/*.idk` for the feature, `.agents/` note if surface moved.

## Hallucination traps (syntax/semantics that do NOT exist in IDEKA)

| Trap (source habit) | IDEKA reality (evidence) |
|---|---|
| `&&`, `\|\|`, `&x`, `&=` bitwise, `x != y` compare, `a ^ b` xor, `~x` bit-not, `!x` bit-not | `&`/`\|` logical; bitwise = backtick (`` `& ``); `@x`; `` `&= ``; `x !== y`; `^|`/`` `^| `` xor; `` `!x `` bit-not (`ilexer.idk` TokenType; `iparser.idk` L9980ff) |
| `await`, async/fn colouring, futures | Colourless async; task = statement/init/RHS placement, joined at first use/block end (spec §Async; `examples/async_method_task.idk`) |
| Rust `match`, `impl`, lifetimes `'a`, `let`, `pub`, `mut`, enums-as-Rust-enums | `switch/case`, object methods + `this`, no lifetime syntax (ties `--borrowcheck`), typed `enum`/tagged `union … Enum; … ._` (`examples/enum_demo.idk`) |
| Zig `errdefer`, `!T` error unions, `comptime` as type-level only | No `errdefer` token; dual-return `T ^| E` + `error` stmt; comptime = VM execution (metaprogramming file) |
| C++ `template<>`, `class`, `p->member` assumptions, header/`.h` model, `using namespace` | Templates+`constraint` (spec §Templates); `object`; member `.` (spec operator table lists `.` member / `->` return — don't assume C++ `->` member access `[UNVERIFIED]`); `#import` loader units, `using a::b;` |
| Python `#` comments, indentation blocks, `def f():` colon suites | `//` line + `///…///` block comments (lexer L1569); braces + `;`; `def name(…) -> T {…};` |
| Go `:=`, `defer` as Go-style only guess | No `:=` token in lexer enum; `defer` exists (cleanup + borrow release idiom) |
| Closures capturing locals, tuples, `loop {}`, `panic()` | Absent (no tokens/nodes): function pointers + explicit context, structs/dual-return, `while(true)`-style loops (`for` forever form in spec), `assert`/throw paths |
| Invented stdlib (`std::io`, `fmt.Println`, `malloc/free` bare names) | IDEKA's own: `#import <standard.idk>; using standard::io::console; println(…);`, allocators `fmalloc/ffree` via runtime — grep [`stdlib-reference.md`](stdlib-reference.md) first, always |
| `Alloc.*` effect family, `vector` bare keyword | `Mem.*` registered (`ieffects_table.idk`, D5); `vector` token has no parser consumer (D4) |

## When the API/feature you need is missing

Fallback ladder, in order — stop at the first rung that works, and say which
you used:
1. **Grep the catalogs:** `stdlib-reference.md`, the 5,226-line stdlib doc,
   the module's own header. (Most "missing" APIs are named differently.)
2. **Neighbour patterns:** implement it in the module's existing style
   (effect tags, `#ifdef` platform splits) + a `tests/*.idk`.
3. **FFI:** `extern def !!name(…) -> T;` + link (`ilink -l`), or translate
   headers with `scripts/cit.py` and review its `CIT_MANUAL_REVIEW_COND` blocks.
4. **Compiler bug / spec gap:** minimal repro → stage-isolate → fix in the
   owning pass (internals file invariants) → bootstrap fixed point. Never
   silently work around in user code without flagging it.

## Unstable / evolving features

- Check the tag before using: `[EVOLVING]` areas include f80/cstruct depth
  (D2/D3), async×effects rulings (D10), IPM/FPM surface (D6), bootstrap
  typer limits. Isolate such uses behind your own wrapper function so a
  syntax/semantics change touches one place.
- `[UNVERIFIED]` items (`vector`, `Alloc.*`, `-E` semantics, shadowing):
  do not write them into shipped code; if unavoidable, comment the risk
  with the drift-file ID (e.g. "D5") so a future reader can re-audit.

## Style observed in-repo (distilled; full guide `docs/style_guide.md`)

Imports → guards → `using` → grouped `const`s → declarations; Allman braces,
`{…};` blocks; `snake_case` functions/locals, `g_` globals, `PascalCase`
types, `UPPER_CASE` constants/enum members, `__init/__exit` lifecycle;
banner section comments; dense sets aligned. `--pedantic` is the enforceable
subset (warnings=errors + borrowcheck + mechanical rewrites like
`!(a & b)` → `a !& b`). Match the file you're editing over any generic rule.

## Pre-response verification checklist (run before claiming done)

- [ ] Relevant `.agents/` topic file + canonical source re-read for the touch
- [ ] `./idkc <file> --check` clean; full compile clean; binary **run**, exit 0
- [ ] `--borrowcheck` clean if pointers/heap/threads/async touched
- [ ] `--pedantic` clean for compiler/stdlib contributions
- [ ] Compiler-source changes: rebuilt tool + bootstrap fixed point (stage2≡stage3); entry tools borrowcheck-clean
- [ ] New/changed surface: `tests/*.idk` added/updated; spec + `.agents/` updated in same commit
- [ ] No invented syntax/APIs: every new identifier traced to a repo file
- [ ] Links in docs resolve; `sources.json` still valid JSON if regenerated
