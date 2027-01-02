# 00 — Overview: What IDEKA Is

Canonical sources: `readme.md`, `about.md`, spec §"IDEKA"
(`docs/Specs/language_specification.md`). Version facts: `version.idk`.

## Identity (verified facts)

| Fact | Value |
|---|---|
| Name | IDEKA — "I Don't Even Know Anymore"; formerly **Flux** (`.fx` in old code / a few compiler spots) |
| Version | `3.0.6` "Gracious Guillotine - Phantom" (`version.idk`; release-date constant there reads `20261231`) |
| Author | Karac Von Thweatt ("Karac"); compiler contributors credited in `idkc.idk` header |
| Kind | Compiled, general-purpose **systems** language; reverse engineering primary, general software secondary (spec) |
| Runtime | No GC, no giant runtime — a *very minimal* runtime; compiler is standalone (embeds IDKVM, assembler, linker) |
| Self-hosted | Compiler written in IDEKA, builds itself in ~seconds; own backends/assembler/linkers for ELF, PE, Mach-O on x86-64 + ARM64 (plus 32-bit x86/ARM32 targets) |
| Corpus | 327 `tests/*.idk` + 143 `examples/*.idk` files (count at pack creation); syntax/grammar described as stable |
| Sources of learning | Spec (8,016 lines), intro/adept tutorials, `docs/showcase.md` ("IDEKA by example"), keyword/operator references |
| Distribution | Installer at idekaspl.org/downloads + browser IDE at idekaspl.org/ide; Windows & Linux on x86-64/ARM64, **no macOS installer yet** (Mach-O linker exists regardless); Discord + GitHub `kvthweatt/IDEKA` |

## Philosophy — "write what you intend"

From `about.md` + spec, the load-bearing principles (agents: respect these in
every change; they explain most surprising design choices):

- **The compiler never injects code you didn't write** and never exploits
  undefined behaviour. You write a loop, you get a loop; you check a pointer,
  your pointer gets checked. Heap/FFI/inline-ASM are `!@Unsafe`-flavoured by
  default and effect walls keep them out of code paths that forbid them.
- **Explicit over magical:** data layout, ownership, allowed effects, and
  object-interaction permissions are *written down in the type/signature* and
  compiler-enforced — not conventions, comments, or external tooling.
- **No legacy baggage / no token-level macro hook:** every `.idk` file parses
  the same way regardless of whose code it is. Build-time code generation is
  done by running real IDEKA in the VM (`comptime`/`emitideka`), not text macros.
- **Safety is opt-in where you want it:** borrow checker + ties are tools you
  switch on (`--borrowcheck`, module locks), not a mandatory gatekeeper.
- Author's working rule for the compiler itself: no cheap hacky fixes, no
  regex workarounds — fixes must adhere to the language's own rules/patterns.
  Match the surrounding `.idk` patterns instead of importing foreign idioms.

## The four headline mechanisms (each: label/type → operator meaning → enforced)

1. **Exact data types** — bit width, alignment, **endianness live in the type**
   (`be32`, `le16`, `data{32:64}`). No hidden padding; bits can be pulled from
   the middle of a struct (`[a``b]` slices); a packet can be parsed by laying a
   struct over bytes. Byte-splitting ints is a cast, not shift/mask code:
   `len_block[0..7] = (byte[8])(u64)aad_bits;` → detail: [`03`](03-types-pointers-memory.md).
2. **Effect system** — functions carry labels (`# effect {!IO}`); the compiler
   propagates them through the whole call graph and rejects violations at
   compile time, erased before codegen (zero runtime cost). Built-in families
   (IO, Mem, Unsafe, Sync, Crypto, …) + user labels; the same machinery is what
   teaches the borrow checker about *your* allocator. → [`06`](06-effects-borrow-async-comptime.md).
3. **Interfaces as protocols** — not method lists (Java/Rust sense): they state
   which objects may call/pass/return to which (`A : B`, `B(A)`, `A -> B`),
   enforced by the compiler. → [`05`](05-objects-interfaces-templates.md).
4. **Comptime VM (IDKVM)** — IDEKA runs at build time inside the compiler
   (`comptime { … }`, `compiler.*` namespace, `emitideka` codegen), so
   generation uses ordinary loops. The same VM powers the REPL and
   `idkvm` tool (`.ivm`/`.idkb`). → [`06`](06-effects-borrow-async-comptime.md).

Plus: C-to-IDEKA translator (`scripts/cit.py`, incl. headers), language
server (LSP on stdio), package manager (IPM/FPM — `src/ipm/`, `docs/ipm.md`),
and the Praetor IDE (`src/ide/`, `docs/praetor.md`).

## What IDEKA is NOT (stop agents importing these assumptions)

- Not C with new spelling: operators, precedence, and assignment rules differ
  deliberately (bitwise binds *tighter* than comparison; `^` is power at `*`
  precedence; assignment banned in conditions). [`04`](04-keywords-operators.md), [`10`](10-do-dont-pitfalls.md).
- Not Rust: ownership/borrow-checking exists but is **selective/opt-in**, no
  mandatory lifetimes, no `await` colour for async.
- Not GC'd/managed, not interpreted (native code is the product; the VM is
  for comptime/REPL/tooling), not macro-language (no token hooks).
- Not "finished/stable-1.0 everywhere": grammar stable + self-hosting, but
  stdlib/build tooling/IDE "still growing" (readme). Check the specific
  module's header/spec section before relying on an API.

## Beginner → adept path (point humans/agents here)

`docs/learn_IDEKA_intro.md` (2,895 lines, assumes nothing) →
`docs/learn_IDEKA_adept.md` (2,071 lines) → `docs/showcase.md` (feature by
feature real code) → spec (reference). Keyword help: `docs/keyword_reference.md`;
operator help: `docs/operator_reference.md`. This pack's [`02`](02-language-core.md)–[`06`](06-effects-borrow-async-comptime.md)
compress those for agent consumption; they never override them.
