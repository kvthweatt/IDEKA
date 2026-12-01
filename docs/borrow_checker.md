# IDEKA Borrow Checker (IBC): In-Depth Reference

**Source:** `src/compiler/iborrow.idk` (native, self-hosted)
**Role:** Memory safety and async validation, proven at compile time.

---

## Contents

1. What the Borrow Checker Is
2. Running It
3. What It Checks
4. How It Reasons
5. Many Readers or One Writer
6. Ownership: Heap, `ffree` and Tie
7. Scope and Lifetime
8. Threads
9. Bounds
10. Async Validation
11. Reading the Output
12. Fixing Violations
13. Modules
14. Limits
15. Zero Runtime Cost

---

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

### What it works on

The checker runs on the parsed program after dead code elimination. Code that is
unreachable from the entry point is removed first, so it never exists in the
program being checked and cannot produce a violation. Reachable code is checked
flow-sensitively: the state of every pointer is followed through branches, loops
and calls, and joined where paths meet.

---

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

A build that fails the check prints:

```
[IBC] Borrow check failed -- compilation aborted.
```

A clean build prints one line:

```
[IBC] OK -- 1 file(s), 412 function(s) checked, no violations found.
```

---

## 3. What It Checks

Each violation has a kind. The kind is the first thing in the diagnostic, and the
last line of the report counts violations per kind.

### Memory

| Kind | Meaning |
|------|---------|
| `mutable_alias` | A write and another access reach the same allocation while both pointers are live |
| `use_after_free` | A pointer is used after its allocation was passed to `ffree` |
| `maybe_use_after_free` | A pointer is used after an allocation that was freed on some path |
| `double_free` | An allocation is passed to `ffree` twice |
| `invalid_free` | `ffree` is called on a stack address or a static |
| `heap_leak` | A heap allocation is never freed or handed off on some path |

### Ownership (tie)

| Kind | Meaning |
|------|---------|
| `use_after_move` | A variable is used after a tie (`~`) moved it |
| `maybe_use_after_move` | A variable is used after a tie that happened on some path |
| `use_after_theft` | A variable is used after a tied pointer took possession of its data |
| `owned_member_leak` | A stack struct owns a tied member that is never released |
| `owned_member_overwrite` | An owned member is overwritten while it may still own an allocation |

### Lifetime

| Kind | Meaning |
|------|---------|
| `scope_escape` | A pointer to a local outlives the scope that owns the local |
| `use_after_scope` | A pointer is used after the scope of its target ended |

### Bounds

| Kind | Meaning |
|------|---------|
| `buffer_overflow` | An array write with an index known to be out of range |
| `out_of_bounds` | An array read with an index known to be out of range |

### Threads

| Kind | Meaning |
|------|---------|
| `thread_escape` | A pointer is passed to a thread while a mutable alias to the same site exists |
| `thread_race` | A pointer is used after its site was passed to a thread |
| `thread_self_race` | A function spawned several times shares a mutable pointer parameter |

### Async

| Kind | Meaning |
|------|---------|
| `async_conflict` | Two async calls reach the same memory and no relation covers them |
| `async_contradiction` | A `#` or `~` claim is contradicted by what the code does |

Async kinds are labelled `[Async Error]` or `[Async Warning]`. Every other kind is
labelled `[IBC error]` or `[IBC warning]`.

---

## 4. How It Reasons

### Regions

Every pointer value is a set of regions, the allocations it may point at. A
region names where memory comes from:

| Region | Meaning |
|--------|---------|
| Stack variable | A local variable of a function, scoped to the block that declares it |
| Heap site | An `fmalloc`, `fcalloc` or `frealloc` call, identified by function, line and column |
| Parameter pointee | What a pointer parameter points at, as seen from inside the callee |
| Static | A global variable |
| Dangling | The stack of a frame that has already returned |
| Field | A member cell of another region |

Heap sites carry the column as well as the line. Two allocations on one line are
two different sites, so they are tracked and reported separately.

Pointer arithmetic and casts keep the region of the pointer they start from.
A pointer that cannot be resolved is treated as unknown, and unknown pointers
never produce an alias violation: the checker only reports what it can prove.

### Flow sensitivity

The state of every region is followed through the function:

- **Owned:** the allocation is live and a path to free it exists.
- **Freed:** the allocation was passed to `ffree`.
- **Maybe freed:** it was freed on some paths and not others.

State is joined where control flow meets. After an `if`, a pointer that was freed
on one branch is maybe-freed. A loop is iterated until its state stops changing.
Two statements on mutually exclusive paths, such as the two arms of an `if`, never
conflict with each other.

### Calls and summaries

A function is summarized once: what it frees, what it returns, which of its pointer
parameters it reads, writes or frees, and what it stores where. A call applies the
summary of the callee to the caller's pointers. The callee body is not walked again
at every call site, and the analysis crosses function boundaries without
annotations.

A function that only wraps an allocator, a single `return` of an `fmalloc` call, is
recognized as returning an allocation, so its result is tracked as a heap site in
the caller.

The checker never walks into allocator bodies. Their internals describe the
allocator, not the program.

---

## 5. Many Readers or One Writer

The aliasing rule is the same one that governs all safe shared memory: any number
of readers, or exactly one writer, at a time.

