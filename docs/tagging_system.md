# IDEKA Tags: In-Depth Reference

## Contents

1. What a Tag Is
2. All Tags at a Glance
3. How the Compiler Handles Tags
4. Where a Tag Goes
5. Chaining and Order
6. `# deprecate`
7. `# naked`
8. `# effect` and `# attenuate`
9. `#<Tag>(...)` Async Tags
10. `# binding` on Operators
11. `# binding` on Contracts
12. `# EnumName` on a Union
13. Interface Tags
14. `# build` and `#[name] = value`
15. `#}` and `}#` in emitideka
16. Things That Look Like Tags and Are Not
17. Diagnostics Catalog
18. Style
19. Quick Recipes

---

## 1. What a Tag Is

A `#` that follows a declaration, instead of starting a line, is a tag. A tag
attaches compile-time information to the declaration it follows. It is written
after the closing brace of the declaration's body, before the `;` that ends the
declaration.

```
def old() -> void { ... } # deprecate;
```

A tag is information about a declaration. It is not a statement, it does not run,
and it has no value. What it changes is what the compiler does with the
declaration:

| Tag family | What the compiler does with it |
|---|---|
| `# deprecate` | Reports calls, and puts the `Deprecated` effect on the caller |
| `# naked` | Emits the function with no prologue and no epilogue |
| `# effect`, `# attenuate` | Proves or constrains the function's effect set |
| `#<Tag>(...)` | Gives the async analysis a relation between async functions |
| `# binding` | Fixes an operator's fixity, or constrains how contracts combine |
| `# EnumName` | Makes a union tagged |
| `# build`, `#[name] = value` | Configures a module's build |
| `#}`, `}#` | Control brace matching inside `emitideka` |

Every tag begins with the one lexer token `#`, except `#}` and `}#`, which are
single tokens of their own. The parser decides what a tag is from the word or
bracket that follows the `#`.

---

## 2. All Tags at a Glance

| Follows | Tag | Meaning | Section |
|---|---|---|---|
| function body or prototype | `# deprecate` | Calls are reported | 6 |
| function body or prototype | `# naked` | No prologue, no epilogue | 7 |
| function body or prototype | `# effect { ... }` | Declares the effect set | 8 |
| function body or prototype | `# attenuate { ... }` | Removes effects at the boundary | 8 |
| function body or prototype | `#<Tag>(targets)` | Attaches an async relation tag | 9 |
| operator body | `# binding {this:}` or `{:this}` | Prefix or postfix fixity | 10 |
| contract body | `# binding { pre : post }` | Constrains contract combinations | 11 |
| union body | `# EnumName` | Makes the union tagged | 12 |
| interface body | `# effect { ... }`, `# attenuate { ... }` | Effect declaration, or boundary | 13 |
| module body | `# build { ... }` | Build configuration | 14 |
| inside a build block | `#[name] = value` | One build setting | 14 |
| inside emitideka | `#}` | Closes a brace of the emitted code | 15 |
| inside emitideka | `}#` | Ends the emitideka block, leaving the splice open | 15 |

---

## 3. How the Compiler Handles Tags

Tags are consumed by different phases of the compiler. Knowing which phase owns a
tag explains when an error appears and what it can see.

**Lexing.** The lexer produces one `TAG` token for a `#` that is not part of a
longer token. `#"` is the ditto token, and `#}` and `}#` are the two emitideka
tokens. A `#` directive at the beginning of a line is a preprocessor directive and
is handled before lexing.

**Parsing.** After a function body the parser loops while the next token is a
`#`. Each pass reads one tag and stores it on the function node:

| Tag | Where the parser stores it |
|---|---|
| `# deprecate` | The `NF_DEPRECATED` flag |
| `# naked` | The `NF_NAKED` flag |
| `# effect { ... }` | An effect annotation on the function |
| `# attenuate { ... }` | An attenuate annotation on the function |
| `#<Tag>(...)` | One async tag use node, appended to the function's tag list |

An unknown word after the `#` is a parse error that lists what was accepted
(section 17). Operators, contracts, unions, interfaces and modules have their own
tag parsing in the places listed in section 2.

**Declaring.** When a function is registered in the symbol table, the deprecated
flag travels with the overload, so every call to that overload can be recognized.

