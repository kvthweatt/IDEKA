# IDEKA Async: In-Depth Reference

## Contents

1. What Async Is
2. The Mental Model
3. Declaring and Calling
4. When a Call Launches a Task
5. The Life of a Task
6. Who Decides What Runs Concurrently
7. Footprints
8. How a Conflict Is Found
9. Tags and Relations
10. Methods
11. Async Inside Async
12. Diagnostics
13. Effects and Async
14. How Lowering Works
15. Worked Examples
16. Patterns
17. Common Questions
18. Limits
19. Quick Reference

---

## 1. What Async Is

An `async` function is declared like any function, and called like any function.
There is no `await`, no future type, no executor, no callback, and no promise. The
future is implicit: the compiler decides when a call becomes a concurrent task, and
when the caller must wait for it.

```IDEKA
async fill(i32* table, i32 lo, i32 hi) -> void
{
    i32 i = lo;
    while (i < hi) { table[i] = i + 1; i++; };
};
```

The decision rests on proof. The compiler works out what every async function
reads, writes and frees, and a call runs on its own thread only when nothing around
it can touch the same memory. A call it cannot prove safe runs as an ordinary call,
in order, and the program stays correct.

That is the whole contract:

- You write ordinary calls.
- The compiler runs them concurrently where it can prove that is safe.
- Where it cannot, the call runs sequentially, and with `--borrowcheck` it tells you
  why and what to declare to change that.
- The result is the same as if every call had run in order, never a data race.

### Why it is built this way

Most languages make concurrency something you write: you start the task, you hold
the handle, you remember to wait, and you reason about races yourself. A mistake is
a bug that appears at runtime, sometimes.

IDEKA moves that work to compile time. You write what the program means, and the
compiler works out the concurrency and proves it. Concurrency that cannot be proven
safe does not happen. That is what makes it colorless: an async function is callable
from anywhere, in any position, with no change to the caller, because the caller
does not manage the task.

### The three parts

| Part | Role |
|------|------|
| The analysis | Computes what each async function touches, and decides which calls may overlap |
| Tags | State relations between async functions: disjoint, commuting, mutually exclusive, ordered |
| The lowering | Turns each approved call into a thread launch and inserts the joins |

The borrow checker is the analysis. It validates async code, and it prints the async
diagnostics. The lowering reads its decisions. See section 6.

---

## 2. The Mental Model

Hold this picture, and the rest of the document follows from it.

**Every async call is a sequential call that the compiler may run early.**

Read your program as if every call ran to completion before the next line. That is
what it means. The compiler is allowed to start an async call on a thread and carry
on, as long as nothing the program does next can observe the difference.

Three questions decide whether a call may run early:

1. **Does it touch anything the code around it touches?** If the call writes memory
   that the next lines read, it cannot overlap them. If their memory is disjoint, it
   can.
2. **Is there a relation that orders or separates it?** A tag can state that two
   functions are disjoint, commute, exclude each other, or must run in order.
3. **When is its result needed?** The compiler waits for the task at the last
   moment: when the result is first used, or the block ends.

A call that fails the first test and is not covered by the second is **sequential**.
It is not an error to have one. It is the safe default, and the diagnostic is there
so you can choose to make it concurrent.

```IDEKA
fill(@t[0], 0, 512);          // writes t[0, 512)
fill(@t[0], 512, 1024);       // writes t[512, 1024): disjoint, may overlap the first
sum(@t[0], 0, 512);           // reads t[0, 512): touches what the first fill writes
```

The two fills overlap each other. The `sum` cannot start until the first fill is
done, because it reads what that fill writes.

---

## 3. Declaring and Calling

`async` goes before the calling convention position:

```IDEKA
async fill(i32* table, i32 lo, i32 hi) -> void { ... };

async vectorcall some_simd_func(...) -> SIMDResult*;
```

An async function can take any parameters and return any type. It can return
nothing (`void`), and then there is no result to wait for. It can return a value,
and then the value is available when the call has finished.

The function is called like any other:

```IDEKA
fill(@table[0], 0, 512);
```

Nothing at the call site says it may run concurrently. The same call is a thread in
one function and an ordinary call in another, depending on what the analysis proves
about the code around it.

An async function can also be called in a position that does not launch (section 4).
Then it runs like any function. Making a function `async` does not change what it
means. It permits the compiler to run it early.

---

## 4. When a Call Launches a Task

A call to an async function launches a task only in one of these positions:

| Position | Example |
|----------|---------|
| Statement expression | `fill(@t[0], 0, 512);` |
| Variable initializer | `i64 s = sum_range(@t[0], 0, 512);` |
| Right-hand side of an assignment to a variable | `s = sum_range(@t[0], 0, 512);` |

Any other position (an argument, an operand, a condition) is an ordinary
synchronous call:

```IDEKA
fill(@t[0], 0, 512);                      // launches a task
i64 s = sum_range(@t[0], 0, 512);         // launches a task
print(sum_range(@t[0], 0, 512));          // synchronous: the call is an argument
i32 x = sum(@t[0], 0, 8) + 1;             // synchronous: the call is an operand
```

