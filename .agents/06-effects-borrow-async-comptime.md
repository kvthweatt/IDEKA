# 06 — Effects, Borrow Checker, Async, Comptime/IDKVM

Deep refs (read the cited one for real work): `docs/effect_system.md` (623 ℓ),
`docs/borrow_checker.md` (992 ℓ), `docs/async_reference.md` (1,262 ℓ),
`docs/comptime_reference.md` (742 ℓ), `docs/idkvm.md` (991 ℓ).
Implementation: `ieffects.idk` + `ieffects_table.idk`, `iborrow.idk`,
`iasync.idk`, `ivmcodegen.idk` + `idkvm.idk` in `src/compiler/`.

## 1. Effect system — labels + operators = enforced guarantees

**Mental model (author's, `about.md`):** *effects are labels; the operators
applied to them are what give them meaning.* `# effect {Hook.Detour}` on
`fmalloc` doesn't stop it allocating — it labels the call graph. Exclusion,
implication, conflict, Pure and boundary operators turn labels into proofs.
All verified pre-codegen, erased before codegen — **zero runtime cost**.

```idk
def checksum(int a, int b) -> int
{
    println("debug");            // introduces IO.Console …
    return a + b;
} # effect {!IO};                // … but checksum excludes IO → compile error
```
Annotation sits **after the body, before the `;`**. `--egraph` prints the
call-graph tree with declared+carried effects per function.

Built-in label families (taxonomy in `ieffects_table.idk` — the source of
truth; `docs/effect_system.md` groups them):
`IO{,.Console,.File,.Socket,.Pipe,.Device,.Serial,.USB,.GPU}` ·
`Unsafe{,.Ptr,.Cast,.ASM,.FFI,.AlienPtr,.Uninit}` ·
`Mem{,.Read…, .Write…, .Exec…, .Heap{,.Allocator,.Deallocator}, .Pool, .Stack…, .Virtual…, .Shared}` ·
`Sync{,.Lock,.Atomic (inferred from atomic ops),.Signal,.Wait}` ·
`Crypto{,.Hash,.Encrypt,.Decrypt,.Random,.Key}` · Process/Hook/Privilege/
Time/State/Control families + anchor labels. There is **no separate
allocation family** — everything memory lives under `Mem`; `.Allocator` =
hands out must-release memory, `.Deallocator` = releases it, both = realloc
(the borrow checker reads exactly these roles).

Operators (spec §Effect System): unary `!` exclusion (incl. `!IO`), Pure
enforcement (no effects at all), binary **conflict** operators `^|`
(exclusive-or) and `<->` (mutual implication), grouping `{…}`, **attenuation**
(`!@` = not-attenuatable — an effect that may not be weakened away at a
boundary). A poor annotation (tagging a non-allocating `foo` as allocating)
is meaningless-by-design — tag **primitive sources** (the constructs that
actually introduce effects: `assert`→`Assertion`, atomics→`Sync.Atomic`,
stdlib functions at their definitions) and let propagation do the rest.
User-defined effects are labels you declare and combine the same way —
including describing *your own allocator* for the borrow checker.
Add built-ins/primitive sources **only** in `ieffects_table.idk` (playbook P5).

Compiler modes: effects checked by default in the native compiler (specific
flags in spec §Effect Compiler Flags; `--egraph`, `--pedantic` interplay —
verify in `idkc.idk`/`ieffects.idk` rather than assuming).

## 2. Borrow checker (IBC) — opt-in proof, zero annotations required

- Run: `--borrowcheck` (errors abort) · `--borrowcheck-warn` (warn, compile
  continues) · `--pedantic` (borrowcheck as errors) · `--entrypoint NAME`
  (default walk root `FRTStartup`→`main`). Runs on the **DCE-pruned** AST,
  flow-sensitive through branches/loops/calls.
- **Needs nothing from your source:** alias/leak/use-after-free/scope analysis
  from plain `fmalloc`/`ffree` code as-written. "The more you say, the more it
  proves" — ties `~` (single owner/moves), tied struct members (ownership),
  `(void)owning;` release, `-> ~T` consuming-`this`, `defer ffree((byte*)~buf);`,
  async tags, and `Mem.*.Allocator/Deallocator` effect tags on (incl. foreign/
  custom) allocators all sharpen precision and remove silent blind spots.
  None of it is required; unannotated code is never rejected *for lacking* it.
  → full table in `docs/borrow_checker.md` §"more you say…". Tie syntax: [`03`](03-types-pointers-memory.md).
- Also validates **async** footprints/claims (below) and threads/bounds.
- Compiler's own entry targets (`idkc`, `iasm`, `ilink`, `ivm`, `irepl`) are
  borrowcheck-clean — keep them that way (regression bar for compiler changes).
- Fixing violations playbook: P7 in [`12`](12-playbooks.md).

## 3. Async — colourless, **no `await` anywhere**

```idk
async fill(i32* table, i32 lo, i32 hi) -> void { … };   // async sits before calling-conv position
```
- Called like any function. A call becomes a concurrent **task only** as a
  statement, a variable initializer, or RHS of an assignment; anywhere else
  it's an ordinary synchronous call. A task is **joined at first use of its
  result variable, or at end of enclosing block** — placement is the mechanism.
- Lowering (`iasync.idk`, after parse+DCE) needs the threading library
  (`<threading.idk>`); **validation is by the borrow checker** (`--borrowcheck`):
  footprints, overlap claims, and static errors.
- **Async tags** (after the body, `#<Tag>(…)` use): inside `async Tag(…) { }`
  bodies, relations `#` disjoint, `~` commute, `!` exclude/mutex, `>` waits-for
  — declared relations replace derived sequential order. Async introduces
  effects the graph tracks. Methods can be async too.
- Never write `await`, `async`/`await` pairs, or futures/promise types from
  other languages. Read `docs/async_reference.md` before concurrent code.

## 4. Comptime + IDKVM + `emitideka` — the compiler runs your IDEKA

- `comptime { … }` blocks execute at **build time** in the IDKVM
  (`ivmcodegen.idk` compiles them; REPL wraps input the same way). Use ordinary
  loops/logic to generate code — there is no token-macro hook to fall back on.
- `compiler.*` namespace (inside comptime; constant-folded outside): console
  (`compiler.io.console.print/println/input`), files (`…io.file.readall/write`,
  flags `"w"/"wt"/"a"/"at"/"r"/"rw"…`), imports (`compiler.import.stdlib/local`,
  `compiler.fpm.package`), IDKVM introspection (`compiler.idkvm.dump/bindump/
  loadlib/setbp/trace.*`, `.stack`/`.heap` snapshots + print), reflection
  (`compiler.symbol_table{functions,structs,…,lookup(),funcinfo()}`),
  target facts (`compiler.target{arch,os,abi,ptr_width,endian,cache_line,
  page_size,has_sse…}`). Full table: spec §Compiler Built-Ins.
- `emitideka` = comptime code *generation*: spliced code with terminators
  `}#` (exit emitideka, stay in comptime) vs `#}` (close a brace *inside*
  emitideka) — they differ by one character and both compile-typos are silent
  bugs; spec §emitideka has the disambiguation table. Named comptime blocks,
  `goto`/scope inside comptime, and execution-order rules are spec §§ there.
- `idkvm` tool: run `.ivm` text or `.idkb` binary images; `-o` converts
  (round-trips losslessly), `--compile/--decompile/--inspect/--strings`.
  VM can do IO/FFI/`loadlib` at runtime (self-DLL-injection style) — its
  errors print with `idkvm:` prefix to stdout. Doc: `docs/idkvm.md`.
- Typing inside comptime is bootstrap-level (`ityper`/`icheck` are explicitly
  "bootstrap" passes) — when comptime code misbehaves, check stage flags
  (`--dump` the block) before assuming VM bugs.
