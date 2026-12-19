<h1 align="center">IDEKA v3.0.1 "Gracious Guillotine"</h1>

<p align="center">
    <img width="512" height="512" alt="IDEKA Logo" src="https://github.com/user-attachments/assets/58da57a7-1924-48a2-ba29-c2040d9343eb" />
</p>

<p align="center">
  <a href="https://discord.gg/Y9RhdWThmB">Discord</a> ·
  <a href="https://fluxspl.org/ide">Online Compiler</a> ·
  <a href="docs/Specs/language_specification.md">Language Specification</a> ·
  <a href="docs/learn_IDEKA_intro.md">Getting Started</a> ·
  <a href="about.md">About</a>
</p>

---

IDEKA ("I Don't Even Know Anymore") is a compiled, statically typed systems programming language with the performance of C and a type system that goes further than C in every direction that matters.

**At a glance**

- **No Python and no LLVM.** v3.0.1 ships native installers for Windows and Linux on x86-64 and ARM64. One download installs the compiler, the VM, the Praetor IDE, the standard library, and a ready-made config. Nothing else is needed to write and build IDEKA programs. See [Install](#install).
- Source files use the `.idk` extension and the compiler is `idkc`. The compiler is written in IDEKA and is self-hosted, with its own backend, assembler, and linkers (ELF, PE, Mach-O), targeting x86-64 and ARM64.
- Memory is stack-first. Everything lives on the stack unless you ask for `heap`, there is no garbage collector, and there is no runtime.
- Memory safety is opt-in. The borrow checker runs when you pass `--borrowcheck` (errors), `--borrowcheck-warn` (warnings), or `--pedantic`. Ownership is opt-in per variable with the tie operator `~`.
- Effects drive the borrow checker. What allocates and what frees is not a hard-coded list of names, it is read from the effects a function is tagged with. Write your own allocator, tag it `# effect {*Mem.Heap.Allocator}`, tag its release function `# effect {*Mem.Heap.Deallocator}`, and the borrow checker reports leaks, double frees, and use after free for pointers from your allocator exactly as it does for the standard one.
- It was previously called Flux. The old `.fx` extension and the Flux name are retired.

**Features**

- **Endianness as a type property:** The compiler can catch a big-endian typed value passed to a little-endian typed parameter and convert values on assignments crossing an endianness-barrier, totally eliminating entire classes of functions and footguns where you forget to swap bytes.
- **Bits are first class.** Bits can be sliced, iterated over, indexed from a value, and you can take slices of slices. You can snip out a run of bits from the middle of a struct, across member boundaries, or from any starting position with bit pointers. This eliminates the headache of bit shifting and masking boilerplate which we've all gotten used to by writing wrappers over our operations.
- **Compile-time code generation.** A built-in VM runs IDEKA at compile time and `emitideka` writes new definitions into your program. Write regular loops, emit regular code.
- **There is no token parsing exposed** so the language can't be changed per domain. This eliminates the ability to change the language in unexpected ways. Ideka's grammar and syntax was very deliberately designed, allowing arbitrary token parsing via some kind of macro hook would totally ruin that. You never have to wonder what context you're in or if someone's token parser has an edge case.
- **Interfaces** that govern which objects may call, feed, and be called from which other objects, enforced by the compiler. More than just a list of "what this one thing can do". It's a data flow protocol between two or more objects. Calling a function is not passing data, passing data by parameter is calling a function. Returning data is passing data, but not by parameter. The relationships are asymmetrical, with more in development.
- **A borrow checker and opt-in ownership.** `--borrowcheck` checks aliasing, use after free, double free, leaks, and async tasks. The tie operator `~` marks a value as owned: a tied value must be untied on use (`consume(~x)`), can be used once, and moves only into tied parameters and variables. Using `x` again after `consume(~x)` is a compile error.
- **A borrow checker that learns your allocator.** The checker does not know `fmalloc` by name. It reads effects. Any function tagged `# effect {*Mem.Heap.Allocator}` is an allocator, any function tagged `# effect {*Mem.Heap.Deallocator}` releases memory, and a function with both reallocates. Bump allocators, pools, slabs, arenas, and externs from a C library all work, with or without a body, and the checker then tracks their pointers for leaks, double free, and use after free across branches, loops, `defer`, and function calls. Leave the tags off and the same code is invisible to the checker. See [Teach the borrow checker your allocator](#teach-the-borrow-checker-your-allocator).
- **A module system** with per-module build settings, declared dependencies, and overrides, and the ability to lock build settings from being overridden by other modules. The module system only controls where the checks apply. For example, a module can lock the `borrow_check` build setting to true so any module using it cannot turn the checker off for that module. Libraries with modules can carry their own safety with them.
- **Effects:** Instead of hard-coded compiler knowledge of IO and other effects found in most languages with them, Ideka effects are inert labels - the active parts doing the work are the operators which relate effects together. `!@` means not-attenuatable, meaning this effect propagates up to callers and cannot be laundered away. For example, the functions `print()` and `println()` have `#effect {!@IO}`, meaning functions calling `print` and `println` will have `IO` in their effect set, and `# attenuate {IO}` on the parent function will be a compiler error. 
- **Recursive C-to-IDEKA translation (cit.py):** The repo includes cit.py, a libclang-based translator that doesn't just convert a single C file - it recursively walks `#includes` and translates the transitive include graph (including CRT/system headers when `cstdlib.output_root` is configured) into `.idk` files, handling cstruct layouts, bitwise/pointer rewrites, sizeof bit-width scaling, switch fallthrough/goto lowering, and hoisting conditional assignments.

It is not a C derivative, and it is not a safe language in the Rust sense. It is a high-trust language that gives you sharp tools and expects you to use them correctly. It is dense, with a high learning curve and a high skill ceiling. Most languages give you some form of type safety, IDEKA lets you create your own.

The language was previously called Flux. Some names in the compiler still carry it and will follow the new names in upcoming patches.

---

## Install

**IDEKA v3.0.1 needs no Python and no LLVM.** Download the installer for your platform from [fluxspl.org/downloads](https://fluxspl.org/downloads), run it, and follow the guided setup: welcome, license, install location, install. It installs:

- `idkc`, the compiler
- `idkvm`, the VM that runs compile-time code
- Praetor, the IDEKA IDE
- the standard library
- the compiler config, already pointing at the installed standard library

Installers are available for Windows and Linux, each on x86-64 and ARM64. There is no macOS installer yet.

### If you cannot run the installer

If there is no installer for your platform, or you cannot run it, you can bootstrap the compiler from a clone of the repo. This is the only case that needs Python and LLVM, and only for the first build, because there is no native compiler yet to build it:

- Run `python idkc.py idkc.idk`, or
- run the setup script at `repo_root\scripts\setup.py`, which automates setup, configuration, and bootstrap.

After that the native compiler builds itself and neither Python nor LLVM is used again. The Python compiler is deprecated for active development and stays in the repo only for this bootstrap.

If you have installed IDEKA with the installer, you do not need any of this. Clone the repo and build it with the installed `idkc`.

---

## A First Look

A struct filled in with a block, a byte pulled apart with bit slices, the bits reversed in one assignment, and a three-way comparison operator the language does not ship with:

```
struct Pixel { byte r, g, b, a; };

operator (int L, int R) [<=>] -> int
{
    if (L < R) return -1;
    if (L > R) return  1;
    return 0;
};

def main() -> int
{
    data{4} as u4;

    Pixel p;
    p { .r = 0xB4; .g = 3; .b = 7; .a = 255; };       // block assignment

    byte r  = p.r;
    u4   hi = r[0``3];                                // bit slice: top nibble
    u4   lo = r[4``7];                                // bottom nibble
    r[0``7] = r[7``0];                                // reverse all eight bits

    println(f"{int(hi)} {int(lo)} {int(r)} {p.g <=> p.b}");
    return 0;
};
```

```
11 4 45 -1
```

## Define Your Own Operators

Declaring an operator extends the grammar. It can be punctuation or a word, and it can take any types you like. You can define unary prefix and postfix like `&a` or `b&`, binary like `a %% b`, ternary like `a <: b :> c`, circumfix like absolute value `|x|`, and a new kind of operator called a <a href="https://github.com/kvthweatt/IDEKA/blob/main/docs/Specs/language_specification.md#variadic-operator">variadic operator</a>. The stdlib does not actively declare or use any operators that are not built-in to the compiler such as `%%` or `<:` for auditability.

```
struct Vec2 { float x, y; };

// A new operator made of punctuation
operator (int L, int R) [<=>] -> int
{
    if (L < R) return -1;
    if (L > R) return  1;
    -> 0;                   // the return arrow -> can substitute the return keyword.
};

// A new operator made of a word
operator (int L, int R) [NAND] -> int
{
    -> L !& R;
};

// Operators take any type: here, two Vec2 pointers
// return-only functions can collapse and have their braces {} eliminated.
operator (Vec2* L, Vec2* R) [DOT] -> float -> L.x * R.x + L.y * R.y;

def main() -> int
{
    Vec2 a = {1.0, 2.0},
         b = {3.0, 4.0};
    Vec2* pa @= a,
          pb @= b;

    println(f"{pa DOT pb}");                       // 11.0
    println(f"{7 <=> 3} {3 <=> 7} {5 <=> 5}");     // 1 -1 0
    println(f"{6 NAND 1} {6 NAND 2}");             // -1 -3  (bitwise: `! is complement on integers)
    return 0;
};
```

Custom operators parse at one fixed precedence tier, between `+`/`-` and `*`/`/`, always left-associative. Parenthesize at the call site to bind them tighter or looser. Contracts attach to operators exactly as they do to functions, and built-in operators can be overloaded for your own types.

---

## Block assignment

Stop repeating the name. Any struct variable, or any indexed element of an array of structs, takes a block:

```
struct Entry { int key, size; byte* name; };

def main() -> int
{
    Entry[4] table;

    // Block assignment works on a variable...
    Entry first;
    first
    {
        .key  = 1;
        .size = 64;
        .name = "alpha\0";
    };

    // ...and on an indexed element
    table[2]
    {
        .key  = first.key + 1;
        .size = first.size * 2;
        .name = "beta\0";
    };

    // Struct literals use the same shape
    Entry third = {3, 256, "gamma\0"};

    println(f"{table[2].key} {table[2].size} {table[2].name} {third.name}");
    return 0;
};
```

```
2 128 beta gamma
```

---

## Bits are first class

### Bit slices and bit indexing

`x[a``b]` reads or writes bits `a` through `b`. ``x[`i]`` addresses a single bit. Bit 0 is always the most significant bit, and numbering runs straight through struct field boundaries because structs have no hidden padding. A reversed range, like `x[7``0]`, reads the bits in reverse order.

