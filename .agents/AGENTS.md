# AGENTS.md — IDEKA Router (read this first)

> You are working in **IDEKA** (v3.0.6 "Gracious Guillotine - Phantom" per
> `version.idk`), a self-hosted systems programming language: the compiler is
> written in IDEKA itself, with its own assembler/linker and a built-in
> compile-time VM. This pack lives in `.agents/`; this file is the entry point.
> **Read the one topic file your task needs before editing** (routing table
> below), then verify against the canonical source it names.

## The 30-second mental model

IDEKA = "write what you intend": **you describe data exactly** (bit width,
alignment, endianness are *in the type*), **canonicalised behaviour is proven
by the compiler** (effects, interfaces, optional borrow checker — all erased,
zero runtime cost), and **nothing hidden is injected** (no GC, no giant
runtime, no token macros — every `.idk` file parses the same way). Systems /
reverse-engineering is the primary audience. Full picture: [`00-overview.md`](00-overview.md).

```idk
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    println("Hello World!");
    -> 0;
};
```
← canonical hello-world: `examples/helloworld.idk`. `idkc examples/helloworld.idk`
then run `build/helloworld/helloworld`.

## Hard rules (violating these is the #1 cause of wrong AI-generated IDEKA)

1. **Operators are NOT C.** `&`=logical AND, `` `& ``=bitwise AND, `^`=power
   (NOT xor — use `^|` logical / `` `^| `` bitwise), `!==`=not-equal.
   **`!=` is not-assign** (`x != y;` ≡ `x = !y;`), never a comparison.
   Address-of is `@x`, never `&x`. Full tables: [`04-keywords-operators.md`](04-keywords-operators.md).
2. **Functions look like** `def name(args) -> RetType { ... };` — trailing
   `# effect {...}` goes *after* the body close-brace, before `;`. Return with
   `return expr;` **or** the return-arrow `-> expr;` (both occur in-tree).
3. **No assignment inside conditions. No keywords as identifiers**
   (`int data;` is illegal — keywords are reserved).
4. **Types are exact.** `data{32:64} as u32;`, endianness types `be32`/`le16`/
   `u64`/`le64`. Byte-splitting is a cast — `(byte[8])(u64)x` — not shift/mask
   loops. Verify with `sizeof/alignof/endianof/typeof`.
5. **Stack by default, heap is explicit** (`heap` keyword or `fmalloc()`).
   Loop-local declarations get a *new slot each iteration*.
6. **Ownership `~` (tie) is opt-in precision, not mandatory.** The borrow
   checker (`--borrowcheck`) works with zero annotations and sharpens with
   ties / allocator effect-tags / `defer ffree(...)`.
7. **No `await`, no token-pasting macros.** Async is colourless (see
   [`06`](06-effects-borrow-async-comptime.md)); codegen-at-build-time is
   `comptime`/`emitideka` in the IDKVM.
8. **Trust code > spec > examples/tests > topical docs > this pack > old docs.**
   Several bundled docs describe the retired Python compiler (`f*.py`,
   `idkc.py`, `.ll`+clang pipeline). Never cite them for current behaviour:
   [`13-sources-and-stale-docs.md`](13-sources-and-stale-docs.md).
9. **Compiler changes require the self-host loop:** fix in `src/compiler/*.idk`,
   rebuild 3 stages (`bootstrap.sh`), stage2≡stage3 byte-identical, then test.
   Never hand-edit binaries or `build/` output. [`09`](09-build-test-develop.md), playbook P3/P4.
10. **Don't invent syntax or stdlib APIs.** Grep `examples/`, `tests/`, the
    spec heading, or the stdlib header first. If unsure, compile a minimal
    file with `--check` instead of guessing.

## Routing table — read this before your task

