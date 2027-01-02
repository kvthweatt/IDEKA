# 10 — DO / DO NOT: Pitfalls for AI Agents

> Most IDEKA errors from AI assistants are *imported habits* from C/C++/Rust/
> Python. Each row: the habit → IDEKA truth → do this instead. Full tables:
> [`04`](04-keywords-operators.md) operators, [`03`](03-types-pointers-memory.md) types.

## ⛔ Never do these (wrong in IDEKA)

| ✗ Habit | Why it's wrong here | ✓ Instead |
|---|---|---|
| `a && b`, `a \|\| b` | Logical ops are single `&` / `\|` (+ words `and`/`or`) | `a & b`, `a \| b` |
| `a & b` for bitwise, `&x` for address | `&` is *logical*; address-of is `@` | `` a `& b `` bitwise; `@x` address; `@= ` rebinds |
| `x != y` as comparison | `!=` is **not-assign**: `x = !y`. Silently corrupts logic | `x !== y` not-equal |
| `a ^ b` for xor | `^` is **power**, binds at `*` level | `a ^\| b` logical xor; `` a `^`\| b `` bitwise |
| `!x` for bit-not, `~x` for bit-not (C) | `!` is logical not; `~` is ownership tie; bitwise-not is `` `! `` | `` `!x `` |
| `if (x = y)` / assignment in conditions | Assignment banned in conditional contexts (by design) | compare `==`/`!==`; assign before the `if` |
| `await task`, prompt/future types | Async is colourless; **no `await` keyword exists** | launch as statement/init/RHS; join = first use/block end (§06) |
| Manual shift/mask endian code, `htonl` | Endianness is *in the type*; casts split bytes | `(byte[8])(u64)x`; `be32`/`le64` types |
| Assuming struct padding / C layout | Layout is exactly-as-written; no hidden padding | `sizeof/alignof/endianof` verify; `from`-recast |
| `data`, `object`, `interface`… as variable names | Keywords are reserved (`int data;` illegal) | pick non-keyword identifiers (§04 list) |
| Token-pasting/text macros to generate code | No token-macro hook exists (by design) | `#def`/`#psub` constants; `comptime`/`emitideka` for generation |
| C++ `template<>`, Rust `trait`/`enum` shapes, Java interfaces | Templates/traits/interfaces are IDEKA-specific (§05) | read spec sections; `union … trait {…}`; protocol ops `A:B` etc. |
| Effect-tagging a function that doesn't do the thing | Labels only matter via operators; wrong tags poison the graph | tag primitive sources in `ieffects_table.idk`; verify `--egraph` |
| `auto x = 5;` expecting `int` | `auto` infers *smallest* width (char-scale) — "not recommended" | declare the exact type |
| Loop-local decls reused across iterations | New stack slot *each iteration* by default | hoist decl, or `singinit` |
| Sprinkling `~` (tie) everywhere / lifetime annotations | Ties are opt-in sharpening; checker works bare | tie only real ownership transfers; `defer ffree` |
| Editing `standard.idk`, `build/` outputs, bootstrapped binaries | Header says do-not-modify; outputs are generated | edit `runtime/*.idk` / sources; re-bootstrap |
| Trusting `project_structure.md`, `docs/Compiler/*`, `scripts/readme.md`, `run_tests.py` | They describe the retired Python compiler (`.py`, `idkc.py`, clang `.ll`) | code > spec > examples ([`13`](13-sources-and-stale-docs.md)) |
| Regex-based "fixes" in compiler sources | Author rule: fixes must follow the language's own patterns | mirror the neighbouring `.idk` pass's idioms |
| Unconditional platform APIs (`windows.h`-style) | Platforms are `#ifdef` sibling files | `net_windows`/`net_linux` pattern (§08) |
| Guessing stdlib APIs / inventing namespaces | Names are IDEKA's own (`standard::io::console::println`) | grep stdlib doc + source header first |

## ✅ Do these

- **Skeleton every program** on `examples/helloworld.idk`: `#import <standard.idk>;`
  → `using standard::io::console;` → `def main() -> int { … -> 0; };`.
- **Compile in stages:** `--check` while drafting → full compile → run binary.
  Frontend bug? walk `-E → --lex → --parse → --dump` ([`09`](09-build-test-develop.md)).
- **Mine examples/tests first** for any feature (`examples/pointers.idk`,
  `ownership.idk`, `enum_demo.idk`…): they are the living syntax reference.
- **State exact types** (`data{32:64}`, `be32`, `ulong`) and let casts do
  byte/width work; verify layout with `sizeof/alignof/endianof/typeof`.
- **Prove, don't assert blindly:** `# effect {!IO}` only where the call tree
  is IO-free (check `--egraph`); `--borrowcheck` before claiming memory-safe;
  `--pedantic` as the final gate for compiler/stdlib work.
- **Release heap ownership visibly:** `defer ffree((byte*)~p);` or `(void)p;`
  on owned values; teach borrowcheck your allocator via `Mem.*.{Allocator,Deallocator}` tags.
- **Match the file you're in:** copy its guard/import/using order, banner
  style, naming ([`11`](11-style.md)); compiler passes mirror each other's patterns.
- **Update the record:** touch spec/`docs/` + this `.agents/` pack in the same
  change when surface changes; add a `tests/*.idk` (and example if user-facing).

## Subtle traps (compile-clean but wrong)

1. **`x != y;`** — compiles as not-assign. Classic silent corruption. Search
   generated code for `!=` used as comparison before debugging logic.
2. **`a == b `& c`** — *correct* IDEKA (`==` binds looser than bitwise), but
   C-trained readers misread it. Parenthesise when humans will read it.
3. **`x ^ y` in crypto/bit code** — compiles as *power*. Bitwise xor is `` `^| ``.
4. **String literals without `\0`** — in-tree idiom terminates explicitly
   (`"ok\n\0"`); byte* consumers may rely on it. Match surrounding code.
5. **`return` vs `->`** mixing is fine — don't churn files converting them.
6. **`emitideka` terminators `}#` vs `#}`** differ by intent (exit vs inner
   brace-close); both wrong-uses compile into wrong generated code (§06).
7. **Wrong-label effects** compile fine and prove nothing (or block legit code
   downstream) — always `--egraph` a new annotation once.
8. **`auto` width shrinkage** compiles fine and truncates. Declare types.
9. **Loop-local storage growth** compiles fine and grows the stack per iteration.
10. **`interface` modelled as method-list** compiles into a design that
    enforces the wrong thing — read `docs/interface_reference.md` first.