**Type checking.** A call to a deprecated overload is reported as a warning.

**Effects.** The effect pass reads the effect and attenuate annotations. A call to
a deprecated function adds the `Deprecated` effect to the caller.

**Async analysis.** The async pass reads every async tag use and resolves its
targets against the declared async functions.

**Code generation.** A naked function gets the `naked` and `noinline` attributes
in the IR. The x64 and ARM64 backends emit a naked body as raw assembler text.

**Modules.** The module system reads build entries before anything else is
compiled. Build settings decide which modules are built and with which checks.

---

## 4. Where a Tag Goes

### After a function body

```
def f() -> int { -> 1; } # effect {Pure};
```

### After a prototype's return type

A tag may go before the `;` of a prototype, and before the comma in a
multi-signature prototype:

```
def a() -> void # effect {*IO.Console};
```

A tag on a prototype and a tag on the definition describe the same function.
Write the tags once, on the definition, after its closing brace. Do not write a
prototype directly above its own definition to carry the tags.

### Which declarations accept which tags

These results come from compiling each form.

- **Free functions** accept `# deprecate`, `# naked`, `# effect`, `# attenuate`
  and, for async functions, `#<Tag>`.
- **Namespace functions** accept `# deprecate`. A call is reported with the
  mangled name, as in `'N__old'`.
- **Template functions** accept `# deprecate`, and calls to them are reported.
- **Object methods** accept `# effect`. They also accept `# deprecate` and
  `# naked`, with the limits described in sections 6 and 7.
- **Constructors** accept `# effect`: `def __init() -> this { ... } # effect {Pure};`
  compiles.
- **Prototypes** accept the tags before the `;`. A `# deprecate` on a prototype
  applies to the function.
- **Operator bodies** accept only `# binding`. Any other tag after an operator
  body is the error `Unexpected #, expected ;`.

### After other declarations

Operator tags (`# binding`) go after the operator body. For an operator prototype
the binding goes before the `;`.

Union, interface, contract and module tags go after the closing brace of that
declaration, before its `;`.

---

## 5. Chaining and Order

Function tags chain. One `;` ends the whole chain.

```
def stub() -> void { volatile asm { ret }; } # naked # deprecate;
```

The parser reads tags one after another until the next token is not a `#`.

Order between different tags does not matter. `# deprecate # effect {Pure}` and
`# effect {Pure} # deprecate` produce the same function, and both report the
deprecated call.

A repeated `# effect` or a repeated `# attenuate` on one function replaces the
earlier one. Only the last is kept.

Async tags chain in the same way, each with its own `#<Tag>`, and may be followed
by other function tags:

```
} #<A>(this) #<B>(this, other) # effect {Pure};
```

---

## 6. `# deprecate`

### Syntax

```
old() -> void { println("old"); } # deprecate;
```

### Behavior

A call to a deprecated function is reported as a warning at the call:

```
p_dep.idk:...: warning: call to deprecated function 'old'
```

The program still builds and runs. `--pedantic` does not turn this warning into an
error.

The rules, from compiling each case:

| Case | Result |
|---|---|
| One call | One warning |
| Two calls | Two warnings, one per call site |
| A deprecated function that is never called | No warning |
| A deprecated function calling another deprecated function | The inner call is still reported, and so is the call to the outer one |
| A call to a deprecated function inside a namespace | Reported with the mangled name, as in `'N__old'` |
| A call to a deprecated template function | Reported |
| A call to a deprecated object method | Not reported |
| A call through a function pointer that holds the address | Not reported |
| Taking the address of a deprecated function | Not reported |
| A tag on the prototype instead of the definition | Reported at calls, as if on the definition |

### The `Deprecated` effect

A call to a deprecated function puts the effect `Deprecated` on the caller. It is
introduced on the caller, not the callee, so the effect system can ban such calls:

```
def old() -> void { println("old"); } # deprecate;
def clean() -> void { old(); } # effect {!Deprecated};
```

compiles to an exclusion error:

```
[effect error] exclusion
  p.idk:4:26  Function clean excludes effect Deprecated but calls function old which introduces it
  caller clean declared effect !Deprecated
  callee old declared effect Deprecated
```

