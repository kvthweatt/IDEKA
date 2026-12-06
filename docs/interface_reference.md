<a id="contents"></a>
# IDEKA Interfaces: In-Depth Reference

## Contents

1. [What an Interface Is](#what-an-interface-is)
2. [The Mental Model](#the-mental-model)
3. [Anatomy of an Interface](#anatomy-of-an-interface)
   - [Roles](#anatomy-roles)
4. [Roles and Traits](#roles-and-traits)
5. [Attaching an Interface](#attaching-an-interface)
   - [Attach from either side](#attach-from-either-side)
   - [Several interfaces](#several-interfaces)
   - [Attachment errors](#attachment-errors)
6. [How the Compiler Builds the Rules](#how-the-compiler-builds-the-rules)
7. [Whitelists and Governed Pairs](#whitelists-and-governed-pairs)
8. [Protocol Operators at a Glance](#protocol-operators-at-a-glance)
9. [`A : B` Call Permission](#call-permission)
10. [`A -> B` Return-To Permission](#return-to-permission)
11. [`B(A)` Pass-Into Permission](#pass-into-permission)
12. [Capability Operators](#capability-operators)
    - [Read, `<:`](#read-capability)
    - [Write, `>:`](#write-capability)
    - [Pointer, `@`, and no pointer, `!@`](#pointer-capability)
    - [Steal, `+~`, and no steal, `!~`](#steal-capability)
    - [Construct, `:+`, and destruct, `:-`](#construct-capability)
    - [What the checks cover](#capability-checks-cover)
13. [Combining Operators](#combining-operators)
14. [Atomicity: `:*:`](#atomicity)
15. [Precedence and Interaction](#precedence-and-interaction)
16. [Interfaces and Effects](#interfaces-and-effects)
17. [Diagnostics](#diagnostics)
18. [Worked Examples](#worked-examples)
    - [A database client and store](#database-client-and-store)
    - [A guarded data holder](#guarded-data-holder)
    - [Controlling who builds and tears down](#lifecycle-control)
    - [Requiring atomic access](#requiring-atomic-access)
19. [Patterns](#patterns)
20. [Common Questions](#common-questions)
21. [Limits](#limits)
22. [Quick Reference](#quick-reference)

---

<a id="what-an-interface-is"></a>
## 1. What an Interface Is

An interface is a compile-time rule set that says which methods two objects may use
on each other. It generates no code. It has no runtime representation, no vtable,
no dispatch cost. Its only job is to make the compiler reject a call that the rules
do not sanction.

```IDEKA
interface Link(A: Sendable, B: Receivable)
{
    A : B { accept(byte* d) -> bool };
};
```

Read that as: "any `Sendable` thing may call `accept` on any `Receivable` thing,
and nothing else."

### Why the word is `interface`

An interface, in the dictionary sense, is a surface that forms a common boundary
between two bodies. It sits between two things.

Most languages use the word for a list of methods one type must provide. That is a
unary idea: it describes one side. IDEKA keeps the original meaning. An IDEKA
interface is a **binary relationship**. It has two sides, and it describes what is
allowed to cross the boundary between them, and in which direction.

The single-sided idea, "this type must provide these methods", lives in `trait`.
The two-sided idea, "these two kinds of object may interact only like this", lives
in `interface`. They are designed to be used together: a trait says what an object
is, an interface says what two objects may do to each other.

---

<a id="the-mental-model"></a>
## 2. The Mental Model

Picture two objects with a wall between them. A trait describes what each object
looks like from the outside. An interface describes the doors in the wall.

- A **role** is a name for one side of the wall ("the sender", "the receiver").
- A role is bound to a **trait**, so it stands for "any object that implements this
  trait".
- A **protocol block** is a door. It names two roles, an operator that says what kind
  of door it is, and a list of methods that may pass through it.
- **Attaching** the interface to a concrete object says "these two real objects are
  the two sides of this wall".

Once a door of some kind exists for a pair of objects, **only the listed methods may
pass through it**. Everything else, even a public method, is rejected at compile
time.

---

<a id="anatomy-of-an-interface"></a>
## 3. Anatomy of an Interface

```IDEKA
interface Name(RoleA: TraitA, RoleB: TraitB)
{
    RoleA : RoleB   { method() -> type, ... };   // call permission
    RoleB(RoleA)    { method() -> type, ... };   // pass-into permission
    RoleA -> RoleB  { method() -> type, ... };   // return-to permission
    RoleA <: RoleB  { method() -> type, ... };   // read capability
    // ... more capability operators
};
```

An interface definition has four parts:

| Part | Example | Notes |
|---|---|---|
| Name | `Link` | Must be unique among top level declarations |
| Roles | `(A: Sendable, B: Receivable)` | Each role is `name: Trait`. A role without a trait is a compile error |
| Protocol blocks | `A : B { accept(byte* d) -> bool };` | Zero or more. Each ends with `;` |
| Annotations | `# attenuate {Sync}` | Optional, after the closing `}` and before the final `;` |

A protocol block has three pieces: the first role, an operator, the second role,
then a braced list of **method prototypes**. A prototype is written
`name(Type param, ...) -> ReturnType`, separated by commas. There is no `def` and no
body. Only the method name matters to the rules, the rest documents intent.

The interface itself is closed with `;`.

<a id="anatomy-roles"></a>
### Roles

A role name is local to the interface. `A` and `B` in `interface Link(A: ..., B: ...)`
mean nothing outside it. An interface may have any number of roles, but protocol
blocks relate them two at a time.

A role without a trait is rejected where the interface is parsed:

```
[ERROR] Compilation failed: Interface parameter 'A' must have a trait constraint (e.g. A: SomeTrait) [3:14]
interface X(A, B) { A : B { f() -> int }; };
-------------^
```

---

<a id="roles-and-traits"></a>
## 4. Roles and Traits

A role stands for "any object that implements this trait". The trait is the
vocabulary of that side of the relationship:

```IDEKA
trait Sendable   { def send(byte* d) -> bool; };
trait Receivable { def accept(byte* d) -> bool; def flush() -> void; };

interface Link(A: Sendable, B: Receivable)
{
    A : B { accept(byte* d) -> bool };
};
```

`Sendable` objects are one side, `Receivable` objects are the other. The interface
is written once and can be attached to any pair of objects that fit.

Traits are an ordinary language feature. They are declared and inherited the usual
way (`Trait object Name`). Interfaces only name them. The native compiler does
**not** currently verify, at attach time, that the bound objects actually implement
the role's trait. See Limits.

---

<a id="attaching-an-interface"></a>
## 5. Attaching an Interface

An interface does nothing until it is attached to an object. Attachment is written
after the closing brace of the object definition, with `:` and the interface name:

```IDEKA
object Sender
{
    def __init() -> this { return this; };
    def __exit() -> void {};
    def __expr() -> int { return 0; };

    def send(byte* d) -> bool
    {
        Receiver r();
        r.accept(d);
        return true;
    };
} : Link(this, Receiver);
```

The arguments bind to the interface roles **in declaration order**. `Link(this, Receiver)`
binds role `A` to `Sender` (`this`) and role `B` to `Receiver`.

`this` means the object being defined. Any other argument is the name of a concrete
object.

<a id="attach-from-either-side"></a>
### Attach from either side

An interface may be attached to either participant, or both. One attachment is enough
to register all the rules for the pair:

```IDEKA
object Receiver { /* ... */ } : Link(Sender, this);   // A = Sender, B = this
```

<a id="several-interfaces"></a>
### Several interfaces

Separate them with commas:

```IDEKA
} : Link(Sender, this), Audit(Sender, this);
```

When two interfaces govern the same pair in the same direction, their lists
**merge**. The pair may use the methods of both. In the example above, with
`Link { accept }` and `Audit { flush }`, a `Sender` method may call `accept` and
`flush` on a `Receiver`, and a call to any other `Receiver` method is rejected.

<a id="attachment-errors"></a>
### Attachment errors

```
Interface 'Nope' attached to an object is not defined
Interface 'X' is given the wrong number of arguments
```

The count of arguments must equal the count of roles.

---

<a id="how-the-compiler-builds-the-rules"></a>
## 6. How the Compiler Builds the Rules

Interface rules are resolved before any function body is checked.

1. The parser reads each `interface` into a definition, and each attachment into a
   list on the object.
2. After all declarations are known, the compiler visits every object that has
   attachments. For each attached interface it finds the definition and checks the
   argument count.
3. For every protocol block, it works out which concrete object plays each of the
   two roles, replacing `this` with the object's own name.
4. It records the listed method names in a table keyed by the **pair of concrete
   object names** and the kind of rule.
5. While generating code for each object method body, every call is looked up in
   those tables.

Two consequences matter in practice:

- Rules are keyed by **concrete object names**, not by trait. `Link(Sender, Receiver)`
  governs `Sender` and `Receiver`. A third object `Spare`, even if it implements the
  same traits, is not governed unless an interface is attached for it.
- Objects that are templates are skipped. An attachment on a template object does
  not register rules.

---

<a id="whitelists-and-governed-pairs"></a>
## 7. Whitelists and Governed Pairs

For every pair a protocol block governs, the listed methods form a **whitelist**.

The rule is simple and uniform:

> Once a pair is governed for a kind of rule, any method not on the list is
> rejected, even if it is public.

A pair with no block of a given kind is **unrestricted** in that direction.

```IDEKA
interface Link(A: Sendable, B: Receivable)
{
    A : B { accept(byte* d) -> bool };
};
```

| Situation | Result |
|---|---|
| `Sender` calls `Receiver.accept` | Allowed, it is listed |
| `Sender` calls `Receiver.flush` | Rejected, a call block exists and `flush` is not on it |
| `Receiver` calls `Sender.anything` | Allowed, no block governs that direction |
| `Sender` calls a method on `Spare` | Allowed, `Spare` is not part of the pair |

Each kind of rule is enforced independently. A pair may be governed by a call rule, a
pass-into rule, a return-to rule, and any number of capability rules at the same time.

---

<a id="protocol-operators-at-a-glance"></a>
## 8. Protocol Operators at a Glance

| Syntax | Name | Meaning |
|---|---|---|
| `A : B { methods }` | call | Code inside `A` may call these methods on a `B` instance |
| `B(A) { methods }` | pass-into | The return value of these `A` methods may be passed as an argument into `B` |
| `A -> B { methods }` | return-to | These `A` methods may be called from inside a `B` method body |
| `A <: B { methods }` | read | `A` may call these `B` methods when they read `B` data |
| `A >: B { methods }` | write | `A` may call these `B` methods when they write `B` data |
| `A @ B { methods }` | pointer | `A` may take a pointer to `B` data only through these `B` methods |
| `A !@ B { methods }` | no pointer | `A` may not take a pointer to `B` data, except through these `B` methods |
| `A +~ B { methods }` | steal | `A` may take ownership of `B` data only through these `B` methods |
| `A !~ B { methods }` | no steal | `A` may not take ownership of `B` data, except through these `B` methods |
| `A :+ B { methods }` | construct | `A` may construct `B` instances only through these constructors |
| `A :- B { methods }` | destruct | `A` may destruct `B` instances only through these destructors |
| `A :*: B { methods }` | atomic | Every use of these `B` methods by `A` must be atomic |

Direction is always **first role acts on second role**, except `->` and `B(A)`,
which are covered in their own sections because their direction reads differently.

---

<a id="call-permission"></a>
## 9. `A : B` Call Permission

Restricts which methods of `B` code inside `A` may call.

```IDEKA
#import <standard.idk>;

trait Sendable   { def send(byte* d) -> bool; };
trait Receivable { def accept(byte* d) -> bool; def flush() -> void; };

interface Link(A: Sendable, B: Receivable)
{
    A : B { accept(byte* d) -> bool };
};

object Receiver, Sender;

object Receiver
{
    def __init() -> this { return this; };
    def __exit() -> void {};
    def __expr() -> int { return 0; };
    def accept(byte* d) -> bool { return true; };
    def flush() -> void {};
};

object Sender
{
    def __init() -> this { return this; };
    def __exit() -> void {};
    def __expr() -> int { return 0; };
    def send(byte* d) -> bool
    {
        Receiver r();
        r.accept(d);
        r.flush();
        return true;
    };
} : Link(this, Receiver);

def main() -> int { Sender s(); return 0; };
```

Compiler output:

```
[ERROR] Compilation failed: Interface violation: Sender is not permitted to call flush from Receiver [25:16]
    r.flush();
    ^
```

Delete the `r.flush();` line and the program compiles and runs.

Where the rule applies: calls made **inside the method bodies of `A`**. A free
function such as `main` is not covered. This compiles:

```IDEKA
def main() -> int { Receiver r(); r.flush(); return 0; };
```

---

<a id="return-to-permission"></a>
## 10. `A -> B` Return-To Permission

Controls which `A` methods may be called from inside `B`'s method bodies. It reads as
"values flow from `A` back to `B`".

```IDEKA
trait Measuring { def value() -> int; };
trait Logging   { def log(Meter* m) -> void; };

interface Report(A: Measuring, B: Logging)
{
    A -> B { value() -> int };
};

object Logger
{
    def log(Meter* m) -> void
    {
        int v = m.value();    // allowed, listed
        int r = m.reset();    // rejected
    };
} : Report(Meter, this);
```

Compiler output:

```
[ERROR] Compilation failed: Interface violation: 'Meter.reset' is not permitted to be called from inside 'Logger' [25:24]
    int r = m.reset();
    ^
```

The shape of the message differs from `A : B`. The call rule names the **caller** and
the method ("`Sender` is not permitted to call `flush` from `Receiver`"). The
return-to rule names the **callee method** and the place it was used ("`Meter.reset`
is not permitted to be called from inside `Logger`").

The two are mirror images. `A : B` limits what the first role may reach into. `A -> B`
limits what the second role may pull out of the first. Together they let you describe
a relationship one direction at a time.

---

<a id="pass-into-permission"></a>
## 11. `B(A)` Pass-Into Permission

Controls what may be fed into `B`. When a call to a `B` method has an argument that is
itself a method call on an `A` instance, that `A` method must be listed in the `B(A)`
block.

```IDEKA
interface Pipe(A: Producer, B: Consumer)
{
    B(A) { read() -> byte* };
};

object Sink
{
    def write(byte* d) -> void {};

    def pump(Source* src) -> void
    {
        this.write(src.read());    // allowed, read is listed
        this.write(src.peek());    // rejected
    };
} : Pipe(Source, this);
```

Compiler output:

```
[ERROR] Compilation failed: Interface violation: return value of 'Source.peek' is not permitted to be passed as an argument into 'Sink' [26:28]
    this.write(src.peek());
    ^
```

Notice the written order: `B(A)`, the consumer first. The block is read as "`B`, given
an `A`". The names in the error are the source method's object (`Source`) and the
consuming object (`Sink`).

What the check looks at:

- A call made inside an object method body.
- An argument that is a **direct method call on a named variable**, such as
  `src.read()`.

What it does not look at: a value stored in a variable first, then passed. This
compiles, even though `peek` is not listed:

```IDEKA
byte* t = src.peek();
this.write(t);
```

If you need a gate on a value that travels through a variable, express it with a
capability operator on the method that produces it (Section 12).

---

<a id="capability-operators"></a>
## 12. Capability Operators

Capability operators describe what `A` does to the **data** of `B` when it calls a
method of `B`. They share the same `{ methods }` list syntax as every other block.

What a call does is **derived from the method it calls**, never from the call site.
The compiler inspects the callee's body and signature:

| Capability | A call of a `B` method counts when |
|---|---|
| `<:` read | the method body reads a member of `this` |
| `>:` write | the method body assigns to, or increments, a member of `this` |
| `@` and `!@` pointer | the method returns a pointer |
| `+~` and `!~` steal | the method returns a tied result (`-> ~T`), consuming its receiver |
| `:+` construct | `A` declares a local or temporary `B` with a constructor, or calls `__init` |
| `:-` destruct | `A` declares a local `B` (destructed at end of scope), or calls `__exit` |

`@this.x` is a pointer take, not a read. A method that both reads and writes must
satisfy every governed capability it has.

As with every block: once any block of a capability exists for a pair, a `B` method
that does that thing and is not listed is rejected.

<a id="read-capability"></a>
### 12.1 Read, `<:`

```IDEKA
interface Access(A: Reader, B: Holder)
{
    A <: B { value() -> int };
};
```

`value` reads `this.v`, so it is a reader and it is listed. A different method that
also reads `this.v` is rejected:

```
[ERROR] Compilation failed: Interface violation: User is not permitted to read Box through getv [42:48]
    def bad_read(Box* b) -> int { return b.getv(); };
```

<a id="write-capability"></a>
### 12.2 Write, `>:`

```IDEKA
A >: B { set(int v) -> void };
```

```
[ERROR] Compilation failed: Interface violation: User is not permitted to write Box through other [42:44]
    def bad_write(Box* b) -> void { b.other(1); };
```

An assignment to a member, a compound assignment (`+=`), and `++`/`--` on a member
all count as writes. A compound assignment and an increment also count as a read.

<a id="pointer-capability"></a>
### 12.3 Pointer, `@`, and no pointer, `!@`

`@` is a whitelist. If any `@` block exists for the pair, a pointer-returning `B`
method is rejected unless listed.

`!@` is the same gate written as exemptions: it forbids pointer-returning `B` methods
**except** those listed. The practical difference is intent. `@` says "pointers may
come from exactly these", `!@` says "no pointers, except these".

```IDEKA
A !@ B { grab() -> int* };
```

```IDEKA
def f(Box* b) -> void { int* p = b.addr(); }   // rejected
def f(Box* b) -> void { int* p = b.grab(); }   // allowed
```

```
[ERROR] Compilation failed: Interface violation: User is not permitted to take a pointer to Box through addr [27:44]
```

<a id="steal-capability"></a>
### 12.4 Steal, `+~`, and no steal, `!~`

A method declared `-> ~T` returns a tied result and consumes its receiver. Only a
tied receiver can call it (see the ownership docs), and the call counts as taking
ownership of `B`'s data.

```IDEKA
A +~ B { value() -> int };       // governs steals: take is not listed
```

```IDEKA
def f(Box* b) -> void { int* p = ~b.take(); }
```

```
[ERROR] Compilation failed: Interface violation: User is not permitted to take ownership of Box through take [27:45]
```

`!~` is the exemption form: ownership may be taken except through the listed methods.

<a id="construct-capability"></a>
### 12.5 Construct, `:+`, and destruct, `:-`

Construction and destruction are governed by the `__init` and `__exit` methods.
Declaring a local `Box bx();` constructs it and registers its destruction at the
end of the scope, so a single local counts for both:

```IDEKA
A :+ B { value() -> int };       // __init is not listed
A :- B { value() -> int };       // __exit is not listed
```

```IDEKA
def f() -> void { Box bx(); }
```

```
[ERROR] Compilation failed: Interface violation: User is not permitted to construct Box through __init [27:23]
[ERROR] Compilation failed: Interface violation: User is not permitted to destruct Box through __exit [27:23]
```

To allow it, list the lifecycle method:

```IDEKA
A :+ B { __init() -> this };
```

<a id="capability-checks-cover"></a>
### 12.6 What the checks cover

Read and write are derived from **direct accesses in the callee's body**, not from
methods it calls in turn. If `getv` reads through a helper method, the helper's read
is invisible to the rule.

---

<a id="combining-operators"></a>
## 13. Combining Operators

Capability operators combine into one block. The operator is a run of the symbols
`:`, `<`, `>`, `*`, `+`, `-`, `@`, `!@`, `+~`, `!~`, and each symbol switches on one
capability:

| Symbol | Capability |
|---|---|
| `<` | read |
| `>` | write |
| `*` | atomic |
| `+` | construct |
| `-` | destruct |
| `@` | pointer |
| `!@` | no pointer |
| `+~` | steal |
| `!~` | no steal |

Colons are separators. They may overlap with the symbols, so `:*:` and `<:` share
their colons. The symbols may be run together or spaced out:

```IDEKA
A <:*:+- B   { methods };        // read, atomic, construct, destruct
A <: :*: :- :+ !~ B { methods }; // the same idea, spaced out
```

A combined block lists **one** method list that applies to every capability it names.

Rules for combining:

- A symbol may appear once per operator. `A <<: B` is an error.
- `@` and `!@` cannot be combined.
- `+~` and `!~` cannot be combined.
- A bare `:` is the call operator and `->` the return operator. Neither combines
  with the others. `->` combined with anything is an error.
- Matching is greedy, so `+~` always reads as steal. Write `:+` and `~` apart if you
  mean both construct and a separate tie token.

Errors:

```
Interface protocol operator repeats a capability
Interface protocol operator combines '@' and '!@'
Interface protocol operator combines '+~' and '!~'
'->' cannot be combined with other interface protocol operators
Expected '@' or '~' after '!' in interface protocol operator
Expected ':', '(' or '->' in interface protocol block
```

One consequence of combining: every capability named gets the same method list. In
`A <:*:+- B { value() -> int }`, `value` is the only method allowed to read, be
atomic, construct, and destruct. A method such as `inc`, that reads `this.v` through
`+=`, is a reader that is not on the list, and is rejected:

```
[ERROR] Compilation failed: Interface violation: User is not permitted to read Box through inc [29:37]
```

Prefer separate blocks when the capabilities need different lists.

---

<a id="atomicity"></a>
## 14. Atomicity: `:*:`

`A :*: B { methods }` says every use of the listed `B` methods by `A` must be
**atomic**: the called method must introduce the `Sync.Atomic` effect.

This one is checked by the effect pass, because it depends on the effects of the
callee:

```IDEKA
interface Shared(A: Reader, B: Holder)
{
    A :*: B { inc() -> void };
};

object Box
{
    int v;
    def inc() -> void { this.v += 1; };     // not tagged
    // ...
};
```

```
[effect error] interface violation
  at3.idk:25:37  Function User.good must use Box.inc atomically (interface :*:) but it does not introduce Sync.Atomic
    def good(Box* b) -> void { b.inc(); b.plain(); };
------------------------------------^
[Effects] 1 violation(s)  interface violation: 1
[ERROR] [effects] Effect check failed -- compilation aborted.
```

Tag the method and it passes:

```IDEKA
def inc() -> void { this.v += 1; } # effect {*Sync.Atomic};
```

Only the methods **listed** in the block are required to be atomic. `plain()` above is
not listed, so calling it is not an error under `:*:`.

The effect system does the proving. See `effect_system.md` for how `*Sync.Atomic` is
introduced, and the atomics library, which carries that tag on its operations.

---

<a id="precedence-and-interaction"></a>
## 15. Precedence and Interaction

Inside a method body, a call to a method of another object is checked in this order:

1. **Return-to**, `A -> B`. If a block exists for that pair, the method must be listed
   or the call is rejected immediately. If it is listed, the call is allowed and the
   call rule below is **not consulted**.
2. **Call**, `B : A`. Checked only when return-to did not already allow the call.
3. **Capabilities**, always last, on every call that survives the first two.

So a return-to listing overrides a call restriction, which lets one interface permit
a call in one direction while restricting the reverse. Capabilities are independent
of both: allowing a call does not exempt it from `<:`, `>:`, `@`, `+~` and the rest.

Pass-into, `B(A)`, is checked separately, on the arguments of calls, not on the
call itself.

---

<a id="interfaces-and-effects"></a>
## 16. Interfaces and Effects

An interface can carry effect annotations after its closing brace:

```IDEKA
interface Shared(A: Reader, B: Holder)
{
    A : B { value() -> int };
} # attenuate {Sync};
```

`# attenuate` turns the interface into an **effect boundary** for the methods its
protocol blocks list. A listed method that introduces an effect must have that effect
attenuated by the boundary, otherwise the effect pass reports it:

```
[effect error] boundary
  value introduces effect Sync.Atomic which crosses boundary Shared without attenuation
  add `# attenuate {v.effect_name}` to boundary Shared to suppress
[Effects] 1 violation(s)  boundary: 1
```

With `# attenuate {Sync}` on the interface, the same program compiles. Attenuating a
parent label attenuates its children (`Sync` covers `Sync.Atomic`).

Methods are matched by **name**. A free function with the same name as a listed
method counts too, so keep protocol method names distinct from unrelated functions.

The hint line prints the text `{v.effect_name}` literally. It stands in for the name
of the effect in the report above, here `Sync.Atomic`.

The atomic operator `:*:` described in Section 14 is the other place interfaces and
effects meet.

---

<a id="diagnostics"></a>
## 17. Diagnostics

Parser errors:

| Message | Cause |
|---|---|
| `Interface parameter 'A' must have a trait constraint (e.g. A: SomeTrait)` | A role without `: Trait` |
| `Expected ':', '(' or '->' in interface protocol block` | The operator between two roles is not valid |
| `Interface protocol operator repeats a capability` | A symbol used twice, `<:<:` |
| `Interface protocol operator combines '@' and '!@'` | Both pointer forms in one operator |
| `Interface protocol operator combines '+~' and '!~'` | Both steal forms in one operator |
| `'->' cannot be combined with other interface protocol operators` | `->` mixed with another symbol |
| `Expected '@' or '~' after '!' in interface protocol operator` | A bare `!` |
| `Expected 'effect' or 'attenuate' after '#' in interface definition` | Unknown annotation |

Attachment errors:

| Message | Cause |
|---|---|
| `Interface 'X' attached to an object is not defined` | No such interface |
| `Interface 'X' is given the wrong number of arguments` | Argument count differs from role count |

Rule violations, all reported as `Interface violation: ...` with the real source
position shown under the message:

| Message | Rule |
|---|---|
| `{Obj} is not permitted to call {method} from {Callee}` | `A : B` |
| `'{Callee}.{method}' is not permitted to be called from inside '{Obj}'` | `A -> B` |
| `return value of '{Obj}.{method}' is not permitted to be passed as an argument into '{Consumer}'` | `B(A)` |
| `{Obj} is not permitted to read {Callee} through {method}` | `<:` |
| `{Obj} is not permitted to write {Callee} through {method}` | `>:` |
| `{Obj} is not permitted to take a pointer to {Callee} through {method}` | `@`, `!@` |
| `{Obj} is not permitted to take ownership of {Callee} through {method}` | `+~`, `!~` |
| `{Obj} is not permitted to construct {Callee} through {method}` | `:+` |
| `{Obj} is not permitted to destruct {Callee} through {method}` | `:-` |

Effect pass reports:

| Report | Cause |
|---|---|
| `interface violation: Function F must use Box.m atomically (interface :*:) but it does not introduce Sync.Atomic` | `:*:` |
| `boundary: m introduces effect E which crosses boundary I without attenuation` | `# attenuate` on an interface |

---

<a id="worked-examples"></a>
## 18. Worked Examples

<a id="database-client-and-store"></a>
### 18.1 A database client and store

This is a complete program. It compiles and runs.

```IDEKA
#import <standard.idk>;

trait Queryable   { def query(byte* sql) -> byte*; };
trait Connectable { def connect() -> bool; };

interface Database(A: Connectable, B: Queryable)
{
    A : B  { disconnect() -> void };
    B(A)   { result() -> byte* };
    A -> B { result() -> byte* };
};

object Client, Store;

object Store
{
    def __init() -> this { return this; };
    def __exit() -> void {};
    def __expr() -> int { return 0; };
    def query(byte* sql) -> byte* { return sql; };
    def disconnect() -> void {};

    def fetch(Client* c) -> byte*
    {
        // Allowed: result() is listed in A -> B
        byte* r = c.result();
        return r;
    };
};

object Client
{
    def __init() -> this { return this; };
    def __exit() -> void {};
    def __expr() -> int { return 0; };
    def connect() -> bool { return true; };
    def result()  -> byte* { return "data"; };
} : Database(this, Store);

def main() -> int
{
    Client c();
    Store  s();
    byte* out = s.query(c.result());
    c.connect();
    return 0;
};
```

Here `Client` is role `A` and `Store` is role `B`. Attaching `Database(this, Store)` to
`Client` registers all three blocks for the pair.

<a id="guarded-data-holder"></a>
### 18.2 A guarded data holder

Allow reads and writes through named accessors only, and no raw pointers:

```IDEKA
interface Guarded(A: Client, B: Holder)
{
    A <: B  { value() -> int };
    A >: B  { set(int v) -> void };
    A !@ B  { };                    // no pointers at all
};
```

Any `Holder` method that touches a member must be `value` or `set` when called from a
`Client`. A method that exposes `@this.v` is rejected.

<a id="lifecycle-control"></a>
### 18.3 Controlling who builds and tears down

```IDEKA
interface Lifecycle(A: Owner, B: Resource)
{
    A :+ B  { __init() -> this };
    A :- B  { __exit() -> void };
};
```

An `Owner` may declare local `Resource`s because both lifecycle methods are listed.
An interface with only `A :+ B { value() -> int }` would forbid construction from
`Owner` entirely.

<a id="requiring-atomic-access"></a>
### 18.4 Requiring atomic access

```IDEKA
interface Counter(A: Worker, B: Tally)
{
    A :*: B { bump() -> void };
};

object Tally
{
    int n;
    def bump() -> void { this.n += 1; } # effect {*Sync.Atomic};
};
```

If `bump` loses its tag, every `Worker` method calling it fails the effect pass with
`must use Tally.bump atomically`.

---

<a id="patterns"></a>
## 19. Patterns

**Narrow door.** Govern a pair with a call block that lists one method. Everything
else on the other object becomes unreachable from the first, without changing either
object.

**One-way valve.** Give a pair `A -> B { result() }` and no call block. `B` can pull
`result` out of `A` but nothing else, while `A` is unrestricted toward `B`.

**Read-only view.** Combine `<:` with a list of getters and `>:` with an empty or
tiny list. Any write through a non-listed method is rejected.

**No leaks.** Use `!@` to forbid handing out pointers to a holder's data, and `!~` to
forbid taking its ownership, with an exemption list for the one blessed accessor.

**Lifecycle gates.** `:+` and `:-` stop an object from creating or destroying another.
Useful when a resource must only be built by its factory.

**Prove atomic use.** `:*:` makes "this must be atomic" a compile error instead of a
convention. Pair it with the atomics library.

**Compose with several interfaces.** Attach more than one interface to the same
pair. Their lists merge, so each interface can carry one concern.

---

<a id="common-questions"></a>
## 20. Common Questions

**Do interfaces cost anything at runtime?** No. They are removed after checking and
produce no code.

**Is an interface the same as a trait?** No. A trait lists methods one object
provides. An interface describes what two objects may do to each other. Roles are
bound to traits.

**Does a rule apply to a third object that implements the same trait?** No. Rules are
keyed by the concrete pair named in the attachment. Attach the interface for the new
pair to govern it.

**Does the order of arguments matter?** Yes. They bind to roles in declaration order.
`Link(this, Receiver)` and `Link(Receiver, this)` mean opposite directions.

**What if I list a method that does not exist?** The list is a set of names. A name
that matches nothing governs nothing.

**What about calls from `main` or other free functions?** Call rules, `B(A)` and the
capability operators are enforced inside object method bodies. Free functions are not
governed by them.

**Can I govern a call that passes through a variable?** A direct `B(A)` check sees
only direct call arguments. Gate the producing method with a capability operator
instead.

---

<a id="limits"></a>
## 21. Limits

These describe the native compiler's current behavior.

- **Where rules apply.** By design, interfaces govern objects. `A : B`, `A -> B`,
  `B(A)` and all capability operators are enforced for calls made inside **object
  method bodies**. Free functions, including `main`, are not governed.
- **`B(A)` sees direct arguments only.** The argument must be a method call on a
  named variable. A value stored in a variable first and then passed is not tracked.
- **Role traits are not verified at attach time.** Binding an object to a role does
  not currently check that the object implements the role's trait. The trait
  documents intent and names the roles.
- **Template objects.** An attachment on a template object does not register rules.
- **Read and write are direct.** They are derived from accesses in the callee's body,
  not from methods it calls.
- **Names, not signatures.** Lists match by method name. The prototype's parameter
  and return types are documentation.
- **Method-name matching in boundaries.** An `# attenuate` boundary matches by
  function name, so an unrelated function with the same name is matched too.

---

<a id="quick-reference"></a>
## 22. Quick Reference

```IDEKA
trait T1 { def m() -> int; };
trait T2 { def n() -> int; };

interface Name(A: T1, B: T2)
{
    A : B     { n() -> int };       // A may call only n on B
    A -> B    { m() -> int };       // B may call only m on A
    B(A)      { m() -> int };       // only m's result may be passed into B
    A <: B    { n() -> int };       // only n may read B data
    A >: B    { n() -> int };       // only n may write B data
    A @ B     { n() -> int* };      // pointers to B data only through n
    A !@ B    { n() -> int* };      // no pointers, except through n
    A +~ B    { n() -> ~int* };     // ownership only through n
    A !~ B    { n() -> ~int* };     // no ownership taking, except through n
    A :+ B    { __init() -> this }; // construct only through __init
    A :- B    { __exit() -> void }; // destruct only through __exit
    A :*: B   { n() -> int };       // n must be used atomically
} # attenuate {Sync};

object X { /* ... */ } : Name(this, Y), Other(Z, this);
```

| Rule of thumb | |
|---|---|
| An interface generates no code | Compile-time only |
| A governed pair is a whitelist | Unlisted methods are rejected |
| An ungoverned direction is free | No block, no restriction |
| Rules are keyed by concrete objects | Not by trait |
| Arguments bind to roles in order | Order sets direction |
| Several interfaces on a pair merge | Lists are unioned |
| Capability is derived from the callee | Not from the call site |