The reason is the join. A task is joined when its result variable is first used, and
only the three launching positions give the task a place to put the result. A call in
an argument or an operand is used immediately, so there is nothing to overlap.

A synchronous call to an async function is not free of consequences. It still
touches memory, and it is checked against any task that is running (section 8).

### When a call in a launching position still runs synchronously

A call in a launching position is lowered only when the lowering can do it faithfully.
It stays an ordinary call when:

- the callee is variadic
- the number of arguments does not match the callee
- the call resolves to a different function than the one named, as with an overload
  the lowering cannot pin down
- it is a method call whose receiver is not a plain variable or `this`

A call that stays synchronous is never an error. It is the safe default.

---

## 5. The Life of a Task

A task has a short life, and every part of it is decided at compile time.

```
 launch ------------- running ------------- join ------------ free
   |                     |                   |                 |
 thread_create     the caller keeps     first use of the    the frame is
 on a heap frame   executing; every     result, or the      released after
                   access it makes      end of the block    the join
                   is checked against
                   the task
```

### Launch

At a launching call, the lowering allocates a **frame** holding the arguments and the
result, and starts a thread that runs the function on it. The caller carries on with
the next statement.

### Running

While the task may be running, the analysis checks everything the caller does against
the task's footprint. A read or write that touches memory the task writes is a
conflict. A new launch is checked against every running task too.

### Join

The task is joined at the earliest of:

1. The first use of its result variable.
2. The end of the enclosing block.

A task that returns `void` has no result variable, and is joined at the end of its
block.

```IDEKA
i64 lo = sum_range(@table[0], 0, 512);     // launched here
i64 hi = sum_range(@table[0], 512, 1024);  // launched here
...                                        // other work overlaps both
return lo + hi !== 524800;                 // joins lo and hi at their first use
```

A relation can force an earlier join. When a call is ordered after a task by a `>`
relation, a join of that task is inserted before the call (section 9).

### Free

When the block ends, the task is joined if it was not already, and then its frame is
freed. Both are emitted through `defer`, so they run in reverse order of launch.

### Tasks belong to the block that launched them

This is the rule that decides most behavior, and it is worth reading twice.

**A task is joined at the end of the block that launched it.** That makes a block
the boundary of concurrency. A task never outlives the block it was launched in.

*A task launched in a loop body is joined at the end of each iteration.* Iterations
do not overlap each other through tasks:

```IDEKA
i32[16] t;
i32 i = 0;
while (i < 4)
{
    fill(@t[0], i * 4, i * 4 + 4);     // launched, joined at the end of this iteration
    i++;
};
i32 s = sum(@t[0], 0, 16);             // all four fills are finished
```

This compiles and runs, and the `sum` after the loop sees every element. A loop that
launches a task over the same range every iteration is fine for the same reason: the
previous iteration's task is already finished.

*A task launched inside an `if` block is joined at the end of that block:*

```IDEKA
i32[16] t;
i32 c = 1;
if (c == 1) { fill(@t[0], 0, 8); };    // joined at the closing brace
fill(@t[0], 4, 12);                    // no conflict: the first fill is already done
```

*A task launched in a block is not running after it.* A function that launches and
returns has joined everything it launched.

To overlap work across iterations or branches, launch before the loop or the `if`, in
the enclosing block, where the task stays alive.

### Using the result joins early

```IDEKA
i32[16] t;
i32 a = sum(@t[0], 0, 8);        // launched: reads t[0, 8)
i32 u = a + 1;                   // first use of a: the task is joined here
fill(@t[0], 0, 8);               // no conflict: the sum is finished
```

Without the use, the same two calls conflict, because the `sum` is still running when
the `fill` launches:

```
[Async Error] async_conflict
  n2.idk:9  async calls 'fill' and 'sum' both reach 'stack:main:t' (write [0, 8) vs read [0, 8)) and no relation orders or separates them; 'fill' cannot be proven safe to run concurrently
  first call launched at n2.idk:9
  declare #<After>(...) between them if that is intended
```

Using the result is the cheapest way to say "wait for it".

---

## 6. Who Decides What Runs Concurrently

The borrow checker decides. The lowering never guesses.

Before lowering, the compiler runs the lifetime analysis over the program silently,
in warn mode, and records for every async call:

- whether it is a candidate to launch
- which earlier tasks it must wait for
- whether it conflicts with a task that may still be running

A call that conflicts with a running task, and is not covered by a relation that
orders or separates them, is marked **sequential**. The lowering leaves it as an
ordinary call. A call whose `#` or `~` claim the code contradicts is sequential too.

```
          parse
            |
           DCE
            |
   +--------+---------------------------+
   |                                    |
 clone of program                  lifetime analysis (silent)
   |                                    |
 borrow check (--borrowcheck)           decides launches and joins
 prints async diagnostics               |
                                   async lowering
                                        |
                                    code generation
```