This is how a codebase turns deprecation into a hard error: tag the functions that
must not use deprecated code with `# effect {!Deprecated}`.

### The keyword

`deprecate` with no `#` is a separate statement for a namespace, member or
signature, documented in the keyword reference. This section is only the tag.

---

## 7. `# naked`

### Syntax

```
def stub() -> void
{
    volatile asm { nop
                   nop
                   ret };
} # naked;
```

### What it does

A naked function is emitted with no stack frame, no argument spills, and no `ret`
added. The emitted function is exactly the instruction bytes of the asm text.
Compiled on x86_64, the function above is `nop`, `nop`, `ret` and nothing else,
and a call to it is a plain `call` to the first `nop`.

The IR attributes are `naked` and `noinline`. A naked function is never inlined.

Use it for interrupt entry points, context switches, trampolines and stubs, where
the function must control every instruction itself.

### What the backends accept

The x64 and ARM64 backends lower a naked body as assembler text and accept a
narrow set of constructs:

| Rule | Detail |
|---|---|
| The body must be `asm` only | Any other statement is reported as `unsupported ... naked body` |
| A literal `$` in the asm text is written `$$` | AT&T immediates are written `movl $$7, %eax`. A single `$` is reported as `unsupported ... naked operand` |
| The function takes no parameters | Parameters are spilled to the stack, which a naked function does not have. A parameter makes the body unsupported |

When a rule is broken the backend prints:

```
x64 backend: unsupported in seven__0__ret_voidE1: naked operand
x64 backend: 1 unsupported construct(s), not assembling.
```

and the build stops.

### Return types

A naked function that declares a value return type is still checked by the front
end for a return of that type, so the compiler reports

```
Function 'seven' must end with a return of its declared type
```

before the backend runs. Write naked functions with a `void` return. A naked
function that leaves a value sets the return register in its own asm text, for
example `movl $$7, %eax`.

### Naked methods

`# naked` is accepted on an object method. In the current compiler a call to a
naked method crashes at run time: calling `o.n()` on a method whose body is
`volatile asm { ret }` segfaults, as does the same method without `# naked`. Write
naked code as a free function.

---

## 8. `# effect` and `# attenuate`

```
def a() -> void { println("x"); } # effect {*IO.Console};
def b() -> void { a(); } # attenuate {IO};
def c() -> void { b(); } # effect {!IO};
```

This program compiles: `b` contains the console write, and the attenuation keeps it
from reaching `c`, which excludes IO.

`# effect { ... }` declares a function's effect set. It holds origin labels written
with `*`, exclusions written with `!`, anchors such as `Pure`, and user-defined
effect names. The compiler computes the real effects over the call graph and
checks every declaration.

`# attenuate { ... }` removes the named effects at the function's boundary, so
callers do not inherit them. An attenuation acts on the callers of the function
that carries it. It does not remove effects inside that function's own `# effect`
declaration.

Both tags may be present on one function, in either order. `# effect` is accepted
on free functions, prototypes, methods and constructors.

The effect system reference covers labels, hierarchy, operators, propagation,
attenuation, the branchless guarantee and diagnostics. This section fixes only
their place as tags.

---

## 9. `#<Tag>(...)` Async Tags

An async tag states a relation between async functions. It has two halves: a
definition that names relations, and a use that attaches the definition to real
functions.

### Defining a tag

```
async After(a, b)
{
    b > a;
};
```

A tag has a name, a list of formal parameters, and a body of relation statements.
Each statement is `lhs OP rhs`, where `lhs` and `rhs` are formal parameters. A tag
is a template: it means nothing until it is attached.

### The relation operators

| Operator | Meaning | Kind |
|---|---|---|
| `a # b` | `a` and `b` touch disjoint memory | A claim, checked |
| `a ~ b` | Overlapping accesses commute | A claim, checked |
| `a ! b` | `a` and `b` never run at the same time | Enforced with a mutex |
| `x > y` | `y` waits for `x` to finish | Enforced as an ordering |

The `#` between two parameters is a relation operator. It is not itself a tag.

A relation between a parameter and itself (`a # a`) applies between two calls of
the same function.

### Using a tag

```
async sum(i32* table, i32 lo, i32 hi) -> i32
{
    ...
} #<After>(this, fill);
```

