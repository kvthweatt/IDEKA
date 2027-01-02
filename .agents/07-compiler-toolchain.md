# 07 — Compiler & Toolchain

Source of truth: `src/compiler/*.idk` file headers + `idkc.idk` (`usage()` and
arg parsing). ⚠ `docs/Compiler/compiler_architecture.md` describes the retired
Python pipeline (`.ll`→clang) — do not use it for build decisions ([`13`](13-sources-and-stale-docs.md)).

## Current pipeline (native, self-hosted)

```
.idk ─► iloader (lexes each file directives-on, follows #import/#segment/#def… itself, PP_UNIT per import → IMPORT_FILE AST nodes — no separate preprocessor pass, drift D1)
     ─► ilexer ─► iparser ─► iast (Node/NodeKind)
     ─► idce (dead-code elimination)
     ─► icheck/ityper/itypesys (types) ─► ieffects (erased) ─► iborrow ─► iasync lowering
     ─► icodegen via ibackend/imodel/issa ─► backend (ix86_64 | iarm64 | ix86_32 | iarm32)
     ─► text asm  build/<name>/<name>.s
     ─► iasm (+ elf/coff/macho/a64/a32 writers) ─► .o
     ─► ilink (elf/pe/macho/elf32/pe32) ─► executable
```
Stage flags stop the chain after that stage (`-E/--lex/--parse/--dump/--check`,
see Flags) — the primary debugging tool. `IDEKA_language_core.idk` must remain
the first import in `idkc.idk`. The frontend passes are labelled "bootstrap"
ports of the old Python compiler (`iast.py`→`iast.idk` etc.) — behaviour is
defined by the `.idk` ports now; old `.py` names in comments are provenance,
not missing files. `i_llvmir.idk` (LLVM-IR text builder) is the stage-1
bootstrap codegen heritage — the default chain emits native asm via
iasm/ilink, and the `a64` backend path per `usage()` uses system `as`/`ld`;
check `ibackend.idk` selection before assuming either.

## Entry points (each: `module … {…};` + `# build { #[entrypoint]=this, #[name]=… };`)

| Tool | Entry | Library | Use |
|---|---|---|---|
| `idkc` | `idkc.idk` (`IDEKA_MEP`) | all of `src/compiler/` | Compile `.idk` (full chain by default) |
| `idkvm` | `idkvm_main.idk` | `src/compiler/idkvm.idk` | Run/convert/inspect `.ivm`/`.idkb` ([#06](06-effects-borrow-async-comptime.md)) |
| `iasm` | `iasm_main.idk` | `iasm*.idk` | Assemble text → ELF/COFF/Mach-O objects; `--encode` hex dump mode |
| `ilink` | `ilink_main.idk` | `ilink*.idk` | `ilink [-t elf\|pe\|macho] [-o out] [-e entry] [-l lib]… [-L dir]… [-I interp] obj…` |
| `irepl` | `irepl.idk` | `src/repl/irepl_core.idk` + `ivmcodegen` | Interactive VM REPL (multi-line editor; CTRL+ENTER runs) |
| `ilsp` | `ilsp_main.idk` | `src/lsp/ilsp_*.idk` | LSP server over stdio (`--srcdir DIR` or `IDEKA_SRCDIR`) |
| Praetor IDE | `src/ide/praetor.idk` | `src/ide/iide_*.idk` | Graphical IDE (own guide: `docs/praetor.md`) |
| IPM (FPM) | `src/ipm/ipm_main.idk` (+ `tools/ipm.idk`) | `src/ipm/ipm_*.idk` | Package manager; state in `.ipm/`; doc `docs/ipm.md` |
| `cit` | `scripts/cit.py` | — | C (+headers) → IDEKA translator |

`IDEKA_SRCDIR` (env) locates `src/stdlib` + `config/` for `iconfig.idk` and
tool discovery; `ilsp` falls back to nearest ancestor holding `idkc`, then cwd.

## `idkc` flags (from `idkc.idk` `usage()` — verify there, it evolves)

```
idkc <input.idk> [options]        (no stage flag = full chain: .s → .o → link)
  -o <output>                     output binary name (2nd positional also works)
  -E, --preprocess                preprocessor output only
  --lex | --parse | --dump | --check   stop after lex / parse / AST dump / typecheck
  -v, --verbose · -c, --count     detailed tokens · token-count summary
  --warn-as-error · --asm-only    warnings fatal · emit .s, no object
  --backend <x64|a64|x32|a32>     codegen backend (x64 default: native asm+iasm+ilink)
  --arch <x86_64|arm64|x86_32|arm32>  target CPU (default host; non-host ⇒ portable baseline)
  --portable                      baseline instruction set only (any host CPU runs it)
  --thumb                         --arch arm32 ⇒ Thumb-2 (Cortex-M class)
  --abi <sysv|win64|win32>        ELF / PE32+ / PE32(+x86_32) (default host)
  --egraph [file]                 effect graph tree, then stop
  --borrowcheck · --borrowcheck-warn · --entrypoint NAME
  --pedantic                      warnings=errors + borrowcheck + style rewrites suggested
  --pedantic-rwx [N|-N]           --pedantic + interactive rewrite(*.idk.bak kept)+recompile
Also handled in arg parsing (grep idkc.idk): --shared, --module, --output, --backend x32/a32 names.
```
Diagnostics all render through `ierrors.idk` with `isrcmap` positions; `--pedantic`
style findings show the line + a concrete rewrite. `--arch` cross-compiles
imply `--portable`. 32-bit combos: `x86_32`+`win32`→PE32, `arm32`→Linux EABI
(`--abi win64` unsupported with arm32 — compiler says so).

## Backends / assemblers / linkers matrix

| Target | Backend file | Assembler | Linker | Format |
|---|---|---|---|---|
| x86_64 SysV | `ix86_64.idk` | `iasm`+`iasm_elf` | `ilink_elf` (dynamic libc) | ELF64 |
| x86_64 Windows | `ix86_64.idk` | `iasm`+`iasm_coff` | `ilink_pe` (no SDK libs needed) | PE32+ |
| arm64 (Linux/macOS) | `iarm64.idk` | `iasm_a64` (ELF64 RELA) / system `as` per backend | `ilink_elf` / `ilink_macho` | ELF64/Mach-O |
| x86_64/arm64 macOS | `ix86_64`/`iarm64` | `iasm_macho` | `ilink_macho` | Mach-O 64 |
| x86_32 | `ix86_32.idk` | `iasm` 32-bit+ELF32 | `ilink_elf32` static / `ilink_pe32` DLL-importing | ELF32/PE32 |
| arm32 (A32 EABI, opt. Thumb-2) | `iarm32.idk` | `iasm_a32` | `ilink_elf32` | ELF32 |

Shared: `imodel.idk` (code model) + `issa.idk` (SSA) mean a frontend/middle
change usually lands once; a backend change must be mirrored per-arch
(playbook P4). Inline `asm` blocks (AT&T syntax) are consumed by the same
assemblers — stdlib inline asm is why a32/a64 assemblers exist.

## Configuration

`config/IDEKA_config.cfg` (`key = value ;`) read by `iconfig.idk` from
`IDEKA_SRCDIR` (or `cfg_set_dir`): OS target, pointer width, endianness
defaults, string null-termination, debug levels. ⚠ The file still contains a
self-marked DEPRECATED `input/output` block and Python-era defaults
(32-bit/big-endian) — treat flags/`compiler.target` as authoritative for a
given compile, and verify any config key in `iconfig.idk` before using it.
`config/IDEKA_config.py.cfg`, `IDEKA_logging.json`, `cit.cfg` are legacy-era.
