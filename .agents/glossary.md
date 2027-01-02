# Glossary — IDEKA Terms (one-liners; follow the link for the real definition)

| Term | Meaning |
|---|---|
| **attenuate / `!@`** | Weakening an effect at a boundary; `!@` = not-attenuatable (may not be weakened away). Effect system ([`06`](06-effects-borrow-async-comptime.md)) |
| **borrow checker (IBC)** | Opt-in compile-time memory/async proof (`--borrowcheck`); needs zero annotations, sharpens with ties/tags ([`06`](06-effects-borrow-async-comptime.md)) |
| **chain arrow `<-`** | `f() <- x;` passes `x` into `f(…)` — function chaining ([`02`](02-language-core.md)) |
| **codify `~$`** | Turn text back into code (inverse of stringify) ([`04`](04-keywords-operators.md)) |
| **comptime / IDKVM** | Build-time execution of IDEKA in the in-compiler VM (`comptime {…}`, `compiler.*`) ([`06`](06-effects-borrow-async-comptime.md)) |
| **`data{N:M}`** | Exact-width primitive type with alignment; endianness families `be*/le*` ([`03`](03-types-pointers-memory.md)) |
| **ditto `#"`** | Repeat the previous statement/expression (incl. parameterized in calls) ([`02`](02-language-core.md)) |
| **`emitideka`** | Comptime code generation; splices end with `}#` (exit) vs `#}` (inner brace) ([`06`](06-effects-borrow-async-comptime.md)) |
| **FPM / IPM** | Package manager names across eras (`src/ipm/`, `.ipm/` state, `docs/ipm.md`) ([`07`](07-compiler-toolchain.md)) |
| **f-string / i-string** | Interpolated string (`f"…{x}…"`) / the other spec-defined string form ([`02`](02-language-core.md)) |
| **IDKB / IVM** | IDKVM binary image (`.idkb`) / VM program text (`.ivm`) run by `idkvm` ([`06`](06-effects-borrow-async-comptime.md)) |
| **interface (protocol)** | Compiler-enforced permission relation between objects (`A:B`, `B(A)`, `A->B`) — *not* a method list ([`05`](05-objects-interfaces-templates.md)) |
| **lext** | Compiler-defined external symbol declaration (FFI surface) ([`02`](02-language-core.md)) |
| **no-mangle `!!`** | `def !!name(…)` keeps the exact symbol name for FFI ([`04`](04-keywords-operators.md)) |
| **pedantic** | `--pedantic`: warnings=errors + borrowcheck + style rewrites ([`07`](07-compiler-toolchain.md)) |
| **Praetor** | The IDEKA IDE (`src/ide/`, `docs/praetor.md`) |
| **protocol operators** | The three interface permission forms above ([`05`](05-objects-interfaces-templates.md)) |
| **singinit** | Single-initialized variable: one slot reused (vs new slot per loop iteration) ([`03`](03-types-pointers-memory.md)) |
| **splice terminators** | `}#` / `#}` in `emitideka` — see there ([`06`](06-effects-borrow-async-comptime.md)) |
| **tag / effect label** | A behavioural label (`IO`, `Mem.Heap.Allocator`…) meaningful only via effect operators ([`06`](06-effects-borrow-async-comptime.md)) |
| **tie `~`** | Ownership transfer/move marker; types carrying it are tracked by borrowcheck ([`03`](03-types-pointers-memory.md)) |
| **trait** | Methods attached to a **union** (`U trait {…}`) — not Rust traits ([`05`](05-objects-interfaces-templates.md)) |
| **Flux** | former name of IDEKA; `.fx` in legacy spots ([`00`](00-overview.md)) |