The targets bind positionally to the tag's parameters. A target is one of:

| Target | Binds to |
|---|---|
| `this` | The function being defined |
| `name` | The async function `name` |
| `name(types)` | The overload of `name` with those parameter types |
| `name(types) -> ret` | The overload with those parameter types and return type |

Several uses may follow one body, and they chain with other function tags:

```
} #<A>(this) #<B>(this, other) # effect {Pure};
```

### Requirements

A program that declares async functions imports `<threading.idk>`. Without it the
compiler reports:

```
[ASYNC] error: async lowering needs the threading library; add #import <threading.idk>;
```

### Errors

| Mistake | Message |
|---|---|
| Using a tag that was never defined | `unknown async tag 'Nope'` |
| Wrong number of targets | `async tag 'After' takes 2 target(s), got 1` |
| A target that is not an async function | `'plain' is not async and cannot be a target of '#<After>'` |
| A target name that does not exist | `unknown async function 'ghost'` |
| An unknown relation operator in a tag body | `Expected a relation operator ('#', '>', '~' or '!') in async tag 'Bad'` |
| A name in a tag body that is not a parameter | `'c' is not a parameter of async tag 'Bad'` |

The async reference covers the analysis, what each relation proves, and the
diagnostics that report contradicted claims and missing relations.

---

## 10. `# binding` on Operators

A custom operator with one parameter and one symbol is unary only when it carries
a binding. The binding says which side the operand is on.

```
operator (i32 a) [&] -> int { -> a + 1; } # binding {:this};
operator (i32 a) [~~] -> int { -> a + 100; } # binding {this:};

i32 x = 5;
i32 y = x&;     // 6, postfix
i32 z = ~~x;    // 105, prefix
```

| Binding | Fixity | Use |
|---|---|---|
| `{this:}` | Prefix | The operand follows the symbol: `~~x` |
| `{:this}` | Postfix | The operand precedes the symbol: `x&` |

A prefix operator takes a unary expression as its operand.

### What the compiler checks

| Situation | Result |
|---|---|
| One parameter, one symbol, no binding | `Operator takes a single parameter and defines one symbol (unary) and must have a #binding{:}` |
| One parameter, two symbols (circumfix), with a binding | `Operator takes a single parameter and defines two symbols (circumfix) and cannot have a #binding{:}` |
| Two symbols, more parameters, with a binding | `Operator defines two symbols and cannot have a #binding{:}` |
| A binding on an operator with more than one parameter | `# binding on an operator definition is only valid for unary operators (exactly one parameter)` |

### Prototypes

A prototype of a unary operator carries the binding before the `;`. A definition
that follows a prototype that declared a binding needs no binding of its own and
takes the prototype's.

### Symbols

A symbol is a bare identifier or a run of the language's punctuation tokens. A
symbol that is already a token of its own cannot be used: `!!` is rejected with
`Token '!!' cannot be part of an operator symbol`.

---

## 11. `# binding` on Contracts

A contract may declare a binding that the compiler enforces at every function that
attaches the contract. The binding says which other contracts must, or must not,
appear before and after the function body.

```
contract Pos { x > 0; } # binding { this : ! };
```

The binding block has two sides separated by `:`. The left side constrains the
pre-contracts of the function. The right side constrains the post-contracts.

### Pre side

| Form | Meaning |
|---|---|
| `!` | No pre-contracts are allowed on the function |
| `this` | The contract itself must be used as a pre-contract |
| `OtherContract` | `OtherContract` must also be a pre-contract |
| `this, OtherContract` | Both apply, in that order |

### Post side

| Form | Meaning |
|---|---|
| `!` | No post-contracts are allowed |
| `this` | The contract itself must be used as a post-contract |
| `A, B` | Both must be post-contracts, in that order |
| `A \| B` | Any that are present must appear in that order |
| `A & B` | Both must be present, in any order |
| `!A` | `A` must not be a post-contract |

### Diagnostics

A violation is a compile error that names the contract, the function and the
offending contracts:

```
Contract 'P' binding declares no pre-contract is allowed on function 'f', but pre-contracts are present: ['P']
Contract 'P' binding requires pre-contract 'A2' on function 'f', but it is not present
Contract 'P' binding requires post-contract 'B2' on function 'f'
Contract 'P' binding forbids post-contract 'B2' on function 'f'
```