The consequence is a guarantee, not a convention: **the program is correct whether
or not you ask for the check.** Without `--borrowcheck`, a conflicting call runs
sequentially, silently. With `--borrowcheck-warn` it runs sequentially and the
conflict is reported as a warning. With `--borrowcheck` the conflict is an error.

| Build | A conflicting call | Result |
|-------|--------------------|--------|
| No flag | Runs sequentially | Compiles, correct, no report |
| `--borrowcheck-warn` | Runs sequentially | Compiles, `[Async Warning]` printed |
| `--borrowcheck` | Not allowed | `[Async Error]`, compilation aborted |

An `async_contradiction`, a claim the code disproves, is not softened by any flag.

Build with `--borrowcheck` when you want to know that the concurrency you wrote is
the concurrency you get. Build without it when you only need a correct program.

---

## 7. Footprints

For every async function the analysis computes a **footprint**: what the function
reaches through its pointer parameters and through globals. Everything else in this
document is built on footprints.

### What a footprint holds

A footprint maps each **root** to the accesses the function makes through it.

- A **parameter root** names a pointer parameter by its position. The function
  `fill(i32* table, i32 lo, i32 hi)` has one root, its first parameter.
- A **global root** names a global variable by its name.

An access has three parts:

| Part | Values |
|------|--------|
| Mode | read, write or free |
| Atomic | whether the access is atomic |
| Range | a half-open index range `[lo, hi)`, or the whole object |

### Ranges

A range end is a **term**: a parameter plus a constant, or just a constant. A
function that fills `[lo, hi)` of its `table` parameter has this footprint:

```
root: parameter 0 (table)
  write, not atomic, range [lo, hi)
```

At a call site the terms are translated into the caller's values. A call
`fill(@t[0], 8, 16)` has the footprint `write t[8, 16)`. That is how two calls to one
function get different footprints.

Counting loops are understood. A loop that runs an index `i` from `lo` to `hi` and
writes `t[i]` contributes the range `[lo, hi)`, not a write to the whole array. This
is what lets the compiler separate two calls that fill different halves of one array
without help.

When the compiler cannot work out a range, the access covers the **whole object**. A
whole-object write conflicts with everything else that touches the object. It is
conservative, never unsafe.

An object with more than eight distinct accesses collapses to one whole-object access,
so a function with a very scattered pattern costs a conflict where a tighter pattern
would not.

### Conflicts between two accesses

Two accesses to the same object conflict **unless** at least one of these holds:

- both only read
- both are atomic
- their ranges are disjoint

| First | Second | Conflict |
|-------|--------|----------|
| read | read | No |
| read | write | Yes, if the ranges overlap |
| write | write | Yes, if the ranges overlap |
| atomic | atomic | No |
| atomic | non-atomic | Yes, if the ranges overlap |

### Atomics

The primitives of `standard::atomic` are atomic by definition. Every pointer passed to
one is read and written atomically. A function that touches shared state only through
them has an atomic footprint:

```IDEKA
async bump(i32 n) -> void { standard::atomic::fetch_add32(@hits, n); };
```

Two calls to `bump` do not conflict, because both accesses to `hits` are atomic. Any
other access to the same object is not atomic, and does conflict.

### Calls compose

A function's footprint includes the footprints of the functions it calls, translated
through the arguments. An async function that calls `helper(table)` has helper's
accesses to `table` in its own footprint. That is why the analysis works across
function boundaries without annotations.

---

## 8. How a Conflict Is Found

Conflicts come from two places: a launch against the tasks already running, and the
caller's own accesses against the tasks already running. Both use the same test.

### A launch against running tasks

At every launching call the analysis has the set of tasks that may still be running.
The new call's footprint is translated into the caller's terms and compared with each
running task's footprint. For each running task:

1. Find a root both footprints reach, with accesses that conflict (section 7).
2. If none, there is no conflict, and the new call overlaps the running task.
3. If one, look for a relation between the two functions. If a `!`, `>` or its
   reverse relates them, the conflict is covered and the call is not reported.
4. Otherwise the new call is marked **sequential**, and a conflict is reported.

```
[Async Error] async_conflict
  asy.idk:11  async calls 'fill' and 'fill' both reach 'stack:main:t' (write [8, 16) vs write [0, 12)) and no relation orders or separates them; 'fill' cannot be proven safe to run concurrently
  first call launched at asy.idk:10
  declare an async tag with ! or > between them if that is intended
```

The message names both functions, the memory both reach, and the two accesses with
their ranges: here `[8, 16)` and `[0, 12)` overlap on `[8, 12)`. The detail line
names where the first call was launched. The hint names the tags declared in the
program that could resolve it; when there are none it says to declare one.

### The caller's own accesses

While a task may be running, the caller's reads and writes are checked against its
footprint. This is the case that catches the quiet bug: starting a task and then
touching its memory.