```
struct Pair { int a, b; };

def main() -> int
{
    data{4} as u4;
    data{1} as bit;
    byte x = 0xA5;
    u4 hi = x[0``3]
       lo = x[4``7];
    println(f"{int(hi)} {int(lo)}");

    u32 packed = 0x12345678;
    packed[24``31] = 0xFF;
    println(f"{packed}");

    u16 w = 0xABCD;
    u4 n = w[4``7];
    println(f"{int(n)}");

    byte r = 0b11010010;
    r[0``3] = r[3``0];
    println(f"{int(r)}");

    Pair p = {5, 10};
    u4 nib = p[60``63];
    println(f"{int(nib)}");
    return 0;
};
```

```
10 5
305420031
11
178
10
```

```
def main() -> int
{
    byte flags = 0b10100000;
    int a = flags[`0],
        b = flags[`1],
        c = flags[`2];
    println(f"{a} {b} {c}");
    flags[`7] = 1;
    flags[`0] = 0;
    println(f"{int(flags)}");
    u16 w = 0x8001;
    int hi = w[`0],
        lo = w[`15];
    println(f"{hi} {lo}");
    return 0;
};
```

```
1 0 1
33
1 1
```

```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    byte b;

    b[`7] = 1;

    println("Success!") if (b == 1);

    int i = 420691337;

    data{13} as d13;

    d13 d = 0b1010101010101;

    for (`x in i)  // "for bit x in i"
    {
        print((int)x);  // x is a data{1} type
    };

    print();

    for (`x in d)
    {
        print((int)x);
    };

    -> b[`0];
};
```

```
Success!
00011001000100110011110110001001
1010101010101
```

### Width, alignment, and endianness are part of the type

```
signed data{13:16} as strange13;   // 13-bit signed, 16-bit aligned
data{3}            as tiny;        // 3-bit unsigned (0-7)
data{7:8}          as aligned7;    // 7-bit with 8-bit alignment
data{5}[10]        as 5b_array;    // Array of ten 5-bit values

