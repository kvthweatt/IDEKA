# IDEKA Effect System: In-Depth Reference

## Contents

1. What Effects Are
2. Design Principles
3. Enforcement and Diagnostics
4. The Labels
5. The Hierarchy
6. The Operators
7. Propagation
8. Attenuation
9. What the Compiler Does With Effects
10. Built-in Implications
11. Primitive Effect Sources
12. User-Defined Effects
13. Conflict Detection
14. Annotation Syntax
15. Effects and Interfaces
16. Patterns and Recipes
17. Complete Example
18. Known Limits
19. Zero Runtime Cost

---

## 1. What Effects Are

An effect is a fact about what a function does, and the compiler proves it.
`# effect {Hook.Detour}` says a function installs a detour. `# effect {!Alloc}`
says a function and everything it calls never allocates. The compiler computes
the full set of effects of every function over the whole call graph and checks
every claim against it.

Effects do three things.

1. **They reject programs.** A function that claims `!IO` and reaches an IO call
   through any chain of calls is a compile error, at the call that carries the
   effect in.
2. **They change the code the compiler generates.** `!Control.Branch` makes the
   backend emit the function as one straight run of code with no conditional
   jump, and then verifies the machine code. This is the effect system acting on
   codegen, not only checking the source.
3. **They are erased afterwards.** Nothing is emitted for an effect. The binary
   contains only the consequences of what the effects proved.

A label on its own asserts nothing. `IO.Socket` in a call graph is a fact that
callers carry. The rules come from the operators (`!`, `~`, `^|`, `<->` and the
rest) and from the checks the compiler applies to the built-in effects (`Pure`,
`Control.*`, `State.Global.Write`, `Unsafe.*`). A user-defined effect is a named
set of such rules.

### What an effect is not

- It is not a type. A function's effects do not change its signature, and two
  functions with different effects can be used interchangeably wherever their
  types match.
- It is not a runtime check. No effect is tested, stored or looked up while the
  program runs.
- It is not a hint. Every claim is verified against the call graph, and a claim
  the compiler cannot verify is an error.

---

## 2. Design Principles

**Facts, not requests.** Declaring `# effect {!Alloc}` is not asking the
compiler to try to avoid allocation. It is stating a property that the compiler
then proves or rejects. If the claim is false the program does not build.

**Transitive by default.** An effect travels up the call graph through every
function that does not stop it. A function does not need to be annotated to
carry the effects of what it calls. This is why `!Alloc` on one function is
enough to prove that nothing beneath it allocates, however deep the calls go.

**Two annotation sites.** A function can say what it introduces (origin,
`# effect {}`) and what it stops (boundary, `# attenuate {}`). Everything else is
inferred.

**The effect decides the code.** Where an effect describes the shape of
generated code (`Control.*`), the backend honors it, and verifies the result.
An effect that cannot be satisfied is a compile error, not a silent downgrade.

**Compose, don't enumerate.** The built-in labels are small and precise. Larger
policies such as "real-time safe" or "memory scanner" are named operator
expressions built from them.

---

## 3. Enforcement and Diagnostics

The effect check is part of the compiler. It always runs, and its violations are
always errors. There is no opt-in mode. Effect errors do not stop the borrow
check: it still reports, and the build is aborted once both have run, so one pass
shows everything that is wrong. The two are linked, because the borrow checker is
what validates async code and it uses effects to assist that validation (see
section 9, Async).

A violation names the function, the effect and the construct or call that
introduced it:

```
[effect error] exclusion
  _e.idk:13:5  Function bad excludes effect Control.Branch but contains an if statement which introduces it
  function bad declared effect !Control.Branch
    if (c == 1) { -> a; };
----^
```

Violations fall into these kinds:

| Kind | Meaning |
|------|---------|
| Exclusion | A function declares `!X` and X is introduced by its own body or by something it calls |
| Boundary | An effect crosses a boundary that must contain it |
| Permanent attenuation | `# attenuate` names an effect marked `!@` |
| Conflict | A user-defined effect's constraints (`^\|`, `<->`) are violated by the transitive set |

### Reading an exclusion error

An exclusion error has three parts.

1. **Where.** The file, line and column of the construct or call that brought the
   effect into the function. For an effect that arrives through a call, this is
   the call site, not the place deep in the call chain where the effect
   originates.
2. **What.** The function that made the claim, the effect it excluded, and the
   construct that introduced it (`an if statement`, `a call to f`, and so on).
