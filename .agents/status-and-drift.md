# Status & Drift — Active Development Audit

Pin: branch `arena/bb9243e9-ideka`, code commit
`6e187007511cfb6dfcd1468271221805a827d47f`, IDEKA `3.0.6` (`version.idk`),
generated `2027-01-02T04:21:34Z`. Methodology + tag definitions:
[`README.md`](README.md).

## Recent-commit themes — honest limit

This checkout is a **shallow clone** (`git rev-parse --is-shallow-repository`
→ `true`; `git log --all` shows **2 commits**): the audited code commit
`6e18700` (2026-12-31, "finally eliminated the preprocessor. Now imports are
AST nodes and the compiler can reason about file boundaries", Karac V.
Thweatt) is a root import of the whole tree, followed by this docs pack.
**No 30-commit history is available locally, and none is fabricated here.**
Themes below are therefore derived from that commit message + in-source
evidence (headers, spec, tests), which is the correct evidence base for
agents. To audit real history, unshallow against upstream
`kvthweatt/IDEKA` and re-run the refresh checklist (bottom).

In-source theme evidence at the pin: loader/unit import architecture
(`iloader.idk` header), self-hosted native backends/assemblers/linkers
(`src/compiler/i*asm*`, `ilink*`, `ix86_64/iarm64/ix86_32/iarm32`), effect +
borrow + async passes as native `.idk` ports (`ieffects.idk`, `iborrow.idk`
12,821 lines, `iasync.idk`), generated test corpus (`scripts/gen_tests.idk`
header: 46,080 template-constraint programs + 700 interface configurations +
atomic cases with `.expected.txt`), IPM package manager (`src/ipm/`).

## Test-suite facts (verified by walking the tree)

| Fact | Value | Evidence |
|---|---|---|
| Top-level `tests/*.idk` | 327 files | `ls tests/*.idk \| wc -l` |
| Total `tests/**/*.idk` | 48,524 files (48,172 under `tests/generated/`, 191 MB) | `find tests -name '*.idk'` |
| Loader tests | 24 files in `tests/loader/` (segment/package/import cases, incl. negative-named `pkg_missing.idk`, `bad_arity.idk`, `stop.idk`) | `tests/loader/` listing |
| Generated suites | `tests/generated/{atomic_types,interfaces,template_constraints}` produced by running `scripts/gen_tests.idk` (comptime + `emitideka`) | `scripts/gen_tests.idk` header |
| Default runner | `scripts/run_tests.idk` (IDEKA-native): compiles+**runs** top-level `tests/*.idk` (or `examples/`), flags `--verbose/-v --keep-artifacts --compile-only --filter PATTERN --examples --help`; discovery is `dir/*.idk` non-recursive, cap `MAX_TESTS 2048` (L48, `find_test_files` L495) | `scripts/run_tests.idk` header + L48/L495 |
| Python runner | `scripts/run_tests.py` is **stale** — requires root `idkc.py` (absent) | drift D8 |
| Negative tests | Generated atomic suite includes "negative programs that must be rejected" + `.expected.txt` oracles (`gen_tests.idk` header); loader has must-fail fixtures. Top-level suite is overwhelmingly positive (compile+run+exit 0) | `gen_tests.idk`, `tests/loader/` |
| Executed in this audit? | **No** — no `idkc` binary or Python seed compiler exists in this checkout (`ls idkc` absent; no `src/compiler/v1.5.4/`; `llvmlite` not installed) | README methodology |

## Spec-vs-compiler drift table

`Topic | Docs/spec say | Compiler/source actually does | Evidence | Status`

