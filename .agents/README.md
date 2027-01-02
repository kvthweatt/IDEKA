# IDEKA — Agent Knowledge Base (`.agents/`)

Authoritative, source-grounded context for AI coding agents working on the
**IDEKA** programming language. Every claim in this folder is pinned to a
commit and backed by a repo-relative path (symbol/line where useful). If this
folder and the code disagree, **the code wins** — then fix this folder
(checklist in [`status-and-drift.md`](status-and-drift.md)).

## Pinning & provenance

| | |
|---|---|
| Repo (upstream) | `https://github.com/kvthweatt/IDEKA` |
| This checkout remote | `https://github.com/Hemansh2633B/IDEKA.git` (`origin`) |
| Branch | `arena/bb9243e9-ideka` |
| Code under audit (commit) | `6e187007511cfb6dfcd1468271221805a827d47f` — "Fix to compiler, finally eliminated the preprocessor…" (Karac V. Thweatt, 2026-12-31) |
| Release tag | **None present in this checkout** (`git tag` is empty; shallow clone, see drift file). Version identity comes from `version.idk`: **`3.0.6` "Gracious Guillotine - Phantom"** |
| Generated (UTC) | `2027-01-02T04:21:34Z` |
| Machine manifest | [`sources.json`](sources.json) (schema v1) |

## Architecture snapshot

IDEKA is a compiled systems language (formerly **Flux** `[LEGACY-FLUX]`):
no GC, minimal runtime, exact data types (bit-width/alignment/endianness in
the type), compiler-enforced effects/interfaces, opt-in borrow checker, and a
built-in VM (IDKVM) that runs IDEKA at compile time (`comptime`). The compiler
is **self-hosted** — written in IDEKA (`idkc.idk` + `src/compiler/*.idk`, 47
files) with its own assemblers/linkers (ELF/PE/Mach-O; x86_64, arm64, x86_32,
arm32 targets). Maturity: grammar/spec described as stable and the toolchain
bootstraps itself (3-stage byte-identical fixed point), while stdlib/build
tooling/IDE are explicitly "still growing" (`readme.md`). See
[`status-and-drift.md`](status-and-drift.md) for what is actually stable vs in flight.

## Status tags (used on every feature claim)

| Tag | Meaning **as applied in this audit** |
|---|---|
| `[STABLE]` | Implemented in compiler source (lexer+parser+owning pass/codegen) **and** exercised by an in-tree `tests/*.idk` or `examples/*.idk` file. Test *coverage presence* is verified; execution was **not** run in this audit (no compiler binary/seed exists in this checkout — see methodology note below) |
| `[EVOLVING]` | Implemented, but semantics/APIs flagged open in-source (e.g. `examples/async_effects.idk` "UNDEFINED" rulings), bootstrap-level passes, or no dedicated test found |
| `[SPEC-ONLY]` | In spec/docs only; no parser/codegen consumer found in `src/compiler/` |
| `[LEGACY-FLUX]` | Flux-era artifact (`.fx`, old names). Old → new mapping in drift file |
| `[DEPRECATED]` | Still present, explicitly marked for removal in source/docs |
| `[UNVERIFIED]` | Single-source evidence (e.g. token exists, no grammar consumer found). Needs human confirmation |

**Status methodology (read this):** the strict definition of `[STABLE]`
requires *passing* tests. This checkout contains **no built `idkc` binary and
no Python seed compiler** (`src/compiler/v1.5.4/` does not exist here;
`llvmlite` is not installed), and distribution hosts for installers are
outside this environment — so the suite could not be executed during the
audit. `[STABLE]` therefore means "implemented + in-tree test/example
coverage present", never "executed green by the auditor". Re-run
`./bootstrap.sh` then `scripts/run_tests.idk` on a seeded machine to promote
coverage-presence to execution proof. Anything less certain is tagged down.

## File map & reading order

Required deep references (this audit):

| File | Contents | Read when… |
|---|---|---|
| [`grammar-and-syntax.md`](grammar-and-syntax.md) | Lexical structure, full keyword/token table, literals, operators+precedence, declarations, functions, control flow, imports, directives | writing/debugging any `.idk` |
| [`type-system-and-memory.md`](type-system-and-memory.md) | Primitives (incl. `f80`), endianness/`data{}``cstruct`, composites, generics/interfaces, conversions/overflow, ownership/borrow, effects, errors | types, memory, safety work |
| [`metaprogramming.md`](metaprogramming.md) | `comptime`, `emitideka`, `compiler.*`, conditional compilation, what is intentionally absent | build-time codegen, macros questions |
| [`compiler-and-vm-internals.md`](compiler-and-vm-internals.md) | Pipeline (loader-based imports!), source map, IDKVM (130 opcodes), backends, contributor invariants | modifying the compiler/VM |
| [`toolchain-cli-and-interop.md`](toolchain-cli-and-interop.md) | Bootstrap, every `idkc`/`idkvm`/`ilink`/`ilsp`/`ipm` flag, package manifest, IDE/LSP, C FFI + `cit.py`, test commands | building, shipping, interop |
| [`stdlib-reference.md`](stdlib-reference.md) | Source-extracted catalog of all 105 `src/stdlib/**/*.idk` files: types, signatures, effect labels, status + gaps | using/adding stdlib |
| [`verified-examples.md`](verified-examples.md) | 15 minimal snippets, each traced to a repo file | you need a correct idiom fast |
| [`diagnostics-and-debugging.md`](diagnostics-and-debugging.md) | Error catalog (lexer/loader/parser/effects/borrow/VM) with root cause + fix, stage-isolation workflow | a compile fails |
| [`agent-playbook.md`](agent-playbook.md) | Agent workflow, hallucination traps, selection of missing-API fallbacks, pre-response checklist | always (operational rules) |
| [`status-and-drift.md`](status-and-drift.md) | Commit themes, spec-vs-code drift table, Flux migration map, refresh checklist | docs/code disagree; re-syncing |
| [`sources.json`](sources.json) | Machine-readable manifest + audit trail | tooling |