3. **The claim.** The declaration the function made, so the error can be read
   without opening the prototype.

To find the origin of an effect that arrived through a call, follow the named
call into that function and look at what it contains, repeating until you reach a
primitive source (see section 11).

### What a fix looks like

There are only three ways to resolve an exclusion error.

- Remove the construct or call that introduces the effect.
- Move the effect behind an attenuating boundary, if the effect is genuinely
  contained there (section 8).
- Weaken the claim, if it was never true.

The compiler never fixes the claim for you, and there is no way to silence it.

---

## 4. The Labels

Built-in effect names are a taxonomy of behavioral facts about systems code.
They give the operators something precise to act on. Parent names stand for all
of their children. There are 82 built-in effects.

### IO

```
IO              any external communication
IO.Console      stdin / stdout / stderr
IO.File         filesystem read or write
IO.Socket       network communication
IO.Pipe         IPC and named pipes
IO.Device       hardware device communication
IO.Serial       serial port
IO.USB          USB device IO
IO.GPU          GPU command submission
```

### Alloc

```
Alloc           any allocation
Alloc.Heap      standard heap allocation
Alloc.Pool      pool or arena allocator
Alloc.Stack     stack allocation (VLAs etc.)
Alloc.Virtual   VirtualAlloc / mmap, page level
Alloc.Shared    shared memory allocation
```

### Unsafe

All `Unsafe.*` effects carry `!@`: they can never be attenuated.

```
Unsafe          any unsafe operation
Unsafe.Ptr      raw pointer dereference
Unsafe.Cast     unsafe type cast
Unsafe.ASM      inline assembly
Unsafe.FFI      calling foreign functions
Unsafe.Uninit   reading uninitialized memory
```

### Mem

```
Mem                 any memory operation
Mem.Read            any memory read
Mem.Read.Process    reading another process
Mem.Read.Kernel     kernel memory read
Mem.Read.Mapped     mapped file or shared memory read
Mem.Write           any memory write
Mem.Write.Process   writing another process
Mem.Write.Kernel    kernel memory write
Mem.Write.Exec      writing executable memory
Mem.Write.Mapped    mapped file or shared memory write
Mem.Exec            executing memory directly
Mem.Exec.JIT        JIT-compiled execution
Mem.Exec.Shellcode  raw shellcode execution
Mem.Volatile        a volatile asm block
```

### Control

Control effects describe how a function's control flow is built. `!Control`
states a function with no branches, no loops and no jumps.

```
Control                      any control flow construct
Control.Branch               if, elif, else, if expressions, ?:, ??,
                             and the short-circuit logical & | !& !|
Control.Branch.Indirection   a call through a function pointer
Control.Loop                 any loop
Control.Loop.For             for (init; cond; update) and for (x in y)
Control.Loop.While           while, do, do-while
Control.Loop.Switch          a switch loop: for switch (x in y)
Control.JumpTable            switch (every switch generates a jump table)
Control.Jump                 goto and jump
Control.Diverge              noreturn
```

A switch loop introduces `Control.Loop.Switch` and `Control.JumpTable`, the
second because the loop is built from a `switch`.

### State

```
State                  any program state
State.Global           any access to a global variable
State.Global.Read      reading a global variable
State.Global.Write     writing a global variable
```

Writing a global means assigning to it or to a member or element of it, a
compound assignment, `++` or `--`, and taking its address with `@`. A compound
assignment is also a read. A dereference of a global pointer reads the pointer;
what it points at is not tracked. A local variable or parameter with the same
name as a global hides it. `!State.Global.Write` states a function that never
changes global state, however deep the call chain.

### Sync

```
Sync                      any synchronization operation
Sync.Lock                 mutex or critical section
Sync.Atomic               atomic operations
Sync.Signal               signals or events
Sync.Wait                 blocking wait
Sync.Disjoint             work on disjoint data, no synchronization needed
Sync.Disjoint.Partition   disjoint partitions of data: the # async relation
```

### Crypto

```
Crypto          any cryptographic operation
Crypto.Hash     hashing
Crypto.Encrypt  encryption
Crypto.Decrypt  decryption
Crypto.Random   random number generation
Crypto.Key      key generation or management
```

### Process

```
Process          any process operation
Process.Spawn    creating processes
Process.Kill     terminating processes
Process.Inject   code injection
Process.Suspend  suspending or resuming threads
Process.Token    token or privilege manipulation
```

### Hook