```IDEKA
i32[16] t;
fill(@t[0], 8, 16);
i32 x = t[15];            // conflict: a task is still writing t[8, 16)
```

```
[Async Error] async_conflict
  ex2.idk:12  read of 'stack:main:t' conflicts with async call 'fill' still running (read [15, 16) vs write [8, 16)); the call has no relation to this code; 'fill' cannot be proven safe to run concurrently
  async call launched at ex2.idk:11
  use the call's result, or relate the two with an async tag, to order them
```

The fix is in the hint: use the task's result first, or relate the two with a tag.

### Synchronous calls to async functions

A call to an async function in a position that does not launch still touches memory.
Its translated footprint is checked against running tasks:

```IDEKA
i32[16] t;
fill(@t[0], 0, 8);
i32 x = sum(@t[0], 0, 8) + 1;      // synchronous, and reads what fill writes
```

```
[Async Error] async_conflict
  l3.idk:6  call to 'sum' of 'stack:main:t' conflicts with async call 'fill' still running (read [0, 8) vs write [0, 8)); the call has no relation to this code; 'fill' cannot be proven safe to run concurrently
  async call launched at l3.idk:6
  use the call's result, or relate the two with an async tag, to order them
```

### Branches

State is joined where control flow meets. A task launched on one side of a branch is
considered possibly running after the branch, and the two sides' sets of tasks are
merged. A task launched in a block still ends with the block (section 5), so this
matters only for tasks launched in the enclosing block before a branch.

---

## 9. Tags and Relations

By default the analysis infers everything and orders conflicting tasks sequentially.
A **tag** states relations between async functions so that work the analysis cannot
separate on its own can still overlap, or so that an order is guaranteed.

### Defining a tag

```IDEKA
async Tag(a, b)
{
    a # b;
    b > a;
};
```

A tag has a name, a list of formal parameters, and a body of relation statements.
Each statement is `lhs OP rhs`, where `lhs` and `rhs` are formal parameters. A tag
is a template: it names relations between its parameters, and means nothing until it
is attached.

### The relation operators

| Operator | Meaning | Kind |
|----------|---------|------|
| `a # b` | Disjoint: `a` and `b` touch disjoint memory | A claim, checked |
| `a ~ b` | Commute: overlapping accesses are atomic, any order is correct | A claim, checked |
| `a ! b` | Mutual exclusion: never run at the same time, any order | Enforced with a mutex |
| `x > y` | `y` waits for `x`: `x` must finish before `y` starts | Enforced as an ordering |

A relation between a parameter and itself (`a # a`) applies between two calls of the
same function.

### Attaching a tag

A tag is attached after the function body with `#<Tag>(targets)`:

```IDEKA
async sum_range(i32* table, i32 lo, i32 hi) -> i64
{
    ...
} #<After>(this, fill);
```

The targets bind positionally to the tag's parameters. A target is one of:

| Target | Binds to |
|--------|----------|
| `this` | The function being defined |
| `name` | The async function `name` |
| `name(types)` | The overload of `name` with those parameter types |
| `name(types)->ret` | The overload with those parameter types and return type |

Several clauses may be attached to one function:

```IDEKA
} #<A>(this) #<B>(this, other);
```

A relation is symmetric as far as it is a claim: the analysis records it in both
directions, so it covers a pair whichever of the two is launched first.

### Reading a tag against its attachment

Bind the targets to the parameters in order, then read each statement:

```IDEKA
async After(a, b) { b > a; };

async sum_range(...) -> i64 { ... } #<After>(this, fill);
```

`a` is `sum_range` (the first target is `this`). `b` is `fill`. The statement
`b > a` reads `fill > sum_range`, and `x > y` means `y` waits for `x`: `sum_range`
waits for `fill`.

### What each relation does

**`#` is a claim of disjointness.** The analysis checks it against the footprints. It
is contradicted when the footprints overlap:

```
[Async Error] async_contradiction
  con.idk:12  relation '#' between 'fill' and 'fill' is contradicted by the code: both reach 'stack:main:t' (write [8, 16) vs write [0, 12))
  first call launched at con.idk:11
  the derived footprint is the truth, the tag claim is wrong
```

A `#` claim that holds costs nothing and permits the overlap. The analysis already
separates calls whose footprints it can compute. `#` matters when it cannot compute a
tight range itself and you know the memory is disjoint: the claim stands in for the
range, and the compiler verifies the claim against whatever it can see.

**`~` is a claim that overlapping accesses are atomic.** It is contradicted when any
of the overlapping accesses is not atomic:

```IDEKA
async Commute(a) { a ~ a; };
i32 hits;
async bump(i32 n) -> void { hits = hits + n; } #<Commute>(this);   // not atomic
```

```
[Async Error] async_contradiction
  c2.idk:5  relation '~' between 'bump' and 'bump' is contradicted by the code: the accesses to 'hits' (read [whole object] vs write [whole object]) are not all atomic
  first call launched at c2.idk:5
  the derived footprint is the truth, the tag claim is wrong
```