Condensed quick-reference layer (same audit, shorter):

| File | Contents |
|---|---|
| [`AGENTS.md`](AGENTS.md) | 2-minute router (hard rules + routing table) |
| [`00-overview.md`](00-overview.md) · [`01-repo-map.md`](01-repo-map.md) | Orientation; annotated repo map |
| [`02-language-core.md`](02-language-core.md) · [`03-types-pointers-memory.md`](03-types-pointers-memory.md) · [`04-keywords-operators.md`](04-keywords-operators.md) · [`05-objects-interfaces-templates.md`](05-objects-interfaces-templates.md) · [`06-effects-borrow-async-comptime.md`](06-effects-borrow-async-comptime.md) | Topic summaries (deep files above win on conflict) |
| [`07-compiler-toolchain.md`](07-compiler-toolchain.md) · [`08-stdlib-map.md`](08-stdlib-map.md) · [`09-build-test-develop.md`](09-build-test-develop.md) · [`10-do-dont-pitfalls.md`](10-do-dont-pitfalls.md) · [`11-style.md`](11-style.md) · [`12-playbooks.md`](12-playbooks.md) · [`13-sources-and-stale-docs.md`](13-sources-and-stale-docs.md) · [`glossary.md`](glossary.md) · [`context.json`](context.json) | Toolchain/stdlib/build detail; traps; style; task recipes; stale-doc ladder; glossary; legacy machine index (superseded by `sources.json` for tooling) |

Recommended paths by task: **write `.idk`** → AGENTS.md → grammar → verified-examples → type-system. **Debug a compile error** → diagnostics → grammar/types as named. **Work on stdlib** → stdlib-reference (grep it) → type-system → playbook P2 in `12-playbooks.md`. **C interop** → toolchain §FFI + `scripts/cit.py` header. **Modify the compiler** → compiler-and-vm-internals → status-and-drift → grammar (parser/lexer truth).

## Top 10 rules for agents (current, verified)

1. **Operators are not C:** `&`/`|` logical, backtick forms bitwise; `^` is power; `!==` not-equal but **`!=` is not-assign** (`iparser.idk` `assignment_expression`, ~L9980; error text itself warns about this).
2. **Address-of is `@x`**, rebind with `@=`, reinterpret with `(@)` — never `&x`.
3. **No assignment in conditions** — enforced: `cond_expression` (L9967) rejects it with "use `==` to compare".
4. **Keywords are reserved** (full lexer list in grammar file; `int data;` is illegal).
5. **Imports are loader units, not a text preprocessor pass** in the current compiler (`iloader.idk`: PP_UNIT → `IMPORT_FILE` AST nodes; `-E` still exists as a flag — see drift D1).
6. **Types are exact:** `data{32:64}`, `be32`/`le64`, `cstruct` for C layout `[EVOLVING]`; split ints to bytes by cast, never shift/mask loops.
7. **Stack by default, heap explicit;** loop-local declarations allocate a new slot per iteration (spec §Memory); `singinit` reuses.
8. **Borrow checking is opt-in** (`--borrowcheck`); ties `~` sharpen it, custom allocators are taught via `Mem.*.Allocator/Deallocator` effect tags.
9. **No `await`, no token macros, no closures/tuples/`errdefer`** (verified absences — grammar file §absent features); alternatives named there.
10. **Verify, don't recall:** grep `tests/`/`examples/`/spec heading/`src/stdlib` header, compile `--check` first, and never trust the stale docs listed in [`status-and-drift.md`](status-and-drift.md) (D8).

Root pointers: [`../AGENTS.md`](../AGENTS.md), [`../CLAUDE.md`](../CLAUDE.md), [`../.github/muse-instructions.md`](../.github/muse-instructions.md), [`../.cursor/rules/ideka-context.mdc`](../.cursor/rules/ideka-context.mdc) all redirect here. Maintenance rule: update this folder in the same commit as any language/compiler/stdlib/CLI change (refresh checklist in drift file).