data{16}    as be16;   // Big-endian 16-bit  (default)
data{16::0} as le16;   // Little-endian 16-bit

// Assigning between endian types emits a byte swap automatically
le16 host   = (be16)network_value;
```

You are not masking bits out of a `uint32_t`. You are working with the type you actually have.

### 16 lines of C become 2 lines of IDEKA

This is real cryptography code. The C version is a manual byte-by-byte extraction. The IDEKA version is a direct consequence of how the type system works.

**C:**
```c
len_block[0]  = (byte)((aad_bits >> 56) & 0xFF);
len_block[1]  = (byte)((aad_bits >> 48) & 0xFF);
len_block[2]  = (byte)((aad_bits >> 40) & 0xFF);
len_block[3]  = (byte)((aad_bits >> 32) & 0xFF);
len_block[4]  = (byte)((aad_bits >> 24) & 0xFF);
len_block[5]  = (byte)((aad_bits >> 16) & 0xFF);
len_block[6]  = (byte)((aad_bits >>  8) & 0xFF);
len_block[7]  = (byte)( aad_bits        & 0xFF);
len_block[8]  = (byte)((cipher_bits >> 56) & 0xFF);
// ... 8 more identical lines
```

**IDEKA:**
```
len_block[0..7]  = (byte[8])(u64)aad_bits;
len_block[8..15] = (byte[8])(u64)cipher_bits;
```

Casting an integer to a fixed-size byte array packs the bytes big-endian into the array. No masking. No shifting. No loop. And with `be32` as a real type, the SHA-256 finalisation loop becomes eight lines with no `htonl` in sight:

```
hash[0..3]   = (byte[4])(be32)ctx.state[0];
hash[4..7]   = (byte[4])(be32)ctx.state[1];
// ...
hash[28..31] = (byte[4])(be32)ctx.state[7];
```
turns into:
`hash[0..31] = (byte[32])(be32)ctx.state[0..7];`


### Zero-copy packet parsing

```
struct Packet
{
    data{8}  type;
    data{16} length;
    data{32} timestamp;
    data{32} checksum;
};