Make the accesses atomic and the claim holds:

```IDEKA
async bump(i32 n) -> void { standard::atomic::fetch_add32(@hits, n); } #<Commute>(this);
```

**`!` is enforced with a mutex.** It is not a claim, so it cannot be contradicted.
Every function in an exclusion group takes one global mutex on entry and releases it
on exit, so no two of them run at the same time. The order between them is
unspecified. Groups are transitive: if `a ! b` and `b ! c`, all three share one
mutex.

```IDEKA
async Excl(a, b) { a ! b; };
i32 total;
async add(i32 n) -> void { total = total + n; } #<Excl>(this, this);

main() -> int
{
    add(1);
    add(2);
    add(3);
    return 0;
};
```

The three calls run concurrently, and the mutex keeps the updates to `total` apart.
Use `!` when the tasks must not overlap but their order does not matter.

**`>` is enforced as an ordering.** `x > y` means `y` waits for `x`. Where `y` is
called, a join of every earlier launch of `x` is inserted first. A call to
`sum_range` joins the running `fill` tasks before it starts:

```IDEKA
async After(a, b) { b > a; };
async sum_range(i32* table, i32 lo, i32 hi) -> i64 { ... } #<After>(this, fill);

fill(@table[0], 0, 512);
fill(@table[0], 512, 1024);
i64 s = sum_range(@table[0], 0, 1024);     // joins both fills first
```

The `>` relation orders a call after the **earlier launches** of the function it
waits for. It does not reorder your source. If the waiting function is launched
before the other, there is nothing earlier to wait for, and the call is not delayed.

### Which conflicts a relation covers

A conflict between two calls is not reported when a `!`, `>`, or the reverse of `>`
relates them. Those are enforced by the lowering, so no proof is needed. A `#` or `~`
relation does not cover a conflict. It is a claim, and a claim the code contradicts
is an error.

| Relation | Checked against the code | Enforced at runtime | Covers a conflict |
|----------|--------------------------|---------------------|-------------------|
| `#` | Yes | No | No: it is contradicted if the code overlaps |
| `~` | Yes | No | No: it is contradicted if accesses are not atomic |
| `!` | No | Yes, a mutex | Yes |
| `>` | No | Yes, a join | Yes |

---

## 10. Methods

A method of an object can be `async`. It is written inside the object body without
`def`, and its tag is attached after the body with `this` naming the method itself:

```IDEKA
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
    i32 n = w.run(@t[0], 0, 8);      // launches a task; the receiver is passed to it
    return 0;
};
```

A method call launches a task in the same positions as a function call. The receiver
is the first argument of the task. For the analysis, a method is a function whose
first parameter is `this`, so the object's own fields appear in the footprint as
accesses through the first parameter.

A method call is lowered to a thread when the object is declared at the top level and
the receiver is a plain variable or `this`. Any other receiver (a member access, an
array element) or an object inside a namespace keeps the call synchronous.

The receiver is passed to the task by address when the method needs it by address, so
the method works on the object itself, not a copy.

---

## 11. Async Inside Async

An async function can call other async functions. The calls inside launch tasks by
the same rules, and the tasks belong to the function's own blocks (section 5).

```IDEKA
async both(i32* t) -> void
{
    fill(t, 0, 8);          // launched
    fill(t, 8, 16);         // launched: disjoint from the first
};                          // both are joined as the block ends
```

The function `both` returns only when both fills are done. Its footprint is the union
of what its callees touch, translated through its parameters: a write to `t[0, 16)`.

A caller that launches `both` sees that footprint, and checks everything else against
it. Reading the array right after the call conflicts, because `both` may still be
running:

```IDEKA
i32[16] t;
both(@t[0]);
i32 s = sum(@t[0], 0, 16);       // conflict: both is still running
```

```
[Async Error] async_conflict
  n3.idk:9  async calls 'sum' and 'both' both reach 'stack:main:t' (read [0, 16) vs write [0, 8)) and no relation orders or separates them; 'sum' cannot be proven safe to run concurrently
  first call launched at n3.idk:9
  declare #<After>(...) between them if that is intended
```

Tags apply at every level. A tag attached to `both` relates `both` to other functions,
and a tag attached to `fill` relates the inner launches.

---

## 12. Diagnostics

### Static errors

Reported when the tags are read, before any analysis, and always fatal. Each is
reported with the file, line and column, and the offending source line:

| Error | Message |
|-------|---------|
| A tag attached to a function that is not async | `'#<Bad>' can only be applied to an async function, but 'plain2' is not async` |
| An unknown tag name | `unknown async tag 'Nope'` |
| A target count that does not match the tag's arity | `async tag 'After' takes 2 target(s), got 1` |
| A target that is unknown or not async | `unknown async function 'nothere'` |
| A target type list that matches no overload | the overload is named |

```
unknown async tag 'Nope' at m3.idk:2:40
async f(i32 x) -> void { i32 k = x; } #<Nope>(this);
---------------------------------------^
```

