# 11 — Style (condensed)

Full canonical guide: `docs/style_guide.md` (736 lines — it *reflects* stdlib
convention; compiler does not enforce most of it, `--pedantic` enforces a
subset). This file is the agent-usable distillation.

## File skeleton (in this order)

```idk
#ifndef MY_LIB                      // include guard (re-importable files)
#def MY_LIB 1;

#import <standard.idk>, <math.idk>; // imports first, comma-sep, dependency order
#ifdef __WINDOWS__                  // platform imports immediately after
#import <net_windows.idk>;
#endif;

using standard::io::console,        // usings next, aligned, before declarations
      standard::math;
```

## Naming

| Thing | Convention | Example |
|---|---|---|
| Functions, locals | `snake_case` | `send_exact`, `fix_size` |
| Globals | `g_` prefix | `g_num_threads` |
| Structs / objects / enums | `PascalCase` | `WorkSlice`, `GLContext`, `TokKind` |
| Enum members, `const` values, `#def`s | `UPPER_CASE` | `TOK_IDENT`, `MAX_THREADS`, `SIM_W` |
| Type aliases (`as`) / stdint | lowercase | `u32`, `i64`, `size_t` |
| Win32/FFI types | as-declared | `HWND`, `DWORD` |
| Object lifecycle methods | double underscore | `__init`, `__exit` |

Single letters only for loop indices (`i,j,t,k`) / tight-math temporaries —
never in memory-sensitive code.

## Layout (match the surrounding file — compiler sources are orthonormal)

- Allman braces (open brace on its own line); statements end `;`; blocks `{ … };`.
- Banner section comments in non-trivial files:
  ```
  ///
    SECTION NAME
  ///
  ```
  (shorter `// ---` dividers inside a section — see guide).
- Align dense member/declarator sets on names/`=`; group same-type members
  comma-separated on one line when visually dense (`int row_start, row_end;`).
- Constants grouped by purpose under a comment, one `const` with aligned `=`.
- Return with both `return`/`->` present in-tree — follow the file's local habit.

## Enforcement reality

`--pedantic` promotes warnings to errors, enables borrowcheck, and flags
mechanical style issues with suggested rewrites (e.g. `!(a & b)` → `a !& b`,
`!(a | b)` → `a !| b`). For compiler/stdlib contributions, `--pedantic`-clean
is the bar. For user programs, the style guide is advisory — match it, don't
churn working code for cosmetics.
