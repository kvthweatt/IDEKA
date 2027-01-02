# 09 — Build, Bootstrap, Test, Develop

Canonical: `bootstrap.sh`/`.bat`, `scripts/setup.py`, `idkc.idk` `usage()`,
`readme.md` (installer path). SetupGuides in `docs/SetupGuides/` include the
legacy Python-seed route — labelled as such below.

## Two ways to get a compiler

**A. Installer (end users):** idekaspl.org/downloads — compiler + VM +
Praetor IDE + stdlib, no Python/LLVM needed; Windows/Linux x86-64 & ARM64
(no macOS installer yet). Browser compiler: idekaspl.org/ide.

**B. From source (this repo):**
- Seed compiler required for `bootstrap.sh` (it calls an existing `idkc`).
- `scripts/setup.py` is the from-scratch wizard: arranges Python+`llvmlite`
  (seed compiler), LLVM/`llc` or MSVC/SDK pieces per-OS, sets `IDEKA_SRCDIR`
  and PATH, copies the bundled Python seed compiler in *only if missing*,
  bootstraps stage1→2→3, copies `idkc`/`idkvm` to root, removes the copied
  Python files again. Run from repo root; Python 3.10+ (3.13+ recommended).
- Legacy manual route (SetupGuides): Python 3.10+ venv + `pip install
  "llvmlite>=0.43.0"` + LLVM tools, copy `src/compiler/v1.5.4/…` seed in,
  `python idkc.py idkc.idk`, then switch to the native binary forever.
  Verify those paths still exist on your checkout before following verbatim.

## Bootstrap (the self-host fixed point) — `bootstrap.sh` / `bootstrap.bat` / `bootstrap_nbc.bat`

```
[1/5] seed idkc builds idkc.idk        → build/idkc/Linux/Release/idkc → ./idkc, ./idkc_stage1
[2/5] stage1 builds stage2             → ./idkc_stage2
[3/5] stage2 builds stage3             → ./idkc_stage3;  cmp stage2 stage3 MUST be byte-identical
[4/5] ./idkc iasm_main.idk             → ./iasm
[5/5] ./idkc ilink_main.idk            → ./ilink
(+ ./idkvm copied from build/idkvm/… in the same script)
→ "Compile programs with `idkc program.idk` · Run IVM ASM with `idkvm program.ivm`"
```
Windows scripts mirror this with `build\idkc\Windows\Release\idkc.exe` and
`fc /b` comparison. **Any compiler-source change must re-pass this** (stage2≡3
is the determinism proof). `bootstrap_nbc.bat` = Windows without bundled compiler.
After bootstrap the toolchain is standalone: Python/LLVM are *seed-only*
requirements; the shipped `idkc` embeds IDKVM+iasm+ilink.

## Everyday compile loop

```bash
export IDEKA_SRCDIR="$PWD"                 # idkc finds src/stdlib + config/
./idkc examples/helloworld.idk             # → build/helloworld/helloworld (+ .s/.o beside it)
./build/helloworld/helloworld
./idkc file.idk --check                    # fast legality check (stops post-typecheck)
./idkc file.idk -E | --lex | --parse | --dump   # walk one stage at a time (debug frontend)
./idkc file.idk --borrowcheck              # proof pass (§06)
./idkc file.idk -o myprog                  # explicit output name
./idkc file.idk --arch arm64 --abi sysv    # cross target (implies --portable)
```
Outputs: `build/<program>/<program>.s` (+ `.o`, binary named after the source
or `-o`). Tools land at repo root (`./idkc ./idkvm ./iasm ./ilink ./ilsp ./irepl`)
after bootstrap. `build/` is gitignored generated output — never edit/commit it.

## Tests & examples

- `tests/*.idk` (327) — regression corpus, one behaviour per file,
  exit-0-means-pass idiom; `examples/*.idk` (143) — feature demos to mine for
  syntax. When unsure about *any* language behaviour: find the nearest file
  (`ls tests | grep -i endian`), compile it with `--check`, run it.
- ⚠ **`scripts/run_tests.py` is stale**: it looks for `idkc.py` at repo root
  (Python-compiler era) and its companion `scripts/readme.md` names retired
  `flsp.py`/`fparser.py`. Until repaired, run tests directly:
  `./idkc tests/<x>.idk && ./build/<x>/<x>`. (Repairing the runner to the
  native `idkc` is a legitimate standalone task — playbook P6 notes.)
- `pyproject.toml`/`pytest.ini` pytest config targets the old Python compiler
  test harness — verify before invoking `pytest` as an IDEKA test path.
- `scripts/run_tests.idk` / `gen_tests.idk` are IDEKA-native runners — check
  their headers before use; prefer the direct loop above for single files.

## Debugging a bad compile (stage isolation)

1. `-E` — is preprocessing/imports expanding what you think? (`#segment`, guards)
2. `--lex` → `--parse` → `--dump` — tokenise/parse/AST-blame assignment.
3. `--check` — type/symbol errors (or `--babble`: `icheck`/`ityper` bootstrap limits).
4. `--egraph` — effect-gate failures: find which callee introduces the effect.
5. `--borrowcheck-warn` first (see all violations), fix with ties/`defer`/tags,
   re-run `--borrowcheck` to gate.
6. `--pedantic` last — warnings-as-errors + style rewrites; `--pedantic-rwx N`
   shows first N findings (auto-fix leaves `*.idk.bak`).
7. Minimal repro: shrink to one `tests/`-style file before touching the compiler.

## Environment gotchas

- Forgetting `IDEKA_SRCDIR` ⇒ stdlib/config not found (native `idkc` locates
  them via it; from repo root `./idkc` also works relative to itself).
- Cross-arch compile ≠ run locally: use `--arch/--abi/--backend/--portable`
  ([`07`](07-compiler-toolchain.md)) and run only on a matching target/qemu.
- Stage2≠Stage3 after a compiler edit ⇒ nondeterminism or uninitialised state
  in the new pass — stop and find it; never ship a "close enough" stage3.
- `config/IDEKA_config.cfg` defaults are partly legacy (deprecated keys,
  Python-era values) — trust CLI flags + `compiler.target` per-compile.