The error points at the function's contract attachment, so the fix is at the
function, not at the contract.

---

## 12. `# EnumName` on a Union

### Syntax

```
enum Colors { RED, GREEN, BLUE };

union UX
{
    int red;
    bool green;
    char blue;
} # Colors;
```

An enum's name written as a tag after a union body makes the union tagged. The
union gains a tag that holds one value of the enum.

### Reading and writing the tag

`x.#` reads the tag. `x.# = value;` writes it:

```
UX ux;
ux.green = true;
ux.# = Colors.GREEN;

switch (ux.#)
{
    case (Colors.RED)   { println("red active"); }
    case (Colors.GREEN) { println("green active"); }
    case (Colors.BLUE)  { println("blue active"); }
};
```

The compiler does not change the tag when a member is assigned. A fresh union has
the first enum value as its tag, and the tag changes only when it is assigned.
After `ux.green = true;` alone, a switch on `ux.#` still takes the `RED` case.
Assign the tag at the same place you write the member.

A union that is not tagged has no tag to read: using `x.#` on it makes the
function fail codegen with `tag access on non-tagged union`.

### Exhaustive switch

A switch on the tag of a tagged union is exhaustive. It must cover every value of
the enum and it must not have a `default`:

```
'UX' is tagged and thereby a sum type. A switch on its tag has no default case, the cases must cover every tag.
'UX' is tagged and thereby a sum type. Missing case(s): Colors.BLUE
```

Every value of the enum counts, including a leading value such as `INACTIVE`. An
enum that has an `INACTIVE` value needs a case for it.

### What is not checked

The compiler does not check that the enum has as many values as the union has
members, and it does not report a tag name that is not a declared enum. Both
compile without a diagnostic.

---

## 13. Interface Tags

An interface body takes `# effect` and `# attenuate`.

```
interface Shared(A: Reader, B: Holder)
{
    A : B { value() -> int };
} # attenuate {Sync};
```

An interface that carries `# attenuate` is an effect boundary. An effect that
crosses it without being named is reported:

```
[effect error] boundary
  value introduces effect Sync.Atomic which crosses boundary Shared without attenuation
```

Any other word after the `#` of an interface is a parse error:

```
Expected 'effect' or 'attenuate' after '#' in interface definition
```

Both tags may be written on one interface, each introduced by its own `#`.
Interfaces are documented in full in the interface reference.

---

## 14. `# build` and `#[name] = value`

A module body is followed by a `# build { ... };` block. The block holds settings,
comma separated, each written `#[name] = value`. The module system reads the block
before it compiles anything else.

```
module Main
{
    def main() -> int { println("hi"); -> 0; };
}
# build
{
    #[entrypoint] = this,
    #[name] = prog,
    #[dce] = true,
    #[requires] = {Logging},
    #[override for {Logging}] = { #[borrow_check] = true },
    !+#[debug] = false,
};
```

A module body accepts every top-level statement except `module`. A module with no
body and no `from` is an error:

```
module 'Main' has no body: expected '{' after the module name, or 'from "file.idk";' to import it
```

### Value forms

| Form | Used by |
|---|---|
| a single name | `entrypoint`, `name`, `target` |
| `true` or `false` | `debug`, `borrow_check`, `dce` |
| `{A, B, ...}` | `requires`, `using`, `platform` |
| `{ #[subtag], ... }` | `test` |

### Settings

| Setting | Default | Values |
|---|---|---|
| `entrypoint` | `this` | `this` or a module name |
| `name` | module name | The output name |
| `target` | `executable` | `executable`, `bootloader`, `compact`, `library`, `driver` |
| `debug` | `false` | bool |
| `borrow_check` | `false` | bool |
| `dce` | `true` | bool. `false` makes every function of the module a DCE root |
| `requires` | `{}` | The modules this module uses |
| `using` | `{}` | Namespaces, acting as a global `using` |
| `platform` | `{}` (any) | Platforms such as `{Linux, Windows}`, case-insensitive |
| `test` | none | A block of test subtags |

### Errors

