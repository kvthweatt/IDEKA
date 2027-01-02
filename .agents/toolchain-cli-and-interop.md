# Toolchain, CLI & C Interop

Truth: `idkc.idk` `usage()` (L75+) + arg parsing, `idkvm_main.idk` usage,
`ilink_main.idk` header, `src/ipm/ipm_main.idk` header (L1-18),
`scripts/cit.py` header, `src/lsp/ilsp_server.idk` capabilities (L1030+),
`bootstrap.sh`, `scripts/setup.py` header.

## Environment & bootstrapping `[STABLE]`

- **Installer path (end users):** idekaspl.org/downloads — compiler + VM +
  Praetor + stdlib, no Python/LLVM needed; Windows/Linux x86-64 & ARM64; no
  macOS installer yet (`readme.md`). Browser IDE: idekaspl.org/ide.
- **From source:** seed compiler required for `bootstrap.sh`;
  `scripts/setup.py` is the full wizard (Python+`llvmlite` venv/LLVM or
  MSVC pieces per-OS, `IDEKA_SRCDIR`, seed-compiler copy-in **only if
  missing**, stage1→2→3, cleanup). Python 3.10+ (3.13+ recommended) is a
  *seed-only* requirement; legacy manual route in `docs/SetupGuides/` copies
  `src/compiler/v1.5.4/…` — **that directory does not exist in this checkout**
  (no Python seed compiler ships here), so on a fresh clone of this tree use
  an installer/seed `idkc` or `setup.py`'s own flow and verify paths.
- **Bootstrap (`bootstrap.sh` / `.bat` / `_nbc.bat`):** stage1 seed→
  stage2→stage3 with **byte-identical stage2≡stage3 check** (`cmp`/`fc /b`),
  then `iasm` (stage 4/5… script numbering: assembler then linker), copies
  `idkc`, `idkvm`, `iasm`, `ilink` to repo root. Output tree:
  `build/idkc/Linux/Release/idkc` (Windows: `build\idkc\Windows\Release\idkc.exe`).
- **Env vars (verified):** `IDEKA_SRCDIR` (stdlib/config/tool discovery —
  set it to the repo root; every compile in examples assumes it),
  `IPM_KEY`, `IPM_ROOT` (default `$IDEKA_SRCDIR/.ipm`), `IPM_CACERT`
  (default `<root>/../cacert.pem`) — `ipm_main.idk` L18.

## Compiler CLI — `idkc <input.idk> [options]` (from `usage()`, L83-103)

Default (no stage flag) = full chain: write `build/<name>/<name>.s`,
assemble to `.o`, link to binary.

| Flag | Effect |
|---|---|
| `-o <output>` | output binary name (second positional also works) |
| `-E, --preprocess` | preprocessor stage only (post-loader semantics `[UNVERIFIED]`, D1) |
| `--lex` / `--parse` / `--dump` / `--check` | stop after lexer report / bootstrap parser / AST dump / symbol+typecheck pass |
| `-v, --verbose` / `-c, --count` | detailed tokens / token-count summary |
| `--warn-as-error` | warnings fatal (`ierrors.idk` `WARN_SHOW_AS_ERROR` under pedantic) |
| `--asm-only` | emit `.s`, no object |
| `--backend <x64\|a64\|x32\|a32>` | codegen backend (x64 default: native asm + iasm + ilink; a64 per usage uses system `as`/`ld`) |
| `--arch <x86_64\|arm64\|x86_32\|arm32>` | target CPU, default host; non-host ⇒ portable baseline implied |
| `--portable` | baseline instruction set only (runs on any host CPU of that arch) |
| `--thumb` | with `--arch arm32`: Thumb-2 (Cortex-M class) |
| `--abi <sysv\|win64\|win32>` | ELF / PE32+ / PE32(+x86_32); default host (arm32+win64 unsupported — compiler errors) |
| `--egraph [file]` | effect call-graph tree (declared+carried effects), then stop |
| `--borrowcheck` / `--borrowcheck-warn` | borrow proof as errors / as warnings (compile continues) |
| `--entrypoint NAME` | borrowcheck walk root (default `FRTStartup`) |
| `--pedantic` | warnings=errors + borrowcheck on + style checks (`!(a & b)` → `a !& b`) |
| `--pedantic-rwx [N\|-N]` | pedantic + optional interactive rewrites (originals kept `*.idk.bak`), recompile; `N` first N findings, `-N` last N |
| `--shared`, `--module`, `--output` | handled in arg parsing (grep `idkc.idk`) — verify spelling there before scripting `[UNVERIFIED]` beyond presence |

No `-O` optimization levels and no `-g`/DWARF flag exist in the audited
`usage()` (see internals file). Diagnostics render via `ierrors.idk`
(colored severity, source line + suggestion) — catalog in
[`diagnostics-and-debugging.md`](diagnostics-and-debugging.md).

## VM / assembler / linker CLIs

| Tool | Usage (verified) |
|---|---|
| `idkvm` (`idkvm_main.idk`) | `idkvm <prog.ivm\|prog.idkb>` run (type by content, `IDKB` magic); `-o <out>` convert instead (lossless both ways); `--compile`, `--decompile`, `--inspect`, `--strings` |
| `iasm` (`iasm_main.idk`) | `iasm --encode <file.s>` prints one hex line per instruction (unit check vs `llvm-mc --show-encoding`); normal mode is the library chain used by `idkc` |
| `ilink` (`ilink_main.idk`) | `ilink [-t elf\|pe\|macho] [-o out] [-e entry] [-l lib]… [-L dir]… [-I interp] [-subsystem n] [-stack bytes] obj…` — ELF binds dynamically (`-l libc.so.6` style), PE imports via libraries without SDK import libs |

