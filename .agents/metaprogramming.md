# Metaprogramming — Comptime, `emitideka`, Reflection

Truth: NodeKinds `COMPTIME_BLOCK EMIT_IDEKA IDEKAVM_BLOCK` (`iast.idk`),
lexer tokens `COMPTIME EMITIDEKA EMIT_CLOSE EMIT_EXIT IDEKAVM IDEKAVM_BLOCK`
(`ilexer.idk`), codegen `ivmcodegen.idk` (9,494 ℓ) + VM `idkvm.idk`
(13,211 ℓ), spec §§Compile-Time Execution / emitideka / idkvm-blocks /
Compiler Built-Ins, `docs/comptime_reference.md` (742 ℓ), `test.idk`.

## `comptime` blocks `[STABLE]`

`comptime { … }` executes at **build time** in the IDKVM: the block is
compiled by `ivmcodegen.idk` to IDKVM bytecode and run by the same VM the
`idkvm` tool embeds. Verified minimal form (`test.idk`):

```idk
comptime
{
    def foo() -> void
    {
        compiler.io.console.print("comptime foo!!!\n");
    };
};

comptime
{
    foo();
    int x;
    int* px = @x;
    compiler.io.console.print(f"Hello from comptime! {ulong(px)}\n");
};
```
Named blocks, `goto`/scope inside comptime, and execution-order rules
(blocks run in program order relative to what they reference) are spec
§§"comptime Execution Order / Placement / Named blocks". The REPL is the
same mechanism: input wrapped in a comptime block, compiled, run on the
persistent VM (`irepl.idk` header).

## `emitideka` — code generation `[STABLE]`

Inside comptime, `emitideka` emits IDEKA source into the program being
compiled (ordinary loops generate ordinary code — no token macros needed).
Splice control (spec §emitideka, lexer tokens `EMIT_CLOSE`/`EMIT_EXIT`):
`}#` **exits** emitideka (back to comptime code); `#}` closes a brace
**inside** the emitted code while staying in emitideka. The two differ by
character order and both misuses compile into wrong generated programs —
the spec's "How to tell them apart" table is mandatory reading before use.
Generated-corpus proof: `scripts/gen_tests.idk` uses comptime+`emitideka`
to emit 48k test programs.

## `idkvm` blocks `[STABLE-cov]` (5 test files, 2 examples mention `idkvm`)