### Analysis results

| Situation | Result |
|-----------|--------|
| A `#` or `~` claim is contradicted by the code | `async_contradiction`, always fatal, printed even in warn mode |
| Two calls conflict and no relation covers them | `async_conflict` |
| The caller's own access conflicts with a task still running | `async_conflict` |
| A synchronous call to an async function conflicts with a running task | `async_conflict` |

An `async_conflict` is an error under `--borrowcheck`. Under `--borrowcheck-warn` it
is a warning, and the call runs sequentially:

```
[Async Warning] async_conflict
  ex2.idk:11  async calls 'fill' and 'fill' both reach 'stack:main:t' (write [8, 16) vs write [0, 12)) and no relation orders or separates them; 'fill' runs sequentially
  declare an async tag with ! or > between them if that is intended
```

Without either flag it is not reported, and the call runs sequentially.

An `async_contradiction` is never softened. A claim the code disproves is wrong
whether or not you asked to be told, and a program with a wrong claim is rejected.

Async diagnostics are labelled `[Async Error]` or `[Async Warning]`. Every other
borrow checker diagnostic is labelled `[IBC error]`.

### Missing library

```
[ASYNC] error: async lowering needs the threading library; add #import <threading.idk>;
```

### Fixing a conflict

| Cause | Fix |
|-------|-----|
| Two calls reach overlapping ranges | Split the ranges so they do not overlap |
| Two calls reach the same object and the order does not matter | Make the accesses atomic and claim `~`, or declare `!` |
| One call must precede another | Declare `>` between them |
| The caller reads memory a task writes | Use the task's result first, or order the caller after the task with a relation |
| A loop launches tasks that touch each other's memory | Launch before the loop, where tasks stay alive, or partition the ranges by the loop index |

---

## 13. Effects and Async

Async work introduces effects, so it can be tracked and excluded like any other. The
effect system does not validate async code. The borrow checker does, and it uses the
effects to assist.

A launch introduces all of:

| Effect | Because |
|--------|---------|
| `Alloc.Heap` | the frame is allocated with `fmalloc` |
| `Process.Spawn` | the task is a thread |
| `Sync.Wait` | the task is joined |
| `Deferral` | the join and the free are emitted as `defer` |

A function that excludes any of these cannot launch a task:

```IDEKA
def rt_step(i32* t) -> void # effect {!Alloc};
def rt_step(i32* t) -> void
{
    fill(t, 0, 8);
};
```

```
[effect error] exclusion
  e1.idk:10:9  Function rt_step excludes effect Alloc but calls function fill which introduces it
  caller rt_step declared effect !Alloc
  callee fill declared effect Alloc.Heap
    fill(t, 0, 8);
--------^
```

Each relation operator introduces an effect on the functions it binds:

| Operator | Effect | Functions that get it |
|----------|--------|-----------------------|
| `a # b` | `Sync.Disjoint.Partition` | both sides |
| `a ~ b` | `Sync.Atomic` | both sides |
| `a ! b` | `Sync.Lock` | both sides |
| `b > a` | `Sync.Wait` | the waiting side |

A function bound to a relation by a tag carries the effect to its callers. A caller
that excludes `Sync` is rejected when it calls such a function:

```
[effect error] exclusion
  e2.idk:11:9  Function rt_step excludes effect Sync but calls function fill which introduces it
  caller rt_step declared effect !Sync
  callee fill declared effect Sync.Wait
    fill(t, 0, 8);
--------^
```

`# attenuate` on a task contains the effects of the task's body. It does not hide the
launch effects from the function that launches it.

A call in a position that does not launch is synchronous and introduces only the
function's own effects. The launch effects apply to methods in the same way.

This is how a real-time function is kept real-time: declare `!Alloc` or
`!Process.Spawn` on it, and the compiler rejects any path that launches a task. The
guarantee holds through every call the function makes.

---

## 14. How Lowering Works

Lowering runs after parsing and dead code elimination, before code generation. For
each approved launch it emits:

- a **frame struct** `__af_N` holding the arguments, the result, a `joined` flag and
  the thread
- a **trampoline** `__af_N_run` that unpacks the frame, calls the function and stores
  the result
- the launch code, and the joins

```IDEKA
i32 i = f(a);
```

becomes:

```
i32 i;
__af_0* __at1 = (__af_0*)fmalloc(...);
__at1.joined = 0;  __at1.a0 = a;
thread_create(@__af_0_run, (void*)__at1, @__at1.th);
defer { ffree(__at1); <join>; };
...                              // other work runs meanwhile
<join>                           // before the first use of i

<join> = if (__at1.joined == 0) { thread_join(@__at1.th); i = __at1.r; __at1.joined = 1; };
```

- **One frame per callee.** All launches of one function share one frame type. Each
  launch allocates its own frame object.
- **Argument members are typed from the callee.** The frame holds the arguments with
  the same types the function declares.
- **The `joined` flag makes the join idempotent.** The join before the first use and
  the join at block end do not both wait.