| Your task | Read first | Canonical source to verify in |
|---|---|---|
| Understand IDEKA / status / philosophy | [`00-overview.md`](00-overview.md) | `readme.md`, `about.md`, spec §IDEKA |
| Find anything in the repo | [`01-repo-map.md`](01-repo-map.md) | the tree itself (`ls`, file headers) |
| Write/edit any `.idk` program | [`02-language-core.md`](02-language-core.md) + [`10-do-dont-pitfalls.md`](10-do-dont-pitfalls.md) | `examples/*.idk`, spec |
| Types, pointers, arrays, bit tricks, heap | [`03-types-pointers-memory.md`](03-types-pointers-memory.md) | spec §Declaring Types; `examples/pointers.idk`, `ownership.idk`, `heap.idk` |
| "Is X a keyword/operator? precedence?" | [`04-keywords-operators.md`](04-keywords-operators.md) | spec Keyword list + Operator list (end of spec) |
| struct/object/interface/trait/template/module work | [`05-objects-interfaces-templates.md`](05-objects-interfaces-templates.md) | `docs/interface_reference.md`, spec §Objects |
| Effects, borrow checker, async, comptime | [`06-effects-borrow-async-comptime.md`](06-effects-borrow-async-comptime.md) | `docs/effect_system.md`, `docs/borrow_checker.md`, `docs/async_reference.md`, `docs/comptime_reference.md` |
| Compiler internals, backends, flags | [`07-compiler-toolchain.md`](07-compiler-toolchain.md) | `src/compiler/*.idk` headers; `idkc.idk` `usage()` |
| Use/add stdlib code | [`08-stdlib-map.md`](08-stdlib-map.md) | `src/stdlib/<mod>.idk` header + `docs/StandardLibrary/standard_library_v2.3.md` (grep it) |
| Build, bootstrap, run tests, debug a compile | [`09-build-test-develop.md`](09-build-test-develop.md) | `bootstrap.sh`, `scripts/setup.py`, `idkc.idk` usage |
| Style / naming / formatting | [`11-style.md`](11-style.md) | `docs/style_guide.md` (full) |
| Step-by-step recipe for a task | [`12-playbooks.md`](12-playbooks.md) | the playbook's linked sources |
| Docs seem to contradict the code | [`13-sources-and-stale-docs.md`](13-sources-and-stale-docs.md) | precedence ladder there; code wins |
| Term definition | [`glossary.md`](glossary.md) | spec (linked per term) |

## Everyday commands (native compiler, from repo root)

```bash
export IDEKA_SRCDIR="$PWD"            # so idkc finds src/stdlib + config/
./idkc examples/helloworld.idk        # full chain -> build/helloworld/helloworld
./build/helloworld/helloworld

./idkc file.idk --check               # frontend only: preprocess+lex+parse+typecheck
./idkc file.idk -E                    # preprocessor output only
./idkc file.idk --lex|--parse|--dump  # stop after that stage (debugging)
./idkc file.idk --borrowcheck         # opt-in memory/async proof (errors)
./idkc file.idk --pedantic            # warnings=errors + borrowcheck + style checks
./idkc file.idk --egraph              # effect call-graph, then stop
./idkc file.idk -o outname            # choose output binary name
./idkc --help                          # (usage printed by idkc.idk usage())
```

First-time bootstrap (needs a seed `idkc`): `./bootstrap.sh` — 3-stage
self-build with byte-identical stage2/stage3 check, then `./iasm`, `./ilink`.
From-scratch setup wizard: `python3 scripts/setup.py`. Details + platform
notes: [`09-build-test-develop.md`](09-build-test-develop.md).
⚠ `scripts/run_tests.py` is **stale** (expects a retired `idkc.py`); compile
single tests with `./idkc tests/<x>.idk` until it's repaired — see §9 there.

## Repo in one paragraph

Root `*_main.idk`/`idkc.idk`/`irepl.idk` are tool entry points (each a
`module … { … };` + trailing `# build { #[entrypoint]=this, #[name]=… };`).
`src/compiler/` (47 `.idk`) is frontend→SSA backends (x86_64/a64/x86_32/a32)→
assemblers→linkers (ELF/PE/Mach-O) + effects/borrow/async/VM. `src/stdlib/`
(71 top-level `.idk` + subpkgs) is imported as `<name.idk>` after
`#import <standard.idk>;`. `src/ide/`=Praetor IDE, `src/lsp/`=language server,
`src/ipm/`=package manager, `src/repl/`=REPL core. `examples/` (143) +
`tests/` (327) `.idk` files are the behaviour corpus. `docs/` holds the spec
and references (some stale — §13). Full annotated map: [`01-repo-map.md`](01-repo-map.md).

## Verification loop (always, before claiming done)

1. Re-read the relevant `.agents/` file + canonical source for what you touched.
2. Compile the smallest affected program: `./idkc <file>.idk --check`, then full.
3. Run the produced binary; success in-tree idiom is exit code 0 / printed marker.
4. If compiler/stdlib changed: re-bootstrap (or at least rebuild the tool),
   and run the nearest `tests/*.idk` / `examples/*.idk` neighbours.
5. Update `.agents/` + spec/docs in the same change if surface changed.