```
Hook            any hooking operation
Hook.Detour     inline detour or trampoline
Hook.IAT        import address table hook
Hook.SSDT       SSDT hook (kernel)
Hook.Vtable     vtable hook
Hook.Exception  exception handler hook
```

### Privilege

```
Privilege          any privilege operation
Privilege.Elevate  privilege escalation
Privilege.Drop     privilege dropping
Privilege.Check    privilege checking
```

### Time

```
Time            any time-sensitive operation
Time.RealTime   hard real-time constraint
Time.Sleep      thread sleep or delay
Time.Timer      timer creation or management
```

### Anchors

Flat effects with no children.

```
Pure        no side effects: implies !IO & !Alloc & !Mem.Write & !Throw & !State.Global.Write
Throw       can raise exceptions
Deferral    defers work to scope exit: defer statements, and the join and free of an async launch
Assertion   can abort on a failed assert
Inline      calls an inline function
Deprecated  calls a function tagged # deprecate
```

---

## 5. The Hierarchy

Names form a parent-child tree. A parent in an operator expression stands for
itself and all of its children: `!IO` excludes `IO.Console`, `IO.File`,
`IO.Socket` and the rest. `# attenuate {IO}` stops all of them;
`# attenuate {IO.Socket}` stops only network IO.

The same applies to every depth. `Mem.Write` covers `Mem.Write.Process`,
`Mem.Write.Kernel`, `Mem.Write.Exec` and `Mem.Write.Mapped`. `Control.Loop`
covers `Control.Loop.For`, `Control.Loop.While` and `Control.Loop.Switch`.

### Choosing the right level

| You want to say | Write |
|-----------------|-------|
| Never touches the network | `!IO.Socket` |
| Never does any IO at all | `!IO` |
| Never allocates on the heap, but pool allocation is fine | `!Alloc.Heap` |
| Never allocates by any means | `!Alloc` |
| No loops of any kind | `!Control.Loop` |
| No `while`, but `for` is fine | `!Control.Loop.While` |
| No unsafe operation at all | `!Unsafe` |
| Only no inline assembly | `!Unsafe.ASM` |

A narrower exclusion proves less and permits more. A parent exclusion proves more
and is the right default when you do not need the precision.

---

## 6. The Operators

An operator applied to a label produces a rule the compiler enforces.

### Unary

| Operator | Meaning |
|----------|---------|
| `*X` | Implies X: X propagates upward through the call chain |
| `!X` | Excludes X: X must not be present anywhere in the transitive set |
| `~X` | Requires X: X must already be present |
| `?X` | Weak propagation: X propagates but can be suppressed |
| `@X` | Explicitly marks X as attenuatable at a boundary |
| `!@X` | Permanent: X can never be stripped at any boundary |
| `^X` | Suppresses X even if something else implies it |
| `..X` | Propagates exactly one level up, then stops |
| `...X` | Propagates indefinitely (the default) |
| `<*X` | Propagates to the immediate caller only |

### Binary

| Operator | Meaning |
|----------|---------|
| `X & Y` | Both X and Y must hold |
| `X \| Y` | At least one of X or Y must hold |
| `X > Y` | X takes priority over Y at conflict boundaries |
| `X -> Y` | If X is present then Y must also be present |
| `X ^\| Y` | Exactly one of X or Y: exclusive or |
| `X <-> Y` | Both present or neither |
| `X <-> !Y` | If X is present then Y must be absent, and vice versa |

Parentheses `()` and brackets `[]` group subexpressions and are interchangeable.
Operators are only valid inside `effect {}` and `# attenuate {}`.

### Reading an expression

An effect expression is a statement about the function's transitive effect set,
the set of every effect it introduces or inherits.

```IDEKA
# effect {*Alloc.Heap & !IO}
```

reads: this function introduces `Alloc.Heap`, and its transitive set contains no
`IO` effect.

```IDEKA
# effect {Crypto.Hash -> !Alloc}
```

reads: if the transitive set contains `Crypto.Hash`, it must not contain `Alloc`.

### Which operators declare and which constrain

Some operators declare what a function does, and the rest constrain what it may
do.

| Role | Operators |
|------|-----------|
| Declare (introduces) | `*X`, `?X` |
| Constrain (checks) | `!X`, `~X`, `X -> Y`, `X ^\| Y`, `X <-> Y`, `X & Y`, `X \| Y` |
| Shape propagation | `^X`, `..X`, `...X`, `<*X`, `@X`, `!@X` |
| Resolve conflicts | `X > Y` |