| Mistake | Message |
|---|---|
| An unknown setting | `module 'Main': unknown build tag '#[bogus]'` |
| A bool setting with another value | `module 'Main': '#[borrow_check]' takes true or false` |
| A list setting with a bare name | `module 'Main': '#[requires]' takes a list: {A, B}` |
| An invalid target | `module 'Main': '#[target] = bogus' is not one of bootloader, executable, compact, library, driver` |
| A required module that does not exist | `module 'Main': '#[requires]' names module 'Ghost', which is not declared in this file and has no 'module Ghost from "file.idk";' import` |
| A setting with no `=` | `Unexpected ,, expected =` |
| An unknown test subtag | `module 'Main': unknown test tag '#[nonsense]' in '#[test]' (known: expect_build_fail)` |

A bare `#[subtag]` with no `=` is accepted only inside `#[test]`, where it means
`true`.

### Overrides

`#[override for {Logging}] = { ... }` sets settings on other modules.

- The module that writes the override must list the target in its own
  `#[requires]`.
- An override can set only known settings other than `entrypoint`.
- An override block cannot itself be locked.
- Overrides are applied breadth first from the entry module, so the override
  closest to the entry wins.

### Locks

`!+` before a setting locks it: `!+#[debug] = false`. A locked setting ignores
overrides, and the compiler warns that the override was ignored.

The command line flags `--borrowcheck` and `--effects` force the checks on for
every module, including locked ones.

### `#[test]`

`#[test] = { #[subtag] }` describes what a build is expected to do, so the
compiler's own test programs can check failures. The only subtag is
`#[expect_build_fail]`. A bare subtag means `true`, and `= false` is accepted.

With `#[expect_build_fail]` the build is expected to fail. A failed build is
reported as `Failed as expected` and exits with code 0. A build that succeeds is
reported as an error.

---

## 15. `#}` and `}#` in emitideka

Inside an `emitideka` block the compiler captures raw source text up to the
closing brace of the block. Two tokens control where capture ends and how braces
inside the captured text are counted.

Both are single tokens in the lexer. The `;` that may follow either of them is a
separate token.

### `#}`: close a brace of the emitted code

`#}` emits one `}` into the generated source and is not counted as the closing
brace of the block. Use it where a bare `}` would end the emitideka block early:
to close a `switch`, an `if`, or a function body that an earlier fragment opened.

Because `#}` is only the brace, a `;`, or tags, that follow it are ordinary
captured text. A tag can therefore be written directly after the brace it closes:

```
#} # naked;
```

emits `} # naked;` into the generated source, which puts `# naked` on the function
that the `}` closes.

### `}#`: leave the splice open

`}#` ends the emitideka block at any brace depth and returns to the surrounding
`comptime` code. The construct being emitted stays open, so the next emitideka
fragment continues it. The statement's own `;` follows as usual:

```
}#;
```

A block that ends with a plain `};` closes its emitideka block and, with it, any
construct that was opened and closed inside it.

### Depth rules

| Token inside the block | Effect on the brace count |
|---|---|
| `{` | Adds one |
| `}` | Subtracts one. At zero it ends the block |
| `#}` | None. It emits a `}` and the block continues |
| `}#` | Ends the block at any depth |

### A complete splice

```
comptime
{
    emitideka
    {
        def stub() -> void
        {
            println("in stub");
    }#;

    emitideka
    {
    #} # deprecate; }#;

    emitideka
    {
        def two() -> int { -> 2; };
    };
};
```

The first fragment opens `stub` and leaves it open with `}#;`. The second closes it
with `#}`, attaches `# deprecate` to it, and leaves the splice open again. The
third fragment is complete and ends normally with `};`. All three are collected in
order and finalized together, and the call to `stub` in the program reports the
deprecation.

Braces opened in one fragment can be closed in a later one, so the spliced
construct is balanced across the whole splice even though no single fragment is.

### Spacing

`#}` and `}#` are tokens wherever they appear in source, not only inside an
`emitideka` block. Outside one they are an error:

```
Unexpected token: EMIT_CLOSE
Unexpected token: EMIT_EXIT
```

This includes a function tag written straight after a closing brace with no
space, as in `}# deprecate`. Write `} # deprecate`.

### Inside a splice

Other tokens inside the block are copied into the generated source one at a time,
joined by a space. `~$` fuses with the token after it, which is how an expanded
comptime variable becomes part of an identifier:

```
def ~$i"get{}":{n;}() -> int { return 7; };
```

### Known limit

A `volatile asm { ... };` statement inside an `emitideka` block does not survive
the splice: the function that holds it is reported as not found.

---

## 16. Things That Look Like Tags and Are Not

| Form | What it is |
|---|---|
| `#import`, `#def`, `#ifdef`, and the other directives at the start of a line | Preprocessor directives, handled before lexing |
| `#"` | The ditto operator, which repeats the previous initializer |
| `a # b` inside an async tag body | A disjointness relation between two parameters |
| `.#` after a tagged union value | A member read of the tag, section 12 |
| `deprecate name;` with no `#` | The deprecate keyword statement |

---

## 17. Diagnostics Catalog

### Parse errors

| Situation | Message |
|---|---|
| Unknown word after `#` on a function | `Expected 'deprecate', 'effect', 'attenuate', 'naked' or '<Tag>' after '#'` |
| Unknown word after `#` on an interface | `Expected 'effect' or 'attenuate' after '#' in interface definition` |
| Any tag but `# binding` after an operator body | `Unexpected #, expected ;` |
| A setting with no `=` in a build block | `Unexpected ,, expected =` |
| `#}` or `}#` outside emitideka | `Unexpected token: EMIT_CLOSE` or `Unexpected token: EMIT_EXIT` |
| An unterminated emitideka block | `Unexpected EOF inside 'emitideka' block` |
| An unterminated comptime block | `Unexpected EOF inside 'comptime' block` |

### Warnings

| Situation | Message |
|---|---|
| Call to a deprecated function | `warning: call to deprecated function 'name'` |
| An override of a locked build setting | A warning that the override is ignored |

### Errors from later phases

| Situation | Message |
|---|---|
| Value-returning naked function with no return | `Function 'name' must end with a return of its declared type` |
| Naked body with anything but asm, or a parameter | `x64 backend: unsupported in ...: naked body` |
| Naked asm with a single `$` | `x64 backend: unsupported in ...: naked operand` |
| Excluded effect reached | `Function f excludes effect E but calls function g which introduces it` |
| Effect crosses an interface boundary | `value introduces effect E which crosses boundary I without attenuation` |
| Unary operator without a binding | `Operator takes a single parameter and defines one symbol (unary) and must have a #binding{:}` |
| Contract binding violated | `Contract 'C' binding declares/requires/forbids ... on function 'f'` |
| Tagged union switch with a default | `'U' is tagged and thereby a sum type. A switch on its tag has no default case, the cases must cover every tag.` |
| Tagged union switch missing a value | `'U' is tagged and thereby a sum type. Missing case(s): E.V` |
| Unknown build setting, wrong value form, missing module | The module errors in section 14 |
| Async without threading | `async lowering needs the threading library; add #import <threading.idk>;` |
| Async tag mistakes | The six messages in section 9 |

---

## 18. Style

- Write tags after the closing brace of the declaration, never on a prototype
  above its own definition.
- Chain tags on one declaration and end them with a single `;`.
- Put a space between a closing brace and the `#` that starts a tag. `}#` is a
  token.
- Tag the functions that must stay clean with `# effect {!Deprecated}` instead of
  searching for deprecation warnings.
- Write a naked function as a free function with no parameters and an asm-only
  body.
- Assign a tagged union's tag next to every member write.
- Use `#}` and `}#` for emitideka splices. Write the `;` that ends a statement
  after them as a separate token.

---

## 19. Quick Recipes

**Retire a function without breaking callers**

```
old() -> void { ... } # deprecate;
```

**Ban deprecated calls in a hot path**

```
def hot() -> void { ... } # effect {!Deprecated};
```

**Hand-written stub**

```
def stub() -> void
{
    volatile asm { nop
                   ret };
} # naked;
```

**Order two async functions**

```
async After(a, b) { b > a; };

async second() -> void { ... } #<After>(this, first);
```

**Make an operator postfix**

```
operator (i32 a) [&] -> int { -> a + 1; } # binding {:this};
```

**Tagged union with an explicit tag**

```
enum Kind { INT, FLAG };
union V { int i; bool f; } # Kind;

V v;
v.i = 3;
v.# = Kind.INT;
```