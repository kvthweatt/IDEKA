# IDEKA Effect System — In-Depth Reference

## Table of Contents

- [What Effects Actually Are](#what-effects-actually-are)
- [The Labels](#the-labels)
  - [IO Family](#io-family)
  - [Unsafe Family](#unsafe-family)
  - [Mem Family](#mem-family)
  - [Sync Family](#sync-family)
  - [Crypto Family](#crypto-family)
  - [Process Family](#process-family)
  - [Hook Family](#hook-family)
  - [Privilege Family](#privilege-family)
  - [Time Family](#time-family)
  - [Anchor Labels](#anchor-labels)
- [The Hierarchy](#the-hierarchy)
- [The Operators](#the-operators)
  - [Unary Operators](#unary-operators)
  - [Binary Operators](#binary-operators)
- [How Operators Give Labels Meaning](#how-operators-give-labels-meaning)
- [User-Defined Effects](#user-defined-effects)
- [Propagation](#propagation)
- [Attenuation](#attenuation)
- [Built-in Implications](#built-in-implications)
- [Primitive Label Sources](#primitive-label-sources)
- [Annotation Syntax](#annotation-syntax)
- [Conflict Detection](#conflict-detection)
- [Allocators and the Borrow Checker](#allocators-and-the-borrow-checker)
- [Pure Enforcement](#pure-enforcement)
- [Compiler Modes](#compiler-modes)
- [Zero Runtime Cost](#zero-runtime-cost)

---

<a id="what-effects-actually-are"></a>
## What Effects Actually Are

Effects are labels. That is the whole truth of it. A function annotated
`# effect {Hook.Detour}` has been given the label `Hook.Detour`. The compiler
tracks that label and propagates it through the call graph. Nothing more happens
until something somewhere applies an operator that gives the label meaning in a
specific context.

This is the most important thing to understand about the system. The label is
the wire. The operators are the connectors. Connecting white to white through a
red cable is still white to white -- the color of the cable does not change what
is at either end. Labeling `fmalloc` with `Hook.Detour` does not make it unable
to allocate. It just means the call graph now carries that label upward. Whether
that means anything depends entirely on whether something else says it does.

The operators are what make effects meaningful. Without them, you have a rich
vocabulary for describing what code does, and nothing enforced. With them, you
have a compiler programming interface that can express real guarantees.

---

<a id="the-labels"></a>
## The Labels

The built-in effect names are a taxonomy of behavioral facts about systems code.
They exist to give the operator expressions something precise to operate on.

<a id="io-family"></a>
### IO Family

```
IO              -- any external communication
IO.Console      -- stdin / stdout / stderr
IO.File         -- filesystem read or write
IO.Socket       -- network communication
IO.Pipe         -- IPC and named pipes
IO.Device       -- hardware device communication
IO.Serial       -- serial port
IO.USB          -- USB device IO
IO.GPU          -- GPU command submission
```

<a id="unsafe-family"></a>
### Unsafe Family

```
Unsafe          -- any unsafe operation
Unsafe.Ptr      -- raw pointer dereference
Unsafe.Cast     -- unsafe type cast
Unsafe.ASM      -- inline assembly
Unsafe.FFI      -- calling foreign functions
Unsafe.AlienPtr -- a pointer that cannot be tracked, such as one returned by an extern function
Unsafe.Uninit   -- reading uninitialized memory
```

<a id="mem-family"></a>
### Mem Family

```
Mem                 -- any memory operation
Mem.Read            -- any memory read
Mem.Read.Process    -- reading another process
Mem.Read.Kernel     -- kernel memory read
Mem.Read.Mapped     -- mapped file or shared memory read
Mem.Write           -- any memory write
Mem.Write.Process   -- writing another process
Mem.Write.Kernel    -- kernel memory write
Mem.Write.Exec      -- writing executable memory
Mem.Write.Mapped    -- mapped file or shared memory write
Mem.Exec            -- executing memory directly
Mem.Exec.JIT        -- JIT-compiled execution
Mem.Exec.Shellcode  -- raw shellcode execution
Mem.Heap            -- standard heap allocation
Mem.Heap.Allocator    -- function returns a fresh allocation (borrow checker: must be released)
Mem.Heap.Deallocator  -- function releases the pointer it is given (both tags: realloc)
Mem.Pool            -- pool or arena allocator
Mem.Stack           -- stack allocation
Mem.Stack.Allocator / Mem.Stack.Deallocator
Mem.Virtual         -- VirtualAlloc / mmap, page-level
Mem.Virtual.Allocator / Mem.Virtual.Deallocator
Mem.Shared          -- shared memory allocation
```

There is no separate allocation family. Everything that allocates or releases
memory lives under `Mem`. `.Allocator` and `.Deallocator` are the two roles the
borrow checker reads: a function tagged `*Mem.Heap.Allocator` hands out memory
that must be released, one tagged `*Mem.Heap.Deallocator` releases it, and both
together make a reallocation. `Mem.Virtual` works the same way for page-based
allocators. See [Allocators and the Borrow Checker](#allocators-and-the-borrow-checker).

<a id="sync-family"></a>
### Sync Family

```
Sync            -- any synchronization operation
Sync.Lock       -- mutex or critical section
Sync.Atomic     -- atomic operations
Sync.Signal     -- signals or events
Sync.Wait       -- blocking wait
```

`Sync.Atomic` is inferred. A function that uses an atomic operator (`@+`, `@++`, `@+=`, `` `@& ``, `@><` and the others), or contains an `@for`, `@while` or `@do` loop, introduces `Sync.Atomic`. Callers inherit it through the call graph, so `# effect {!Sync.Atomic}` rejects the function and everything that calls it.

<a id="crypto-family"></a>
### Crypto Family

```
Crypto          -- any cryptographic operation
Crypto.Hash     -- hashing
Crypto.Encrypt  -- encryption
Crypto.Decrypt  -- decryption
Crypto.Random   -- random number generation
Crypto.Key      -- key generation or management
```

<a id="process-family"></a>
### Process Family

```
Process             -- any process operation
Process.Spawn       -- creating processes
Process.Kill        -- terminating processes
Process.Inject      -- code injection
Process.Suspend     -- suspending or resuming threads
Process.Token       -- token or privilege manipulation
```

<a id="hook-family"></a>
### Hook Family

```
Hook            -- any hooking operation
Hook.Detour     -- inline detour or trampoline
Hook.IAT        -- import address table hook
Hook.SSDT       -- SSDT hook (kernel)
Hook.Vtable     -- vtable hook
Hook.Exception  -- exception handler hook
```

<a id="privilege-family"></a>
### Privilege Family

```
Privilege           -- any privilege operation
Privilege.Elevate   -- privilege escalation
Privilege.Drop      -- privilege dropping
Privilege.Check     -- privilege checking
```

<a id="time-family"></a>
### Time Family

```
Time            -- any time-sensitive operation
Time.RealTime   -- hard real-time constraint
Time.Sleep      -- thread sleep or delay
Time.Timer      -- timer creation or management
```

<a id="anchor-labels"></a>
### Anchor Labels

```
Pure    -- declared to have no side effects
Throw   -- can raise exceptions
```

These are still just labels. `Pure` on its own does not enforce anything. It is
the enforcement pass that checks `Pure`-labeled functions against `IO`, the allocation
labels under `Mem` (`Mem.Heap`, `Mem.Pool`, `Mem.Stack`, `Mem.Virtual`, `Mem.Shared`),
`Mem.Write`, and `Throw` that makes it meaningful.

---

<a id="the-hierarchy"></a>
## The Hierarchy

Effect names are organized into a parent-child hierarchy. This hierarchy is only
meaningful when an operator references it. Saying `!IO` excludes all `IO.*`
children not because of anything special about the name `IO`, but because the
`!` operator is defined to expand parent names to cover their children.

A label like `IO.Socket` is just a name. The fact that it is under `IO` in the
hierarchy only matters when an operator expression references `IO` -- then the
compiler knows to include `IO.Socket` in the expansion.

---

<a id="the-operators"></a>
## The Operators

The operators are where the system becomes a compiler programming interface.
An operator applied to a label produces a rule the compiler enforces. Without
operators, labels are inert. With them, labels become policy.

<a id="unary-operators"></a>
### Unary Operators

**`*X` -- propagates**

Causes label X to travel upward through the call graph. Every caller of this
function inherits X in its transitive label set. Every caller's caller inherits
it too. Indefinitely.

```IDEKA
def write_socket(byte* data) -> void # effect {*IO.Socket};
```

`IO.Socket` now travels up. On its own this means nothing is forbidden. It just
means callers carry the label. Something else has to say what carrying it means.

**`!X` -- excludes**

X must not appear in the transitive label set of this function. If the compiler
finds X anywhere reachable from here, it is a violation. This is what turns
labels into enforcement.

```IDEKA
def rt_handler() -> void # effect {!Mem.Heap & !IO};
```

Now the labels `Mem.Heap` and `IO` and all their children are forbidden in the
entire call graph below this function. A callee that has `*Mem.Heap` traveling
upward will cause a violation at that call site.

Without `!`, the labels travel freely. `!` is the connector that says this
label cannot cross this point.

**`~X` -- requires**

X must already be present in the label set when this function is called. The
function requires a pre-existing label as a condition of being called.

**`?X` -- weak propagation**

X propagates upward but can be suppressed by `^X` somewhere in the chain.

**`@X` -- attenuatable**

Marks X as capable of being stopped by `# attenuate`. This is the default for
most labels. Explicit `@X` makes that property visible in a composed expression.

**`!@X` -- permanent**

X cannot be stopped by any `# attenuate` anywhere in the program. The compiler
will reject any attempt to attenuate it. The label travels through any boundary.

This is what makes `Unsafe.*` different from other labels. Without `!@`, any
label can be stopped at an attenuation boundary. With `!@`, it cannot. The
operator is the difference, not anything special about the label name.

**`^X` -- suppresses**

Suppresses X even if something else in the expression would imply it.

```IDEKA
effect SafeDetour { *Hook.Detour & ^Mem.Heap };
```

`Hook.Detour` normally implies `Mem.Heap` through certain chains. `^Mem.Heap`
suppresses that implication in this context. Without the `^` operator, the
suppression does not exist.

**`..X` -- one level**

X propagates exactly one level up, then stops.

**`...X` -- indefinite**

X propagates indefinitely. The default. Explicit `...X` makes intent clear when
composing with `..X`.

**`<*X` -- caller only**

X reaches the immediate caller and no further.

<a id="binary-operators"></a>
### Binary Operators

**`X & Y` -- both**

Both X and Y must hold.

**`X | Y` -- at least one**

At least one of X or Y must hold.

**`X > Y` -- priority**

At conflict boundaries, X wins over Y. Without this operator, conflicts between
labels are undefined. With it, the programmer defines the resolution rule inside
the effect definition rather than leaving it to the compiler.

**`X -> Y` -- conditional**

If X is present then Y must also be present.

**`X ^| Y` -- exclusive or**

Exactly one of X or Y may be present. If both appear in the transitive label
set, the compiler reports a conflict. Without this operator, having both labels
present is not a conflict -- it is just two labels coexisting.

**`X <-> Y` -- mutual implication**

Both must be present or neither.

**`X <-> !Y` -- mutual exclusion with implication**

If X present then Y must be absent. If Y present then X must be absent.

---

<a id="how-operators-give-labels-meaning"></a>
## How Operators Give Labels Meaning

The same label means different things depending on what operators are applied
to it.

`IO.Socket` with no operator: a label in the call graph. The compiler knows it
is there. Nothing is forbidden or required.

`*IO.Socket` in an annotation: the label propagates upward. Still not enforcing
anything on its own.

`!IO.Socket` in an annotation: the label is now forbidden. Any callee carrying
`IO.Socket` upward causes a violation.

`!@IO.Socket` in an effect definition: the label cannot be attenuated. Any
`# attenuate {IO.Socket}` is rejected.

Same label, four different behaviors, depending entirely on which operator is
applied. The label is the wire. The operator is the connector.

---

<a id="user-defined-effects"></a>
## User-Defined Effects

User-defined effects are named operator expressions. They let you give a name
to a behavioral profile -- a combination of labels and operators -- then use
that name as a label in other expressions.

```IDEKA
effect RealTime { !Mem.Heap & !IO & !Throw };
```

`RealTime` is now a label. On its own it does nothing. But the expression stored
under that name contains three `!` operators. When the enforcement pass expands
`RealTime`, those operators take effect.

```IDEKA
effect MemoryScanner
{
    *Mem.Read.Process &
    !Mem.Write &
    !Hook &
    !Process.Inject
};
```

The name `MemoryScanner` is inert. The `!` operators inside it are not. Applying
`MemoryScanner` to a function makes those exclusions real. Applying
`MemoryScanner` to `fmalloc` does not prevent `fmalloc` from allocating --
`fmalloc` has no context that says `!Mem.Heap`. The exclusions only matter where
the enforcement pass is checking them against a call graph.

---

<a id="propagation"></a>
## Propagation

The compiler builds a call graph, seeds each function with its own declared
labels, and propagates them upward through fixed-point iteration. Unannotated
intermediate functions are transparent -- labels pass through them.

```IDEKA
// No annotation. Labels pass through.
def mid() -> void* { -> heap_alloc(); };

// Mem.Heap travels through mid() and arrives here.
// !Mem.Heap says it cannot. Violation.
def strict() -> void { mid(); } # effect {!Mem.Heap};
```

The violation is at the `mid()` call site. That is where the label enters
`strict()`'s transitive set and the `!` operator fires.

---

<a id="attenuation"></a>
## Attenuation

`# attenuate {}` is a boundary operator that stops labels from propagating
further. It makes a containment guarantee: the listed labels do not escape
this function's interface to callers.

```IDEKA
def log_event(byte* msg) -> void
{
    write_to_ring_buffer(msg);
} # attenuate {IO};
```

`IO.Console` travels up through `write_to_ring_buffer` and reaches
`log_event`'s boundary. The `# attenuate {IO}` operator stops it. Callers do
not see `IO` in their transitive label set from this call.

Attenuation is precise or coarse:

- `# attenuate {IO}` stops `IO` and all `IO.*` children.
- `# attenuate {IO.Socket}` stops only `IO.Socket`. Other IO labels propagate.

A label marked `!@` cannot be attenuated. The `!@` operator already decided the
outcome. No boundary overrides it.

---

<a id="built-in-implications"></a>
## Built-in Implications

Some labels have operator expressions pre-wired by the compiler based on what
those labels actually mean in reality.

| Label | Implied labels |
|-------|---------------|
| `Hook.Detour` | `Hook`, `Unsafe`, `Mem.Write.Exec` |
| `Hook.IAT` | `Hook`, `Mem.Write` |
| `Hook.SSDT` | `Hook`, `Privilege`, `Mem.Write.Kernel`, `Unsafe` |
| `Hook.Vtable` | `Hook`, `Mem.Write` |
| `Process.Inject` | `Process`, `Mem.Virtual`, `Mem.Write.Exec`, `Hook`, `Unsafe` |
| `Crypto.Key` | `Crypto` |

An inline detour writes a JMP into executable memory. So `Hook.Detour` implies
`Mem.Write.Exec`. Code injection allocates virtual memory and writes executable
content. So `Process.Inject` implies `Mem.Virtual` and `Mem.Write.Exec`. The
compiler encodes these relationships so you do not redeclare them everywhere.

---

<a id="primitive-label-sources"></a>
## Primitive Label Sources

Some constructs introduce labels automatically from the code itself.

| Construct | Label |
|-----------|-------|
| Heap allocation | `Mem.Heap` |
| Inline `asm` block | `Unsafe.ASM` |
| Raw pointer dereference | `Unsafe.Ptr` |
| `throw` | `Throw` |
| Unsafe cast | `Unsafe.Cast` |
| FFI call | `Unsafe.FFI` |
| `extern` function that returns a pointer | `Unsafe.AlienPtr` |

A function with an `asm` block carries `Unsafe.ASM` whether or not it is
annotated. These are seeded from the source itself.

---

<a id="annotation-syntax"></a>
## Annotation Syntax

**`# effect {}`** -- declares labels this function introduces. Can be applied to a prototype, or the definition.

```IDEKA
def hook_fn(void* target) -> void # effect {*Hook.Detour}; // prototype
def hook_fn(void* target) -> void { ... } # effect {*Hook.Detour}; //def
```

**`# attenuate {}`** -- declares labels stopped at this function's boundary.

```IDEKA
def buffered_write(byte* msg) -> void { ... } # attenuate {IO};
```

Both may appear on the same function in any order, after contracts:

```IDEKA
def foo() -> void : Pre { ... } : Post # attenuate {IO};
```

Tags work in multi-prototype lists:

```IDEKA
def read_mem(void* addr) -> byte # effect {*Mem.Read.Process},
    write_mem(void* addr, byte v) -> void # effect {*Mem.Write.Process};
```

---

<a id="conflict-detection"></a>
## Conflict Detection

`^|` and `<->` operators inside an effect definition declare constraints on the
transitive label set of any function using that effect. Without those operators,
having multiple labels present is never a conflict -- labels coexist silently.

```IDEKA
effect ExclusiveIO { IO.Console ^| IO.File };

// Conflict: both IO.Console and IO.File present.
def bad() -> void { write_console("x\0"); read_file("y\0"); } # effect {ExclusiveIO};
```

Without `^|` in `ExclusiveIO`, no conflict. The `^|` operator is what makes it
one.

---

<a id="allocators-and-the-borrow-checker"></a>
## Allocators and the Borrow Checker

The borrow checker does not know `fmalloc` by name. It reads effects. What
allocates and what releases is decided by the labels a function is declared
with:

| Tag | Meaning to the borrow checker |
|---|---|
| `# effect {*Mem.Heap.Allocator}` | returns a fresh allocation that must be released |
| `# effect {*Mem.Heap.Deallocator}` | releases the pointer it is given |
| both | reallocates: releases the old pointer, returns a new one |
| `Mem.Virtual.Allocator` / `Mem.Virtual.Deallocator` | the same roles for page-based allocators |
| `Mem.Pool` | a pool or arena releases what it hands out together, so its blocks are not tracked one by one |

Tag your own allocator and the borrow checker reports leaks, double frees, and
use after free for its pointers exactly as it does for the standard one. Leave
the tags off and the same code is invisible to it.

```IDEKA
byte[4096] arena;
int top = 0;

def bump_get(int n) -> byte* # effect {*Mem.Heap.Allocator}
{
    byte* p = @arena[top];
    top += n;
    -> p;
};

def bump_put(byte* p) -> void # effect {*Mem.Heap.Deallocator}
{
    ->;
};
```

Declarations work too, so a C allocator you link against can be taught the same
way. The standard library tags `fmalloc` and `ffree` exactly like this in
`src/stdlib/runtime/memory.idk`.

---

<a id="pure-enforcement"></a>
## Pure Enforcement

`Pure` is checked by the enforcement pass against the four anchor violations:
`IO`, allocation (`Mem.Heap`, `Mem.Pool`, `Mem.Stack`, `Mem.Virtual`, `Mem.Shared`), `Mem.Write`, `Throw`. If any of those -- or any child of them --
appears in the transitive label set, violation. If the set is clean, the proof
passes silently.

This is not special behavior for the name `Pure`. It is the enforcement pass
applying a known definition to check the label set.

---

<a id="compiler-modes"></a>
## Compiler Modes

| Flag | Behavior |
|------|----------|
| *(default)* | Transparent -- labels stored and propagated, nothing enforced |
| `--effects-warn` | Violations are warnings, compilation continues |
| `--effects` | Violations are errors, compilation aborted |

Default is transparent so existing code compiles unchanged. Enforcement is
opt-in.

---

<a id="zero-runtime-cost"></a>
## Zero Runtime Cost

Effects are erased before codegen. The binary is identical with or without
annotations. Labels and operators exist only during semantic analysis. They
produce verified knowledge about the program and then disappear.

The labels are inert. The operators make them meaningful. The compiler is the
engine that runs the rules.