## Package manager — IPM (formerly FPM) `[EVOLVING]`

Commands + semantics verbatim from `src/ipm/ipm_main.idk` header/usage:
`install [package …]` (no args = `./package.idk` requirements, `ipm.lock`
when present) · `remove [--force] <name>` · `update [name]` ·
`list [--available]` · `info <name>` · `search <text>` · `lock` (write
`ipm.lock`) · `verify` · `keygen [file]` (publisher key, default
`<root>/publisher.key`) · `publish <source> [dir]` (pack+sign+upload) ·
`source add <name> <url> <registry key>` / `source remove` / `source list`.
Package spec: `<name>`, `<name>@<version>` (exact), or quoted requirement
`"name >= 1.0.0"`. Store layout under `IPM_ROOT` (`.ipm/`): `packages/`,
`registry.json`, `sources.json`, `installed.json` (see `ipm_store.idk`
header + `docs/ipm.md`). In-language faces: `#package name;` and
`compiler.fpm.package(name)` (FPM name is `[LEGACY-FLUX]`-era naming, D6).
Maturity: in-tree store has `fhf/gzip/sqlite/test-pack` packages; treat
publishing/registry behavior as `[EVOLVING]` until docs/ipm.md + sources agree on your version.

## IDE / editor / LSP `[STABLE]` server, `[EVOLVING]` IDE surface

- **LSP server `ilsp`** (`ilsp_main.idk` → `src/lsp/ilsp_server.idk`):
  stdio LSP, `ilsp [--srcdir DIR]` (fallback `IDEKA_SRCDIR` → nearest
  ancestor holding `idkc` → cwd). Capabilities (L1030): incremental sync
  (openClose, change=2, save without text), completion (triggers `.` `:`),
  hover, signatureHelp, definition, references, semantic tokens (full),
  publishDiagnostics (cleared on close). Queries in `ilsp_query.idk`
  (`lsp_definition`, `lsp_hover`, …). `scripts/ilsp.py` also exists —
  currency `[UNVERIFIED]` (drift file); prefer the native server.
- **Praetor IDE:** `src/ide/praetor.idk` + `iide_*.idk`; user guide
  `docs/praetor.md` (489 lines). Detailed feature inventory not audited
  line-by-line here `[UNVERIFIED]` — read the guide before automating it.
- **Editor support:** VS Code grammar (`editor-support/vscode/…`),
  Sublime, Notepad++ files. The VS Code/Sublime syntax files are a handy
  keyword cross-check against the lexer table.

## C interop & FFI `[STABLE]`

Declaration forms (spec §External Functions; parser-verified):
`extern def !!GetTickCount() -> DWORD;` (single-line, `!!` = no-mangle),
`extern { def foo() -> void; };` (block), comma-chained prototypes inside
extern blocks (stdlib pattern: `io.idk` L25-45 `GetStdHandle/WriteFile/…`
with per-arch `#ifdef` variants), `lext` for compiler-defined extern
symbols `[EVOLVING]` (parser/codegen present, used inside compiler
sources, no test/example hits). Calling conventions as signature keywords:
`cdecl stdcall fastcall thiscall vectorcall` (`iparser.idk` L993) — Win32
stdcall 32-bit blocks in `io.idk` are the worked example.

IDEKA ↔ C type mapping (from stdlib extern usage, not assumption):
`byte*` ↔ C string/`FILE*`-style handles (`fopen(...) -> byte*`), `void*`
generic pointer, `i32/u32/i64/u64` fixed ints, `DWORD`-style as-declared
aliases from `windows.idk`, structs laid out with **`cstruct`** for C
padding (D3). Callbacks are ordinary function pointers (`def{}*`, spec
§Callbacks). Ownership across the boundary is manual: pointers returned by
externs are `Unsafe.AlienPtr`-flavoured in the effect taxonomy; free with
the matching deallocator and tag your wrapper `Mem.*.Allocator/Deallocator`
if borrowcheck must understand it.

**`cit.py` translator** (`scripts/cit.py`): libclang-based C→IDEKA for
headers *and* bodies. Usage: `python cit.py <input.c|h> [output.idk]`
(stdout when no output). Config `cit.cfg` (searched next to the script,
then cwd `config/`): `[cit] libclang = <path>`, `[cstdlib] output_root`,
`include_roots`, `[clang] args = -x c -std=c11`. Untranslatable condition
regions are walled off with the `CIT_MANUAL_REVIEW_COND` sentinel symbol
("grep for it to find blocks needing manual review" — script header).
Requires a locatable libclang shared library + the `clang.cindex` Python
bindings; verify both before scripting batch translations.

## Format / lint / test commands (exact)

```bash
# single file (the reliable loop in this checkout until a seed binary exists):
./idkc tests/<name>.idk --check            # legality
./idkc tests/<name>.idk                    # full chain -> build/<name>/<name>
./build/<name>/<name>                      # exit 0 = pass idiom

# lint-equivalent (no formatter exists — style_guide.md by convention):
./idkc <file>.idk --pedantic                # warnings=errors + style findings w/ rewrites
./idkc <file>.idk --pedantic-rwx 5          # show first 5, optionally rewrite (*.idk.bak kept)

# full top-level suite (after bootstrap installs ./idkc):
./idkc scripts/run_tests.idk -o run_tests  # build the IDEKA-native runner
./run_tests --filter <pat>                 # substring filter; flags: -v --keep-artifacts
                                           #   --compile-only --examples --help (header)
```
`scripts/run_tests.py` is **stale** (needs absent `idkc.py`) — the native
`scripts/run_tests.idk` supersedes it; generated suites (48k files) have no
documented bulk invocation beyond `gen_tests.idk`'s own compile+run atomic
check `[UNVERIFIED]` (drift file).
