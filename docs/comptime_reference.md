# Compile-Time Programming: `comptime`, `emitideka` and the `compiler` namespace

IDEKA can execute itself at compile time. A `comptime` block is ordinary IDEKA code that the compiler executes in its own virtual machine (IDKVM) while it compiles your program. The block can compute, read and write files, inspect the program being compiled, and generate new source code with `emitideka`. Nothing of a `comptime` block reaches the final binary except the code it emits.

This document covers:

1. [`comptime` blocks](#comptime-blocks): where they can be written and how they run
2. [Named blocks, `goto` and scope](#named-blocks)
3. [`emitideka`](#emitideka): generating code, splicing, and `~$` interpolation
4. [The `compiler` namespace outside `comptime`](#compiler-outside)
5. [Compiler API reference](#api): I/O, imports, IDKVM tools
6. [Reflection: `compiler.symbol_table`](#reflection)
7. [Target information: `compiler.target`](#target)
8. [Errors and limits](#limits)

Requires `#import <standard.idk>` for the reflection structs (`IDKC_SYMTABLE` and friends, defined in `runtime.idk`).

---

<a id="comptime-blocks"></a>
## 1. `comptime` blocks

```
comptime
{
    compiler.io.console.print("Hello from compile time!\n");
};
```

A block is `comptime`, an optional name (see [named blocks](#named-blocks)), a braced body, and a closing `;`.

Compile-time code has no `main`. Execution starts at the first statement of the block and runs to its end. Functions defined inside a block exist only at compile time and are not called automatically:

```
comptime
{
    def foo() -> void
    {
        compiler.io.console.print("called\n");
    };

    foo();      // nothing happens unless you call it
};
```

Any keyword can be used inside a `comptime` block except `comptime` itself: blocks do not nest. Loops, `switch`, `try`, objects and structs all work. An infinite loop at compile time is an infinite loop in the compiler.

### Where a block can be written

A `comptime` block can be written anywhere a block of code or a list of members can be written:

| Position | What `emitideka` text is parsed as |
|---|---|
| Top level and inside namespaces | statements and definitions |
| Function bodies, and any block or loop inside them | statements |
| Members of a `struct` | members (data members) |
| Members of a `union` | members |
| Members of an `object` | members: data members and methods |

What the block emits takes the place of the block.

```
struct S
{
    int a;
    comptime { emitideka { int b; }; };    // S has a, b and c
    int c;
};

union U
{
    int i;
    comptime { emitideka { float f; }; };
};

object O
{
    int x;
    comptime { emitideka { int y; }; };
    __init() -> this { this.x = 1; this.y = 2; return this; };
    __exit() -> void { };
    __expr() -> int { return this.x + this.y; };
    comptime { emitideka { get_y() -> int { return this.y; }; }; };
};

def main() -> int
{
    comptime { emitideka { int local_value = 41; }; };   // a statement inside a function
    return local_value + 1;
};
```

Emitted members of an object are added after the object is parsed. They take part in code generation like written members, but the parser's inheritance merge does not see them. Because emitted object text is only a fragment of an object, the rule that an object must define `__init`, `__exit` and `__expr` is not applied to it; it is applied to the whole object as written.

### How blocks run

- Blocks run in program order, once each, before the program is typed and code is generated. What a block emits is spliced into the program at its position before the next block runs.
- A block sees the program as parsed up to its own position, including imported files. Definitions further down the source are not visible to it. Definitions emitted by earlier blocks are visible.
- Scalar, `data` and pointer locals of a top-level block are kept for the blocks that follow, so a later block can read them. Locals whose names start with `__` are internal and not kept. Strings, arrays and structs are not carried over.
- Output from `compiler.io.console.print` appears in the compiler's output while it compiles.

```
comptime { int k = 7; emitideka { def foo() -> int { return 5; }; }; };

comptime
{
    // sees foo, emitted above, and k, kept from the block above
    IDKC_SYMENTRY e = compiler.symbol_table.lookup("foo");
    compiler.io.console.print(f"{e.kind} {k}\n");     // function 7
};
```

---

<a id="named-blocks"></a>
## 2. Named blocks, `goto` and scope

A block can be given a name, and `goto name;` runs it.

```
comptime A
{
    compiler.io.console.print("A ran\n");
    emitideka { println("from A"); };
};

def main() -> int
{
    goto A;      // runs A here, "from A" is emitted at this spot
    return 0;
};
```

`goto` to a named block executes the block at compile time and puts what it emits where the `goto` stands. It is not a runtime jump.

The scope of the name follows where the block is written:

- **A named block at the top level is global.** A `goto` to it is valid from any body (and from other `comptime` code).
- **A named block written inside a function body is local to that body.** A `goto` in another body, or in a global block, cannot see it.
- **A `label` of the same name inside a body** is an ordinary `goto` target and takes priority over a block of that name.
- A global named block still runs once at its own position, like any other top-level block, in addition to every `goto` that reaches it.

```
comptime A
{
    // goto B;   // error: B is local to main, a global block cannot see into it
    emitideka { println("A"); };
};

main() -> int
{
    goto A;                                       // valid: A is global
    comptime B { emitideka { println("B"); }; };
    goto B;                                       // valid: B is local to main
    return 0;
};
```

A `goto` whose target is neither a label of the body nor a visible named block is a compile error:

```
goto 'B': no label or global named comptime block of that name is visible here
```

---

<a id="emitideka"></a>
## 3. `emitideka`: generating code

`emitideka` is used inside a `comptime` block to inject IDEKA source text into the program at the position of the block.

```
comptime
{
    int x = 42;

    emitideka
    {
        def get_x() -> int { return ~$f"{x}"; };
    };
};

def main() -> int
{
    return get_x();     // 42
};
```

The text between the braces is captured as source, with nested braces counted, and compiled where the block stood. All fragments a block emits are joined with one space and parsed as one unit, so one logical definition can be built across several `emitideka` statements.

### Interpolation with `~$` (codify)

`~$` turns compile-time text into source code. The operand can be any of:

| Operand | Meaning |
|---|---|
| an identifier holding a string | the string's contents become source text |
| a string literal or g-string | the literal's text becomes source text |
| an f-string `~$f"..."` | the interpolated text becomes source text |
| an i-string `~$i"..." : { ... }` | the formatted text becomes source text |

Inside the `{}` parts of an f-string or i-string, anything that has compile-time text can be used: identifiers, string literals, f/i/g-strings, `$name` stringification, and zero constants.

```
comptime
{
    byte*[2] names = ["add", "sub"];
    int i = 0;
    while (i < 2)
    {
        byte* nm = names[i];
        int   iv = i;
        emitideka
        {
            def ~$i"op_{}":{nm;}() -> int { return ~$f"{iv}"; };
        };
        i++;
    };
    // defines op_add() returning 0 and op_sub() returning 1
};
```

### Splice terminators

By default the closing `};` of an `emitideka` block ends emission and returns to the surrounding `comptime` code. Two terminators let you interleave compile-time logic with emitted code, building one construct across several `emitideka` statements.

| Token | Meaning |
|---|---|
| `}#` | Ends the current `emitideka` and returns to `comptime` code, leaving the emitted construct open. |
| `#}` | Emits a closing brace into the generated source without ending the `emitideka`. |

The position of the `#` says which brace it belongs to:

```
#};   // # is on the inside: closes an inner brace of the emitted code, the splice continues
}#;   // # is on the outside: attached to the `{` of the emitideka block, leaving the emitted construct open
```

Braces opened in one fragment are closed by `#};` in a later fragment, so the spliced construct is balanced across the whole splice even though no single fragment is balanced on its own.

### Example: a generated dispatch function

```
#def NUM_OPS 4;

comptime
{
    byte*[NUM_OPS] op_names = ["add", "sub", "mul", "div"];

    // 1. open the function and the switch, then leave emitideka with }#
    emitideka
    {
        def dispatch(int id, int a, int b) -> int
        {
            switch (id)
            {
    }#;

    // 2. a compile-time loop emits one case per operation
    int i = 0;
    while (i < NUM_OPS)
    {
        byte* nm = op_names[i];
        int   iv = i;

        emitideka
        {
                case (~$i"{}":{iv;}) { return ~$i"op_{}":{nm;} (a, b); }
        };

        i++;
    };

    // 3. close the switch and the function with #};
    emitideka
    {
                default { return -1; };
           #};   // closes the switch body
       #};       // closes the function body
    };
};
```

The loop runs at compile time and is not present in the output binary; only `dispatch` is.

### Example: target-specific code

```
comptime
{
    if (compiler.target.has_avx2)
    {
        emitideka
        {
            def dot_product(float* a, float* b, int n) -> float
            {
                // AVX2 vectorized implementation
            };
        };
    }
    else
    {
        emitideka
        {
            def dot_product(float* a, float* b, int n) -> float
            {
                // scalar fallback
            };
        };
    };
};
```

---

<a id="compiler-outside"></a>
## 4. The `compiler` namespace outside `comptime`

`compiler.` can be written in runtime code as well. After all `comptime` blocks have run, every expression that starts at `compiler` is executed at compile time and replaced by its value, a constant in the program.

```
int ptr_bits = compiler.target.ptr_width;       // the constant 64

main() -> int
{
    compiler.io.console.print("building\n");     // runs at compile time, nothing is left in the program
    byte* os = compiler.target.os;               // "linux", a string constant
    return compiler.target.ptr_width + 1;        // 65
};
```

- As a statement, the expression runs for its effects and leaves nothing at runtime.
- In an expression, its value must be a number, bool, char or string; the program then holds that constant. A value that cannot become a constant is an error.
- Everything the expression uses must itself be known at compile time. A runtime variable inside it is a compile error.
- A function body is folded once, when the program is finished. A function that a `comptime` block calls still runs its `compiler.` code at that call, and the same code is folded afterwards for runtime use.

---

<a id="api"></a>
## 5. Compiler API reference

All of these are available inside `comptime` blocks, and, by [section 4](#compiler-outside), folded when written in runtime code.

### Console

| Call | Description |
|---|---|
| `compiler.io.console.print(value)` | Prints to the compiler's output without a newline. |
| `compiler.io.console.println(value)` | Prints followed by a newline. |
| `compiler.io.console.input() -> byte*` | Reads input from standard input. |

### Files

| Call | Description |
|---|---|
| `compiler.io.file.readall(path) -> byte*` | Reads a whole file as bytes. A failure stops the compile with the system error. Also spelled `compiler.io.readfile`. |
| `compiler.io.file.write(path, content, flags)` | Writes `content` (bytes, a string, or any other value as its decimal text) to `path`. Also spelled `compiler.io.writefile`. |

`flags` for `write`:

| Flags | Mode |
|---|---|
| `"w"` (also the default for unknown flags) | write, truncating, binary |
| `"wt"` | write, truncating, text |
| `"a"` / `"at"` | append, binary / text |
| `"r"` / `"rt"` | open for reading |
| `"rw"` / `"rwt"` | read and write without truncating, binary / text |

### Imports

| Call | Description |
|---|---|
| `compiler.import.stdlib(filename)` | Imports a standard library file, like `#import <filename>;`. |
| `compiler.import.local(filename)` | Imports a file relative to the program source, like `#import "filename";`. |
| `compiler.fpm.package(package-name)` | Imports a package from the local FPM registry. |

Imported definitions are available to the code that follows, including later `comptime` blocks.

### IDKVM tools

| Call | Description |
|---|---|
| `compiler.idkvm.dump(path)` | Writes the IDKVM program of the compile-time code as text. |
| `compiler.idkvm.bindump(path)` | Writes it as an `.idkb` binary image. |
| `compiler.idkvm.loadlib(name, ext)` | Loads a shared library so its symbols can be called from compile-time code, for example `("kernel32", "dll")`. |
| `compiler.idkvm.setbp()` | Prints a breakpoint report (function, instruction pointer, locals, stack) to the error output. |
| `compiler.idkvm.trace.begin()` / `compiler.idkvm.trace.end()` | Starts and stops an instruction trace. |

### Inspecting the VM: `compiler.idkvm.stack` and `compiler.idkvm.heap`

`compiler.idkvm.stack` and `compiler.idkvm.heap` return structs that describe the compile-time VM at the point of access, so they can be read element by element. Each has a `print()` that writes all of its information at once to the error output. The structs are defined in `runtime.idk`.

```
struct IDKC_STACKENTRY
{
    int   index;    // position, 0 is the top of the stack; the slot number for a local
    byte* type;     // the VM type of the value: "INT", "BYTES", "PTR", ...
    long  value;    // the raw data of the value
    byte* text;     // the value as printed
};

struct IDKC_FRAME
{
    byte* name;                // the function running in the frame
    int   ip;                  // its instruction pointer
    int   local_count;         // locals that hold a value
    IDKC_STACKENTRY* locals;   // those locals
};

struct IDKC_STACK
{
    int   count;               // values on the operand stack
    IDKC_STACKENTRY* entry;    // top first
    int   frame_count;
    IDKC_FRAME* frame;         // innermost first
};

struct IDKC_HEAPBLOCK
{
    int  index;
    int  address;   // offset of the block in the VM heap
    int  size;      // bytes
    bool live;      // false once freed
};

struct IDKC_HEAP
{
    int  count;         // blocks the heap has handed out, live or freed
    int  bytes_used;    // bytes in live blocks
    int  bytes_total;   // size of the VM heap
    IDKC_HEAPBLOCK* block;
};
```

| Call | Description |
|---|---|
| `compiler.idkvm.stack` | An `IDKC_STACK` snapshot: the operand stack and the call frames with their locals. |
| `compiler.idkvm.heap` | An `IDKC_HEAP` snapshot: every block the VM heap has handed out. |
| `compiler.idkvm.stack.print()` | Prints the frames, their locals and the top of the stack. |
| `compiler.idkvm.heap.print()` | Prints every heap block with its address, size and whether it is live. |

```
comptime
{
    IDKC_HEAP hp = compiler.idkvm.heap;
    compiler.io.console.print(f"{hp.count} blocks, {hp.bytes_used} bytes in use\n");
    compiler.idkvm.heap.print();
};
```

`stack` and `heap` are storage-class keywords. They are accepted as member names only directly after `compiler.idkvm`. Everywhere else a member name must be an identifier.

---

<a id="reflection"></a>
## 6. Reflection: `compiler.symbol_table`

`compiler.symbol_table` exposes the compiler's symbol table as queryable IDEKA structs, so a program can inspect its own structure at compile time. All access is zero runtime cost: everything is erased before code generation.

Requires `#import <runtime.idk>` (or `compiler.import.stdlib("runtime.idk")` inside `comptime`) to bring the struct definitions into scope. It is pulled in by `standard.idk`.

### Structs

```
struct IDKC_TYPESYS
{
    byte*  base_type;        // "int", "byte", "float", "struct", "void", etc.
    byte*  custom_typename;  // named type e.g. "MyStruct", empty if primitive
    bool   is_signed;
    bool   is_const;
    bool   is_volatile;
    bool   is_tied;
    bool   is_pointer;
    bool   atomic_val;       // the value is atomic: @T, or for a pointer type its pointee, @T*
    bool   atomic_ptr;       // the pointer itself is atomic: T@*
    int    pointer_depth;
    bool   is_array;
    int    array_size;       // 0 if not array or dynamic
    int    bit_width;        // 0 if not explicitly set
    int    alignment;        // 0 if not explicitly set
    int    endianness;       // 1 = big-endian, 0 = little-endian
    byte*  storage_class;    // "stack", "heap", "global", "local", "register", "singinit", or ""
    bool   is_dict;
    byte*  dict_key_type;    // key type as string, empty if not dict
    byte*  dict_value_type;  // value type as string, empty if not dict
};

struct IDKC_SYMENTRY
{
    byte*     name;   // unmangled bare name
    byte*     kind;   // "function", "struct", "object", "trait", "interface",
                      // "namespace", "variable", "enum", "union",
                      // "effect", "constraint", "contract"
    IDKC_TYPESYS type; // return type for functions, declared type for variables,
                      // zeroed for kinds with no single type (struct, trait, etc.)
    byte*     ns;     // fully qualified namespace path, empty if top-level
};

struct IDKC_SYMTABLE
{
    int          entries;
    IDKC_SYMENTRY* entry;
};

struct IDKC_PARAM
{
    byte*      name;
    IDKC_TYPESYS type;
};

struct IDKC_FUNCINFO
{
    int         param_count;
    IDKC_PARAM*  params;
    IDKC_TYPESYS return_type;
    byte*       calling_conv;    // "fastcall", "cdecl", etc. Empty = default (fastcall)
    bool        is_variadic;
    bool        is_recursive;
    bool        is_inline;
    bool        no_mangle;
    bool        has_effect;      // true if any overload has a # effect {} annotation
    bool        has_attenuate;   // true if any overload has a # attenuate {} annotation
    int         pre_contracts;   // count of pre-contracts on first overload
    int         post_contracts;  // count of post-contracts on first overload
};
```

### Access forms

**`compiler.symbol_table`** returns an `IDKC_SYMTABLE` of all entries at the point the block executes.

```
IDKC_SYMTABLE st = compiler.symbol_table;
```

**`compiler.symbol_table.<kind>`** returns the table filtered to one kind:

| Access | Kind string in entries |
|---|---|
| `compiler.symbol_table.functions` | `"function"` |
| `compiler.symbol_table.structs` | `"struct"` |
| `compiler.symbol_table.objects` | `"object"` |
| `compiler.symbol_table.traits` | `"trait"` |
| `compiler.symbol_table.interfaces` | `"interface"` |
| `compiler.symbol_table.namespaces` | `"namespace"` |
| `compiler.symbol_table.variables` | `"variable"` |
| `compiler.symbol_table.enums` | `"enum"` |
| `compiler.symbol_table.unions` | `"union"` |
| `compiler.symbol_table.effects` | `"effect"` |
| `compiler.symbol_table.constraints` | `"constraint"` |
| `compiler.symbol_table.contracts` | `"contract"` |

```
IDKC_SYMTABLE fns = compiler.symbol_table.functions;
```

**`compiler.symbol_table.lookup(name)`** returns the first `IDKC_SYMENTRY` matching the name, bare or fully qualified. If nothing matches it returns a zeroed entry (empty strings, `kind == ""`).

```
IDKC_SYMENTRY e  = compiler.symbol_table.lookup("Point");
IDKC_SYMENTRY e2 = compiler.symbol_table.lookup("standard::io::console::print");

if (e.kind == "")
{
    compiler.io.console.print("not found\n");
};
```

**`compiler.symbol_table.funcinfo(name)`** returns an `IDKC_FUNCINFO` for the named function, bare or qualified. With several overloads, the boolean flags (`has_effect`, `has_attenuate`, `is_variadic`, ...) are OR'd across all overloads and the parameter list comes from the first overload. For a name that is not found or is not a function, every field is zero, false or empty.

```
IDKC_FUNCINFO fi  = compiler.symbol_table.funcinfo("f");
IDKC_FUNCINFO fi2 = compiler.symbol_table.funcinfo(e.name);
```

### Snapshot timing

The symbol table is read at the point the `comptime` block starts executing. It reflects the program as parsed up to that point: all imported files and everything emitted by earlier blocks. Definitions that appear after the block in source order are not visible to it.

### Examples

Enumerate all functions:

```
#import <standard.idk>;

using standard::io::console;

comptime
{
    IDKC_SYMTABLE st = compiler.symbol_table.functions;
    int i;
    while (i < st.entries)
    {
        IDKC_SYMENTRY e = st.entry[i];
        println(f"{e.name} -> {e.type.base_type}");
        i++;
    };
};
```

Find all functions with effect annotations:

```
comptime
{
    IDKC_SYMTABLE st = compiler.symbol_table.functions;
    int i;
    while (i < st.entries)
    {
        IDKC_SYMENTRY e = st.entry[i];
        IDKC_FUNCINFO fi = compiler.symbol_table.funcinfo(e.name);
        compiler.io.console.print(f"{e.name} has effect: {fi.has_effect}\n") if (fi.has_effect);
        i++;
    };
};
```

Look up a specific type:

```
comptime
{
    IDKC_SYMENTRY e = compiler.symbol_table.lookup("MyStruct");
    if (e.kind == "struct")
    {
        compiler.io.console.print(f"Found: {e.name} in {e.ns}\n");
    };
};
```

Inspect function parameters:

```
comptime
{
    IDKC_FUNCINFO fi = compiler.symbol_table.funcinfo("f");
    compiler.io.console.print(f"f has {fi.param_count} params\n");
    int i;
    while (i < fi.param_count)
    {
        IDKC_PARAM p = fi.params[i];
        compiler.io.console.print(f"  {p.name} : {p.type.base_type}\n");
        i++;
    };
};
```

Generate code from reflection (a size function for a struct found by lookup):

```
struct P { int a; int b; };

comptime
{
    IDKC_SYMENTRY e = compiler.symbol_table.lookup("P");
    byte* sn = e.name;
    emitideka
    {
        def ~$i"size_of_{}":{sn;}() -> int { return (int)sizeof(~$sn); };
    };
};

// size_of_P() returns 64: sizeof is in bits
```

---

<a id="target"></a>
## 7. Target information: `compiler.target`

`compiler.target` exposes platform and hardware information. Properties are resolved when the block executes and cost nothing at runtime.

### Platform

| Property | Type | Description |
|---|---|---|
| `compiler.target.arch` | `byte*` | CPU architecture: `"x86_64"`, `"arm64"`, `"x86"`, etc. |
| `compiler.target.os` | `byte*` | Operating system: `"windows"`, `"linux"`, `"macos"`, `"freestanding"` |
| `compiler.target.abi` | `byte*` | ABI: `"msvc"`, `"gnu"`, `"musl"` |
| `compiler.target.ptr_width` | `int` | Pointer width in bits: `64` or `32` |
| `compiler.target.endian` | `byte*` | Byte order: `"little"` or `"big"` |

### Memory

| Property | Type | Description |
|---|---|---|
| `compiler.target.cache_line` | `int` | CPU cache line size in bytes |
| `compiler.target.page_size` | `int` | Memory page size in bytes |

### x86/x86_64 instruction sets

| Property | Type | Description |
|---|---|---|
| `compiler.target.has_sse` | `bool` | SSE support |
| `compiler.target.has_sse2` | `bool` | SSE2 support |
| `compiler.target.has_sse4` | `bool` | SSE4.1 support |
| `compiler.target.has_avx` | `bool` | AVX support |
| `compiler.target.has_avx2` | `bool` | AVX2 support |
| `compiler.target.has_avx512` | `bool` | AVX-512 support |
| `compiler.target.has_aes` | `bool` | AES-NI support |
| `compiler.target.has_popcnt` | `bool` | POPCNT support |
| `compiler.target.has_bmi2` | `bool` | BMI2 support |

All `has_*` flags are `false` on non-x86 targets.

### Examples

```
comptime
{
    compiler.io.console.print(f"arch:      {compiler.target.arch}\n");
    compiler.io.console.print(f"os:        {compiler.target.os}\n");
    compiler.io.console.print(f"ptr_width: {compiler.target.ptr_width}\n");
    compiler.io.console.print(f"endian:    {compiler.target.endian}\n");
};
```

Combined with the symbol table:

```
comptime
{
    compiler.io.console.print(f"Building for {compiler.target.arch} / {compiler.target.os}\n");
    IDKC_SYMTABLE st = compiler.symbol_table.structs;
    compiler.io.console.print(f"{st.entries} structs defined\n");
};
```

---

<a id="limits"></a>
## 8. Errors and limits

| Situation | Result |
|---|---|
| `comptime` inside a `comptime` block | Not allowed. |
| `emitideka` outside a `comptime` block | Error: emitideka encountered outside a comptime block. |
| `goto` to a name that is not a label or a visible named block | Compile error, see [named blocks](#named-blocks). |
| A `compiler.` expression in runtime code that has no value | Error: no value to fold into runtime code. |
| Emitted text that does not parse | Error: comptime emitideka parse failed, with the position inside the emitted text. |
| A compile-time failure inside a block | Error: comptime execution failed, followed by the VM's message. |
| A definition used before the block that sees it | Not visible: a block sees only what precedes it. |