---

## 7. Propagation

The compiler builds the call graph, seeds each function with the effects its
own code introduces plus the effects it declares, and propagates upward to a
fixed point. Unannotated intermediate functions are transparent.

```IDEKA
def mid() -> void* { -> heap_alloc(); };

// Alloc.Heap travels through mid() and arrives here. !Alloc forbids it.
def strict() -> void # effect {!Alloc};
def strict() -> void { mid(); };
```

The violation is reported at the `mid()` call in `strict`, where the effect
enters the function's transitive set.

Rules:

1. Effects propagate through unannotated functions. Only two annotation sites
   exist: origin (`# effect {}`) and boundary (`# attenuate {}`).
2. `*X` in an effect definition: introducing the effect also introduces X.
3. `!@X`: X cannot be stripped at any boundary; `# attenuate {X}` is rejected.
4. `?X` propagates unless `^X` suppresses it somewhere in the chain.
5. `..X` stops after one level up; `<*X` reaches only the immediate caller;
   `...X` is indefinite and the default.
6. A parent implies all children. Attenuating a parent blocks all children;
   attenuating a child is precise.
7. Attenuation applies to transitive effects. If `foo` declares
   `# attenuate {IO}`, callers of `foo` see no IO whatever `bar` does inside.

### A traced example

```IDEKA
def leaf() -> void
{
    write_console("hi\0");        // introduces IO.Console
};

def middle() -> void
{
    leaf();                        // inherits IO.Console
};

def outer() -> void # effect {!IO};
def outer() -> void
{
    middle();                      // error: IO.Console arrives here
};
```

1. `leaf` introduces `IO.Console` through the call to `write_console`.
2. `middle` has no annotation. It inherits `IO.Console` from `leaf`.
3. `outer` inherits `IO.Console` from `middle`, and excludes `IO`.
4. The error is reported at the `middle()` call in `outer`, because that call is
   where the excluded effect enters `outer`.

Nothing in `middle` had to mention IO for the proof to reach `outer`.

### Recursion and cycles

Mutually recursive functions form a cycle in the call graph. The effects of every
function in a cycle are the union of the effects of the whole cycle, found by
iterating to a fixed point. A function in a cycle that excludes an effect is
checked against that union, so an effect introduced anywhere in the cycle
violates the exclusion for every member that declares it.

### Calls the compiler cannot see through

A call through a function pointer introduces `Control.Branch.Indirection`, and
the compiler does not guess what is on the other side. Effects of the target are
not propagated. A function that must be provably free of an effect should not
call through a function pointer, and `!Control.Branch.Indirection` states exactly
that.

---

## 8. Attenuation

`# attenuate {}` is a boundary: the listed effects do not escape this function
to its callers.

```IDEKA
def log_event(byte* msg) -> void # attenuate {IO};
def log_event(byte* msg) -> void
{
    write_to_ring_buffer(msg);
};
```

`!@` effects, which include every `Unsafe.*` effect, cannot be attenuated. The
compiler rejects the attempt: `Cannot attenuate permanent effect 'X' at
boundary 'F' (!@ prevents attenuation)`.

On an async task, `# attenuate` contains the effects of the task body. It does
not hide the launch effects from the function that launches it.

### What attenuation is for

Attenuation is for the case where a function really does contain an effect, and
callers should not have to know. A logger that writes to a ring buffer, a cache
that allocates internally and frees before returning, a wrapper that owns its
own thread: the effect happens, but it does not escape.

It is a claim that you are making, and it carries weight. The compiler trusts it:
a caller of `log_event` is not told about IO, because the author of `log_event`
said IO stays inside. Use it where that is true.

### What attenuation is not for

- It is not a way to silence an error. Exclusion errors are fixed by removing the
  effect, or by moving it behind a boundary that actually contains it.
- It cannot remove `Unsafe.*`. Unsafe operations always show.
- It does not change what the function does. The effect still happens inside.

### Choosing what to attenuate

Attenuate the narrowest effect that is true. `# attenuate {IO.Console}` leaves
`IO.File` visible to callers; `# attenuate {IO}` hides all IO. If the function
only ever writes to the console, the narrow form is the honest one, and callers
that exclude `IO.File` still get a useful proof.

---

## 9. What the Compiler Does With Effects

### Pure

`Pure` is checked against five anchors. A function declaring `Pure` must not
transitively introduce `IO`, `Alloc`, `Mem.Write`, `Throw` or
`State.Global.Write`, or any child of them. The check covers the full call
graph.

