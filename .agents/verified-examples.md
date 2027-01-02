# Verified Examples — Cookbook of Real Idioms

Every snippet below is taken from, or is a verbatim subset of, the cited repo
file (path given per snippet). Nothing here was invented for this pack.
`[STABLE]` = implemented + covered in-tree (execution caveat in
[`README.md`](README.md) methodology).

## 1. Hello World / entry point `[STABLE]` — `examples/helloworld.idk` (complete)

```idk
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    println("Hello World!");
    -> 0;
};
```

## 2. Comptime execution `[STABLE]` — `test.idk` (complete file)

```idk
#import <standard.idk>;

using standard::io::console;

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

def main() -> int
{
    return 0;
};
```

## 3. Pointers: `@`, `(@)`, deref `[STABLE]` — `examples/pointers.idk` (core, verbatim)

```idk
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    uint x, y = 10, 0;

    uint* px, py = @x, @y;

    u64 kx = px;

    // (@) is address-cast. It reinterprets the number as an address
    py = (@)kx;

    if (x == 10 & y == 0 & *py == x & px == py & px == (@)kx)
    {
        print("Success, y unchanged, py points to x.\n\0");
        print((uint)*py);
        return 0;
    };

    return 0;
};
```

## 4. Heap allocation + release `[STABLE]` — `examples/heap.idk` (complete)

```idk
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    heap int score = 1500;

    println(f"the heap value is {*score}");
    (void)score;
    return 0;
};
```

## 5. Ownership tie `~` `[STABLE-cov]` — `examples/ownership.idk` (tie idiom lines)

```idk
def bar(~int y) -> ~int  // returns a tied type
{
    return ~y;
};

def main() -> int
{
    ~int x, y, z;
    int  w = 5;

    x = bar(~y);
    z = ~w;
    // … (the example then redeclares `int w = 10;` — redeclaration
    // legality is [UNVERIFIED], see grammar file; copy only the tie lines)
    println(z);
    return 0;
};
```

## 6. Enum + tagged union `[STABLE]` — `examples/enum_demo.idk` (core, verbatim)

```idk
enum my_enum
{
    GOOD_RETURN,
    BAD_RETURN_1
};

union tag_union
{
    int x;
    char y;
} my_enum;

def main() -> int
{
    tag_union myT;

    myT._ = my_enum.GOOD_RETURN; // ._ to access the union tag.

    switch (myT._)
    {
        case (0)
        {
            print("Tagged unions working!\n\0");
        }
        default {};
    };
    return my_enum.GOOD_RETURN;
};
```

## 7. Structs + member biteration `[STABLE]` — `examples/struct_biteration.idk` (complete)

```idk
#import <standard.idk>;

using standard::io::console;

struct S
{
    int x;
    float y;
};

main()->int
{
    S y = {10, 3.14};

    for (`x in y)
    {
        print(int(x));
    };
    flush();
    -> 0;
};
```

## 8. Control flow expressions `[STABLE]` — `examples/if_expr.idk` + `examples/ternary.idk`

```idk
// if_expr.idk — if as an expression
int x = 5;
int y = x if (x == 5) else 2;
if (y == x)
{
    print("if expressions working!\n\0");
};

// ternary.idk — ?: and word comparison `is`
int x = 0;
int y = 5;
int z = x < y ? y : 0;
if (z is 5)
{
    print("Success!\0");
};
```

## 9. Variadic functions `[STABLE]` — `examples/variadic.idk` (core, verbatim)

```idk
def variadic(int x, ...) -> void
{
    print(double(x)); print();
    print(...[0]); print();
    print(...[1]); print();
    print(...[2]); print();
};

def main() -> int
{
    variadic(1,2,3,4);
    return 0;
};
```

## 10. Effects: declaration, origin, exclusion `[STABLE]` / `Alloc` `[UNVERIFIED]` (D5)

```idk
// examples/effect.idk L14-19 — effect declarations
effect ShadowStack { *Hook & !@Unsafe & !Alloc };
effect SafeDetour  { *Hook.Detour & ^Alloc };
effect RealTime    { !Alloc & !IO & !Throw };
effect NetworkIO   { *IO.Socket & [Mem.Write | Mem.Read] };
effect HookContext { *Hook & !@Unsafe & !IO };