- **The join stores the result.** Reading the variable after the join sees the
  task's result.
- **The `defer` runs in reverse order**, so the join runs first and then the frame is
  freed.
- **A method call** puts the receiver first in the frame, and the trampoline calls the
  method on it.

The frame is a heap allocation made with `fmalloc` and freed with `ffree`. The
borrow checker sees the pair, so the frame can never leak or be freed twice.

### Mutex groups

Each `!` group gets a global `Mutex __am_i`. Its initialization is placed at the top
of the entry function, after the threading library's declarations. Every function in
the group locks it on entry and unlocks it on exit.

### Runtime

The threading and heap runtime functions the lowered code uses are added as roots of
dead code elimination, so they are kept even though no source line names them.

### Order of passes

Lowering runs on the program before the borrow check's clone is analysed. The check
sees the program as you wrote it, with calls and tags, and not the lowered frames and
threads. Diagnostics point at your source.

---

## 15. Worked Examples

### Partitioned work and a dependent reduction

```IDEKA
#import <standard.idk>, <atomics.idk>, <threading.idk>;

async Disjoint(a) { a # a; };
async After(a, b) { b > a; };

async fill(i32* table, i32 lo, i32 hi) -> void
{
    i32 i = lo;
    while (i < hi) { table[i] = i + 1; i++; };
} #<Disjoint>(this);

async sum_range(i32* table, i32 lo, i32 hi) -> i64
{
    i64 s = 0;
    i32 i = lo;
    while (i < hi) { s = s + table[i]; i++; };
    return s;
} #<After>(this, fill);

def main() -> int
{
    i32[1024] table;
    fill(@table[0], 0, 512);                       // task A
    fill(@table[0], 512, 1024);                    // task B: disjoint from A
    i64 lo = sum_range(@table[0], 0, 512);         // waits for A and B
    i64 hi = sum_range(@table[0], 512, 1024);
    return lo + hi !== 524800;
};
```

What happens, line by line:

1. The first `fill` launches. Its footprint is a write to `table[0, 512)`.
2. The second `fill` launches. Its footprint, `table[512, 1024)`, is disjoint from the
   first. Both run.
3. `sum_range` reads `table`, which both fills write. `sum_range` waits for `fill`
   under `After`, so a join of both fills is inserted before it launches.
4. The second `sum_range` launches. It reads, and so does the first, so they overlap.
5. `lo` and `hi` are joined at the `return`, where they are first used.

`--borrowcheck` accepts it: `[IBC] OK -- 1 file(s), 14 function(s) checked, no
violations found.` The program exits 0, the sum of 1 through 1024.

### A pipeline of four workers and a total

```IDEKA
async After(a, b) { b > a; };

async smooth(i32* arena, i32 lo, i32 hi) -> void
{
    i32 i = lo;
    while (i < hi)
    {
        arena[1024 + i] = arena[i - 1] + arena[i] + arena[i + 1];
        i++;
    };
};

async total(i32* arena, i32 lo, i32 hi) -> i64
{
    i64 t;
    i32 i = lo;
    while (i < hi) { t = t + arena[1024 + i++]; };
    return t;
} #<After>(this, smooth);

main() -> int
{
    i32[2048] arena;
    i32 i;
    while (i < 1024) { arena[i++] = 1; };

    smooth(@arena[0], 1, 256);        // four tasks, disjoint output slices
    smooth(@arena[0], 256, 512);
    smooth(@arena[0], 512, 768);
    smooth(@arena[0], 768, 1023);

    i64 s = total(@arena[0], 1, 1023);    // waits for all four
    if (s !== 3066) { return 1; };
    return 0;
};
```

Each `smooth` reads a window overlapping its neighbours' windows, a halo of one
element, and writes only its own slice of the second half. Reads of the first half
never conflict with each other, and the output slices are disjoint. The four run
together. `total` reads the output half, so it waits for all four.

This is the example in `examples/async_bc_test.idk`. It builds clean under
`--borrowcheck`.

### Counting with atomics

```IDEKA
async Commute(a) { a ~ a; };
i32 hits;

async bump(i32 n) -> void
{
    standard::atomic::fetch_add32(@hits, n);
} #<Commute>(this);

main() -> int
{
    bump(1);
    bump(2);
    return 0;
};
```

Both calls write `hits`. Both are atomic, so they commute, and the `~` claim holds.
Remove the atomic and the same program is an `async_contradiction`.

### Serializing updates

```IDEKA
async Excl(a, b) { a ! b; };
i32 total;
async add(i32 n) -> void { total = total + n; } #<Excl>(this, this);

main() -> int
{
    add(1);
    add(2);
    add(3);
    return 0;
};
```

The update is not atomic, but the calls do not conflict, because the functions
exclude each other: one mutex covers the three. The calls run on three threads, and
the mutex lets them through one at a time.

---

## 16. Patterns

### Partitioned work

Split an array into ranges and launch one task per range. No tag is needed: the
footprints are disjoint, so the calls overlap on their own.