```IDEKA
def bad(int* a, int* b) -> void;

def run() -> void
{
    int* p = (int*)fmalloc(16);
    defer ffree(p);
    bad(p, p);           // mutable_alias: both arguments reach one allocation
};
```

```
[IBC error] mutable_alias
  file.idk:7  arguments 'p' and 'p' alias the same allocation 'heap:run:5@19' and the callee may write through one of them (many readers or one writer)
```

A conflict is reported when a pointer writes (or reads, with another writing)
through an allocation while another live pointer to the same allocation is used
again afterwards. The "used again afterwards" condition is what makes the rule
precise. Two pointers to the same allocation are fine so long as one of them is
finished before the other is used.

Several conflicts on one allocation are shown as one diagram, so the whole story
of that allocation reads in one place.

Tied pointers (section 6) are exempt: a tied pointer is a single owner by
definition, so it cannot be one side of an aliasing conflict.

---

## 6. Ownership: Heap, `ffree` and Tie

### Freeing

A heap allocation must be freed or handed off on every path out of the function:

- passed to `ffree`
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

```
[IBC error] heap_leak
  file.idk:12  heap allocation 'heap:run:12@21' has no reachable ffree on all paths
  allocated at file.idk:12
  never freed or handed off on the path ending at file.idk:20
```

A second free is a `double_free`. The report names the first free:

```
[IBC error] double_free
  file.idk:9  allocation site 'heap:run:5@19' passed to ffree again
  first ffree at file.idk:8
```

When the allocation may already have been freed on some path, the message adds
`(it may already have been freed)`.

`ffree` on a stack address or on a static is an `invalid_free`.

`ffree` ignores pointers the allocator does not own. Freeing a pointer that may be
a string literal default is therefore safe at runtime, and the checker treats it
as safe.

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
  file.idk:3  pointer to local 'x' returned and outlives its stack allocation 'stack:bad:x@2' (allocation scope exited)
  returned at file.idk:3
```

**Storing it somewhere longer lived.** A pointer to a local stored through a
parameter, into a heap cell or into a global outlives the function that owns the
local. The message names where it was stored.

**Leaving the block.** A pointer declared in an outer scope that is assigned the
address of a local from an inner block still holds it after the block ends. Using
the pointer then is a `use_after_scope`.

Pointers that hold a freed site are tracked the same way: a read through them is a
`use_after_free`.

---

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

## 10. Async Validation

Async is colorless: a call to an `async` function becomes a concurrent task when it
appears in a launching position, and the compiler decides when it is joined. The
borrow checker is what validates this. The effect system does not. It supplies
what each launch, join and relation does, and the checker reads it when it checks
the code. Both must pass.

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

### Running tasks

The checker keeps the set of tasks that may still be running at every point of the
caller. A new launch is checked against them. An access of the caller's own, a read
or a write through a pointer a running task reaches, is checked against them too,
until the task is joined.

A task is joined at the first use of its result variable, or at the end of the
enclosing block.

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

```
[Async Error] async_conflict
  file.idk:14  async calls 'fill' and 'sum' both reach table[0..512) and no relation orders or separates them
  first call launched at file.idk:13
```

Method tasks are checked the same way. For the checker a method is a function
whose first parameter is `this`.

---

## 11. Reading the Output

A violation has a header, a location, a message and a list of detail lines:

```
[IBC error] heap_leak
  file.idk:12  heap allocation 'heap:run:12@21' has no reachable ffree on all paths
  allocated at file.idk:12
  never freed or handed off on the path ending at file.idk:20
```

- **Header:** the severity and the kind.
- **Location:** the original file and line. Lines are remapped through the
  preprocessor, so a violation in an imported file is attributed to that file.
- **Message:** what is wrong, with the pointer names and the region.
- **Detail:** the supporting facts, such as where an allocation was made and
  where it escaped.

Allocation names in messages use the forms `stack:func:var@line`, `heap:func:line@col`,
`param:func:param`, `derived:site` and `freed:site`.

Aliasing conflicts, and async conflicts, are drawn as a diagram of the source with
the conflicting accesses marked, so the order of events is visible at a glance.

The final line summarizes the run, with the count of each kind, sorted by name:

```
[IBC] 3 file(s), 412 function(s) checked -- 4 total conflicts
  double_free: 1, heap_leak: 2, mutable_alias: 1
```

Colors are used when the terminal supports them: red for an error, yellow for a
warning, cyan for locations.

---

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

## 14. Limits

- The checker reports only what it can prove. A pointer it cannot resolve is
  unknown and never produces an alias violation.
- Array bounds are checked only when the size and the index are integer literals.
- A pointer passed through a function pointer is not followed into the target.
- An allocator wrapper is recognized when its body is a single return of an
  `fmalloc` call. A wrapper with more logic is analyzed as an ordinary function.
- Allocator bodies are not walked.
- Dead code is removed before the check, so a violation in a function that is
  unreachable from the entry point is not reported.
- Data races on non-pointer types are outside the checker's scope.

---

## 15. Zero Runtime Cost

The borrow checker runs at compile time and emits nothing. Ties, annotations and
tags add no instructions and no data. The ordering and exclusion that async needs
are the compiler's lowering of the relations you wrote, and the checker only
decides whether they were stated correctly.

What the checker proves reaches the binary only as its consequence: no allocation
is freed twice, no pointer outlives its target, and no two tasks touch the same
memory without a relation that says so.