```IDEKA
def add(int a, int b) -> int # effect {Pure};
def add(int a, int b) -> int { -> a + b; };
```

`Pure` does not exclude reads of global state, branches or loops. A pure function
may be as complicated as it likes, so long as it changes nothing outside itself.
Combine it with other exclusions when you want more:

```IDEKA
# effect {Pure & !Control.Loop}
```

### The branchless guarantee

A function that excludes `Control.Branch` is branchless itself, not only in the
functions it calls. The guarantee is checked twice, on the source and on the
machine code.

**Source.** Any construct written directly in the function that introduces
`Control.Branch` is an effect error: `if`, `elif`, `else`, the `if` expression,
the ternary `?:`, the null coalesce `??`, and the logical `&`, `|`, `!&`, `!|`.
The function has to say what it means without them, with arithmetic and the
bitwise operators `` `& ``, `` `| ``, `` `^| ``. This holds even where the
compiler could have lowered the construct without a jump.

```IDEKA
// select: c is 0 or 1
def pick(int c, int a, int b) -> int # effect {!Control.Branch};
def pick(int c, int a, int b) -> int
{
    int m = 0 - c;
    -> (a `& m) `| (b `& `!m);
};
```

When `c` is 1, `m` is all ones, so the result is `a`. When `c` is 0, `m` is zero,
so the result is `b`. There is no jump on either path, and the time taken does
not depend on `c`.

**Machine code.** The backend compiles such a function as one straight run of
code. Any condition the compiler itself introduces becomes a conditional move or
a flag operation, and every return becomes a select of the value its path
produced. After register allocation the backend checks the emitted
instructions, on x64 and on ARM64, and the function is a compile error if a
conditional jump is left. This works when the code that runs on only one side of
a condition is safe to run on both: integer and pointer arithmetic,
comparisons, casts and address computation. It is not possible for:

- a loop whose trip count is not a constant, since its exit is a conditional jump
- a call, a store, or a load that only runs on one side of a condition, since
  running it on both sides changes behavior or can fault
- floating point values chosen by a condition

The error names the function and the block that needs the jump:

```
x64 backend: unsupported in lp: the function excludes Control.Branch but the code needs a conditional jump (block vr.head), a loop needs a constant trip count to be written out, and data dependent control flow has no branchless form
```

**Loops.** A counted loop whose start, step and bound are constants is written
out once per trip, so `for (int i = 0; i < 8; i++)` and `while (i < 5)` with a
constant start are allowed in such a function, nested or not. The limit is 1024
trips and 16384 instructions of unrolled code; a loop past either limit is a
compile error. A loop with a runtime bound, or a `break` or `return` under a
condition, is a compile error. A loop with no condition at all (`do`,
`for (;;)`, `while (1)`) is a single unconditional jump back and is allowed; it
never exits.

Because the effect propagates, `!Control.Branch` on a function also requires
every function it calls to be free of `Control.Branch`. The check is the same
exclusion check as any other effect.

**Why it matters.** A function whose instruction stream does not depend on its
data has a running time that does not depend on its data. That is the property
constant-time cryptographic code needs, and it is normally maintained by hand,
by reading disassembly after every compiler update. Here it is stated once in the
signature and verified by the compiler on every build, at the source and again on
the emitted instructions.

**Two layers, two jobs.** The source check keeps the function written in the
branchless style, so the intent is visible and reviewable. The machine-code check
keeps the compiler honest about what it emitted. Either one failing is a compile
error.

### Global state

`!State.Global.Write` proves a function never changes global state through any
call chain. `Pure` includes it. `!State.Global` is stronger: the function neither
reads nor writes any global, which makes its result a function of its arguments
alone.

### Async

Async work introduces effects, so it can be tracked and excluded like any other.

The effect system does not validate async code. Only the borrow checker does.
It uses the effects below to assist that validation: the effects record what a
launch, a join and each relation operator do, and the borrow checker reads them
when it checks the code. The effect check and the borrow check are separate
passes, and both must pass.

A launch (a call to an async function in a launching position) introduces all of:

| Effect | Because |
|--------|---------|
| `Alloc.Heap` | the frame is allocated with `fmalloc` |
| `Process.Spawn` | the task is a thread |
| `Sync.Wait` | the task is joined |
| `Deferral` | the join and the free are emitted as `defer` |

A call in a position that does not launch (an argument, an operand, a
condition) is synchronous and introduces only the function's own effects.

Each relation operator introduces an effect on the functions it binds:

| Operator | Effect | Functions that get it |
|----------|--------|-----------------------|
| `a # b` | `Sync.Disjoint.Partition` | both sides |
| `a ~ b` | `Sync.Atomic` | both sides |
| `a ! b` | `Sync.Lock` | both sides |
| `b > a` | `Sync.Wait` | the waiting side (`b`) |

A caller that excludes the effect, such as `# effect {!Sync}`, is reported when
it calls such a function.

Because a launch introduces `Alloc.Heap`, a function declared `!Alloc` cannot
launch async work, and the error names the launch. This is the intended behavior:
the frame is a heap allocation, and the effect says so.

### Effects given to callers

`Inline` and `Deprecated` are introduced on the caller of the function, not on
the function itself. An `inline` function is inlined into its caller, so the
caller carries `Inline`. `# effect {!Inline}` on a function therefore prevents
inline functions from being inlined into it. In the same way `!Deprecated` bans
calls to deprecated functions.

### Methods, constructors and destructors

A method is tracked as `Object.method`. Calling a method introduces its
effects. Declaring a local object value introduces the effects of its
constructor, and the effects of its `__exit` at the end of its scope. An
inherited method resolves to the object that declares it.

This means an object whose constructor allocates makes every function that
declares one a function that allocates. A function declared `!Alloc` cannot hold
such an object as a local.

---

## 10. Built-in Implications

Some effects imply others when introduced. The compiler applies these
transitively, so you do not redeclare them.

| Effect | Implies |
|--------|---------|
| `Hook.Detour` | `Hook`, `Unsafe`, `Mem.Write.Exec` |
| `Hook.IAT` | `Hook`, `Mem.Write` |
| `Hook.SSDT` | `Hook`, `Privilege`, `Mem.Write.Kernel`, `Unsafe` |
| `Hook.Vtable` | `Hook`, `Mem.Write` |
| `Process.Inject` | `Process`, `Alloc.Virtual`, `Mem.Write.Exec`, `Hook`, `Unsafe` |
| `Crypto.Key` | `Crypto` |

The consequence is that one declaration carries the whole picture. A function
tagged `# effect {*Hook.Detour}` is also known to write executable memory and to
be unsafe, so a caller that excludes `Mem.Write.Exec` or `Unsafe` is rejected
without the author of the hook function having listed either.

Because `Unsafe` is `!@`, a function carrying `Hook.Detour` or `Process.Inject`
cannot be hidden behind an attenuating boundary. The unsafe part of it always
reaches the caller.

---

## 11. Primitive Effect Sources

Constructs that introduce effects from the code itself, with no annotation.

| Source | Effect introduced |
|--------|------------------|
| `heap` allocation | `Alloc.Heap` |
| Inline `asm` block | `Unsafe.ASM` |
| `volatile asm` block | `Mem.Volatile`, in addition to `Unsafe.ASM` |
| Raw pointer dereference | `Unsafe.Ptr` |
| `throw` statement | `Throw` |
| Unsafe cast | `Unsafe.Cast` |
| FFI call | `Unsafe.FFI` |
| `defer` statement | `Deferral` |
| `assert` statement | `Assertion` |
| `if`, `elif`, `else`, `if` expression, `?:`, `??`, logical `&` `\|` `!&` `!\|` | `Control.Branch` |
| Call through a function pointer | `Control.Branch.Indirection` |
| `for (;;)`, `for (x in y)` | `Control.Loop.For` |
| `while`, `do`, `do`-`while` | `Control.Loop.While` |
| `for switch (x in y)` | `Control.Loop.Switch` and `Control.JumpTable` |
| `switch` | `Control.JumpTable` |
| `goto`, `jump` | `Control.Jump` |
| `noreturn` | `Control.Diverge` |
| Reading a global variable | `State.Global.Read` |
| Writing a global variable | `State.Global.Write` |
| Async task launch | `Alloc.Heap`, `Process.Spawn`, `Sync.Wait`, `Deferral` |
| Async relation (`#`, `~`, `!`, `>`) | `Sync.Disjoint.Partition`, `Sync.Atomic`, `Sync.Lock`, `Sync.Wait` |
| Call to an `inline` function | `Inline` (on the caller) |
| Call to a function tagged `# deprecate` | `Deprecated` (on the caller) |

Everything not in this table is introduced by an explicit `# effect {*X}`
annotation. That is how wrappers around system calls, drivers and foreign
libraries state what they do: the compiler cannot see inside them, so the
declaration is the source of the effect.

### Where origin annotations belong

Annotate at the lowest level that actually performs the effect, and let
propagation carry it up. A wrapper around a `write` system call carries
`*IO.File` once; every function that calls the wrapper inherits it. Annotating
the callers as well is redundant and invites the two to disagree.

---

## 12. User-Defined Effects

A user-defined effect is a named operator expression. Using the name applies
every rule inside it.

```IDEKA
effect RealTime { !Alloc & !IO & !Throw };

effect MemoryScanner
{
    *Mem.Read.Process &
    !Mem.Write &
    !Hook &
    !Process.Inject
};

effect ShadowStack { *Hook & !@Unsafe & !Alloc };
```

A function declared `# effect {RealTime}` is checked against all three
exclusions across its whole call graph. A name can be used inside other effect
expressions, and user-defined effects compose on top of the built-ins.

```IDEKA
effect AudioThread { RealTime & !Sync.Wait & !Control.Loop.While };
```

Effect names may be dot-separated to express namespacing. Built-in effects
cannot be redefined or made self-referential. A capital letter distinguishes
effect namespaces from code namespaces (`IO.Socket` vs `standard::io::socket`).

### What a user-defined effect can express

| Intent | Expression |
|--------|------------|
| A policy: forbid a set | `!A & !B & !C` |
| A declaration with a policy | `*A & !B` |
| A dependency | `A -> B` |
| Mutual exclusion | `A ^\| B` |
| Locked together | `A <-> B` |
| A guarantee that survives boundaries | `!@A` |

### Naming

Name an effect for the property it guarantees, not for the mechanism: `RealTime`,
`ConstantTime`, `NoNetwork`, `Sandboxed`. A function's signature then reads as a
list of promises.

---

## 13. Conflict Detection

`^|` and `<->` inside an effect definition declare constraints on the
transitive effect set of any function that uses it.

```IDEKA
effect ExclusiveIO { IO.Console ^| IO.File };

// Conflict: both IO.Console and IO.File are present.
def bad() -> void # effect {ExclusiveIO};
def bad() -> void { write_console("x\0"); read_file("y\0"); };

// OK: only one side.
def good() -> void # effect {ExclusiveIO};
def good() -> void { write_console("x\0"); };
```

```IDEKA
effect ReadOnly { *Mem.Read <-> !Mem.Write };
```

The `>` operator resolves a conflict at a boundary deterministically by
declaring which effect wins. Without it, two conflicting effects at a boundary
produce a conflict diagnostic.

### Conflicts are about the whole set

A conflict is checked against the function's transitive effect set, not only its
own body. `bad` above conflicts whether the two IO calls are written directly or
arrive from two different callees.

---

## 14. Annotation Syntax

**`# effect {}`** declares the effects a function introduces. It goes on the
prototype and definitions inherit it. It may also follow the closing brace of a
definition body.

```IDEKA
def hook_fn(void* target) -> void # effect {*Hook.Detour};
def hook_fn(void* target) -> void { ... };

def foo() -> void
{
    ...
} # effect {*IO.Console};
```

**`# attenuate {}`** declares the effects stopped at this function's boundary.

Both may appear on the same function in any order, after contracts:

```IDEKA
def foo() -> void : Contract # effect {*Alloc.Heap} # attenuate {IO};
```

Tags work in multi-prototype lists:

```IDEKA
def read_mem(void* addr) -> byte # effect {*Mem.Read.Process},
    write_mem(void* addr, byte v) -> void # effect {*Mem.Write.Process};
```

### Prototype or definition

Put the annotation on the prototype. Callers that only see the prototype, such as
code importing a library, then see the promise without seeing the body. A
definition inherits what its prototype declares, so the annotation is written
once.

---

## 15. Effects and Interfaces

Effects and interfaces are separate mechanisms that are designed to be used
together, and both are erased at compile time.

An interface is a compile-time binary relationship between two roles. It has
three whitelists: `A : B` (A may call B), `B(A)` (A may be passed into B) and
`A -> B` (A may be returned to B). An interface generates no code. It is a
statement of who may talk to whom.

An effect is a statement about what a function does. An interface is a statement
about which functions may interact. The two answer different questions, and
together they describe a function completely:

- The effect says that `render` does no IO and does not allocate.
- The interface says that `render` may only be called from the frame loop.

Neither implies the other, and neither adds a runtime check. A project can use
effects alone, interfaces alone, or both.

---

## 16. Patterns and Recipes

### Real-time loop

```IDEKA
effect RealTime { !Alloc & !IO & !Throw };

def tick(State* s) -> void # effect {RealTime};
```

Nothing under `tick` can allocate, perform IO or raise. If a later change to a
helper breaks that, the build fails at the helper's call site.

### Constant-time select

```IDEKA
def ct_select(int c, int a, int b) -> int # effect {!Control.Branch};
```

The function is one straight run of code on every build, and the machine code is
checked as well as the source.

### Sandboxed plugin entry

```IDEKA
effect Sandboxed { !IO & !Process & !Mem.Read.Process & !Mem.Write.Process };
```

Declare the plugin interface with this effect. A plugin that reaches the network
or another process fails to compile, wherever in its call graph it does so.

### Containing a side effect

```IDEKA
def checksum(byte* data, uint n) -> uint # attenuate {Alloc};
```

A function that allocates a scratch buffer and frees it before returning can
present itself to its callers as allocation-free. The claim is yours to make, and
the compiler trusts it.

### Proving a function is a pure computation

```IDEKA
def hash_round(uint s, uint k) -> uint # effect {Pure & !Control.Loop};
```

No IO, no allocation, no writes outside the function, no exceptions, no global
writes, and no loops. The result depends only on the arguments.

### Banning a dangerous capability project-wide

Put the exclusion in a named effect and apply it to every public entry point. The
rule then lives in one place, and tightening it later is a one-line change that
the compiler re-verifies across the whole call graph.

---

## 17. Complete Example

```IDEKA
// Real-time constraint: no allocation, no IO, no exceptions.
effect RealTime { !Alloc & !IO & !Throw };

// Pure math: no side effects, no global writes.
def dot_product(float* a, float* b, uint n) -> float # effect {Pure};
def dot_product(float* a, float* b, uint n) -> float
{
    float acc;
    uint  i;
    while (i < n) { acc += a[i] * b[i]; i++; };
    -> acc;
};

// Real-time safe: only calls functions that satisfy RealTime.
def rt_update(float* state, float* input, uint n) -> void # effect {RealTime};
def rt_update(float* state, float* input, uint n) -> void
{
    float v = dot_product(state, input, n);
    state[0] = v;
};

// Constant-time select: no conditional jump in the source or in the machine code.
def pick(int c, int a, int b) -> int # effect {!Control.Branch};
def pick(int c, int a, int b) -> int
{
    int m = 0 - c;
    -> (a `& m) `| (b `& `!m);
};

// Contains its own IO: callers see no IO effect from this function.
def log_event(byte* msg) -> void # attenuate {IO};
def log_event(byte* msg) -> void
{
    write_to_ring_buffer(msg);
};
```