def parse(byte* buf) -> void
{
    Packet pkt from buf;   // Reinterpret buf's bytes as a Packet in place. buf is consumed.

    println(f"Type:      {int(pkt.type)}");
    println(f"Length:    {pkt.length}");
    println(f"Timestamp: {pkt.timestamp}");
};
```

`from` recasts a byte buffer into a struct without copying. What you declare is what you get in memory.

---

## Interfaces

An interface says how objects may interact, and the compiler holds them to it. `A : B` lists the methods an `A` may call on a `B`. Call anything else and the program does not compile. Two more forms control which return values may be passed across the boundary (`B(A)`) and which methods may be called from inside the other object's methods (`A -> B`).

```
object trait Queryable  { def query(byte* sql) -> byte*; };
object trait Connectable { def connect() -> bool, disconnect() -> bool; };

interface Database(A: Connectable, B: Queryable)
{
    A : B { connect() -> bool };
};

object Client, Store;

object Store
{
    def __init() -> this -> this;
    def __exit() -> void {};
    def __expr() -> Store* -> this;

    def query(byte* sql) -> byte* -> sql;
    def connect() -> bool -> true;
    def disconnect() -> bool -> true;
};

object Client
{
    def __init() -> this -> this;
    def __exit() -> void {};
    def __expr() -> Client* -> this;

    def connect() -> bool -> true;
    def disconnect() -> bool -> true;

    def go(Store* s) -> void
    {
        s.connect();      // listed in A : B, allowed
        s.disconnect();   // not listed, compile error
    };
} : Database(this, Store);

