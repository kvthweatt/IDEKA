# IDEKA Borrow Checker (IBC): In-Depth Reference

**Source:** `src/compiler/iborrow.idk` (native, self-hosted)
**Role:** Memory safety and async validation, proven at compile time.

---

<a id="contents"></a>
## Contents

1. [What the Borrow Checker Is](#what-the-borrow-checker-is)
2. [Running It](#running-it)
3. [What It Checks](#what-it-checks)
4. [How It Reasons](#how-it-reasons)
5. [Many Readers or One Writer](#many-readers-or-one-writer)
6. [Ownership: Heap, `ffree` and Tie](#ownership-heap-ffree-and-tie)
7. [Scope and Lifetime](#scope-and-lifetime)
8. [Threads](#threads)
9. [Bounds](#bounds)
10. [Async Validation](#async-validation)
11. [Reading the Output](#reading-the-output)
12. [Fixing Violations](#fixing-violations)
13. [Modules](#modules)
14. [Limits](#limits)
15. [Zero Runtime Cost](#zero-runtime-cost)

---

<a id="what-the-borrow-checker-is"></a>
## 1. What the Borrow Checker Is

The borrow checker proves that a program cannot use memory it should not.
Every pointer is tracked to the allocation it refers to, every heap allocation is
tracked to the point where it is freed or handed off, and every claim about
concurrent code is checked against what the code actually touches. A program with
a violation does not build.

It needs nothing from your source:

- no lifetime annotations
- no ownership annotations where plain `ffree` is enough
- no changes to the program to turn it on

Ownership is expressed when you want it to be, with the tie operator `~`. The
checker is a tool you opt into, not a gatekeeper every line of the program has to
satisfy.

The checker is native. It is part of the self-hosted compiler and does not need
Python or LLVM to run. The same checker validates the compiler's own source: every
entry target of the compiler (`idkc`, `iasm`, `ilink`, `ivm`, `irepl`) is
borrow-check clean.

<a id="what-it-works-on"></a>
### What it works on

The checker runs on the parsed program after dead code elimination. Code that is
unreachable from the entry point is removed first, so it never exists in the
program being checked and cannot produce a violation. Reachable code is checked
flow-sensitively: the state of every pointer is followed through branches, loops
and calls, and joined where paths meet.

<a id="the-more-you-say-the-more-it-proves"></a>
### The more you say, the more it proves

The checker works without ties. It needs nothing from your source, and a plain
program with `fmalloc` and `ffree` is analyzed as it stands. But it is built to use
every fact the program gives it, and the more information you give, the sharper
its answers are.

Information reaches the checker before it walks a single function:

1. **The parser** records the tie. A `~` on a declaration, a parameter, a member,
   a return type or an argument becomes part of the type the node carries. A tied
   `this` on a method (`-> ~T`) marks every call to that method as one that
   consumes its receiver.
2. **The type system** runs over a typed copy of the program, before the checker
   starts. The checker reads what the type pass knows: which variables are tied,
   which struct members are tied, which methods consume their receiver, and which
   function a method call actually targets.
3. **The call graph** collects those facts into tables the walk uses. For every
   struct that declares a tied pointer member it records that the struct *owns*
   what the member holds.

So when the walk reaches `defer ffree((byte*)~buf)`, the checker already knows
`buf` is a single owner, that the call consumes it, and that the allocation is
released on every path. It does not have to infer ownership from the shape of the
code, and it cannot be fooled by a shape it has not seen.

What each kind of information buys you:

| You write | The checker gains |
|-----------|-------------------|
| Nothing | Alias, leak, free and scope analysis from the code as written |
| `~` on a pointer | A single owner: no alias conflicts, moves tracked, use-after-move and use-after-theft proven |
| `~` on a struct member | The struct owns what the member holds, so a leak or overwrite of that member is found |
| `(void)s` on an owning struct | An explicit release of every owned member |
| `-> ~T` on a method's `this` | Calls that consume their receiver are tracked as moves |
| `defer ffree(...)` | A release on every path out of the scope |
| An async tag | Declared relations between tasks instead of a derived sequential order |
| Effects (`Mem.Heap.Allocator`, `Mem.Heap.Deallocator` and the rest of the `Mem` family) | Which functions allocate and release memory, including your own allocators and foreign ones, and async behavior the checker can reason about |

None of these is required, and an unannotated program is never rejected for
lacking them. They make the checker more precise, and they remove the cases where
it would otherwise have to stay silent because it could not prove something.

---

<a id="running-it"></a>
## 2. Running It

| Flag | Effect |
|------|--------|
| `--borrowcheck` | Check the program. A violation aborts compilation |
| `--borrowcheck-warn` | Check the program. Violations print as warnings and compilation continues |
| `--pedantic` | Turns the borrow checker on as errors, and makes every warning an error |
| `--entrypoint NAME` | Start the walk from `NAME` instead of the default entry point |

The default entry point is `FRTStartup`, the runtime startup that calls `main`.
The checker visits every function reachable from it.

Async code is validated by the borrow checker, so a program that uses `async`
should be built with `--borrowcheck`. See section 10.

A build that fails the check ends with:

```
[ERROR] [IBC] Borrow check failed -- compilation aborted.
```

A clean build prints one line:

```
[IBC] OK -- 1 file(s), 13 function(s) checked, no violations found.
```

---

<a id="what-it-checks"></a>
## 3. What It Checks

Each violation has a kind. The kind is the first thing in the diagnostic, and the
last line of the report counts violations per kind.

<a id="memory"></a>
### Memory

| Kind | Meaning |
|------|---------|
| `mutable_alias` | A write and another access reach the same allocation while both pointers are live |
| `use_after_free` | A pointer is used after its allocation was passed to `ffree` |
| `maybe_use_after_free` | A pointer is used after an allocation that was freed on some path |
| `double_free` | An allocation is passed to `ffree` twice |
| `invalid_free` | `ffree` is called on a stack address or a static |
| `heap_leak` | A heap allocation is never freed or handed off on some path |

<a id="ownership-tie"></a>
### Ownership (tie)

| Kind | Meaning |
|------|---------|
| `use_after_move` | A variable is used after a tie (`~`) moved it |
| `maybe_use_after_move` | A variable is used after a tie that happened on some path |
| `use_after_theft` | A variable is used after a tied pointer took possession of its data |
| `owned_member_leak` | A stack struct owns a tied member that is never released |
| `owned_member_overwrite` | An owned member is overwritten while it may still own an allocation |

<a id="lifetime"></a>
### Lifetime

| Kind | Meaning |
|------|---------|
| `scope_escape` | A pointer to a local outlives the scope that owns the local |
| `use_after_scope` | A pointer is used after the scope of its target ended |

<a id="bounds-kinds"></a>
### Bounds

| Kind | Meaning |
|------|---------|
| `buffer_overflow` | An array write with an index known to be out of range |
| `out_of_bounds` | An array read with an index known to be out of range |

<a id="threads-kinds"></a>
### Threads

| Kind | Meaning |
|------|---------|
| `thread_escape` | A pointer is passed to a thread while a mutable alias to the same site exists |
| `thread_race` | A pointer is used after its site was passed to a thread |
| `thread_self_race` | A function spawned several times shares a mutable pointer parameter |

<a id="async"></a>
### Async

| Kind | Meaning |
|------|---------|
| `async_conflict` | Two async calls reach the same memory and no relation covers them |
| `async_contradiction` | A `#` or `~` claim is contradicted by what the code does |

Async kinds are labelled `[Async Error]` or `[Async Warning]`. Every other kind is
labelled `[IBC error]` or `[IBC warning]`.

---

<a id="how-it-reasons"></a>
## 4. How It Reasons

<a id="regions"></a>
### Regions

Every pointer value is a set of regions, the allocations it may point at. A
region names where memory comes from:

| Region | Meaning |
|--------|---------|
| Stack variable | A local variable of a function, scoped to the block that declares it |
| Heap site | A call to an allocator (`fmalloc`, `fcalloc`, `frealloc`, or any function tagged as one), identified by function, line and column |
| Parameter pointee | What a pointer parameter points at, as seen from inside the callee |
| Static | A global variable |
| Dangling | The stack of a frame that has already returned |
| Field | A member cell of another region |

Heap sites carry the column as well as the line. Two allocations on one line are
two different sites, so they are tracked and reported separately.

Pointer arithmetic and casts keep the region of the pointer they start from.
A pointer that cannot be resolved is an alien pointer (`Unsafe.AlienPtr`), and
alien pointers never produce an alias violation: the checker only reports what
it can prove. A pointer returned by an `extern` function is always alien.

<a id="flow-sensitivity"></a>
### Flow sensitivity

The state of every region is followed through the function:

- **Owned:** the allocation is live and a path to free it exists.
- **Freed:** the allocation was passed to `ffree`.
- **Maybe freed:** it was freed on some paths and not others.

State is joined where control flow meets. After an `if`, a pointer that was freed
on one branch is maybe-freed. A loop is iterated until its state stops changing.
Two statements on mutually exclusive paths, such as the two arms of an `if`, never
conflict with each other.

<a id="calls-and-summaries"></a>
### Calls and summaries

A function is summarized once: what it frees, what it returns, which of its pointer
parameters it reads, writes or frees, and what it stores where. A call applies the
summary of the callee to the caller's pointers. The callee body is not walked again
at every call site, and the analysis crosses function boundaries without
annotations.

A function that returns an allocation is summarized as returning one, so its result
is tracked as a heap site in the caller, however much logic the function has.
Allocator bodies are walked like any other body, including the ones you tagged as
allocators.

A pointer passed through a function pointer is followed into the target. The
checker stops only where the call crosses FFI, because it cannot see a foreign
body. See "Allocators come from effects" in section 6 for how to describe one.

---

<a id="many-readers-or-one-writer"></a>
## 5. Many Readers or One Writer

The aliasing rule is the same one that governs all safe shared memory: any number
of readers, or exactly one writer, at a time.

```IDEKA
def main() -> int
{
    int* p = (int*)fmalloc(16);
    int* q = p;
    q[0] = 2;
    p[1] = 3;            // p writes while q is still live
    writer(q);           // q used again
    ffree(p);
    return 0;
};
```

```
[IBC error] mutable_alias   main   a.idk:11
 1 conflict, 1 allocation: allocation 'heap:main:8'

 line  p q
    6       def main() -> int
            … 1 line
    8  ┬---     int* p = (int*)fmalloc(16);   // p born
    9  │ ┬-     int* q = p;                   // q born, aliases p
   10  │ ✗      q[0] = 2;                     // q written, path ends
   11  ✗ │      p[1] = 3;                     // p written
   12    ◄      writer(q);                    // q used again (last use), after write at 11

 ✗ write through   ┬ alias born   │ alias live   ◄ later use reachable from a write

[IBC] 1 violation(s) -- 1 file(s), 13 function(s) checked -- 1 total conflicts
  mutable_alias: 1
```

A conflict is reported when a pointer writes (or reads, with another writing)
through an allocation while another live pointer to the same allocation is used
again afterwards. The "used again afterwards" condition is what makes the rule
precise. Two pointers to the same allocation are fine so long as one of them is
finished before the other is used.

Conflicts are never printed as a bare line of text when the source is readable.
They are drawn as a diagram of the allocation, one diagram per allocation, so
the whole story of that allocation reads in one place. Section 11 explains how
to read it.

Tied pointers (section 6) are exempt: a tied pointer is a single owner by
definition, so it cannot be one side of an aliasing conflict.

---

<a id="ownership-heap-ffree-and-tie"></a>
## 6. Ownership: Heap, `ffree` and Tie

<a id="freeing"></a>
### Freeing

A heap allocation must be freed or handed off on every path out of the function:

- passed to `ffree`, or to any function tagged as a deallocator
- returned to the caller
- stored into something that outlives the function
- moved into a tied pointer

```IDEKA
def ok() -> void
{
    byte* buf = (byte*)fmalloc(64);
    defer ffree(buf);        // runs on every exit path
    ...
};
```

If a path exists on which none of these happen, the allocation is a `heap_leak`:

Leaks are drawn as a diagram with one lane per allocation. This function frees
`a` and `b` on some paths and not on others:

```IDEKA
def f(int c) -> int
{
    byte* a = (byte*)fmalloc(32);
    byte* b = (byte*)fmalloc(16);
    a[0] = 1;
    if (c == 1) { ffree(a); ffree(b); return 1; };
    if (c == 2) { ffree(b); return 2; };
    ffree(a);
    return 0;
};
```

```
[IBC error] heap_leak   f   leak2.idk:4
 2 allocations never freed

 line  a b
    2       def f(int c) -> int
            … 1 line
    4  ┬---     byte* a = (byte*)fmalloc(32);          // a allocated
    5  │ ┬-     byte* b = (byte*)fmalloc(16);          // b allocated
    6  │ │      a[0] = 1;                              // a used
       │ │  … 1 line
    8  ✗ │      if (c == 2) { ffree(b); return 2; };   // path ends: a never freed or handed off
         │  … 1 line
   10    ✗      return 0;                              // path ends: b never freed or handed off

 ✗ path ends with the allocation still owned   ┬ allocated   │ still owned
```

Each lane runs from the allocation to the line where a path out of the function
leaves it still owned.

A second free is a `double_free`, and a use after the first free is a
`use_after_free`. The report names the first free:

```
[IBC error] use_after_free
  dfree.idk:6  pointer 'b' used after its allocation site 'heap:main:4' was passed to ffree
  ffree called at dfree.idk:5

[IBC error] double_free
  dfree.idk:7  allocation site 'heap:main:4' passed to ffree again
  first ffree at dfree.idk:5
```

When the allocation may already have been freed on some path, the use is a
`maybe_use_after_free` instead:

```
[IBC error] maybe_use_after_free
  leak.idk:6  pointer 'b' used but its allocation site 'heap:f:4' may already have been passed to ffree
  ffree called at leak.idk:5
```

`ffree` on a stack address or on a static is an `invalid_free`.

`ffree` ignores pointers the allocator does not own. Freeing a pointer that may be
a string literal default is therefore safe at runtime, and the checker treats it
as safe.

<a id="allocators-come-from-effects"></a>
### Allocators come from effects

Most languages hard-code which functions allocate. IDEKA does not. The checker reads
effects, so an allocator is whatever you tag as one, and a deallocator is whatever
you tag as one. It does not matter whether the function calls `fmalloc`. The `Mem`
family of effects (`Mem.Heap`, `Mem.Stack`, `Mem.Virtual` and the others) decides
what the checker treats as an allocation and as a release.

This is a complete bump allocator that never calls `fmalloc`:

```IDEKA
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

The checker treats `bump_get` as an allocator and `bump_put` as a release, and the
usual rules follow:

- Add `bump_put(a);` and the program passes.
- Add it twice and you get `double_free`.
- Use `a[0]` after it and you get `use_after_free`.
- Remove the two tags and the checker sees nothing at all. As far as it knows,
  `bump_get` is an ordinary function that returns a pointer.

The checker can also reason about foreign functions, because their tags tell it
what they do. It cannot prove anything about a foreign body, but it does not need
to when the tag states the behavior. Tag the C allocator and the Windows virtual
memory calls in an `extern` block:

```IDEKA
extern
{
    // Memory allocation
    def !!
        malloc(size_t) -> void* # effect {*Mem.Heap.Allocator},
        free(void*) -> void # effect {*Mem.Heap.Deallocator},
        calloc(size_t, size_t) -> void* # effect {*Mem.Heap.Allocator},
        realloc(void*, size_t) -> void* # effect {*Mem.Heap.Allocator & *Mem.Heap.Deallocator},
        VirtualAlloc(ulong, size_t, u32, u32)  -> ulong # effect {*Mem.Virtual.Allocator},
        VirtualFree(ulong, size_t, u32)        -> bool # effect {*Mem.Virtual.Deallocator},
        VirtualProtect(ulong, size_t, u32, u32*) -> bool # effect {*Mem.Virtual};
};
```

With these tags a `malloc` that is never passed to `free` is a `heap_leak`, a second
`free` is a `double_free`, and so on, exactly as for `fmalloc` and `ffree`. A
foreign function with no tag is opaque: the checker does not know what it does.

<a id="tie"></a>
### Tie: `~`

The tie operator marks a pointer as a single-use move. A tied pointer owns its
allocation, and handing it on consumes the variable.

```IDEKA
~byte* buf = (byte*)fmalloc(64);
defer ffree((byte*)~buf);        // frees on every path; buf is moved into the call
```

Rules:

- A tied variable is moved by `~x`. Using `x` afterwards is a `use_after_move`.
- If the move happened on only some paths, the later use is a `maybe_use_after_move`.
- If another tied pointer took possession of the data, using the original is a
  `use_after_theft`.
- A tied variable is exempt from `mutable_alias`. There is one owner, so there is
  no second pointer to conflict with.

`defer ffree((byte*)~x)` and `defer pv_free(~x)` are the usual way to attach a free
to a tied variable. The deferred call runs on every path out of the scope, so the
checker sees the allocation released on all of them.

<a id="owned-members"></a>
### Owned members

A struct can declare a pointer member tied. The struct then **owns** what that
member holds. A stack struct that owns tied members must release them:

```IDEKA
(void)s;        // releases every tied member the struct owns
```

- If the struct goes out of scope without its members released, the checker reports
  `owned_member_leak`. The message names the member and where the struct was
  declared, and says to use `(void)name`.
- If an owned member is assigned while it may still own an allocation, the checker
  reports `owned_member_overwrite`. Release it first.
- If a struct that owns tied members is freed as raw bytes, `ffree((byte*)s)`, the
  members are never released. The checker reports it and tells you to use
  `ffree(s)` so the struct's own release runs.

Ownership nests: a by-value struct inside an owning struct is part of what the
outer struct owns.

---

<a id="scope-and-lifetime"></a>
## 7. Scope and Lifetime

A pointer to a local cannot outlive the local. The checker tracks three ways it can
try:

**Returning it.**

```IDEKA
def bad() -> int*
{
    int x = 5;
    -> @x;           // scope_escape
};
```

```
[IBC error] scope_escape
  esc.idk:5  pointer to local 'x' returned and outlives its stack allocation 'stack:bad:x' (allocation scope exited)
  returned at esc.idk:5

[IBC error] use_after_scope
  esc.idk:7  pointer 'p' used after the stack allocation 'stack:bad:x' it points to was returned from a callee
```

The second violation is the caller side: the pointer `bad` returned is
dangling, and the caller used it.

**Storing it somewhere longer lived.** A pointer to a local stored through a
parameter, into a heap cell or into a global outlives the function that owns the
local. The message names where it was stored.

**Leaving the block.** A pointer declared in an outer scope that is assigned the
address of a local from an inner block still holds it after the block ends. Using
the pointer then is a `use_after_scope`.

Pointers that hold a freed site are tracked the same way: a read through them is a
`use_after_free`.

---

<a id="threads"></a>
## 8. Threads

Thread spawn calls (`thread_create`, `pthread_create`, `CreateThread` and the
standard library wrappers) are recognized. For each:

- A pointer passed to a thread while a mutable alias to the same site exists is a
  `thread_escape`.
- A pointer used after its site was passed to a thread is a `thread_race`. The
  report names the line where the site escaped.
- A function spawned as a thread more than once, that takes mutable pointer
  parameters, is a `thread_self_race`: each spawn receives its own pointer value,
  but if those values alias one site, the instances race.

---

<a id="bounds"></a>
## 9. Bounds

When the size of an allocation and the index of an access are both known integer
literals, the checker compares them. An out-of-range write is a `buffer_overflow`
and an out-of-range read is an `out_of_bounds`. The report gives the array, the
index and the size:

```
array write through 'buf' at index 16 is out of bounds for site 'stack:f:buf@4' (size 16)
```

The checker only reports a bound it can prove. An index it cannot evaluate is not
an error.

---

<a id="async-validation"></a>
## 10. Async Validation

Async is colorless: a call to an `async` function becomes a concurrent task when it
appears in a launching position, and the compiler decides when it is joined. The
borrow checker is what validates this. The effect system does not. It supplies
what each launch, join and relation does, and the checker reads it when it checks
the code. Both must pass.

<a id="footprints"></a>
### Footprints

For every async function the checker computes a **footprint**: the memory the
function reaches through its parameters and through globals, as a set of accesses.
Each access has:

- a **mode**: read, write or free
- whether it is **atomic**
- an **index range**, a half-open range whose ends are a parameter plus a constant

An access with no range covers the whole object. A function with more than eight
distinct accesses to one object collapses them to a whole-object access.

Two accesses to the same object conflict unless both only read, or both are
atomic. Operations from `standard::atomic` count as atomic. Index ranges that are
disjoint do not conflict, so two tasks that fill different halves of one array are
independent without any annotation.

<a id="running-tasks"></a>
### Running tasks

The checker keeps the set of tasks that may still be running at every point of the
caller. A new launch is checked against them. An access of the caller's own, a read
or a write through a pointer a running task reaches, is checked against them too,
until the task is joined.

A task is joined at the first use of its result variable, or at the end of the
enclosing block.

<a id="relations"></a>
### Relations

By default conflicting tasks are ordered sequentially. A **tag** states relations
between calls so that independent work can overlap:

| Operator | Meaning | Checked as |
|----------|---------|-----------|
| `a # b` | Disjoint: `a` and `b` touch disjoint memory | A claim, verified |
| `a ~ b` | Commute: overlapping accesses are atomic | A claim, verified |
| `a ! b` | Mutual exclusion: never run at the same time | Enforced with a mutex |
| `x > y` | `y` waits for `x` | An ordering edge |

`#` and `~` are claims about the code, and the checker verifies them against the
footprints. `!` and `>` are enforced by the compiler, not claimed.

<a id="results"></a>
### Results

| Situation | Result |
|-----------|--------|
| A `#` claim, and the two functions reach the same memory | `async_contradiction` |
| A `~` claim, and the accesses to shared memory are not all atomic | `async_contradiction` |
| Two calls conflict and no relation covers them | `async_conflict` |
| A caller's access conflicts with a task still running | `async_conflict` |

`async_contradiction` is a claim the code disproves. It is always fatal and is
printed even with `--borrowcheck-warn`.

`async_conflict` is a missing relation. Under `--borrowcheck` it is an error. Under
`--borrowcheck-warn` the conflicting tasks are made sequential, so the program
still runs correctly, with less overlap.

Two launches of `fill` over overlapping ranges of one array:

```IDEKA
i32[16] t;
fill(@t[0], 0, 12);
fill(@t[0], 8, 16);
```

```
[Async Error] async_conflict
  asy.idk:11  async calls 'fill' and 'fill' both reach 'stack:main:t' (write [8, 16) vs write [0, 12)) and no relation orders or separates them; 'fill' cannot be proven safe to run concurrently
  first call launched at asy.idk:10
  declare an async tag with ! or > between them if that is intended
```

The ranges are the derived footprint: the second call writes `[8, 16)` and the
first still-running call writes `[0, 12)`, so they overlap on `[8, 12)`. Had the
calls covered `[0, 8)` and `[8, 16)` there would be no conflict and no tag would
be needed.

A claim the footprints disprove is an `async_contradiction`. Here a `#` tag
states that the two calls are disjoint, and the code says otherwise:

```
[Async Error] async_contradiction
  con.idk:12  relation '#' between 'fill' and 'fill' is contradicted by the code: both reach 'stack:main:t' (write [8, 16) vs write [0, 12))
  first call launched at con.idk:11
  the derived footprint is the truth, the tag claim is wrong
```

Method tasks are checked the same way. For the checker a method is a function
whose first parameter is `this`.

---

<a id="reading-the-output"></a>
## 11. Reading the Output

<a id="plain-violations"></a>
### Plain violations

Violations that name one pointer and one fact are printed as a header, a location
with the message, and detail lines:

```
[IBC error] use_after_free
  dfree.idk:6  pointer 'b' used after its allocation site 'heap:main:4' was passed to ffree
  ffree called at dfree.idk:5
```

- **Header:** the severity and the kind.
- **Location:** the original file and line. Lines are remapped through the
  preprocessor, so a violation in an imported file is attributed to that file.
- **Message:** what is wrong, naming the pointer and the allocation.
- **Detail:** the supporting facts, such as where the free happened.

Allocation names use these forms:

| Form | Meaning |
|------|---------|
| `stack:func:var` | A local variable |
| `heap:func:line` | An `fmalloc` call site |
| `param:func:param` | A pointer parameter with no caller-supplied site |
| `derived:site` | Pointer arithmetic or a cast of another site |
| `freed:site` | A pointer read after its site was freed |

Tie violations are plain too:

```
[IBC error] use_after_move
  tie.idk:6  'a' used after it was moved by a tie (~)
```

<a id="diagrams"></a>
### Diagrams

Aliasing conflicts, argument aliasing and heap leaks are different. A line of text
cannot show *when* a pointer is born, which pointer wrote, and which pointer is
used later, so the checker draws the source instead. A diagram has one column
(a lane) per pointer, and one row per source line that matters. You read it from
top to bottom as time.

There are three diagrams. All share the same layout.

```
[IBC error] mutable_alias   main   lanes.idk:7
 8 conflicts, 1 allocation: allocation 'heap:main:4'

 line  p q r
    2         def main() -> int
              … 1 line
    4  ┬-----     int* p = (int*)fmalloc(64);   // p born
    5  │ ┬---     int* q = p;                   // q born, aliases p
    6  │ │ ┬-     int* r = p + 1;               // r born, aliases p
    7  ✗ │ │      p[0] = 1;                     // p written
    8  │ ✗ │      q[1] = 2;                     // q used again, after write at 7; q written
    9  │ │ ✗      r[0] = 3;                     // r used again, after write at 7; r written
   10  ✗ ✗ │      int v = p[2] + q[3];          // q used again, after write at 7; p read, q is a writer; q read, r is a writer
   11    │ ✗      r[1] = v;                     // r used again (last use), after write at 7; r written
   12    ◄        q[0] = 9;                     // q used again (last use), after write at 7

 ✗ write through   ┬ alias born   │ alias live   ◄ later use reachable from a write

[IBC] 1 violation(s) -- 1 file(s), 12 function(s) checked -- 8 total conflicts
  mutable_alias: 1
```

**The header** gives the kind, the function, and the file and line of the first
conflict. The line under it counts the conflicts and the allocations they are on,
and names the allocation.

**The lane row** (`line  p q r`) names one lane per pointer variable. Lanes appear
in the order the pointers are born.

**The rows** are the lines of source that matter, with their original line
numbers, the lane marks to the left, the source text, and a comment on the right.
Lines that do not matter are folded into a gap marker such as `… 1 line`, so a
long function stays short. The function's own signature is shown at the top so you
know where you are.

**The marks.** A lane starts where the pointer is born and carries on while the
pointer is still live, that is while it is used again later:

| Mark | Meaning |
|------|---------|
| `┬` | A pointer is born here. It is an alias of the one above it if the comment says so |
| `│` | The pointer is still live: it is used again later |
| `✗` | A write through this pointer. In a readers/writer diagram this is the write that conflicts |
| `◄` | A later use that is reachable from a write: the use that turns the write into a conflict |
| `-` | The horizontal line from a lane to its source text |

**The comments** name what happened on that line: which pointer was born, which
wrote, and the rule that makes the line a conflict, for example `q used again,
after write at 7`. When a line reads and writes through several pointers at once,
the comment lists each pair, such as `p read, q is a writer`.

The legend under the diagram lists the marks that appear in it, and only those.

<a id="reading-the-example"></a>
#### Reading the example

1. `p`, `q` and `r` are born at lines 4, 5 and 6 and all point into one
   allocation.
2. Line 7 writes through `p`. `q` and `r` are still live, so they are used again
   later: those later uses are what the checker holds against the write.
3. Lines 8 and 9 write through `q` and `r` while the others are live. Each is a
   writer with other pointers live.
4. Line 12 is the last use of `q`. The `◄` says it is reachable from the write at
   line 7, so the write at line 7 was not the only access to the allocation.

The fix is to end the use of one pointer before the next writes, or to make one
pointer the sole owner. A tied pointer would not conflict at all.

<a id="argument-aliasing"></a>
#### Argument aliasing

When two arguments of one call share an allocation and the callee writes through
one of them, the diagram has two extra marks:

```
[IBC error] mutable_alias   main   call2.idk:11
 1 conflict, 1 allocation: allocation 'heap:main:9'

 line  buf alt
    7           def main() -> int
                … 1 line
    9  ┬-------     byte* buf = (byte*)fmalloc(64);   // buf born
   10  │   ┬---     byte* alt = buf;                  // alt born, aliases buf
   11  ✗   ●        copy(buf, alt, 8);                // buf and alt share one allocation; copy writes through buf

 ✗ argument the callee writes through   ● argument aliasing it   ┬ alias born   │ alias live
```

`✗` marks the argument the callee writes through. `●` marks the argument that
aliases it. The comment names the callee and which argument it writes through.

<a id="heap-leaks"></a>
#### Heap leaks

A leak diagram has one lane per allocation. Lanes begin at the allocation (`┬`)
and stay open (`│`, still owned) until a path out of the function reaches the
line marked `✗`, with the allocation still owned. Each such line is a path that
leaves without freeing, returning or handing off the allocation.

```
[IBC error] heap_leak   f   leak2.idk:4
 2 allocations never freed

 line  a b
    2       def f(int c) -> int
            … 1 line
    4  ┬---     byte* a = (byte*)fmalloc(32);          // a allocated
    5  │ ┬-     byte* b = (byte*)fmalloc(16);          // b allocated
    6  │ │      a[0] = 1;                              // a used
       │ │  … 1 line
    8  ✗ │      if (c == 2) { ffree(b); return 2; };   // path ends: a never freed or handed off
         │  … 1 line
   10    ✗      return 0;                              // path ends: b never freed or handed off

 ✗ path ends with the allocation still owned   ┬ allocated   │ still owned
```

Lane `a` ends at line 8: the `c == 2` path frees `b` and returns, and `a` is
never freed on it. Lane `b` ends at line 10: the fall-through path frees `a` but
never `b`.

<a id="when-the-source-cannot-be-read"></a>
#### When the source cannot be read

A diagram needs the original source text. If it cannot be read, such as for
preprocessor-generated code, the checker prints the same finding as plain text:

```
[IBC error] mutable_alias
  file.idk:11  pointer 'p' is written through while pointer 'q' to the same allocation 'heap:main:8' is still live (many readers or one writer)
  'p' accessed at file.idk:11
  'q' is used again after this point
```

<a id="async-violations"></a>
### Async violations

Async violations are plain text with a different label, and carry a hint line:

```
[Async Error] async_conflict
  asy.idk:11  async calls 'fill' and 'fill' both reach 'stack:main:t' (write [8, 16) vs write [0, 12)) and no relation orders or separates them; 'fill' cannot be proven safe to run concurrently
  first call launched at asy.idk:10
  declare an async tag with ! or > between them if that is intended
```

Under `--borrowcheck-warn` the label becomes `[Async Warning]`.

<a id="the-summary"></a>
### The summary

The last lines summarize the run:

```
[IBC] 3 violation(s) -- 1 file(s), 13 function(s) checked -- 10 total conflicts
  double_free: 1, mutable_alias: 1, use_after_free: 1
```

`violation(s)` counts reports. `total conflicts` counts every conflict, so a
diagram that shows eight conflicts is one violation and eight conflicts. The
second line gives the count of each kind, sorted by name.

Colors are used when the terminal supports them: red for an error, yellow for a
warning, cyan for locations, green for the declaration hints.

---

<a id="fixing-violations"></a>
## 12. Fixing Violations

| Violation | The usual fix |
|-----------|---------------|
| `heap_leak` | Add `defer ffree(p)` after the allocation, or tie the pointer and `defer ffree((byte*)~p)` |
| `double_free` | Remove one free. A `defer ffree` plus an explicit `ffree` is the common cause |
| `use_after_free` | End the use before the free, or free later |
| `mutable_alias` | Make the writing pointer the only live one, or pass a copy. If one pointer is the only owner, tie it |
| `scope_escape` | Allocate on the heap and return that, or pass the destination in as a parameter |
| `use_after_move` | Stop using the variable after `~x`, or take the result from whatever received it |
| `owned_member_leak` | Add `(void)s;` before the struct goes out of scope |
| `owned_member_overwrite` | Release the member before assigning it |
| `async_conflict` | Attach a tag that states how the two functions relate |
| `async_contradiction` | Remove the claim, or fix the code so it holds |

Never silence a violation by restructuring until the checker cannot see it. If a
real alias is hidden from the checker, the program is no safer. The checker only
reports what it can prove, and that is the property worth keeping.

---

<a id="modules"></a>
## 13. Modules

A module can opt in to the checker with a tag, so one file can hold checked and
unchecked programs:

```IDEKA
#[borrow_check] = true,
```

The checker runs once over the whole program. Violations are attributed to the
function that owns them and filtered to the modules with the check enabled. A
violation with no known owner is kept. Each live checked module prints one line:

```
[INFO] [IBC] Borrow checking Name
```

`--borrowcheck` forces the check on for every module, including modules that lock
the tag with `!+#[borrow_check] = false`.

---

<a id="limits"></a>
## 14. Limits

- The checker reports only what it can prove. A pointer it cannot resolve is
  alien and never produces an alias violation.
- Array bounds are checked only when the size and the index are integer literals.
- The body of a foreign function cannot be proven. What the checker knows about
  one comes from its tags, so a foreign allocator or deallocator has to be tagged
  (section 6). A pointer passed through a function pointer is followed into the
  target, but not across an FFI call.
- Dead code is removed before the check, so a violation in a function that is
  unreachable from the entry point is not reported.
- Data races on non-pointer types are outside the checker's scope.

---

<a id="zero-runtime-cost"></a>
## 15. Zero Runtime Cost

The borrow checker runs at compile time and emits nothing. Ties, annotations and
tags add no instructions and no data. The ordering and exclusion that async needs
are the compiler's lowering of the relations you wrote, and the checker only
decides whether they were stated correctly.

What the checker proves reaches the binary only as its consequence: no allocation
is freed twice, no pointer outlives its target, and no two tasks touch the same
memory without a relation that says so.