# 01 — Repository Map

> Rule: file *headers* in `src/compiler/*.idk` are accurate one-paragraph
> module docs — read the top ~15 lines of a file before editing it. Paths are
> repo-root-relative. Counts at pack creation.

## Root — tool entry points & project files

| Path | What it is |
|---|---|
| `idkc.idk` (129 KB) | **Compiler entry point.** `module IDEKA_MEP { … }` imports every frontend/codegen module; its `usage()` is the authoritative `idkc` flag list. Full chain writes `build/<name>/<name>.s`, assembles `.o`, links. |
| `idkvm_main.idk` | Standalone IDKVM runner: `idkvm <program.ivm|.idkb>` (+ `-o` convert, `--compile/--decompile/--inspect/--strings`). VM lib is `src/compiler/idkvm.idk`. |
| `iasm_main.idk` | Standalone assembler entry (`iasm --encode <file.s>` = hex per instruction; unit check vs `llvm-mc --show-encoding`). Libs in `src/compiler/iasm*.idk`. |
| `ilink_main.idk` | Standalone linker: `ilink [-t elf\|pe\|macho] [-o out] [-e entry] [-l lib]… [-L dir]… obj…`. Libs `src/compiler/ilink*.idk`. |
| `irepl.idk` | REPL entry: wraps input in a `comptime` block, compiles via IDKVM codegen, runs on persistent VM. Core: `src/repl/irepl_core.idk`. |
| `ilsp_main.idk` | LSP server entry (`ilsp [--srcdir DIR]`, stdio/LSP for `.idk`). Server: `src/lsp/ilsp_*.idk`. |
| `# build { … };` tails | Entry files end with a build block, e.g. `# build { #[entrypoint] = this, #[name] = "ilsp" };` — module/build-tag system, spec §Modules. |
| `version.idk` | `IDEKA_COMPILER_VERSION` / `…_NAME` / `…_RELEASE_DATE` constants. |
| `helloworld.ivm`, `test.idk` | Sample VM program / sample source (comptime demo). |
| `bootstrap.sh` / `.bat`, `bootstrap_nbc.bat` | 3-stage self-build (stage2≡stage3 check) + iasm/ilink; `nbc` = no-bundled-compiler Windows variant. → [`09`](09-build-test-develop.md) |
| `pyproject.toml`, `pytest.ini` | **Legacy Python-compiler packaging** (`llvmlite`, pytest, `[project.scripts] IDEKA=…`). Treat as stale for the native toolchain — [`13`](13-sources-and-stale-docs.md). |
| `config/` | `IDEKA_config.cfg` (read by `iconfig.idk`; note its own DEPRECATED `input/output` keys), `IDEKA_logging.json`, `cit.cfg`, `IDEKA_config.py.cfg` (Python-era). Verify before relying. |
| `.ipm/` | Package-manager state (`installed.json`, `registry.json`, `sources.json`, `packages/`, `source-cache.json`). Machine state — don't hand-edit as source. |
| `cacert.pem`, `LICENSE`, `SECURITY.md`, `resources/` | Cert bundle, license, security note, misc assets. |

## `src/compiler/` — the self-hosted compiler (47 `.idk`)

Pipeline order (current native chain — **not** the old `.ll`+clang pipeline in
stale docs): loader/preprocessor → lexer → parser/AST → DCE → type/effect/
borrow/async passes → SSA codegen via backend → `.s` → iasm → `.o` → ilink → binary.