def main() -> int
{
    Client c();
    Store  s();
    return 0;
};
```

```
Interface violation: Client is not permitted to call disconnect from Store
```

Attaching an interface also requires both sides to satisfy the traits it names, checked at compile time.

---

## Compile-time execution

IDEKA runs itself at compile time. A `comptime` block executes inside the compiler, in the built-in VM, with file and console I/O available. Its results can become part of your program.

```
comptime
{
    // Runs inside the compiler. Nothing here exists in the binary.
    int a,
        b = 1,
        t, n,
        max = 30;
    while (n < max)
    {
        t = a + b;
        a = b;
        b = t;
        n++;
    };
    compiler.io.console.println(f"[comptime] fib({max}) = {a}");

    emitideka
    {
        def ~$f"fib{max}"() -> int { return ~$f"{a}"; };
    };
};

def main() -> int
{
    println(f"{fib30()}");     // a constant, computed before the program existed
    return 0;
};
```

```
[comptime] fib(30) = 832040      <- printed by the compiler
832040                           <- printed by the program
```

### Generate code with `emitideka`

`emitideka` injects real IDEKA definitions into the program from inside a comptime block. Combine it with comptime loops and you get code generation without a macro preprocessor. Here a loop writes four functions, then builds a `dispatch` function whose `switch` is assembled one case at a time:

```
#def NUM_OPS 4;

comptime
{
    byte*[NUM_OPS] op_names = ["add", "sub", "mul", "div"],
         [NUM_OPS] op_exprs = ["a + b", "a - b", "a * b", "a / b"];

    // One function per operation: op_add, op_sub, op_mul, op_div
    int i;
    byte* nm,
          expr;
    while (i < NUM_OPS)
    {
        nm   = op_names[i];
        expr = op_exprs[i];
        emitideka
        {
            def ~$i"op_{}":{nm} (int a, int b) -> int { return ~$expr; };
        };
        i++;
    };

    // Open dispatch() and its switch, then drop back into comptime with }#;
    emitideka
    {
        def dispatch(int id, int a, int b) -> int
        {
            switch (id)
            {
    }#;

    // One case per operation, emitted from a loop
    int j, jv;
    while (j < NUM_OPS)
    {
        nm = op_names[j];
        jv = j;
        emitideka
        {
                case (~$f"{jv}") { return ~$i"op_{}":{nm;} (a, b); }
        };
        j++;
    };

    // Close the switch and the function
    emitideka
    {
                default { return -1; };
           #};
       #};
    };
};

def main() -> int
{
    println(f"{dispatch(0, 12, 4)} {dispatch(1, 12, 4)} {dispatch(2, 12, 4)} {dispatch(3, 12, 4)} {dispatch(9, 1, 1)}");
    return 0;
};
```

```
16 8 48 3 -1
```

`}#;` leaves an `emitideka` block without closing the construct being built, so you can run ordinary comptime code between pieces. `#};` closes a brace inside generated code. The finished function is parsed like any other and is part of the AST.

### Drop into VM assembly

You can write VM assembly inside a comptime block and modify comptime variables directly:

```
comptime
{
    int x = 5;

    idkvm
    {
        LOCAL_GET x
        PUSH 10
        ADD
        LOCAL_SET x
    };

    compiler.io.console.print(f"x is now {x}\n");   // Prints: x is now 15
};
```

(`emitideka` and `idkvm` are becoming `emitideka` and `idekavm`.)

### Comptime control flow

Named comptime blocks are `goto` targets, so you can build loops out of them:

```
comptime A
{
    // per-iteration setup
    goto B;
};

comptime B
{
    // more work
    if (condition) { goto A; };   // Loop back to A
};
```

---

## Modules

A module is a named group of declarations with its own build settings. Settings are set by the module itself, and a module sees only what it asks for with `#[requires]`.

```
module Math
{
    square(int x) -> int -> x * x;
    cube(int x)   -> int -> x * x * x;
}
# build
{
    !+#[borrow_check] = true        // locked: no other module can switch this off
};

module Logging
{
    log(byte* msg) -> void -> println(msg);
}
# build
{
    #[dce] = true
};

module App
{
    main() -> int
    {
        log("starting\0");
        println(f"{square(7)} {cube(3)}");
        return 0;
    };
}
# build
{
    #[entrypoint] = this,
    #[name]       = "app",
    #[requires]   = {Math, Logging},
    #[override for Logging] = { #[effect_check] = false }
};
```

```
starting
49 27
```

Each `# build` block is plain data the compiler reads:

| Tag | What it does |
|---|---|
| `#[entrypoint] = this` | Marks the program's entry module. A file with several modules that define `main` builds each as its own program. |
| `#[name]`, `#[target]`, `#[debug]` | Output name, kind (`executable`, `library`, `bootloader`, `compact`, `driver`), and Debug or Release layout. |
| `#[requires] = {A, B}` | The modules this one uses. Only these, and what `from "file.idk"` pulls in, are built into it. |
| `#[borrow_check]`, `#[effect_check]`, `#[dce]` | Per-module checks and dead code elimination. |
| `#[using]`, `#[platform]` | Namespaces made visible to the module, and the platforms it builds for. |
| `!+#[tag]` | Locks a setting so no other module can override it. |
| `#[override for {M}] = { ... }` | Changes `M`'s settings as `M` is built into this program. The module closest to the entry wins. |

Dependencies are enforced. A module cannot call into a module it does not require, and it cannot override one:

```
module B
{
    main() -> int { foo(); return 0; };    // foo() lives in module A
}
# build
{
    #[entrypoint] = this,
    #[override for A] = { #[borrow_check] = false }
};
```
```
Module error: module 'B': cannot override module 'A' because 'B' does not use it.
Add '#[requires] = {A}' to the build settings of 'B' first
```

---

## And more

### Contracts

```
contract NonZero(a, b)
{
    assert(a != 0, "a must be nonzero");
    assert(b != 0, "b must be nonzero");
};

def divide(int a, int b) -> int : NonZero(a, b) -> return a / b;

operator (int L, BigInt R) [+] -> BigInt : NonZero(L, R)
{
    // Contracts apply to operators too
};
```

Contracts are pre- and post-condition blocks attached to functions and operators as part of their specification, not their implementation. They transform into assertions at the call boundary, and can contain any statement that can go inside a function.

### Templates with type geometry constraints

```
constraint NoNarrowing(A)
{
    A !`< A    // A must never be narrowed anywhere in this template body
};