What the compiler proves about this file:

- `dot_product` changes nothing outside itself.
- `rt_update` reaches no allocation, IO or exception anywhere beneath it. It
  calls `dot_product`, which is `Pure`, so the exclusions hold.
- `pick` compiles to straight-line code with no conditional jump.
- Callers of `log_event` carry no IO effect from it.

If `rt_update` is later changed to call a function that allocates, the build
fails at that call with an exclusion error naming `Alloc.Heap`.

---

## 18. Known Limits

- A function pointer is recognized by its `def{}*` declaration, which is how a
  pointer stored in a struct or object member is called.
- Overloaded methods share one effect set.
- An array of objects, and a global or nested object, do not introduce
  destructor effects.
- A dereference of a global pointer reads the pointer; what it points at is not
  tracked.
- The effects of a function reached through a function pointer are not known to
  the compiler. The call itself introduces `Control.Branch.Indirection`.
- The branchless guarantee cannot be met by loops with runtime bounds, by
  conditional calls, stores or loads, or by floating point values chosen by a
  condition. The compiler reports these as errors.
- An effect declared on a foreign or assembly function is a statement the
  compiler cannot verify. It is trusted, and it is the source of that effect for
  everything above it.

---

## 19. Zero Runtime Cost

Effects are erased before the code leaves the compiler. Annotations add no
instructions and no data. What the system proves reaches the binary only as its
consequences: a `!Control.Branch` function really is one straight run of code,
and a `Pure` or `!Alloc` function really calls nothing that allocates.

The cost of the system is paid at compile time, in one pass over the call graph.
The cost at runtime is nothing, because there is nothing left to pay.