The `idkvm` keyword is valid **only inside comptime** (parser error
otherwise). `idkvm { … }` content is raw (lexer `ASM_BLOCK` path: "block
after the asm or idkvm keyword. Content is raw", `ilexer.idk` L1789) — you
are embedding VM-level text directly. `compiler.idkvm.dump(path)` /
`.bindump(path)` write the compiled comptime program out as `.ivm`/`.idkb`
for the standalone `idkvm` tool ([`compiler-and-vm-internals.md`](compiler-and-vm-internals.md)).

## The `compiler.*` namespace (compile-time API surface)

Available inside comptime, constant-folded outside (spec §Compiler
Built-Ins, full table). Prefix discipline matters — these are *compiler*
services, not stdlib:

| Access | Capability |
|---|---|
| `compiler.io.console.print/println(v)`, `.input() -> byte*` | compiler stdout / stdin line |
| `compiler.io.readfile(path)` = `compiler.io.file.readall(path) -> byte*` | read whole file at build time (failure stops compile) |
| `compiler.io.writefile(path, content, flags)` = `…io.file.write(…phase)` flags `"w"`(default/truncate bin), `"wt"`, `"a"`, `"at"`, `"r"`, `"rw"`, `"rwt"` | write/append at build time |
| `compiler.import.stdlib(name)` / `.local(name)` | import as if `<name>` / `"name"` |
| `compiler.fpm.package(name)` | import from the local package registry (IPM store; naming drift D6) |
| `compiler.idkvm.loadlib(lib, type)` e.g. `("kernel32","dll")` | load a shared library callable from comptime code (FFI at build time) |
| `compiler.idkvm.trace.begin()/end()`, `.setbp()` | instruction trace / breakpoint report (fn, IP, locals, stack) |
| `compiler.idkvm.stack` / `.heap` (+`.print()`) | `IDKC_STACK`/`IDKC_HEAP` snapshots (frames, locals, operand stack; every VM heap block, live?) — structs in `runtime.idk` |
| `compiler.symbol_table` | reflection: `.functions/.structs/.objects/.traits/.interfaces/.namespaces/.variables/.enums/.unions/.effects/.constraints/.contracts`, `.lookup(name)`, `.funcinfo(name)` (param_count, return_type, calling_conv, is_variadic/recursive/inline, no_mangle, has_effect/attenuate, pre/post contracts) — snapshot at block start: everything parsed so far incl. imports and earlier emissions |
| `compiler.target` | `arch` (`"x86_64"\|"arm64"\|"x86"`), `os` (`windows\|linux\|macos\|freestanding`), `abi` (`"msvc"\|"gnu"\|"musl"` — **different vocabulary from `idkc --abi sysv\|win64\|win32`**, don't conflate), `ptr_width`, `endian`, `cache_line`, `page_size`, `has_sse/sse2/has_avx/has_avx2/has_aes/has_popcnt/has_bmi2` (x86 only, false elsewhere) |

## Conditional compilation `[STABLE]`

`#ifdef NAME` / `#ifndef` / `#elif` / `#else` / `#endif;` (loader `PP_*`
tokens; `#ifpsub/#ifnpsub` test `#psub` definitions). Predefined target
macros **observed in-tree** (stdlib + compiler sources): `__WINDOWS__`,
`__LINUX__`, `__MACOS__`, `__ARCH_X86__`, `__ARCH_ARM__`, `__ARCH_ARM64__`,
`__THUMB__` (e.g. `io.idk` extern blocks per-arch; `math.idk` softfloat
split). `#def NAME value;` constants and `#psub NAME(args) body;`
parameterized substitution are resolved by the loader (`iloader.idk`
`consts`/`psubs` symtabs) — they are the *only* substitution mechanisms;
there is no user token-hook (below).

## Limits & security boundaries (exact audit result)

- **No sandbox found.** Comptime code can do file IO (`readall/writefile`)
  and load/call native libraries (`loadlib`) at build time. Treat build
  inputs as trusted code — there is no capability restriction in the
  `compiler.*` surface audited. `[STABLE]`
- **Evaluation limits:** no documented numeric recursion/memory caps were
  found in the spec sections audited; the VM allocates a value stack and
  handler stack and reports `"value stack allocation failed"` /
  `"handler stack allocation failed"` on exhaustion (`idkvm.idk` strings).
  Any tighter cap is `[UNVERIFIED]`.
- Typing inside comptime goes through the bootstrap typer (`ityper.idk`)
  — "Derives the type of every expression node… following the rules
  icodegen.py uses" (header). Expect bootstrap-grade diagnostics there.

## Intentionally absent (verified) → idiomatic alternative

| Absent | Why / evidence | Use instead |
|---|---|---|
| Token-level macro hook / token pasting as user extension | Explicit design: "there's no token-level macro hook, so every IDEKA file parses the same way" (`readme.md`) | `comptime` + `emitideka` (real code generation), `#def`/`#psub` (constants/substitution), `macro` named expressions (NodeKind `MACRO_DEF/CALL`, spec §macro) |
| Proc-macros / AST-transform macros | No such node/token; the only AST injection is `emitideka` emission + `compiler.symbol_table` reads | comptime loops over `symbol_table` + `emitideka` |
| Hygiene concerns | Generated code is ordinary parsed IDEKA inserted at the emission point (spec splice rules) | keep generated names in generated namespaces/modules |

`macro` named expressions (spec §"Named Expressions with `macro`") are
language-level expression aliases, distinct from `#psub` text substitution
and from `emitideka` — three mechanisms, don't conflate them.