| # | Topic | Docs say | Source does | Evidence | Status |
|---|---|---|---|---|---|
| D1 | Preprocessor existence | Spec has a full "The Preprocessor" chapter; `idkc -E` help says "Run the preprocessor and print the result"; old docs pipeline `→ build/tmp.idk` | No separate pass in native compiler: lexer runs per-file with **directives on** (`PP_*` tokens), loader replaces imports with `PP_UNIT`, parser builds `IMPORT_FILE` **AST nodes**; `-E` flag remains in `idkc.idk` arg parsing (~L2437) | `iloader.idk` header; `ilexer.idk` TokenType `PP_*` (L270-290); commit msg of `6e18700` | `[EVOLVING]` — directive *syntax* stable, implementation model changed; `-E` exact output unverified without binary → `[UNVERIFIED]` for `-E` semantics. Also `ilexer.idk` L19 still says "source must already be preprocessed text" — stale comment |
| D2 | `f80` primitive | Spec primitive-types table omits it | First-class: `DataType.F80`, width 80 (`itypesys.idk` L45/L75), x87 16-byte memory type in codegen (`icodegen.idk` L525/L647-651), literal typing float→double→f80 by decimal places (≤5 float, ≤17 double, else f80, `iparser.idk` ~L13778) | lexer `F80_KW/F80_LIT`; no word-matched test/example found | `[EVOLVING]` — implemented end-to-end, **no dedicated test found**; spec table incomplete |
| D3 | `cstruct` | Spec §Structs (L1384): "`cstruct` follows standard padding/alignment… when handling C code" | Lexer maps `cstruct`→`STRUCT` token; parser sets `NF_CSTRUCT` only when spelled `cstruct` (`iparser.idk` L20873); codegen applies C alignment rules (`icodegen.idk` L1967) | Used in stdlib (`math.idk` `cstruct POINT`); no test/example hit | `[EVOLVING]` — implemented + spec'd, no dedicated test found |
| D4 | `vector` keyword | Spec keyword list has `vectorcall` only | Lexer tokenizes bare `vector` → `TokenType.VECTOR` (`ilexer.idk` L893-895) but **no parser consumer found** (`grep TokenType.VECTOR src/compiler/iparser.idk` → only `VECTORCALL` in `is_calling_conv` L993) | lexer vs parser grep | `[UNVERIFIED]` — token exists, grammar use unconfirmed; do not write bare `vector` |
| D5 | Effect family name `Alloc` | `docs/effect_system.md`: "There is no separate allocation family… everything lives under `Mem`" | Builtin table registers only `Mem.*` (`ieffects_table.idk` `er_register_builtins`), **but** `examples/effect.idk` uses `Alloc`, `Alloc.Heap`, `Alloc.Virtual` throughout (L14-16, L42-45+) with no `effect Alloc` declaration found | `ieffects_table.idk`; `effect_system.md` ~L110-125; `examples/effect.idk` | `[UNVERIFIED]` — whether `*Alloc.*` origin annotations auto-register or the example is stale needs compiler/author confirmation. Use `Mem.*` (both documented + registered) |
| D6 | `#package` location | Spec §Importing with `#package`: packages from "local FPM registry… `.fpm\packages`" | No `.fpm/` dir exists; IPM store is `.ipm/` (`IPM_ROOT` default `$IDEKA_SRCDIR/.ipm`, `ipm_main.idk` L18/L85; `.ipm/packages/{fhf,gzip,sqlite,test-pack}` present); loader test `tests/loader/pkg.idk` uses `#package lp;` | spec vs `src/ipm/*`, tree listing | `[EVOLVING]` — FPM→IPM rename mid-flight; `.ipm` is current on disk `[LEGACY-FLUX]` for `.fpm` naming |
| D7 | Trait has **two** grammars | Older summaries (incl. prior version of this pack) describe one trait form | (a) **Union type-trait:** `MyUnion trait { foo(MyUnion,) -> T; };` existence+use checks (`itypetrait.idk` header); (b) **Object trait:** `object trait Connectable { def connect() -> bool; };` required methods — parser *rejects* bare `trait Name` ("A trait must be declared 'object trait Name'…", `iparser.idk` error strings) | `itypetrait.idk` header; `tests/gen_tests.idk` L237-238; NodeKinds `TRAIT_DEF`, `TYPE_TRAIT_DEF`, `TYPE_TRAIT_REQ` (`iast.idk`) | `[STABLE-cov]` both forms (generated interface suite uses (b); union form in `itypetrait.idk` + tests) — semantics in type-system file |
| D8 | Python-era docs/tooling | `docs/Compiler/compiler_architecture.md` (`.ll`→clang, `f*.py`), `project_structure.md`, `scripts/readme.md` (`flsp.py`), `scripts/run_tests.py` (needs `idkc.py`), `docs/Compiler/what_works.md` (compt/super unchecked), `pyproject.toml` (`llvmlite`, pytest) | None of those files' subjects exist in the native tree (no `idkc.py`, no `src/compiler/v1.5.4`, no clang pipeline in `idkc.idk` usage) | tree walk; `idkc.idk` usage L83-103 | `[DEPRECATED]` as references — historical only. `what_works.md` checkboxes contradict current spec keyword list (`comptime` present) |
| D9 | Example `effect_2.idk` | `readme.md`: examples are "battle-tested" | File contains a speculative section (`/// # unsafe { … }` with undefined `rdata`, placeholder comment lines) after the real code | `examples/effect_2.idk` | `[UNVERIFIED]` as a whole file — do not copy its second half; `effect.idk` is the effect example |
| D10 | Async×effects semantics | `docs/async_reference.md` + spec present rules | `examples/async_effects.idk` header states its SHOULD PASS/FAIL/UNDEFINED marks are the *author-of-the-example's reading*, "not a statement of what the compiler does", with cases awaiting ruling | `examples/async_effects.idk` L1-25 | `[EVOLVING]` — async+effects interaction partially undecided in-source |
| D11 | Keyword list completeness | Spec end-matter keyword list | Lexer `keyword_type` (L416-1108) additionally recognizes `f80`, `cstruct` (→STRUCT), `idkvm` (→IDEKAVM), `vector` (→VECTOR, see D4), `emitideka`, `lext` — several absent from spec list | extraction in grammar file | `[EVOLVING]` — spec list is a subset; lexer table is authoritative for spelling |
| D12 | `examples/default_params.idk` | Example prints success branches for `x == 6` / `x == 7` | `foo()` defaults (5,2) sum to 7, so the `x == 6` branch is unreachable and its message wrong if read as output | `examples/default_params.idk` | `[STABLE-cov]` for the *feature* (default params parse `iparser`), example's first branch is dead — cosmetic drift, harmless |