### A pipeline

One stage must finish before the next begins. `>` orders them.

### A shared counter

Every task adds to one location. Make the accesses atomic and claim `~`.

### Exclusive access

Tasks update shared state in an order that does not matter, and the update is not
atomic. Declare `!`.

### A task that returns a value

```IDEKA
i64 a = sum_range(@t[0], 0, 512);      // launched
i64 b = sum_range(@t[0], 512, 1024);   // launched
return a + b !== 524800;               // each is joined at its first use
```

A comparison uses `!==`. In IDEKA `!=` is the not-assign operator, not a comparison.

### Fire and forget within a block

A `void` task is joined at the end of its block. It runs alongside everything that
follows in the block, and the block does not end until it is finished.

### Work that spans a loop

Tasks do not survive a loop iteration, so launch the tasks that must overlap the
whole loop before the loop, in the enclosing block.

---

## 17. Common Questions

**Why did my call run sequentially?**
A launch conflicted with a running task and no relation covered it, or a claim was
contradicted, or the call is in a position that does not launch. Build with
`--borrowcheck-warn`. Each sequential call is reported with the accesses that
conflict.

**Is a sequential call a bug?**
No. It is the safe default, and the program is correct. It is only a missed
opportunity to overlap.

**Does the order of results change?**
No. A task's result is stored when the task is joined, and the join happens before
the first use. The program behaves as if every call had run in order.

**Do I need `--borrowcheck` for async to be correct?**
No. The lowering runs the same analysis silently and runs conflicting calls
sequentially. `--borrowcheck` is how you hear about it.

**What does `a ! b` guarantee?**
That the two functions never run at the same time. It does not guarantee an order.

**What does `a > b` guarantee?**
That when `b` is called, every earlier launch of `a` has finished. It orders a
call after the launches before it in the source.

**Can a task outlive its function?**
No. Every task is joined at the end of the block that launched it, so the function
returns only when its tasks are done.

**How many threads are started?**
One per launched call. A launch in a loop starts one per iteration, and the tasks of
different iterations do not overlap, since each is joined at the end of its
iteration.

**Why is `!=` giving an assignment error in my async example?**
`!=` is the not-assign operator. Use `!==` to compare.

---

## 18. Limits

- A task is a thread, started with `thread_create`, with a heap frame. It has a
  thread's cost. Launch work big enough to repay it.
- A call is lowered only in the three launching positions. A call passed as an
  argument or used in an expression is synchronous.
- A variadic async function, and a call whose arguments do not match its callee, run
  as ordinary calls.
- A method call is lowered only when the receiver is a plain variable or `this` and
  the object is declared at the top level.
- The analysis reports only what it can prove. A pointer it cannot resolve is not a
  conflict, so an async function that reaches memory through a pointer the analysis
  cannot follow is not separated from anything else.
- The `#` and `~` claims are checked against the derived footprints. They cannot
  claim more than the code allows.
- `!` serializes the functions in a group. It guarantees the tasks do not overlap, and
  does not guarantee an order.
- `>` orders a call after the earlier launches of the function it waits for. It
  does not delay a call that is launched before them.
- A conflicting call that no relation covers runs sequentially. It is never a runtime
  race: the compiler does not launch a call it cannot prove safe.
- A task lives for the block that launched it. Concurrency that must outlast a block
  is launched in an enclosing block.

---

## 19. Quick Reference

### Launch positions

| Position | Launches |
|----------|----------|
| `f(...);` | Yes |
| `T x = f(...);` | Yes |
| `x = f(...);` | Yes |
| `g(f(...))` | No |
| `f(...) + 1` | No |
| `if (f(...))` | No |

### Join points

| Event | Joins |
|-------|-------|
| First use of the result variable | That task |
| End of the enclosing block | Every task launched in it |
| Call to a function that waits (`>`) | Every earlier launch of the function it waits for |

### Relations

| Syntax | Meaning | Checked or enforced |
|--------|---------|--------------------|
| `a # b` | Disjoint memory | Checked, contradiction is fatal |
| `a ~ b` | Overlapping accesses are atomic | Checked, contradiction is fatal |
| `a ! b` | Never run at the same time | Enforced with a mutex |
| `x > y` | `y` waits for `x` | Enforced with a join |

### Diagnostics

| Kind | Meaning | Softened by `--borrowcheck-warn` |
|------|---------|----------------------------------|
| `async_conflict` | Two calls, or the caller and a task, reach the same memory with no relation | Yes, the call runs sequentially |
| `async_contradiction` | A `#` or `~` claim is false | No |

### Flags

| Flag | Effect |
|------|--------|
| `--borrowcheck` | Validate async code. Conflicts are errors |
| `--borrowcheck-warn` | Validate async code. Conflicts are warnings and run sequentially |
| none | Conflicts run sequentially, silently |

### Imports

```IDEKA
#import <standard.idk>, <atomics.idk>, <threading.idk>;
```