| Group | Files (role from their headers) |
|---|---|
| Language core | `IDEKA_language_core.idk` — "language expressed in terms of itself"; must be first import in `idkc.idk`, goal is shrinking built-in keywords |
| Loader/front | `iloader.idk` (files+imports → tokens, `PP_*` directive tokens), `ilexer.idk` (tokenizer), `isrcmap.idk` (token/node → file:line for all diagnostics/LSP/borrowcheck), `isupport.idk` (byte buffers, int vectors, symtabs, paths — shared plumbing) |
| AST/parser | `iast.idk` (one shared `Node` struct, `NodeKind` enum — port of `iast.py`), `iparser.idk` (recursive-descent + precedence climbing; bootstrap skeleton — check its "implemented" list) |
| Middle passes | `idce.idk` (dead-code elimination, runs before checker/codegen), `icheck.idk` (type-check pass), `ityper.idk` (expression typer → `TypeSpec`), `itypesys.idk` (type model: bit widths, infer, mangling), `iunused.idk` (unused-var warnings), `ipedantic.idk` (`--pedantic` style checks + suggested rewrites) |
| Proof systems | `ieffects.idk` (effect propagation/exclusion/Pure/conflict; erased pre-codegen), `ieffects_table.idk` (**the one place** to add a built-in effect / primitive source), `iborrow.idk` (borrow checker on DCE-pruned AST; violations collected, never raised), `iasync.idk` (async lowering after parse+DCE, uses borrow analysis) |
| Modules/traits | `imodules.idk` (module system/build blocks), `itypetrait.idk` (traits attached to unions) |
| Codegen core | `icodegen.idk` (AST→code via backend object only), `ibackend.idk` (backend selector), `imodel.idk` (backend-independent code model), `issa.idk` (target-independent SSA structures/state) |
| Backends | `ix86_64.idk` (SysV, AT&T), `iarm64.idk` (AAPCS64, GNU syntax), `ix86_32.idk` (cdecl, SSE2), `iarm32.idk` (A32/Linux EABI, VFP) — all build `imodel` through `issa` |
| Assemblers | `iasm.idk`+`iasm_core.idk` (x86-64 AT&T core/sections/symbols), `iasm_buf.idk`, `iasm_elf.idk` (ELF64), `iasm_coff.idk` (PE/COFF), `iasm_macho.idk` (Mach-O 64 x86-64+arm64), `iasm_a64.idk` (AArch64→ELF64 RELA), `iasm_a32.idk`/`iasm_32.idk` (A32→ELF32), `iasm_*.idk` are libraries (no `main`) |
| Linkers | `ilink.idk` (shared helpers), `ilink_elf.idk` (ELF64 x86-64, dynamic `-lc`-style), `ilink_pe.idk` (PE32+ x86-64, no SDK import libs), `ilink_pe32.idk` (PE32 i386), `ilink_elf32.idk` (static ELF32 i386/ARM), `ilink_macho.idk` (Mach-O x86-64+arm64) |
| VM/comptime | `idkvm.idk` (VM library, no main/imports — runner is `idkvm_main.idk`), `ivmcodegen.idk` (AST comptime block → IDKVM bytecode) |
| Legacy/bootstrap | `i_llvmir.idk` (LLVM-IR text builder — "bootstrap code generator, stage 1", port of the llvmlite subset Python codegen used). **Not** the current default chain; don't extend the pipeline through it without checking `idkc` backend selection first |
| Config/errors | `iconfig.idk` (reads `config/IDEKA_config.cfg` via `IDEKA_SRCDIR`), `ierrors.idk` (single renderer for all user diagnostics) |

## `src/` subtrees beyond the compiler

| Path | Contents |
|---|---|
| `src/stdlib/` | Standard library (see [`08`](08-stdlib-map.md)): `standard.idk` entry, ~71 top-level modules, `runtime/` (minimal runtime: allocators, atomics, memory, threading, ffifio, exceptions, shadowstack, sharedmemory, softfloat, timing, operators, doslib, libc32), `builtins/` (raw string/file/socket objects, default-main stub), `utility/`, `platform/wayland.idk`, `fhf/` (hotpatch framework subpackage + own `package.json`/readme), `gzip/gzip.idk`, `fpm/fpm.idk`, `package.json` |
| `src/ide/` | Praetor IDE: `praetor.idk` + `iide_core/font/font_aa/graph/lsp/lsp_draw/tg.idk`, `guide_data.idk`. Doc: `docs/praetor.md` |
| `src/lsp/` | Language server: `ilsp_server/io/main/query/text.idk` (root `ilsp_main.idk` is the entry module) |
| `src/ipm/` | Package manager (IPM): `ipm_main/manifest/resolve/fetch/store/verify/version/index/publish/ops.idk`. Doc: `docs/ipm.md` |
| `src/repl/` | `irepl_core.idk` (REPL core used by root `irepl.idk`) |