## Legacy Flux → IDEKA migration map

Verified leftovers (`grep -ri flux` over sources/docs, excluding `.agents/`):
only 5 files mention Flux at all — `readme.md`, `docs/showcase.md`,
`docs/operator_reference.md`, `src/stdlib/discord.idk`, `tools/idksite.idk`.
Plus the `.fx` artifact below. `ib.fx`/`a.fx` hits in `iasm*.idk` are
fixup-array *field names* (relocation fixups), not Flux — do not "rename" blindly.

| Old `[LEGACY-FLUX]` | Current | Evidence |
|---|---|---|
| `.fx` source extension; `#import <standard.fx>;` | `.idk`; `<standard.idk>` | `tests/reflect.f` (sole `.fx` file in tree — Flux-era test artifact, imports `<standard.fx>`, uses `$Colors.RED` vs members `Red/Green/Blue`) `[LEGACY-FLUX]` |
| Language/binary lineage "Flux" | IDEKA (`idkc`, `idkvm`, `iasm`, `ilink`, `ilsp`, `irepl`) | `readme.md` L97; `docs/showcase.md` L857: "Flux name and `.fx` extension are retired, and some names inside the compiler still carry it and will follow in upcoming patches" |
| FPM (package mgr name, `.fpm\packages`) | IPM (`src/ipm/`, `.ipm/`, `ipm.lock`, `package.idk`) — note both names still live: `src/stdlib/fpm/fpm.idk` + `compiler.fpm.package()` + `docs/ipm.md` | drift D6; `ipm_main.idk` header |
| Python-compiler file names (`flexer.py`, `fparser.py`, `fc.py`, `idkc.py`, `flsp.py`) in comments/docs only | Native ports (`ilexer.idk`, `iparser.idk`, `icodegen.idk`, `idkc.idk`, `igsp`→`ilsp` in `src/lsp/`) — headers say "(port of X.py)" as provenance | file headers throughout `src/compiler/`; `ierrors.idk` "port of ferrors.py" comments |
| `fluxspl.org` doc links | `idekaspl.org` (installer/IDE) + GitHub | `docs/operator_reference.md` header links; `readme.md` |

