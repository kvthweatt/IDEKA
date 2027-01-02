# Compiler & VM Internals — Pipeline, Architecture, Contributor Guide

Truth: `src/compiler/*.idk` headers (read the top of the file you touch) +
`idkc.idk` (`usage()` L75+, arg parsing). Stale pipeline docs flagged in
[`status-and-drift.md`](status-and-drift.md) D8 — this file supersedes them.

## End-to-end pipeline (current native chain)

```
source .idk files
  │
  ├─ iloader.idk ── lexes EACH file (directives ON: PP_* tokens), follows
  │                 #import/#package/#segment…, replaces each import with a
  │                 PP_UNIT token → one LexUnit (token array) per file.
  │                 (No separate textual-preprocessor pass / tmp file — D1.)
  ├─ ilexer.idk ─── TokenType stream, per file; values in lexer arena.
  │                 Lexer object can also *stand for* loader units (iloader gives root unit).
  ├─ iparser.idk ── PP_UNIT → IMPORT_FILE AST nodes; recursive descent,
  │                 expression tiers expression()→…→primary() (L9964+).
  ├─ iast.idk ───── one shared Node struct; NodeKind enum (136 kinds, L244);
  │                 isrcmap.idk maps every token/node to file:line via one
  │                 combined text (files in load order).
  ├─ idce.idk ───── dead-code elimination (before checker/codegen);
  │                 unreachable-from-entry code does not exist downstream.
  ├─ icheck.idk ─── type-check pass (BOOTSTRAP level — header admits limits)
  │   ityper.idk ─── expression typing → TypeSpec (bootstrap, mirrors old codegen rules)
  │   itypesys.idk ─ DataType model (widths, infer_int_width, mangling)
  ├─ ieffects.idk ─ effect propagation/exclusion/conflict/boundary;
  │   +ieffects_table registry/tags. Effects ERASED after this pass.
  ├─ iborrow.idk ── borrow/async validation on DCE-pruned AST (opt-in flags;
  │                 also runs for --pedantic; entry FRTStartup default)
  ├─ iasync.idk ─── async lowering (after parse+DCE; uses borrow footprints)
  ├─ imodules.idk ─ module/build-block processing (#[requires], !+ locks…)
  ├─ ivmcodegen.idk comptime blocks → IDKVM bytecode (run during compile)
  └─ icodegen.idk ─ via ibackend.idk selector only:
        imodel.idk (code model) + issa.idk (SSA) →
        backend: ix86_64.idk | iarm64.idk | ix86_32.idk | iarm32.idk
          → text asm  build/<name>/<name>.s
          → iasm family (iasm*.idk) → .o     (a64 backend: system as/ld per usage())
          → ilink family (ilink*.idk) → executable
```
Stage flags stop the chain for debugging: `-E/--preprocess` (flag retained;
exact semantics post-loader-change `[UNVERIFIED]` D1), `--lex`, `--parse`,
`--dump`, `--check`, plus `--egraph` (stop after effect pass), `--asm-only`.

## Source map (`src/compiler/`, 47 files — responsibility per header)

| Area | Files |
|---|---|
| Language core bootstrap | `IDEKA_language_core.idk` — "language expressed in terms of itself"; **must stay first import** in `idkc.idk`; goal: shrink built-in keywords |
| Front | `iloader.idk` (directives/imports→units, `LoadError{NONE,SYNTAX,NOT_FOUND,IO,ALLOC,LEX,STOP,UNSUPPORTED}`), `ilexer.idk`, `isrcmap.idk`, `isupport.idk` (buffers/vectors/symtabs/paths) |
| AST/parse | `iast.idk` (Node/NodeKind/DataType/StorageClass/SymbolKind), `iparser.idk` (28,566 ℓ) |
| Middle | `idce.idk`, `icheck.idk`, `ityper.idk`, `itypesys.idk`, `iunused.idk` (unused-var warnings), `ipedantic.idk` (`--pedantic` style checks + rewrites) |
| Proofs | `ieffects.idk` (4,395 ℓ), `ieffects_table.idk` (115 ℓ — **only place** to register builtins/tag constructs), `iborrow.idk` (12,821 ℓ), `iasync.idk` |
| Modules/traits | `imodules.idk`, `itypetrait.idk` (union trait existence/use checks) |
| Codegen | `icodegen.idk`, `ibackend.idk` (selector), `imodel.idk`, `issa.idk` |
| Backends | `ix86_64.idk` (SysV AT&T), `iarm64.idk` (AAPCS64 GNU), `ix86_32.idk` (cdecl SSE2), `iarm32.idk` (A32 EABI VFP) — all build `imodel` through `issa` |
| Assemblers (libs, no main) | `iasm.idk`+`iasm_core.idk` (x86-64 core), `iasm_buf.idk`, `iasm_elf.idk`, `iasm_coff.idk`, `iasm_macho.idk`, `iasm_a64.idk`, `iasm_a32.idk`/`iasm_32.idk` |
| Linkers (libs) | `ilink.idk` helpers, `ilink_elf.idk`, `ilink_pe.idk`, `ilink_pe32.idk`, `ilink_elf32.idk`, `ilink_macho.idk` |
| VM | `idkvm.idk` (library, no imports of compiler), `ivmcodegen.idk` |
| Diagnostics/config | `ierrors.idk` (single renderer; SEV_ERROR/WARNING, `--warn-as-error`, `--pedantic` show-as-error), `iconfig.idk` |
| Legacy | `i_llvmir.idk` stage-1 bootstrap LLVM-IR builder `[DEPRECATED]` for new work (D8) |