// examples/effect.idk L41-42 — origin annotation on a prototype leaf
leaf_heap() -> void* # effect {*Alloc.Heap};
```
Failing case (documented violation, `readme.md`): `checksum` tagged
`# effect {!IO}` calls `println` (IO.Console) → compile error
"[effect error] exclusion … Function checksum excludes effect IO but calls
function println which introduces it". Use `Mem.*` labels (registered in
`ieffects_table.idk`) in new code; `Alloc.*` in the example is drift D5.

## 11. Borrow checking: violation vs clean `[STABLE-cov]` — `tests/fbc_test.idk`

```idk
// Case 1 (violation): Expected: [FBC] use_after_free on the *p line
def test_uaf_deref() -> int
{
    byte* p = (byte*)fmalloc((u64)64);
    ffree((u64)p);
    byte x = *p;
    return (int)x;
};

// Case 6 (clean): no violations expected
def test_clean_path() -> byte
{
    byte* p = (byte*)fmalloc((u64)64);
    p[0] = (byte)0xFF;
    p[63] = (byte)0x01;
    byte first = p[0];
    ffree((u64)p);
    return first;
};
```
Run with `--borrowcheck` to see the checker verdicts (comments are the
file's own expectations). `ffree((u64)p)` cast style is verbatim in-tree.

## 12. Async, colourless + async tag + object `[STABLE-cov]` — `examples/async_method_task.idk` (complete)

```idk
#import <standard.idk>, <atomics.idk>, <threading.idk>;
using standard::io::console;

async Disjoint(a) { a # a; };

object W
{
    i32 base;
    def __init(i32 b) -> this { this.base = b; return this; };
    def __exit() -> void { return; };
    def __expr() -> i32 { return this.base; };

    async run(i32* t, i32 lo, i32 hi) -> i32
    {
        i32 i = lo;
        while (i < hi) { t[i] = i + this.base; i++; };
        return hi - lo;
    } #<Disjoint>(this);
};

main() -> int
{
    W w(10);
    i32[8] t;
    i32 n = w.run(@t[0], 0, 8);
    print(f"n={n} t0={t[0]} t7={t[7]}\n\0");
    return 0;
};
```
Note: launch-as-initializer (`i32 n = w.run(…)`) is a task position; first
use in the `print` joins it. No `await` anywhere.

## 13. Modules & multi-file imports `[STABLE]` — `tests/loader/{a,b,seg_root}.idk`

```idk
// tests/loader/a.idk — root: b brings in c; second import of b brings nothing (once-only)
#import "b.idk";
int x = 1;
#import "b.idk", "c.idk";
int y = 2;

// tests/loader/b.idk
int bb = 1;
#import "c.idk";

// tests/loader/seg_root.idk — segment selectors (+ union, ! drop, ^ drop-shared)
#import "seg.idk : A";
#import "seg.idk : B + !A";
#import "seg.idk : ^A";
```
Whole-file vs segment double-read rule and selector operators:
grammar file §Modules (spec L363-392).

## 14. C FFI declaration `[STABLE]` — `scripts/run_tests.idk` extern block + `examples/burning_ship.idk:147`

```idk
extern def !! GetTickCount() -> DWORD;   // examples/burning_ship.idk L147 (single-line, no-mangle)

extern
{
    def !!
        system(byte*) -> int;
};                                          // scripts/run_tests.idk (both OS branches)
```
Link the library at build time via the normal `idkc` chain / `ilink -l`.

## 15. Exact-width & C-layout types `[EVOLVING]` — `src/stdlib/math.idk` head

```idk
union SfDouble { double d; u64 u; };       // under #ifdef __THUMB__ in math.idk
cstruct POINT { int x, y; };               // C layout (D3) — stdlib usage, no dedicated test found
struct Complex { double re, im; };
```
Plus the spec byte-split cast (readme/spec): `len_block[0..7] = (byte[8])(u64)aad_bits;`

## 16. Object traits (interfaces side) `[STABLE-cov]` — `scripts/gen_tests.idk` L237-238 = `tests/generated/interfaces/i_0000.idk` L4-5

```idk
object trait Connectable { def connect() -> bool; };
object trait Queryable   { def query(int q) -> int; };
```
(Two trait grammars exist — union traits differ; see drift D7 and
[`type-system-and-memory.md`](type-system-and-memory.md). Template/constraint
syntax is spec-defined; no snippet is reproduced here because no minimal
template program was read verbatim in this audit — consult spec §Templates
before writing one, do not guess C++ shapes.)