def serialize<T: int, :{NoNarrowing}>(T x) -> byte -> return 5 + x;   // Compile error: narrowing T to byte violates NoNarrowing
```

`!`<` is not a predicate on a concrete type. The compiler walks the instantiated function body and finds the actual narrowing. Template constraints express relationships between types, not just properties of a single type.

### Teach the borrow checker your allocator

Most languages hard-code which functions allocate. In IDEKA the borrow checker reads effects instead, so an allocator is whatever you tag as one. This is a complete bump allocator that never calls `fmalloc`:

```
byte[4096] arena;
int top = 0;

def bump_get(int n) -> byte*
{
    byte* p = @arena[top];
    top += n;
    -> p;
} # effect {*Mem.Heap.Allocator};

def bump_put(byte* p) -> void
{
    ->;
} # effect {*Mem.Heap.Deallocator};

def main() -> int
{
    byte* a = bump_get(16);
    a[0] = 1;
    -> 0;                  // --borrowcheck: heap_leak, a was never released
};
```

Add `bump_put(a);` and it passes. Add it twice and you get `double_free`. Use `a[0]` after it and you get `use_after_free`. Remove the two tags and the checker sees nothing at all, because as far as it knows `bump_get` is an ordinary function that returns a pointer.

The tags are:

| Tag | Meaning to the borrow checker |
|---|---|
| `# effect {*Mem.Heap.Allocator}` | Returns a fresh allocation that must be released |
| `# effect {*Mem.Heap.Deallocator}` | Releases the pointer it is given |
| both | Reallocates: releases the old pointer, returns a new one |
| `Mem.Virtual.*` | Same roles for page-based allocators (`VirtualAlloc`, `mmap`) |

It works on declarations too, so you can teach the checker about a C allocator you link against:

```
extern
{
    def !!slab_get(int) -> byte*  # effect {*Mem.Heap.Allocator};
    def !!slab_put(byte*) -> void # effect {*Mem.Heap.Deallocator};
};
```

The standard library does exactly this for `fmalloc` and `ffree` in `src/stdlib/runtime/memory.idk`. There is nothing special about them.

Here's the effect graph of `examples/helloworld.idk`:
<img width="1664" height="1184" alt="image" src="https://github.com/user-attachments/assets/0e41c087-1f8b-4a50-9b7f-78f46db4df5a" />


### Opt-in ownership

```
def consume(~int z) -> void {};   // Takes a tied parameter

def main() -> int
{
    ~int x;   // Tied variable

    consume(~x);   // Transfer ownership into consume
    consume(~x);   // Compile error: x has already been untied

    return 0;
};
```

Ownership is opt-in per type. Apply it where you need move semantics. The rest of your program has no borrow checker.

### Inline assembly with architecture guards

```
def exchange64(i64* ptr, i64 value, i64* out) -> void
{
    #ifdef __ARCH_X86_64__
    volatile asm
    {
        movq $0, %rsi
        movq $2, %rdi
        movq $1, %rax
        xchgq %rax, (%rsi)
        movq %rax, (%rdi)
    } : : "r"(ptr), "r"(value), "r"(out) : "rax", "rsi", "rdi", "memory";
    #endif;

    #ifdef __ARCH_ARM64__
    volatile asm
    {
    .retry:
        ldaxr x0, [$0]
        stlxr w3, x1, [$0]
        cbnz  w3, .retry
        str   x0, [$2]
    } : : "r"(ptr), "r"(value), "r"(out) : "x0", "w3", "memory";
    #endif;
};
```

### Raw bytecode functions

```
byte[] some_bytecode = [0x48, 0x31, 0xC0, 0xC3];  // xor rax,rax ; ret

{}* fp()->void = @some_bytecode;

fp();
```

---

## Design principles

- Everything is stack allocated unless you write `heap`
- Everything is zero-initialized on declaration unless you specify otherwise
- Struct fields have no hidden padding - layout is exactly what you declare
- The compiler does not add safety overhead you did not ask for
- Endianness, alignment, and bit width are type properties, not runtime concerns
- Explicit is better than implicit

---

## Current status

The syntax and grammar are stable and will not change. The compiler works. Real programs run. The standard library is the current focus of development.

**What exists:**
- Self-hosted native compiler, with native installers for Windows and Linux (x86-64 and ARM64) that need no Python and no LLVM
- Compiler source in IDEKA
- Language Server Protocol (LSP)
- Package Manager (FPM)
- [Online Compiler / IDE](https://fluxspl.org/ide)
- [Language Specification](docs/Specs/language_specification.md)
- [Beginner Tutorial](docs/learn_IDEKA_intro.md) and [Adept Tutorial](docs/learn_IDEKA_adept.md)
- Style Guide, Keyword Reference
- Windows, Linux, and macOS setup guides
- C->IDEKA translation utility

**In progress:**
- Standard library expansion
- Build tooling
- IDE

---

## Requirements

- **To use IDEKA:** nothing. The installer needs no Python and no LLVM.
- **If you cannot run the installer:** Python 3.12+ and LLVM 21+, only for the first bootstrap.

---

## Get involved

- **Discord:** [discord.gg/wVAm2E6ymf](https://discord.gg/Y9RhdWThmB)
- **Online IDE:** [fluxspl.org/ide](https://fluxspl.org/ide)
- **GitHub:** [github.com/kvthweatt/IDEKA](https://github.com/kvthweatt/IDEKA)

---

## Star History

[![Star History Chart](https://api.star-history.com/svg?repos=kvthweatt/IDEKA&type=date&legend=top-left)](https://www.star-history.com/#kvthweatt/IDEKA&type=date&legend=top-left)

---

---

## RepoBeats

![Repobeats analytics](https://repobeats.com/kvthweatt/IDEKA?theme=dark&size=medium&period=90)

---

*Copyright (C) 2024 Karac Von Thweatt. All rights reserved.*