## Known fragile / incomplete areas (exact current state, no placeholders)

- **Bootstrap passes:** `icheck.idk`/`ityper.idk` self-describe as "bootstrap" type checking ("The base compiler has no general type check. Its only type rules are the template constraints…" — `icheck.idk` header). Many type rules live in the parser (`iparser.idk`, 28,566 lines) instead. `[EVOLVING]`
- **Parser is bootstrap skeleton:** `iparser.idk` header: "bootstrap skeleton… What is implemented:" list — read it before assuming a construct is rejected vs unimplemented. `[EVOLVING]`
- **`i_llvmir.idk`** is the stage-1 bootstrap LLVM-IR builder (port of the Python `llvmlite` subset). Default chain emits native asm via iasm/ilink (a64 backend per `usage()` uses system `as`/`ld`). New work should not extend through `i_llvmir.idk` without checking `ibackend.idk`. `[DEPRECATED]` for new pipeline work
- **`config/IDEKA_config.cfg`** contains a self-marked DEPRECATED `input/output` block and Python-era defaults (32-bit, big-endian `default_endianness = 1`); CLI flags + `compiler.target` are authoritative per-compile. `[DEPRECATED]` keys
- **Generated-test execution gap:** 48,172 generated programs exist, but the default runner only discovers top-level `tests/*.idk` (327, cap 2048) — how generated suites are invoked in CI is not documented in-tree beyond `gen_tests.idk`'s header (compile+run the generator = atomic check). `[UNVERIFIED]` invocation path for template/interface generated batches
- **`scripts/ilsp.py`** exists beside native `src/lsp/` server — which is canonical for editor users is not stated in either header beyond the native server's completeness (hover/completion/definition/references/signatureHelp/diagnostics in `ilsp_server.idk`). Prefer native; `[UNVERIFIED]` for `ilsp.py` currency

## Refresh checklist (future agent, after pulling new commits)

1. Re-pin: `git rev-parse HEAD`, branch, `version.idk`, UTC timestamp; update README pinning table + `sources.json` (`commit_sha`, `generated_at`, `ref`) in the same commit.
2. Unshallow if possible (`git fetch --unshallow`) and replace the "2 commits" limit above with real `-30` themes; keep the no-fabrication rule.
3. Re-extract lexer truth: `keyword_type` literals + `TokenType` enum in `ilexer.idk`; diff against grammar file's keyword table (watch D11-style additions like `f80`).
4. Re-extract `ieffects_table.idk` builtins/tags; resolve or re-flag the `Alloc` question (D5) if the table/examples changed.
5. Recount: `ls tests/*.idk | wc -l`, `find tests -name '*.idk' | wc -l`, stdlib file count; regenerate `stdlib-reference.md` with the documented extraction method (script logic lives in that file's header note — re-run an equivalent walk).
6. Re-check every `[UNVERIFIED]`/`[SPEC-ONLY]` item below/sections: `vector` token consumer (D4), `-E` semantics (D1), `ilsp.py` (above), generated-suite invocation.
7. If a compiler binary is available: run `./bootstrap.sh`, then `scripts/run_tests.idk` (top-level) and record pass/fail counts here — promoting `[STABLE-cov]` claims to executed `[STABLE]` only with that evidence.
8. Validate: `python3 -m json.tool .agents/sources.json`, relative-link sweep over `.agents/*.md`, and this folder's "no placeholder" scan (feature-absence statements must stay exact, never stub text).