## `docs/`, `examples/`, `tests/`, `scripts/`, `tools/`, `editor-support/`

| Path | Contents — trust level |
|---|---|
| `docs/Specs/language_specification.md` | **Canonical language spec** (8,016 lines). Grep headings; TOC at top. Highest doc trust. |
| `docs/learn_IDEKA_intro.md` / `…_adept.md` | Tutorials (beginner / advanced). Good trust; verify syntax against spec/examples. |
| `docs/keyword_reference.md`, `docs/operator_reference.md` | Per-keyword / per-operator examples. Good trust. |
| `docs/effect_system.md`, `borrow_checker.md`, `async_reference.md`, `comptime_reference.md`, `interface_reference.md`, `algebraic_types.md`, `tagging_system.md`, `idkvm.md`, `idkgui.md`, `praetor.md`, `ipm.md`, `discord.idk.md`, `showcase.md`, `style_guide.md`, `readme.md` | Topical deep references. Generally good; `showcase.md` = feature-by-feature real code. |
| `docs/StandardLibrary/standard_library_v2.3.md` | Stdlib reference (5,226 lines) — **grep** for a module/function; don't guess APIs. |
| `docs/Compiler/compiler_architecture.md`, `what_works.md` | ⚠ **Stale** (Python `f*.py` compiler, `.ll`→clang pipeline, old checklists). Historical only. |
| `docs/SetupGuides/{linux,windows,macos}_setup_guide.md` | Setup paths incl. legacy Python/LLVM seed-compiler route. Prefer `bootstrap.sh`/`scripts/setup.py`/`readme.md` for the native route. |
| `examples/*.idk` (143) | Battle-tested feature demos — best syntax examples after the spec. One feature per file (e.g. `pointers.idk`, `ownership.idk`, `heap.idk`, `enum_demo.idk`, `mandelbrot*.idk`). |
| `tests/*.idk` (327) | Regression corpus. Small focused `.idk` programs (`*test*.idk`, crypto, stdlib, edge cases). Behaviour oracle. |
| `scripts/` | `setup.py` (current setup wizard), `cit.py` (C→IDEKA translator), `docgen.py`, `ilsp.py` (legacy LSP shim?), `run_tests.py` ⚠ stale (expects `idkc.py`), `run_tests.idk`/`gen_tests.idk`, `ast_hist.py`/`lang_hist.py`/`manual_va.py`/`migrate_*.py` (maintenance utilities), `readme.md` ⚠ stale (`flsp.py`/`fparser.py` names) |
| `tools/` | `idkc_install.idk`, `idkpkg.idk`, `idksite.idk`, `ipm.idk`, `ship.idk` (tooling written in IDEKA), `site/default.php.tpl` |
| `editor-support/` | VS Code (`IDEKA.IDEKA.lang-1.0.0/` grammar+config), Sublime, Notepad++ language files. Syntax files are a quick keyword/operator cross-check. |

## "Where do I find X?" — instant lookup

| Looking for… | Go to |
|---|---|
| Is this syntax valid / what does it mean? | spec heading (grep) → closest `examples/<feature>.idk` → compile `--check` |
| Keyword/operator/tokens | [`04`](04-keywords-operators.md) → spec end-matter lists → `src/compiler/ilexer.idk` |
| A built-in effect name or primitive source | `src/compiler/ieffects_table.idk`, then `docs/effect_system.md` |
| Why borrowcheck flagged something | `docs/borrow_checker.md` §Fixing + `src/compiler/iborrow.idk` |
| A stdlib function signature | `docs/StandardLibrary/standard_library_v2.3.md` (grep) → `src/stdlib/<mod>.idk` header/source |
| Which backend/arch/ABI combo compiles my file | `idkc.idk` `usage()` + arg parsing; [`07`](07-compiler-toolchain.md) |
| How modules/build blocks work | spec §Modules and Build Blocks → `src/compiler/imodules.idk` → `# build` tails of root mains |
| A compiler pass's contract | top ~15 lines of its `src/compiler/*.idk` file |
| Build outputs / where binaries land | `build/<program>/<program>.s` (+ `.o`, binary); bootstrap copies tools to repo root — [`09`](09-build-test-develop.md) |