Entry points (root): `idkc.idk`, `idkvm_main.idk`, `iasm_main.idk`,
`ilink_main.idk`, `irepl.idk`, `ilsp_main.idk` — each a `module …{…};` plus
`# build { #[entrypoint] = this, #[name] = "…"; };`. Tools also in
`src/ide/` (Praetor), `src/lsp/`, `src/ipm/`, `src/repl/`.

## IDKVM (bytecode VM) `[STABLE-cov]`

- **Model:** stack machine. `IDKVM_OP_COUNT 130` (`idkvm.idk` L178) —
  instruction set is stack ops, calls/frames, heap, IO/FFI (loadlib). State
  inspectable at comptime via `compiler.idkvm.stack` (`IDKC_STACK`: operand
  stack + frames with locals) and `.heap` (`IDKC_HEAP`: all allocated blocks
  with address/size/live flag; snapshot structs live in `runtime.idk`).
- **Formats:** `.ivm` text opcode files and `.idkb` binary images (magic
  `IDKB`); `idkvm` tool runs either (detected by content) and converts
  losslessly both ways. `compiler.idkvm.dump/bindump` produce them from
  comptime compilations.
- **Runtime errors (exact strings in `idkvm.idk`):** `unknown opcode N`,
  `value stack allocation failed`, `handler stack allocation failed`,
  `stack pointer: the frame is gone`, `stack pointer: index …`,
  `a pointer to a stack variable cannot be passed to native code`.
  Errors print with `idkvm:` prefix to **stdout** (the project has no stderr
  facility — `idkvm_main.idk` header).
- **Native-codegen relation:** the VM is *not* the native backend. Native
  codegen goes AST→SSA→asm→iasm→ilink; the VM executes comptime blocks,
  the REPL, and standalone `.ivm` programs. `ivmcodegen.idk` is the bridge
  (comptime AST → VM bytecode) and is bootstrap-grade like `ityper`.

## Optimization & debug info (audit result)

- Passes that always run in the native chain: DCE (`idce.idk`, pre-check).
  **No `-O<n>` optimization-level flag was found** in `idkc.idk` arg parsing
  during this audit (full flag list in toolchain file) — optimization
  beyond DCE/SSA construction is not CLI-exposed as levels. `[UNVERIFIED]`
  for any per-backend peephole behavior beyond the pass headers.
- **No DWARF/`-g` debug-info flag found** in `idkc.idk`/`icodegen.idk` grep
  — debug via stage flags (`--dump`, `--lex`…), `--egraph`, VM trace
  (`compiler.idkvm.trace`, `idkvm` tool), and `--pedantic` rewrites.

## Invariants & gotchas for modifying the compiler itself

1. **Self-host fixed point is the gate:** edit `src/compiler/*.idk` →
   rebuild (`./idkc idkc.idk` for the tool, `./bootstrap.sh` for proof) →
   stage2≡stage3 byte-identical or stop. Entry tools must stay
   `--borrowcheck`-clean (borrow doc: every entry target is).
2. **Single-home rules:** diagnostics only via `ierrors.idk`; built-in
   effects/primitive tags only via `ieffects_table.idk` (register *then* tag;
   unregistered tag = registry-build error); codegen only through
   `ibackend.idk`'s object (never call a backend directly from `icodegen`).
3. **Cross-backend completeness:** a codegen-affecting change must land in
   all applicable backends (`ix86_64/iarm64/ix86_32/iarm32` via `imodel`/`issa`)
   and assembler/linker writers as needed; cross-check with
   `--arch/--abi/--backend/--portable/--thumb` combos (toolchain file).
4. **Match the pass's own patterns.** Author rule (about.md): no cheap
   hacky fixes, no regex workarounds in compiler sources — mirror the
   neighbouring `.idk` idioms (the passes are ports of the Python originals;
   `.py` names in comments are provenance).
5. **Locations are sacred:** every token/node carries an `isrcmap` position
   in the combined-text line space; diagnostics/LSP/borrowcheck all consume
   it. Break it and every error message lies.
6. **Tests are the corpus:** add `tests/*.idk` (and generated cases via
   `scripts/gen_tests.idk` for template/interface/atomic surfaces); the
   default runner is `scripts/run_tests.idk` (top-level only, cap 2048).
