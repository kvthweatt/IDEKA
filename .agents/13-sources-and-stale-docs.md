# 13 — Sources of Truth & Stale Docs ⚠ Read Before Trusting Any Doc

IDEKA transitioned from a Python compiler to the current self-hosted `.idk`
compiler. Many bundled documents still describe the Python era accurately
*for that era* — and wrongly for today. This file is the precedence ladder.

## Precedence ladder (highest wins)

1. **Code on this branch** — `src/compiler/*.idk`, `src/stdlib/*.idk`, root
   mains (`idkc.idk` usage/arg-parse is the flag authority), `version.idk`,
   `bootstrap.sh`. File-header comments are part of the code record.
2. **Language specification** — `docs/Specs/language_specification.md`
   (maintained, 8,016 lines; grep its TOC headings).
3. **Behaviour corpus** — `tests/*.idk` (327) + `examples/*.idk` (143):
   if it compiles/runs there, that's ground truth for syntax/semantics.
4. **Topical references** — `docs/*_reference.md`, `effect_system.md`,
   `borrow_checker.md`, `comptime_reference.md`, `async_reference.md`,
   `interface_reference.md`, `showcase.md`, `StandardLibrary/…v2.3.md`,
   tutorials. Generally current; spot-verify surprising claims at (1)–(3).
5. **This `.agents/` pack** — accurate compression at creation (see Freshness),
   always subordinate to 1–4.
6. **Known-stale items below** — historical only; never cite for current behaviour.

## Known-stale / legacy items (do not build on these)

| Item | What's stale | Use instead |
|---|---|---|
| `project_structure.md` | Lists Python tree (`ic.py`, `idkc.py`, `f*.py`, `tg.py`…) | [`01-repo-map.md`](01-repo-map.md) |
| `docs/Compiler/compiler_architecture.md` | Pipeline `.idk→.ll→clang→ld`, `fpreprocess.py/flexer.py/…`, `build/tmp.idk` | [`07`](07-compiler-toolchain.md) (native `.s`→iasm→ilink chain) |
| `docs/Compiler/what_works.md` | Checkbox era list (`compt ❌ Deferred`, `super ❌`…) contradicting current spec keyword list (`comptime`, …) | spec keyword list + code (`ilexer.idk`) |
| `scripts/readme.md` | Documents `flsp.py` wrapping `fparser.py`; `run_tests.py` via `idkc.py` | `src/lsp/` + root `ilsp_main.idk`; direct `./idkc` test loop ([`09`](09-build-test-develop.md)) |
| `scripts/run_tests.py` | Exits “Compiler not found” — expects root `idkc.py` | `./idkc tests/<x>.idk && ./build/<x>/<x>` until runner is repaired |
| `pyproject.toml`, `pytest.ini` | `llvmlite>=0.43` Python packaging, pytest harness, `[project.scripts] IDEKA=IDEKA_compiler:main` | `bootstrap.sh` / `scripts/setup.py` native flow; Python is seed-only |
| `docs/SetupGuides/*` (Python/LLVM parts) | Describe pre-bootstrap seed-compiler setup as the path | `bootstrap.sh` + `scripts/setup.py`; guides' *platform notes* still useful |
| `docs/readme.md` links | Points stdlib ref at `standard_library_v1.1.md` (tree has `v2.3`) | `docs/StandardLibrary/standard_library_v2.3.md` |
| `config/IDEKA_config.cfg` keys `input/output` | File self-marks them DEPRECATED; other defaults are Python-era values | CLI flags + `compiler.target`; verify keys in `iconfig.idk` |
| `.fx` / “Flux” mentions, `f*` filenames in comments | Pre-rename name (`fluxspl.org` links) | `.idk` tree as-is; old names are provenance only |
| `i_llvmir.idk` role | Stage-1 bootstrap LLVM-IR heritage, easily mistaken for the live pipeline | `ibackend.idk` selection + backend files ([`07`](07-compiler-toolchain.md)) |

Not stale-by-accident: `readme.md`, `about.md`, spec, topical references,
`docs/style_guide.md`, examples/tests, `bootstrap.*`, `scripts/setup.py`,
`scripts/cit.py` (verify its own header for current scope).

## Grep recipes (find it in seconds)

```bash
grep -n "^#.*<heading>" docs/Specs/language_specification.md   # spec section anchors
grep -rn "println" examples/*.idk | head                       # living syntax examples
grep -n "usage()" -A 40 idkc.idk                               # authoritative flags
grep -rn "<effectlabel>" src/compiler/ieffects_table.idk       # effect homes
grep -n "<function>" docs/StandardLibrary/standard_library_v2.3.md  # stdlib API
head -n 15 src/compiler/<pass>.idk                             # pass contract
ls tests examples | grep -i <feature>                          # behaviour corpus
```
(Use the environment's search/read tools equivalently; line numbers above are
orientation, not guarantees.)

## Freshness of this pack

Built from commit `6e18700` of `main` (branch creation) on 2027-01-02:
IDEKA `3.0.6` per `version.idk`; counts 327 tests / 143 examples /
47 `src/compiler/*.idk` / 71 top-level `src/stdlib/*.idk`.
Update rule: any language/compiler/stdlib/CLI change updates the matching
`.agents/` file + `context.json` in the same commit (playbook P8).
If you find a contradiction pack-vs-code: **code wins, fix the pack.**
