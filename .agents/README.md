# `.agents/` — Pre-built AI Context Pack for IDEKA

> **Agent: start at [`AGENTS.md`](AGENTS.md) in this folder.** This file explains
> how the pack is organised. Root `AGENTS.md` / `CLAUDE.md` also point here so
> auto-discovering tools find it without being told.

This folder is a **pre-built context layer** over the IDEKA repository: short,
accurate, load-on-demand summaries so an AI agent does not have to re-read
~31,000 lines of docs + ~190 `.idk` sources before doing useful work — and does
not hallucinate C/Rust/Python syntax onto a language that deliberately differs.

It is a **summary, not a replacement**. Every file names the canonical source
(spec section / source file / example) to verify against. When this pack and
the code disagree, **the code wins** — see [`13-sources-and-stale-docs.md`](13-sources-and-stale-docs.md).

## How to use this pack (reading order)

| Budget | Read | You will know |
|---|---|---|
| 2 min | [`AGENTS.md`](AGENTS.md) | Identity, hard rules, routing table, canonical hello-world, build/test commands |
| 10 min | AGENTS.md + [`00-overview.md`](00-overview.md) + [`10-do-dont-pitfalls.md`](10-do-dont-pitfalls.md) | What IDEKA is, philosophy, and the C-habit traps that cause most AI errors |
| 30 min | + [`02-language-core.md`](02-language-core.md), [`04-keywords-operators.md`](04-keywords-operators.md), [`09-build-test-develop.md`](09-build-test-develop.md) | Enough to write and compile correct `.idk` programs |
| Deep work | The one topic file for your task (see routing table in AGENTS.md) | Types/memory, effects/borrow/async/comptime, compiler internals, stdlib, playbooks |

**Do not load everything at once.** Load AGENTS.md, then the single topic file
your task needs, then grep the canonical doc named in it. The full spec alone
is `docs/Specs/language_specification.md` (8,016 lines) — grep a heading, don't
read it cover-to-cover.

## File index

| File | Purpose |
|---|---|
| [`AGENTS.md`](AGENTS.md) | **Router / entry point.** Hard rules, task→file routing, hello-world, commands, flags |
| [`00-overview.md`](00-overview.md) | What IDEKA is, version/status, design philosophy, the three proof systems, honest scope |
| [`01-repo-map.md`](01-repo-map.md) | Annotated map of every directory, entry point, and compiler/stdlib module; "where do I find X" table |
| [`02-language-core.md`](02-language-core.md) | Program shape, preprocessor, declarations, control flow, functions, strings, namespaces |
| [`03-types-pointers-memory.md`](03-types-pointers-memory.md) | `data{}` types, endianness-in-type, casts, pointers `@`, arrays/slices/bit-slices, storage, heap, tie `~` |
| [`04-keywords-operators.md`](04-keywords-operators.md) | Full keyword list, full operator tables, precedence, and the precedence surprises |
| [`05-objects-interfaces-templates.md`](05-objects-interfaces-templates.md) | struct vs object vs union vs enum vs trait vs interface vs module — distinctions other languages blur |
| [`06-effects-borrow-async-comptime.md`](06-effects-borrow-async-comptime.md) | Effect system, borrow checker, async (no `await`), comptime/IDKVM/`emitideka` |
| [`07-compiler-toolchain.md`](07-compiler-toolchain.md) | Self-hosted compiler pipeline, module map, backends/arch/ABI, `idkc` flags, iasm/ilink/idkvm/ilsp/irepl/IPM |
| [`08-stdlib-map.md`](08-stdlib-map.md) | Standard library map: import names, namespaces, module groups, platform conditionals |
| [`09-build-test-develop.md`](09-build-test-develop.md) | Install/bootstrap, everyday compile loop, stage-by-stage debugging flags, tests, self-host rebuild rule |
| [`10-do-dont-pitfalls.md`](10-do-dont-pitfalls.md) | DO / DO NOT tables: C/C++/Rust/Python habits that are **wrong** in IDEKA, and what to do instead |
| [`11-style.md`](11-style.md) | Condensed style guide (naming, file order, formatting) + pointer to the full guide |
| [`12-playbooks.md`](12-playbooks.md) | Step-by-step recipes: write a program, add stdlib/compiler feature, fix a bug, write a test, fix borrowcheck… |
| [`13-sources-and-stale-docs.md`](13-sources-and-stale-docs.md) | Source-of-truth precedence, **which bundled docs are stale** (old Python compiler), grep recipes, pack freshness |
| [`glossary.md`](glossary.md) | One-line definitions of IDEKA-specific terms (attenuate, ditto, singinit, splice, …) |
| [`context.json`](context.json) | Machine-readable index: version, entry points, flags, counts, canonical docs (for tooling) |

## Maintenance rule

When you change the language, compiler, stdlib surface, CLI flags, or canonical
docs, **update the matching `.agents/` file in the same change** (playbook P8 in
[`12-playbooks.md`](12-playbooks.md)). A stale agent pack is worse than none —
it manufactures confident errors. Keep entries short, link the canonical
source, and date-stamp structural changes.
