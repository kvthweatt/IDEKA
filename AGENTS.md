# AGENTS.md — IDEKA (root pointer + essentials)

> **Full pre-built agent context pack: [`.agents/AGENTS.md`](.agents/AGENTS.md)**
> (index: [`.agents/README.md`](.agents/README.md)). Read it first; load the
> one topic file your task needs. This root file exists so auto-discovering
> tools (Codex, Cursor, Copilot, Claude, …) find the pack without being told.

**Project:** IDEKA v3.0.6 — a self-hosted systems language (compiler written
in IDEKA, own assembler/linker, no GC/minimal runtime). Canonical spec:
[`docs/Specs/language_specification.md`](docs/Specs/language_specification.md).
Examples/tests are the living syntax corpus (`examples/`, `tests/`).

**Hard rules (full list in `.agents/AGENTS.md` + `.agents/10-do-dont-pitfalls.md`):**
`&`/`|` = logical, `` `& `` = bitwise · `^` = power (xor is `^|`/`` `^| ``) ·
`!==` = not-equal but **`!=` is not-assign** · `@x` address-of, `@=` rebind ·
no `await` (async is colourless) · no assignment in conditions · keywords
reserved · heap explicit, stack default · exact types via `data{}`/`be32`/casts.

**Commands:**
```bash
export IDEKA_SRCDIR="$PWD"
./idkc examples/helloworld.idk && ./build/helloworld/helloworld
./idkc <file>.idk --check        # frontend-only check
./idkc <file>.idk --borrowcheck  # opt-in memory proof
./bootstrap.sh                   # 3-stage self-build (stage2≡stage3)
```
⚠ Some bundled docs describe the retired Python compiler (`idkc.py`, `.ll`+clang,
`scripts/run_tests.py`) — trust code > spec > examples. See
[`.agents/13-sources-and-stale-docs.md`](.agents/13-sources-and-stale-docs.md).
