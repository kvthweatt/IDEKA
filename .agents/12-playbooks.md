# 12 — Task Playbooks

Step recipes. Each: read → do → verify. Cross-refs: [`09`](09-build-test-develop.md) build/test,
[`07`](07-compiler-toolchain.md) toolchain, [`10`](10-do-dont-pitfalls.md) traps.

## P1 — Write a new IDEKA program

1. Read [`02`](02-language-core.md) + [`10`](10-do-dont-pitfalls.md); find nearest `examples/*.idk`, copy its skeleton.
2. Start from helloworld shape (`#import <standard.idk>;` + `using standard::io::console;` + `def main() -> int`).
3. Declare exact types; heap only where needed (`heap`/stdlib allocators); release with `defer ffree`/ `(void)`.
4. Verify loop: `./idkc prog.idk --check` → `./idkc prog.idk` → run `build/prog/prog`. Add `--borrowcheck` if memory-heavy, `--pedantic` before done.
5. Async needed? Statement/init/RHS placement + `<threading.idk>` + `--borrowcheck` (§06) — never `await`.

## P2 — Add a stdlib module or function

1. Read [`08`](08-stdlib-map.md); open the nearest sibling module's header + its doc entry (`docs/StandardLibrary/…`, grep).
2. Mirror its guard/import/namespace/effect-tag conventions; platform split via `#ifdef` sibling files.
3. Implement in `src/stdlib/<mod>.idk` (**not** `standard.idk` — do-not-modify).
4. Add `tests/<mod>_test.idk` (P6) + doc entry in `standard_library_v2.3.md`.
5. Verify: compile a consumer using it (`--check`, full, run), `--pedantic` clean, `--borrowcheck` if it allocates.

## P3 — Fix a compiler bug

1. Minimal repro file first (shrink from `tests/`; one feature, exit-code oracle).
2. Stage-isolate: `-E/--lex/--parse/--dump/--check` ([`09`](09-build-test-develop.md)); map stage→file via [`01`](01-repo-map.md)/[`07`](07-compiler-toolchain.md); read that file's header + code.
3. Fix inside the responsible pass in `src/compiler/*.idk`, mirroring neighbouring patterns (no regex hacks — author rule, [`10`](10-do-dont-pitfalls.md)).
4. Rebuild tool (`./idkc idkc.idk` or `bootstrap.sh` for full fixed-point), repro now passes, nearest `tests/` neighbours pass, `--pedantic` clean.
5. If behaviour/spec changed: update spec + topic doc + this pack (P8).

## P4 — Add/extend a language feature (keyword/operator/type)

1. Spec first: find/create the spec section; check `ilexer` token, `iast` node, `iparser` grammar, `itypesys/ityper/icheck`, `idce`, effects primitives (`ieffects_table.idk`), borrow implications (`iborrow.idk`) — a feature touching one pass only is usually incomplete.
2. Codegen: `icodegen` via `imodel/issa` → **all backends** (`ix86_64/iarm64/ix86_32/iarm32`) + assembler/linker implications (`iasm*`/`ilink*`) as needed. Cross-compile matrix-check: `--arch x86_64|arm64|x86_32|arm32 --abi sysv|win64|win32` combos that apply.
3. Tests per surface (`tests/*<feature>*.idk`), example if user-facing, spec + keyword/operator refs + `.agents/04`/`02`/`03` updates.
4. Full bootstrap fixed-point (stage2≡stage3) + `--pedantic` + borrowcheck-clean entry tools. This is the biggest playbook — scope honestly.

## P5 — Add a built-in effect / primitive source

1. Read `docs/effect_system.md` (hierarchy + operators) and `src/compiler/ieffects_table.idk` (the *only* place for built-in labels/primitive introductions — it's call-only data).
2. Add label/family + the constructs that introduce it; implications/conflicts/Pure interactions if any.
3. Verify with a two-function exclusion example + `--egraph`; add `tests/*effect*.idk`; update effect doc + [`06`](06-effects-borrow-async-comptime.md) family list.

## P6 — Write a test or example

1. Copy the closest `tests/*.idk`/`examples/*.idk` (naming: `<feature>_test.idk` / feature demo name).
2. One behaviour per file; success = exit 0 (+ printed marker in-tree idiom); failure cases assert via exit code/printed FAIL string like neighbours.
3. Run: `./idkc tests/<x>.idk && ./build/<x>/<x>` (note: `scripts/run_tests.py` is stale — [`09`](09-build-test-develop.md)). Examples: same, from `examples/`.

## P7 — Fix a borrowcheck violation

1. Re-run `--borrowcheck-warn` to list all sites; open `docs/borrow_checker.md` §Fixing + the alias that fired.
2. Cheapest correct fix, in order: missing release → `defer ffree((byte*)~p);`; ownership confusion → add tie `~` at the transfer (not everywhere); owning struct member overwritten/leaked → tie the member or `(void)owning;`; custom allocator invisible → tag it `Mem.*.Allocator/Deallocator` (P5 rules); async claim → fix footprint/tag relations (§06).
3. Re-run `--borrowcheck` (errors) → `--pedantic`. Never silence via `-warn` in committed code.

## P8 — Documentation change (incl. keeping this pack honest)

1. Spec is canonical for language behaviour — edit `docs/Specs/language_specification.md` section (grep TOC), then topical refs (`keyword_reference.md` etc.).
2. Sync `.agents/` topic file (short, linked, no new unverified claims) + `context.json` if flags/counts changed.
3. Never revive stale facts (`.py` pipeline, `idkc.py`, `.ll`+clang) — if a doc contradicts code, code wins and the doc gets fixed or flagged in [`13`](13-sources-and-stale-docs.md).

## P9 — Package with IPM/FPM

Read `docs/ipm.md` + `src/ipm/ipm_main.idk` headers first (manifest/resolve/fetch/store/verify/publish), `.ipm/` is tool state. `src/stdlib/fpm/fpm.idk` + `compiler.fpm.package()` are the comptime/programmatic faces. Verify against current `ipm_*` sources — package tooling is still growing.
