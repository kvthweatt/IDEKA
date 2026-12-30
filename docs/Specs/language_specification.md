# Table of Contents

- [IDEKA](#IDEKA)
  - [The Preprocessor](#the-preprocessor)
    - [Importing with `#import`](#importing-with-import)
      - [Code segments: `#segment` and `#endsegment`](#code-segments)
    - [Importing with `#package`](#importing-with-package)
    - [`#def`, `#dir`, `#warn`, and `#stop`](#def-dir-warn-and-stop)
      - [Parameterized Substitution: `#psub`](#parameterized-substitution)
        - [How `#psub` works](#how-psub-works)
  - [Declaring Types & the Type System](#declaring-types)
    - [The `data` keyword](#the-data-keyword)
      - [The `typeof`, `sizeof`, `alignof`, and `endianof` built-ins](#the-typeof-sizeof-alignof-and-endianof-builtins)
      - [Direct type conversion](#direct-type-conversion)
      - [Casting](#casting)
      - [Mixing Signed/Unsigned Values in Expressions](#mixing-signedunsigned-in-expressions)
      - [Endianness Handling](#endianness-handling)
    - [Pointers](#pointers)
      - [Taking an address](#taking-an-address)
      - [Dereferencing](#dereferencing)
      - [Address-equals `@=`](#address-equals)
      - [`const` and pointers](#const-and-pointers)
      - [Address casting `(@)`](#address-casting)
      - [Advanced pointer manipulation](#advanced-pointer-manipulation)
        - [Taking address of literals](#taking-address-of-literals)
        - [Pointer to integer conversions](#pointer-to-integer-conversions)
      - [Type System Edge Cases](#type-system-edge-cases)
      - [`void` Semantics](#void-semantics)
    - [Ownership with the tie operator `~`](#ownership-with-the-tie-operator)
    - [Arrays](#arrays)
      - [Pointers to arrays](#pointers-to-arrays)
      - [Static array comprehension](#static-array-comprehension)
      - [Static array comprehension using a dynamic type](#static-array-comprehension-dynamic-type)
      - [Membership testing with `in`](#membership-testing-with-in)
    - [Heap allocation](#heap-allocation)
    - [Freeing from the heap](#freeing-from-the-heap)
    - [Storage Classes and Variable Qualifiers](#storage-classes-and-qualifiers)
      - [`global`](#global)
      - [`local`](#local)
      - [`noinit`](#noinit)
      - [`const`](#const)
      - [`volatile` variables](#volatile-variables)
      - [`auto`](#auto)
    - [Structs](#structs)
      - [C Compatible Structs](#c-compatible-structs)
      - [Block initialization with `{}`](#block-initialization-with)
      - [Block assignment](#block-assignment)
      - [Struct recast with `from`](#struct-recast-with-from)
    - [Dictionaries](#dictionaries)
      - [Inline dict literals with `d{}`](#inline-dict-literals-with-d)
  - [Functions](#functions)
    - [Prototypes](#prototype-functions)
    - [Shorthand Functions](#shorthand-functions)
    - [i-Strings and f-Strings](#istrings-and-fstrings)
    - [Logic with if/elif/else](#logic-with-ifelifelse)
    - [Comparison Words: `is` and `has`](#is-and-has)
    - [Enumerated Lists](#enumerated-lists)
    - [Unions](#unions)
    - [Switching](#switching)
      - [Tagged unions](#tagged-unions)
    - [Loops](#loops)
    - [Recursion](#recursion)
      - [Strict Recursion with `<~`](#strict-recursion-with)
      - [Escaping strict recursion with `escape`](#escaping-strict-recursion-with-escape)
    - [Single-initialized variables with `singinit`](#singleinitialized-variables-with-singinit)
    - [`goto` and `label`](#goto-and-label)
    - [`jump`](#jump)
    - [`break` and `continue`](#break-and-continue)
    - [`return` and `noreturn`](#return-and-noreturn)
    - [Memory Layout and Alignment Tricks](#memory-layout-and-alignment-tricks)
      - [Bit-Field Manipulation](#classic-bitfield-manipulation)
      - [Advanced data manipulation techniques](#advanced-data-manipulation-techniques)
      - [Reworking a loop](#reworking-a-loop)
      - [Bit Slices](#bit-slices)
      - [Taking bit slices from structs](#taking-bit-slices-from-structs)
      - [Bit slices of bit slices](#bit-slices-of-bit-slices)
      - [Bit Indexing](#bit-indexing)
      - [Bit Iteration](#bitwise-iteration)
      - [Bit Pointers](#bit-pointers)
        - [Numbering](#numbering)
    - [The Ditto Operator `#"`](#the-ditto-operator)
      - [Repeating Statements With Ditto](#repeating-statements-with-ditto)
      - [Parameterized Ditto in Function Calls](#parameterized-ditto-in-function-calls)
    - [Named Expressions with `macro`](#expressionbased-macros-with-macro)
    - [Using Dual-Return Functions as an Error Return Mechanism](#error-returns)
      - [The `error` statement](#the-error-statement)
    - [Chaining Functions](#chaining-functions)
    - [Variadic Functions](#variadic-functions)
    - [Volatile Functions](#volatile-functions)
    - [Function Pointers](#function-pointers)
    - [Callbacks](#callbacks)
    - [Inline Functions](#inline-functions)
    - [Functions and `contract`](#functions-and-contract)
      - [Contract `# binding`](#contract-binding)
        - [Syntax](#contract-binding-syntax)
        - [Examples](#contract-binding-examples)
        - [Forward Declarations](#contract-binding-forward-declarations)
        - [Contract `# binding` Compiler Errors](#contract-binding-compiler-errors)
    - [Defining Type Functions](#defining-type-functions)
    - [Functionless Types](#functionless-types)
    - [Templates](#templates)
      - [Template Constraints](#template-constraints)
      - [Templates and Type Relationships](#templates-and-type-relationships)
    - [External Functions (FFI)](#external-functions-ffi)
      - [Compiler-defined external symbols with `lext`](#external-symbols-with-lext)
    - [Exporting Functions with `export`](#exporting-functions-with-export)
  - [Namespaces](#namespaces)
    - [Namespace elimination with `!using` or `not using`](#namespace-elimination-with-using-or-not-using)
    - [Deprecation with `deprecate`](#deprecation-with-deprecate)
  - [Objects](#objects)
    - [`this`](#this)
    - [Required Methods](#required-methods)
    - [Deferred Object Cleanup with `defer`](#deferred-object-cleanup-with-defer)
      - [You can also `defer` in blocks](#you-can-also-defer-in-blocks)
    - [Inheritance](#inheritance)
    - [Traits](#traits)
      - [Union traits](#union-traits)
    - [Interfaces](#interfaces)
      - [Attaching an interface](#attaching-an-interface)
      - [Protocol relationship operators](#protocol-relationship-operators)
      - [`A : B` - call permission](#a-b-call-permission)
      - [`B(A)` - pass-into permission](#ba-pass-into-permission)
      - [`A -> B` - return-to permission](#a-b-return-to-permission)
      - [Precedence](#protocol-precedence)
      - [Full example](#protocol-full-example)
      - [Attachment rules](#attachment-rules)
    - [Public/Private with Objects](#publicprivate-with-objects)
    - [Pointers to objects, and structs](#pointers-to-objects-and-structs)
  - [Error handling with `try`/`throw`/`catch`](#error-handling-with-trythrowcatch)
  - [Assertion with `assert()`](#assertion-with-assert)
  - [Custom Operators and Overloading](#custom-operators-and-overloading)
      - [Variadic Operators](#variadic-operators)
      - [`contract` on custom operators](#contracts-on-operators)
      - [Templating Operators](#templating-operators)
      - [Combining Templates, Contracts, and Operators](#combining-templates-contracts-and-operators)
  - [Advanced Data Type Features](#advanced-data-type-features)
    - [Unusual Bit Widths](#unusual-bit-widths)
  - [Raw Bytecode Functions - ACE as a Feature](#raw-bytecode-functions)
  - [Code Smuggling](#code-smuggling)
  - [Control Flow Edge Cases](#control-flow-edge-cases)
  - [Nested Switches with Fallthrough](#nested-switches-with-fallthrough)
  - [Complex Try/Catch with Multiple Types](#complex-trycatch-with-multiple-types)
  - [Nested Loops with Break/Continue](#nested-loops-with-breakcontinue)
  - [Simple Packet Parser](#simple-packet-parser)
  - [Fixed-Point Math](#fixedpoint-math)
  - [Calling Conventions](#calling-conventions)
  - [Stringification with `$`](#stringification-with)
  - [Codification with `~$`](#codification)
  - [Compile-Time Execution with `comptime`](#compile-time-execution-with-comptime)
  - [`emitideka` - Compile-Time Code Generation](#emitideka)
    - [Splice terminators](#splice-terminators)
    - [`}#` - exit emitideka, stay in comptime](#exit-emitideka-stay-in-comptime)
    - [`#}` - close a brace inside emitideka without ending it](#close-a-brace-inside-emitideka-without-ending-it)
    - [How to tell them apart](#how-to-tell-them-apart)
    - [Spliced code generation example](#spliced-code-generation-example)
    - [`comptime` Execution Order](#copmtime-execution-order)
    - [Where `comptime` can appear](#comptime-placement)
    - [Named blocks, `goto` and scope](#comptime-named-scope)
    - [The `compiler` namespace outside `comptime`](#compiler-namespace-anywhere)
    - [Dumping the VM and running it again: `idkvm`](#idkvm-blocks)
  - [You can also use in-line assembly directly](#you-can-also-use-inline-assembly-directly)
    - [`volatile asm`](#volatile-asm)
  - [Atomic Operators](#atomic-operators)
    - [Atomic types](#atomic-types)
    - [Tied atomic types](#tied-atomic-types)
    - [Operators](#atomic-ops-list)
    - [Atomic loops](#atomic-loops)
  - [Async Functions](#async-functions)
    - [When a call launches a task](#when-a-call-launches-a-task)
    - [When an Async Task is Joined](#when-an-async-task-is-joined)
    - [Requirements](#async-requirements)
    - [Async methods](#async-methods)
    - [Async tags](#async-tags)
      - [Defining an Async Tag](#defining-an-async-tag)
      - [Async's Relation Operators](#asyncs-relation-operators)
      - [Attaching an Async Tag](#attaching-an-async-tag)
      - [Footprints and checking](#footprints-and-checking)
      - [Static errors](#static-errors)
      - [Async and effects](#async-and-effects)
      - [Async Lowering](#async-lowering)
    - [Example](#async-example)
  - [Modules and Build Blocks](#modules-and-build-blocks)
    - [Defining a module](#defining-a-module)
      - [Referencing a module with `from`](#referenceing-a-module-with-from)
    - [Using modules with `#[requires]`](#using-modules-with-requires)
    - [Placement](#module-placement)
    - [Build tags](#build-tags)
      - [`#[test]`](#build-test)
    - [Overrides and locks](#overrides-and-locks)
      - [Modular Programs](#modular-programs)
    - [Per-module checks](#per-module-checks)
    - [Output](#output)
    - [Command line](#command-line)
    - [Errors](#module-errors)
  - [The Effect System - Algebraic Effect Tracking](#IDEKA-effect-system)
    - [Overview](#effect-overview)
    - [Syntax](#effect-syntax)
      - [Effect declaration](#effect-declaration)
      - [Origin annotation](#origin-annotation)
    - [Compiler Flags](#effect-compiler-flags)
    - [Operator Set](#effect-operator-set)
      - [Unary operators](#effect-unary-operators)
      - [Binary operators](#effect-binary-operators)
      - [Grouping](#effect-grouping)
    - [Propagation Rules](#propagation-rules)
    - [Conflict Detection](#conflict-detection)
      - [Exclusive or (`^|`)](#conflict-exclusive-or)
      - [Mutual implication (`<->`)](#conflict-mutual-implication)
    - [Pure Enforcement](#pure-enforcement)
    - [Built-in Effects](#built-in-effects)
      - [IO family](#io-family)
      - [Mem family](#alloc-family)
      - [Unsafe family](#unsafe-family)
      - [Mem family](#mem-family)
      - [Sync family](#sync-family)
      - [Control family](#control-family)
      - [State family](#state-family)
      - [Crypto family](#crypto-family)
      - [Process family](#process-family)
      - [Hook family](#hook-family)
      - [Privilege family](#privilege-family)
      - [Time family](#time-family)
      - [Anchor effects](#anchor-effects)
    - [Built-in Implication Rules](#built-in-implication-rules)
    - [Primitive Effect Sources](#primitive-effect-sources)
    - [Complete Example](#effect-complete-example)
    - [Notes](#effect-notes)
  - [Tags with `#`](#tags)
    - [`# naked`](#naked-functions)
    - [`# EnumName` on a union](#tagged-union-tag)
  - [Keyword list](#keyword-list)
  - [Compiler Built-Ins](#compiler-builtins)
    - [The `compiler.` namespace](#the-compiler-namespace)
  - [Operators](#operators)
    - [Arithmetic operators](#operators-arithmetic)
    - [Comparison operators](#operators-comparison)
    - [Logical operators](#operators-logical)
    - [Bitwise operators](#operators-bitwise)
    - [Atomic operators](#operators-atomic)
    - [Shift operators](#operators-shift)
    - [Assignment operators](#operators-assignment)
    - [Pointer operators](#operators-pointer)
    - [Ternary and null operators](#operators-ternary-null)
    - [Arrow operators](#operators-arrows)
    - [Scope and member operators](#operators-scope-member)
    - [Range and slice operators](#operators-range-slice)
    - [String and code operators](#operators-string-code)
    - [Type and ownership operators](#operators-type)
  - [Operator list](#operator-list)
  - [Operator Precedence and Associativity](#operator-precedence-and-associativity)
  - [Primitive types](#primitive-types)
  - [Preprocesor directives](#preprocesor-directives)

---


<a id="IDEKA"></a>
# IDEKA

IDEKA is a compiled, general-purpose programming language designed primarily for reverse engineering and systems programming, with general-purpose software development as a secondary focus. There is no giant runtime, in fact there's a very minimal runtime.

The central idea behind IDEKA is that a programming language should give the programmer direct control over the things the machine actually works with, while giving the compiler enough information to reason about what the program is doing. Data representation, memory, object relationships, function behavior, and execution are not separate concerns to be hidden behind layers of abstraction. They are things the language should let you describe directly.

That philosophy influences nearly every part of the language. IDEKA has a type system that can describe data at arbitrary bit widths, alignments, and endianness. Its ownership model gives you control over when ownership is enforced rather than making a borrow checker an unavoidable gatekeeper. Its effect system allows functions to declare properties that the compiler can track and reason about. Its interfaces describe relationships and permitted interactions between objects, rather than simply listing methods a type must implement. Its compile-time execution and code-generation facilities let the language participate in constructing the programs written in it.

IDEKA is not an attempt to reproduce the syntax or philosophy of any one existing language. It takes ideas from languages such as C, C++, Rust, and Python, but combines them according to a different set of priorities. If you're coming from C-like languages, much of the syntax will feel familiar, but the behavior is not always what you expect. Operator precedence is more natural, assignment is not permitted inside conditional contexts, and declarations follow consistent type-first rules. If you're coming from C++, you'll find a template system with a different approach to expressing constraints and relationships. If you're coming from Rust, you'll recognize ownership and borrow checking, but with the ability to use those mechanisms selectively instead of treating them as mandatory for every part of a program. If you're coming from Python, you'll find conveniences such as array comprehensions alongside a language that compiles to native code. There are also features that don't have a direct equivalent in those languages, such as variadic operators.

Reverse engineering is the primary reason many of these design decisions exist. Working with binaries, executable memory, hardware, foreign interfaces, and unknown data structures requires more than the ability to write ordinary application logic. It requires control over the exact representation of data and the ability to express operations at the level where that data actually exists.

For example, endianness is a property of a type, not something that must be remembered and manually handled through comments or naming conventions. This allows the compiler to distinguish between big-endian and little-endian values and reason about their compatibility. The data keyword allows the creation of primitive types with explicitly defined bit widths, alignment, and endianness. Bit slices and bit indexing make individual portions of values directly accessible. Struct reinterpretation, pointers, inline assembly, and raw bytecode functions provide further access to the underlying machine representation.

The same principle extends beyond data representation. IDEKA's built-in effects allow functions to declare properties that propagate through the call graph and can influence how the compiler reasons about operations. User-defined effects can introduce additional properties of their own. This even allows you to describe things such as allocator behavior in a way the borrow checker can understand. Interfaces take a similarly structural approach: rather than merely requiring a collection of functions, they define protocols between objects, specifying which interactions and data flows are permitted. These are not just documentation conventions; they are relationships the compiler can enforce.

The result is a language where many things that would ordinarily require external tooling, runtime checks, conventions, or extensive boilerplate can instead be expressed directly in the language. The individual features are only part of the design. Their composition creates capabilities that are easy to miss when evaluating each feature in isolation.

Memory management follows the same preference for explicit control. Everything in IDEKA is stack allocated by default, unless otherwise specified. This has an important consequence: variable declarations inside loops allocate separate stack slots as the loop executes. If you want to reuse storage, declare the variable outside the loop or use a singleton with singinit. Heap allocation is explicit. You can request it with the heap keyword in a declaration or use an allocator such as `fmalloc()` from the standard library. A thread-safe counterpart is also available through `standard::allocators::threaded::tfmalloc()`.

IDEKA does not attempt to make every operation safe by restricting what the programmer is allowed to express. Instead, it provides mechanisms for describing constraints, ownership, contracts, and relationships, while retaining direct access to the underlying machine when that control is needed. You can use those mechanisms to build highly constrained systems and work closer to the hardware when the task demands it.

The language is still evolving, but its priorities are deliberate: make the machine accessible, make intent expressible, and give the compiler meaningful information to work with. Things you can represent in IDEKA:
- What a value physically represents.
- How its bits are arranged.
- How it is aligned and interpreted.
- Who owns it.
- Which objects may interact.
- How values may flow between those objects.
- What effects a function introduces.
- Which effects may escape.
- Which asynchronous operations can overlap.
- What constraints must hold during compile-time specialization.

These may not all seem special until you see how IDEKA achieves them.

If you like IDEKA, please consider contributing to the language or joining the [IDEKA Discord server](https://discord.gg/Y9RhdWThmB) where you can ask questions, provide feedback, and talk with other IDEKA enjoyers!

\- Karac

---

<a id="the-preprocessor"></a>
# The Preprocessor

<a id="importing-with-import"></a>
## **Importing with `#import`**

Any file you import will take the place of the import statement.

```
#import <standard.idk>;  // <> means stdlib, "" means local to source file
#import "mylib.idk", "foobar.idk";  // Multi-line imports are processed from left to right in the order they appear.
```

Example:  
**`somefile.idk`**

```
int myVar = 10;
```

**`main.idk`**

```
#import "somefile.idk";  // int myVar = 10;

def main() -> int
{
    print(myVar);
    return 0;
};
```
Output:  
`10`

<a id="code-segments"></a>
### Code segments: `#segment` and `#endsegment`

A file can mark named ranges of lines, and an import can take only the ranges it needs instead of the whole file. An import with a selector behaves exactly like any other import: the chosen lines take the place of the import statement, and errors still report the original file and line.

```
a;
#segment Base1
b;
#segment Seg1
c;
#segment Seg1_Sub1_overlap
d;
#endsegment Seg1;
e;
#endsegment Seg1_Sub1_overlap;
f;
#endsegment;
g;
#segment Base2
h;
#endsegment;
```

- `#segment NAME` opens a segment. It takes no semicolon. The name is an identifier.
- `#endsegment;` closes the most recently opened segment that is still open. `#endsegment NAME;` closes `NAME` specifically. It ends with a semicolon.
- Segments may overlap. A line belongs to every segment that is open when it appears. The directive lines themselves are never part of any segment and never reach the output.
- A segment name may be used once per file. A duplicate name, a segment that is never closed, and an `#endsegment` with nothing to close are preprocessor errors.

#### Import selectors

A selector follows a single `:` in an import entry. An entry has at most one `:`. Several entries in one `#import` are separated by commas, inside `""` and `<>` alike, and each entry has its own selector.

| Import | Lines taken from the file above |
| --- | --- |
| `#import "file_a.idk";` | `a b c d e f g h` (the whole file) |
| `#import "file_a.idk:Base1";` | `b c d e f` |
| `#import "file_a.idk:Seg1";` | `c d` |
| `#import "file_a.idk:Seg1_Sub1_overlap";` | `d e` |
| `#import "file_a.idk:Base1+Base2";` | `b c d e f h` |
| `#import "file_a.idk : Base1 & Base2";` | `b c d e f h` |
| `#import "file_a.idk:!";` | `a g` (every segment line dropped) |
| `#import "file_a.idk:!Base1";` | `a g h` |
| `#import "file_a.idk:!Seg1";` | `a b f g h` |
| `#import "file_a.idk:^Seg1";` | `a b d e f g h` |
| `#import "file_a.idk:!Base1 & !Base2";` | `a g` |
| `#import "file_a.idk:Base1, other.idk:SomeBase";` | `Base1` of `file_a.idk`, then `SomeBase` of `other.idk` |

- `NAME` selects the lines of that segment. `+` and `&` are the same: they join terms, and the selected lines are the union.
- `!NAME` drops `NAME` and every segment that partly overlaps it. Two segments partly overlap when they share lines and neither contains the other. Above, `Seg1` and `Seg1_Sub1_overlap` partly overlap, so `!Seg1` drops both.
- `^NAME` drops `NAME` but keeps the lines it shares with a segment that partly overlaps it. `^Seg1` drops only `c`, because `d` is shared with `Seg1_Sub1_overlap`.
- A lone `!` drops every segment line.
- `!` and `^` apply to the one name that follows them. To drop two segments, write `!Base1 & !Base2`.
- When a selector has no plain `NAME` term, the whole file is the starting point and the `!` and `^` terms are removed from it. When it has plain terms, those are taken first and the `!` and `^` terms are removed from them.
- `!^`, `^!`, `!!` and `^^` are preprocessor errors. An unknown segment name, an empty selector or term, and a second `:` in one entry are preprocessor errors too.

A file is remembered by its path together with its selector, so the same selection is read once however many times it is imported. Importing a whole file and also one of its segments reads those lines twice.

Dropped lines and directive lines become empty lines, so every other line keeps its number.

<a id="importing-with-package"></a>
## **Importing with `#package`**

Packages are imported from the compiler's local FPM registry located inside `.fpm\packages`.

To import a package, use the package name directly:
```
#package super-types, IDEKA-boost;  // these don't exist, yet..
```

You still need to perform `using` statements unless the package self-uses, meaning it has the `using` statements inside of it near the end of entrypoint file.

Packages and FPM are still in development and should not be used for now.

<a id="def-dir-warn-and-stop"></a>
### `#def`, `#dir`, `#warn`, and `#stop`
```
#import <standard.idk>;

#ifdef __WINDOWS__
#def DEFAULT_CONFIG_FLAG 0x4000;
#elif __LINUX__
#def DEFAULT_CONFIG_FLAG 0x8000;
#endif;

#warn "This will show a warning message.";

#stop "This will hard-stop compilation.";

#dir "C:\\path\\to\\some\\lib";
// Adds a path to the preprocessor's search list
```

`#def` defines a preprocessor text substitution constant. This is not a macro, just a "dumb" replacement. It is not parameterized, meaning you cannot pass anything into it.

<a id="parameterized-substitution"></a>
### Parameterized Substitution:
To achieve C macro-like behavior, you can use `#psub`.  

`#psub` is also "dumb" replacement, and is the other half of `#def`.

Example:
```
#import <standard.idk>;

using standard::io::console;

#psub test(x,y) println(x); #
                println(y);

def main() -> int
{
    test("Hello", "world!");

    return 0;
};
```

<a id="how-psub-works"></a>
#### How `#psub` works

**Defining**
- `#psub name(p1, p2, ...) body` defines a parameterized substitution. It takes no terminating semicolon; any semicolons are part of the body.
- A `#` at the end of a line continues the definition on the next line. The `#` is removed and the lines are joined with a single space, so a body is always one line.
- The parameter list ends at the first `)`. Parameters are comma separated and each is trimmed; empty entries are skipped. The body is everything after that `)`.
- A `#psub` with no `(`...`)` parameter list is a preprocessor error.
- Definitions are global to the whole compilation, including imported files. Defining a name again replaces the previous definition.
- The lines of a definition become blank lines in the output, so line numbers are preserved.

**Expanding**
- A call is the `#psub` name immediately followed by `(`, with no whitespace between them. The same name not followed by `(` is left alone, and only whole identifiers match.
- A call must be written on a single line.
- Arguments are split at commas that are outside nested parentheses and outside string literals (`"` and `'`). Each argument is trimmed. The argument count must equal the parameter count, otherwise the preprocessor reports `Macro 'name' expects N argument(s), got M`.
- Each parameter name in the body is replaced, as a whole word, with its argument text. Substitution is purely textual: it does not know about strings, so parameter names inside string literals in the body are replaced too.
- Parameters are replaced one at a time in declaration order, so an argument that contains the name of a later parameter is replaced as well:
  ```
  #psub add(a, b) a + b

  x = add(b, 1);   // a -> b gives "b + b", then b -> 1 gives "1 + 1"
                   // result: x = 1 + 1;
  ```
- The result is scanned again, so a body may call other `#psub`s. Expansion repeats until no call remains. If it does not settle within 64 passes, the preprocessor stops with `Macro expansion exceeded depth limit (64). Possible infinite recursion.`

**Conditionals**
`#ifpsub NAME` is true when the `#psub` NAME is defined, and `#ifnpsub NAME` is true when it is not. Both are closed with `#endif;`. A parameter list written after the name, as in `test2(a)` below, is ignored.

You can also perform conditional logic with `#ifpsub` and `#ifnpsub`:
```
#import <standard.idk>;

using standard::io::console;

#psub test(x,y) println(x); #
                println(y);

#ifnpsub test2(a)
#warn "[Warning] #psub test2(a) not defined!";
#endif;

def main() -> int
{
    test("Hello", "world!");

    return 0;
};
```

---

<a id="declaring-types"></a>
## **Declaring Types & the Type System**
The Ideka type system is highly permissive and largely determines compatibility of types by their bit width.  
If you have an array of 4 bytes, they can pack into a 32-bit integer; 8 bytes packs into a 64-bit integer. The type system will happily put data wherever and however you want. Type safety is achieved in a number of ways and through multiple layers of the language. Functions have effects in the classical sense, the difference from other effects systems is that Ideka's effects are composable, just like everything else in this language. The standard library is colorfully tagged with effects, giving any programs you write a rich effect graph that other parts of the language interact with. Some keywords themselves introduce effects - `asm` introduces `!@Unsafe.ASM`, `defer` introduces `Deferral`, branch producing constructs such as `if(x!==y)` or `return (a + b) & c;` introduce `!@Control.Branch`. The `!@` sigil means "not-attenuatable" and is on `Unsafe.ASM` as well as `Control.Branch` because they are facts of the code. `asm` ***usage can't be laundered***, neither can `extern` FFI or `Control.Branch`. You can define branchless code in terms of other effects with a generic label-based system `#effect Branchless {!Control.Branch};` then tag a function `# effect {Branchless}` and the compiler enforces branchless programming.

Ideka is left-hand side (LHS) typed, as C is. The only exception is with function signatures, and this is because of custom operators. It should be noted that there are very few exceptions of this nature - nearly none - and they are not the rule for this language. Ideka breaks nearly all C conventions that make one go insane. Everything is pattern-based. Once you understand the underlying perspective it's very easy to reason about code at a glance and very "DRY" (Don't Repeat Yourself) in nature. Attaching an interface to a pair of objects only needs to be done on one of the two, and both objects gain the `trait` requirements of the interface.

The type system is more than just integers, floats, strings, pointers, arrays, structs, objects, enums, unions, functions, templates, and the like. There's traits governing types, interfaces as boundaries between objects, algebraic effects over code and data, static reflection with no runtime engine, effectful keywords and compositional effects over data for taint tracking, and more. The language looks different because it is different. Be fooled not by curly braces and semicolons.

You do not need to use every part of the type system to write programs in Ideka. Think of all of the extra pieces as layers you add on top, not as learning requirements.

The standard types found in `src/stdlib/types.idk` include primitive integer types that are built from the `data` keyword and a few structs.
```ideka
namespace standard
{
    namespace types
    {
        unsigned data{4} as nybble;
        byte[] as noopstr;

        unsigned data{16} as u16;
        unsigned data{32} as u32;
        unsigned data{64} as u64;

        signed data{8}  as i8;
        signed data{16} as i16;
        i16 as short;
        u16 as ushort;
        signed data{32} as i32;
        signed data{64} as i64;

        // ============ POINTER TYPES ============
        byte* as byte_ptr;
        i32* as i32_ptr;
        i64* as i64_ptr;
        void* as void_ptr;
        noopstr* as noopstr_ptr;

        // ============ SYSTEM TYPES ============
        // Platform-dependent pointer-sized integers
        #ifdef __ARCH_X86_64__
        i64* as intptr;
        u64* as uintptr;
        i64 as ssize_t;
        u64 as size_t;
        #endif;
        
        #ifdef __ARCH_ARM64__
        i64* as intptr;
        u64* as uintptr;
        i64 as ssize_t;
        u64 as size_t;
        #endif;

        #ifdef __ARCH_X86__
        i32* as intptr;
        u32* as uintptr;
        i32 as ssize_t;
        u32 as size_t;
        #endif;

        i16 as wchar;

        // ============ NETWORK/ENDIAN TYPES ============
        // Big-endian types (network byte order)
        data{16::1} as be16;
        data{32::1} as be32;
        data{64::1} as be64;

        // Little-endian types (host byte order)
        data{16::0} as le16;
        data{32::0} as le32;
        data{64::0} as le64;
```

Single-line comments are C-style, with multiline being a triple-slash `///` for open and close `///`.

Here we immediately see a few *strange* things. Firstly, `data` is a reserved keyword. This is a "super-primitive", this is how you define primitive types. Secondly, `noopstr` probably jumps out at you as well. Most other things are recognizable beyond that if you're already a programmer.

<a id="the-data-keyword"></a>
## **The `data` keyword**

`data` is a variable bit width, primitive datatype creation keyword. Anything can cast to it, and it can cast to any primitive like char, int, float, and so on, including custom ones you've made with it. It is intended to allow you to build any basic integer type to fit their needs. Data types use big-endian byte order by default (when unspecified), bit width must always be specified, and alignment cannot be less than the bit width.

Syntax for declaring a datatype:

```
data {bit width : alignment : endianness} (as) your_new_type

//    Example of a non-OOP string:
data{8}[] as noopstr;    // Unsigned 8-bit array, default alignment
```

This allows the creation of primitive, non-OOP types that can construct other types.  
`data` creates user-defined types.

For example, you can just keep type-punning:
`unsigned data{16} as dbyte;`  
`dbyte as xbyte;`  
`xbyte as ybyte;`  
You can pun and declare a variable as well:  
`ybyte as zbyte zbx = 0xFF;`

Data decays to an integer type under the hood. All data is binary, and is therefore an integer.

**Minimal declaration**
`unsigned data{8} as byte; // 8-bit width & alignment, big endian`

**Full syntax**
`data{width : alignment : endianness}`

**Example**
`unsigned data{16::0} as cle16;   // 16-bit, 16-bit aligned, little endian`

To prevent a custom type from having functions, use `data!`. See [functionless types](#functionless-types)

<a id="the-typeof-sizeof-alignof-and-endianof-builtins"></a>
### **The `typeof`, `sizeof`, `alignof`, and `endianof` built-ins**
```
data{8:8:0}* as lestr;
signed data{13:16} as strange;

sizeof(lestr);    // 8
alignof(lestr);   // 8
typeof(lestr);    // unsigned data{8:8}*
endianof(lestr);  // 0

sizeof(strange);   // 13
alignof(strange);  // 16
typeof(strange);   // signed data{13:16}
endianof(strange); // 1
```

<a id="direct-type-conversion"></a>
### Direct type conversion:
You can do function-like conversion only with built-in types like `int`, `long`, `double`, `bool`, etc.
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    double d = 3.1415925658;

    int i = int(d);

    print(i);

    return 0;
};
```
Result:
`3`

<a id="casting"></a>
### **Casting**

Casting in IDEKA is C-like.

```
float x = 3.14;
i32 y = (i32)x;                  // 3 (numeric conversion, the value is truncated)

// To reinterpret the bits instead, route through a same-size array:
u32 bits = (u32)(u16[2])x;       // 0x4048F5C3 == 1078523331 (bit pattern of 3.14f)
```
There are only two types. Integers, and floating point decimals. `float` and `double` are floating point types. All other types are integer types.

Casting anything to `void` is the functional equivalent of freeing the memory occupied by that thing.  
This is dangerous on purpose, it is equivalent to free(ptr) in C. This syntax is considered explicit in IDEKA once you understand the convention.  
It calls `ffree()` under the hood, which uses the standard heap allocator. You should not `void` cast free anything unless it was allocated with `fmalloc()`

**Void casting in relation to the stack and heap**
```
def example() -> void
{
    int stackVar = 42; // Stack allocated

    (void)stackVar;    // What happens here?
};
```

In this case, `stackVar` is zeroed out and the reference invalidated.

**The general casting rules.** Every cast falls into one of the following cases, determined by
the source and target type pair:

- **Same underlying representation, different IDEKA type.** If the source and target type happen
  to share the same underlying machine representation (for example, `le32` and `uint` are both
  a plain 32-bit integer), the cast performs no bit-level work. Instead, the compiler re-tags the
  value with the target type's metadata. This is the mechanism behind clearing an endianness tag
  explicitly:
  ```
  le32 netValue = ...;
  uint plain = uint(netValue);   // same bits, but now untagged as native/no endianness
  ```
- **Integer to integer.** Narrowing truncates to the target width. Widening extends to the
  target width, sign-extending for signed sources and zero-extending for unsigned sources.
- **Integer and floating point.** `(float)`/`(double)` casts from an integer, and
  `(int)`/`(long)`-style casts from a float or double, convert the numeric value (not the bit
  pattern) using standard signed conversion. `(float)x` and `(double)x` between each other
  extend or truncate the floating-point value as expected. To convert *bits* rather than *value*
  between an integer and a float of the same width, route through a same-size array (see
  "Arrays" below).
- **Pointers.** Pointer to pointer is a plain reinterpretation - any pointer type converts to
  any other pointer type directly. Pointer to integer normally takes the pointer's address and
  stores it as an integer value. **The one exception is a pointer whose pointee is an array
  type** - casting an array pointer to an integer does not produce the array's address as a
  number; it packs the array's *contents* into the integer, following the array-packing rules
  below. To get the numeric address of an array instead of its packed contents, take the
  address of the array variable itself and cast through a non-array pointer type first (see
  "Pointer to integer conversions"). Integer to pointer zero-extends the integer to a full
  machine address width if it's narrower, then reinterprets it as the target pointer type.
- **Structs.** Casting between two struct types reinterprets the same bits as the new layout,
  provided both structs have the same total bit width. A size mismatch is a compile-time error -
  there is no implicit padding or truncation when reinterpreting one struct as another. Casting
  a struct value to a pointer type takes its address (allocating a temporary stack slot first if
  the value doesn't already live in memory); casting a struct pointer to another pointer type is
  a plain reinterpretation.

<a id="mixing-signedunsigned-in-expressions"></a>
### Mixing Signed/Unsigned Values in Expressions
```
signed data{32} as i32;
unsigned data{32} as u32;

i32 a = -10;
u32 b = 20;

// Mixed arithmetic (result type determined by widest type)
i32 result1 = a + (i32)b;    // -10 + 20 = 10 (signed)
u32 result2 = (u32)a + b;    // 4294967286 + 20 (unsigned, wraps)

// Comparison with mixed signs
if (a < (i32)b)  // true: -10 < 20
{
    print("Signed comparison");
};

if ((u32)a < b)  // false: 4294967286 > 20
{
    print("Unsigned comparison");
};
```

<a id="endianness-handling"></a>
### **Endianness Handling**
```
data{16::0} as le16;  // Little-endian 16-bit
data{16}    as be16;  // Big-endian default 16-bit

def swap_endian_16(be value) -> data{16}
{
    data{16::0} v2 = value; // Explicit byte swap on assignment
    return v2;
};

// Network byte order (big-endian) to host (little-endian)
def network_to_host(be16 net_value) -> le16
{
    le16 x = net_value;     // Explicit byte swap on assignment
    return x;
};

// Reading from network buffer
data{8::0}[4] buf = [0x12, 0x34, 0x56, 0x78];
be16[2] net = buf; // autopack and convert endianness
```

1. Single-endian arithmetic model - All math is performed in one endianness (big).
2. Swapping on assignment means the compiler doesn't need to track mixed-endian states through complex expressions.

---

<a id="pointers"></a>
## **Pointers**

A pointer is a variable that holds the address of another value. IDEKA uses three symbols for pointer work:

| Syntax | Meaning |
|---|---|
| `T*` | In a type: pointer to `T` |
| `@x` | Address-of: yields a pointer to `x` |
| `*p` | Dereference: reads or writes the value `p` points to |

When writing Ideka, you should be careful not to confuse it with C because:
```
byte* a, b, c, d;
```
Is **identical** to:
```
byte* a;
byte* b;
byte* c;
byte* d;
```

This is because Ideka treats every declared item as the type used at the beginning of the definition. Pointer-ness is not attached to the name, it is attached to the type, and these names are `byte*` type. Not only does this save time writing, but is less code for the parser to have to chew through.

C will give you `a` as a `byte*` while the rest are plain `byte` because you must write `byte *a, *b, *c, *d;` in C. **Ideka is not C.** This will trip you up if you are used to writing C code.

<a id="taking-an-address"></a>
### Taking an address

`@` produces the address of a variable, array element, object, struct, or function. The result type is a pointer to the operand's type.

```
int idata = 0;
int* p_idata = @idata;     // p_idata holds the address of idata
```

<a id="dereferencing"></a>
### Dereferencing

`*p` accesses the pointed-to value, on either side of an assignment. Compound assignments work through the pointer.

```
*p_idata += 3;             // idata is now 3
print(idata);              // 3

string a = "Test";
string* pa = @a;
*pa += "ing!";
print(a);                  // Testing!
```

<a id="address-equals"></a>
### Address-equals `@=`

`@=` assigns the address of the right-hand side. `T* p @= expr;` is shorthand for `T* p = @expr;`, and `p @= expr;` is shorthand for `p = @expr;`.

```
int x = 10;
int* px = @x;     // normal
int* px @= x;     // address-equals, same result
```

It is cleaner when the right-hand side is itself an address:

```
int* px @= @x;
```

This is **not** an identity. `px @= @x;` is equivalent to `px = @@x;`: the right-hand side `@x` is evaluated first and yields a pointer value that lives somewhere on the stack, then the address of that pointer is taken and becomes the value of `px`. `px` therefore holds the address of a pointer, not the address of `x`. IDEKA does not allow writing `@@x` directly.

<a id="const-and-pointers"></a>
### `const` and pointers

```
const int*  px; // pointer to const int: px can be repointed, *px can't be written
const* int* px; // const pointer to int: px can't be repointed, *px can be written
```

<a id="address-casting"></a>
### Address casting `(@)`

`(@)` converts an integer into a pointer, so you do not have to write the pointer type of the cast by hand. The compiler parses `(@)expr` as a cast of `expr` to `void*`, and the result converts to the typed pointer it is assigned to.

```
uint* px = @x;
u64 kx = (u64)px;       // address stored as an integer
uint* py = (@)kx;       // integer back to a pointer

long val = 0x4700FF33324EBA60;
byte* some_byte = (@)val;
```

The intended width of the resulting pointer is the compiler's configured default pointer width. That is not implemented yet: currently the width is 32 bits on a 32-bit system and 64 bits on a 64-bit system.

See also **Advanced pointer manipulation** and **Function Pointers** below.

<a id="advanced-pointer-manipulation"></a>
### **Advanced pointer manipulation**

<a id="taking-address-of-literals"></a>
#### Taking address of literals
```
// You can take the address of a literal value
int* p = @42;
print(*p);  // 42

// The address can be manipulated as an integer
unsigned data{64}* as u64ptr;
u64ptr addr = (u64ptr)p;
addr += 8;  // Move 8 bytes forward in memory
int* p2 = (int*)addr;

// Pointer arithmetic on literal addresses
int* base = @100;
int* offset = base + 5;
*offset = 200;  // Writing to calculated memory location
```

<a id="pointer-to-integer-conversions"></a>
#### Pointer to integer conversions
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    uint x, y = 10, 0;

    uint* px, py = @x, @y;

    // A pointer is simply a variable and its value is an address
    // An address is a number.
    // Therefore, we can store that address
    //
    u64 kx = px;

    // (@) is address-cast. It reinterprets the number as an address
    // When we treat a number as an address, we call that a pointer.
    // Therefore, we can assign this to another pointer.
    //
    py = (@)kx;

    // py now points to x

    // Dereference py to get the value at the address
    // Cast to make sure it's the proper type to print

    if (x == 10 & y == 0 & *py == x & px == py & px == (@)kx)
    {
        print("Success, y unchanged, py points to x.\n");
        print((uint)*py);
        return 0;
    };

        return 0;
};
```

<a id="type-system-edge-cases"></a>
## **Type System Edge Cases**

<a id="void-semantics"></a>
### `void` semantics
```
// Void as a value
void x = void;      // Cannot have void type, only void pointer
void* px = @0;      // Null void pointer. Allocates a 0 and takes its address
                    // Based on default pointer width (64)

if (px is void)
{
    print("px is null");
};

// Conditional void assignment
void y = condition ? void : some_value;

// Void in arrays (creates holes)
int[] sparse = [1, 2, void, 4, void, 6];
if (sparse[2] == void)
{
    sparse[2] = 3;  // Fill the hole
};

// Function returning void pointer
def get_nullable() -> int*
{
    if (error_condition)
    {
        return (int*)void;  // Return null
    };
    return @some_value;
};
```

---

<a id="ownership-with-the-tie-operator"></a>
## **Ownership with the tie operator `~`**

Ownership only occurs if you use `~` to tell the compiler to perform a very simple set of rules:
- A tied value requires it to be untied on-use
- A tied value can only move to a tied type
- One-time use, old reference invalidated on use

A function returning a tied type cannot return to a variable of non-tied type.  
Similarly, you cannot pass a non-tied variable to a tied parameter.

```
#import <standard.idk>;

def foo(~int z) -> void  // accepts a tied parameter
{
    return;
};

def main() -> int
{
    ~int x;
    int  y;  // Non-tied var

    foo(~x); // Untie from main, tie to foo()

    foo(~x); // Compile error, use after untie

    foo(y);  // Compile error, foo expects tied param

    return 0;
};
```

---

<a id="arrays"></a>
## **Arrays**

Array declarations have the syntax `type[n] var`. Never `type var[n]`.

A single dimension array: `int[] x = [1,2,3,4,5];`
A two dimensional array: `int[][] y = [[1,2,3,4],[5,6,7,8]];`
A three dimensional array:
```
int[][][] z = [
                [
                  [ 1,  2,  3], [ 4,  5,  6], [ 7,  8,  9]
                ],
                [
                  [10, 11, 12], [13, 14, 15], [16, 17, 18]
                ],
                [
                  [19, 20, 21], [22, 23, 24], [25, 26, 27]
                ]
              ];
```

<a id="pointers-to-arrays"></a>
### Pointers to arrays
```
int*[] ip_arr = [@x, @y, @z];   // Array of pointer
int[]* ap_arr = @ip_arr;        // Pointer to array
```

<a id="static-array-comprehension"></a>
### **Static array comprehension**

Ranges are inclusive on both ends: `1..10` is the ten values 1 through 10.
```
// Python-style comprehension
int[10] squares = [x ^ 2 for (int x in 1..10)];

// With condition
int[20] evens = [x for (int x in 1..20) if (x % 2 == 0)];

// With type conversion
float[sizeof(int_array)] floats = [(float)x for (int x in int_array)];

int[10] squares = [x ^ 2 for (int x = 1; x <= 10; x++)];

// With condition
int[20] events = [x for (int x= 1; x <= 20; x++) if (x % 2 == 0)];
```

<a id="static-array-comprehension-dynamic-type"></a>
### **Static array comprehension using a dynamic type**
```
#import <standard.idk>;

using standard::collections; // For the dynamic array 'Array'

Array[] myArr = [x.name for (Array x in oldArr) if (x.name.len() > 5)];
```

**Casting between arrays, integers, and floating-point values**

Casting a fixed-size array to an integer or floating-point type (and back) packs or unpacks the
array element by element, following one fixed convention:

> **Element 0 occupies the most significant bits of the integer; the last element occupies the
> least significant bits.** This holds regardless of array length, element width, or any
> endianness tag on the element type - array packing is always big-endian at the array level.

```
u64 packed = (u64)[0x12u, 0x34u, 0x56u, 0x78u, 0x9Au, 0xBCu, 0xDEu, 0xF0u];
// packed == 0x123456789ABCDEF0 - element 0 is the highest byte.

byte[8] bytes = (byte[8])packed;
// bytes == [0x12, 0x34, 0x56, 0x78, 0x9A, 0xBC, 0xDE, 0xF0]
```

Floats and doubles participate in the same packing rule by having their raw bit pattern treated
as the integer payload for that slot - packing four bytes into a `float` reinterprets those four
bytes' bits as the float's bit pattern (not as a numeric conversion of the bytes' values).

**The total bit width must match exactly.** Packing an array into an integer (or unpacking an
integer into an array) requires `element_count * element_bit_width == target_bit_width`. There
is no implicit zero-padding or truncation to make a mismatched size fit - a three-element
`byte[3]` cannot be packed directly into a 32-bit integer; pack into a 24-bit `data{24}` instead,
or pad the array to four elements first.

**Unpacking into a byte or char array adds one extra, null element.** `(byte[8])someValue`
allocates and returns nine bytes: the eight packed bytes followed by a `0` terminator, so the
result can be used immediately as a C-style string. This applies specifically to 8-bit element
arrays; arrays of wider elements (`u16[4]`, for example) are not null-padded.

This packing convention is also what powers the rewrites shown under "Advanced data manipulation
techniques" - `hash[0..3] = (byte[4])(be32)ctx.state[0];` relies on exactly this
element-0-is-high-bits ordering to place the most significant byte of `ctx.state[0]` at
`hash[0]`.

<a id="membership-testing-with-in"></a>
### **Membership testing with `in`**
Beyond `for (x in y)`, `in` is also a general binary operator usable in any expression context -
`if`, ternaries, `return`, assignments, anywhere a boolean is expected:

```
int x = 5;
int[5] arr = [1, 2, 3, 4, 5];

if (x in arr) { ... };          // true: 5 is an element of arr
bool found = 3 in arr;
```

It resolves differently depending on what the needle and haystack look like:

| Needle | Haystack | Behavior |
|---|---|---|
| single value | string (`byte*`/`char*`) | true if that single byte/char occurs anywhere in the string |
| single value | fixed-size or decayed array | true if any element of the array equals the value |
| array / sub-sequence | string | true if the sequence occurs as a substring |
| array / sub-sequence | array | true if the sequence occurs as a contiguous sub-sequence anywhere in the array |

```
byte* greeting = "Hello, World!";
if ('W' in greeting) { ... };          // true
if ("World" in greeting) { ... };      // true - substring search

int[6] nums = [1, 2, 3, 4, 5, 6];
int[2] pair = [3, 4];
if (pair in nums) { ... };             // true - contiguous sub-sequence
```

`not in` is the negation, and `in` is the same keyword used by `for (x in y)`:
```
byte* hay = "hello world\0";
if ("xyz\0" not in hay) { ... };       // true - not found
```

```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    int a = 5;
    if (a is 5) { println("is\0"); };                       // same as a == 5

    byte* hay = "hello world\0";
    if ("wor\0" in hay) { println("in\0"); };
    if ("xyz\0" not in hay) { println("not in\0"); };

    int[2] needle = [2, 3];
    int[4] arr = [1, 2, 3, 4];
    if (needle in arr) { println("sub-sequence\0"); };
    -> 0;
};
```

<a id="heap-allocation"></a>
## **Heap allocation**
```
heap int x = 5;      // Allocate
(void)x;             // Deallocate
```

`(void)` casting works on both stack and heap allocated items.  
If you do this to a stack element, it is nulled, and all references invalidated. You will need to redeclare `x`.
Doing this to a heap element will call `ffree()` under the hood.

Allocating with `heap` calls `fmalloc(sizeof(T))` under the hood. `x` is a pointer.

<a id="freeing-from-the-heap"></a>
## **Freeing from the heap**
IDEKA's standard heap allocator is **incompatible** with C's `malloc` and `free`.

You **must** use `ffree` for anything allocated with `fmalloc`, including `heap` allocations.  
Alternatively you may void cast.

---

<a id="storage-classes-and-qualifiers"></a>
## **Storage Classes and Variable Qualifiers**

A declaration may start with a storage class and may carry qualifiers. Everything is stack allocated unless a storage class says otherwise.

| Keyword | Kind | Meaning |
|---|---|---|
| `stack` | storage class | Stack allocated. This is the default, so `stack int x = 10;` is identical to `int x = 10;` |
| `heap` | storage class | Allocated with `fmalloc(sizeof(T))`. The variable is a pointer to `T`, read it with `*x` and free it with `(void)x;`. See [Heap allocation](#heap-allocation) |
| `global` | storage class | One variable for the whole program, wherever it is declared. See [`global`](#global) |
| `local` | storage class | Confined to its scope. See [`local`](#local) |
| `register` | storage class | A hint that the variable should live in a CPU register. It is a hint and is not enforced |
| `singinit` | storage class | Initialized once, kept across calls. See [`singinit`](#singleinitialized-variables-with-singinit) |
| `noinit` | initializer | Suppresses zero initialization |
| `const` | qualifier | Cannot be assigned after its initializer |
| `volatile` | qualifier | Every access is performed as written |
| `auto` | type | The type is taken from the initializer |

```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    stack int s = 8;        // same as: int s = 8;
    heap int h = 9;         // h is an int* to heap memory
    register int r = 7;     // hint: keep in a CPU register
    int n = noinit;         // not zeroed, contents indeterminate
    const int c = 10;       // cannot be assigned after this line
    volatile int v = 1;     // every access is performed
    auto a = 42;            // type comes from the initializer

    n = 4;
    v = 2;
    println(f"{s} {*h} {r} {n} {c} {v} {a}");   // 8 9 7 4 10 2 42

    (void)h;                // free the heap allocation
    -> 0;
};
```

<a id="global"></a>
### **`global`**

`global` declares a variable at global scope regardless of where the declaration appears. A `global` declared inside a function is one variable shared by every call and every function, not a new variable per call. Unlike [`singinit`](#singleinitialized-variables-with-singinit), it is visible program-wide and not only to its own function. Like any global it starts at zero when it has no initializer.
```
global int counter;
```

<a id="local"></a>
### **`local`**

`local` explicitly marks a variable as local to its scope. A `local` variable cannot escape: returning it, or passing it to a function, is a compile error.
```
local int x = 25;
-> x;                               // error: local variable 'x' cannot leave its scope via return
take(x);                            // error: local variable 'x' cannot leave its scope via function call
```

```
#import <standard.idk>;

using standard::io::console;

def bump() -> int
{
    global int counter;         // one variable for the whole program, even though it is declared here
    counter++;
    -> counter;
};

def main() -> int
{
    local int x = 25;           // may not be returned or passed to a function
    bump();
    bump();
    println(f"counter={bump()} x={x}");     // counter=3 x=25
    -> 0;
};
```

<a id="noinit"></a>
### **`noinit`**

A variable declared without an initializer is zeroed. `= noinit` suppresses that: no store is emitted and the contents are indeterminate until you assign to the variable.
```
int x = noinit;                     // not zeroed
x = 4;                              // now it has a value
```

`noinit` is also valid as the `else` branch of a conditional initializer, which leaves the variable uninitialized when the condition fails:
```
int z = y if (y > 5) else noinit;
```

<a id="const"></a>
### **`const`**

A `const` variable cannot be assigned after its initializer. Assigning to it is a compile error.
```
const int x = 10;
x = 11;                             // error: assign to const
```

On pointers the position of `const` decides what is constant:
```
const int*  px;                     // pointer to const int: px can be repointed, *px cannot be written
const* int* px;                     // const pointer to int: px cannot be repointed, *px can be written
```

<a id="volatile-variables"></a>
### **`volatile` variables**

A `volatile` variable is read and written exactly where the source says, so the optimizer may not remove, merge or reorder the accesses. Use it for memory-mapped hardware registers and for any value that changes outside the compiler's view.
```
volatile int status = 0;
```

`volatile` has two other uses: [volatile functions](#volatile-functions) and [`volatile asm`](#volatile-asm).

<a id="auto"></a>
### **`auto`**

`auto` infers the variable's type from its initializer and coerces it to the smallest width type that holds the value. After that the variable has that fixed type, exactly as if you had written it out. `auto x = 5;` makes `x` a `char`.
```
auto a = 42;
auto s = "Hello\0";
```

An initializer is required, since it is the only source of the type. An explicit type states your intent and is preferred whenever the width matters.

---

<a id="structs"></a>
## **Structs**

Prototype / forward declaration: `struct myStruct;`  
Definition: `struct myStruct {int x,y,z;};`  
Instance: `myStruct newStruct;`  
Instance with assignment: `myStruct newStruct {x = 10, y = 20, z = -5};`  
Member access: `newStruct.x;`

Structs are packed and have no padding naturally. There is no way to change this.  
You set up padding with alignment in your data types.  
Members of structs are aligned and tightly packed according to their width unless the types have specific alignment.  
Structs are non-executable, and therefore cannot contain functions or objects.  
Placing a for, do/while, if/elif/else, try/catch, or any executable statements other than variable declarations will result in a compilation error.

Example:

```
struct xyzStruct
{
    int x,y,z;
};

struct newStruct
{
    xyzStruct myStruct {x = 1, y = 1, z = 1};              // structs can contain structs
};
```

Structs are non-executable.  
Structs cannot contain functions, or objects. This includes prototypes and definitions. Pointers are ok, including function pointers.  

Structs support composition via prepending and appending other structs. Example:
```
struct Header
{
    data{16} sig;
    data{32} filesize, reserved, dataoffset;
};

struct InfoHeader
{
    data{32} size, width, height;
    data{16} planes, bitsperpixel;
    data{32} compression, imagesize, xpixelsperm, ypixelsperm, colorsused, importantcolors;
};

struct ExtraData
{
    byte[64] author;
};

struct BMP : Header, InfoHeader
{
    // More bitmap fields
} : ExtraData;
```

<a id="c-compatible-structs"></a>
### C Compatible Structs
If you need a C-compatible struct, you can use `cstruct` which follows standard padding and alignment rules that you would expect when handling C code.
```
cstruct
{
    int x;
    long z;
};
```

<a id="block-initialization-with"></a>
### Block initialization with `{}`
```
noopstr[3] test =
[
    "String 1", // this is a list of items, not assignment statements
    "string 2",
    "string 3!"
];
```

<a id="block-assignment"></a>
### Block assignment
Below is an example snippet from the standard library in `runtime\allocators.idk` around line 415. If the object[at this index] is a struct, you can do block assignment instead of writing `new_tbl[rm_hole]` 4 times.
```
new_tbl[rm_hole]
{
    .key  = new_tbl[rm_next].key;
    .size = new_tbl[rm_next].size;
    .kind = new_tbl[rm_next].kind;
    .slab = new_tbl[rm_next].slab;
};
```

<a id="struct-recast-with-from"></a>
### **Struct recast with `from`**
`from` reinterprets an existing value's bytes as a struct, without copying. It's the
struct-typed counterpart to casting a byte array into an integer - useful for parsing a buffer
into a structured view in place rather than building the struct field by field.

```
struct Header
{
    data{16} sig;
    data{32} filesize;
};

byte[6] buf = [0x42, 0x4D, 0x00, 0x01, 0x02, 0x03];

Header h from buf;
// h.sig == 0x424D, h.filesize == 0x00010203
// `buf` is no longer usable after this point.
```

The right-hand side of `from` may be a plain identifier (an array or other addressable variable)
or an array slice (`buf[a:b]`). When the source is a slice, the compiler builds the struct view
directly over the original buffer starting at the slice's offset - there is no intermediate copy
of the sliced range.

The total size of the source must match the struct's total byte size; a mismatch is a
compile-time error, the same as casting one struct type to another of a different size.

**By default, `from` consumes its source.** After the recast, the original identifier is removed
from scope - referencing it again is a compile-time error. This mirrors the ownership-transfer
behavior of the `~` tie operator: once the bytes are viewed as the new struct type, the old name
for them is gone, so there's exactly one live name pointing at that memory.

To keep the source usable after the recast, append `!` to the source expression:

```
Header h from buf!;   // buf is still valid and usable after this line
```

```
// Recasting directly from a slice - no copy, h aliases buf[2:6]
Header h from buf[2:6];
```

---

<a id="dictionaries"></a>
## **Dictionaries**

Definition: `dict{KeyType:ValueType} myDict`  

Dictionaries keys and values can be any types except objects.

Instance with initializer:
```
dict{"":""} myDict
{
    "Hello": "World!",
    "hey": "you"
};
```

Access: `myDict["Hello"]`  
Merge: `dict{"":""} merged = myDict + myDict2;`

Dictionaries are key-value stores with a homogeneous key type and homogeneous value type declared in the `dict{K:V}` type specifier.
```
dict{"":""} greetings
{
    "en": "Hello",
    "es": "Hola",
    "jp": "Konnichiwa"
};

println(greetings["en"]); // Hello
```

Dictionaries can be passed to and returned from functions using the templated `dict{T:U}` type:
```
def foo<T,U>(dict{T:U} d) -> dict{T:U} -> d;
```

Dictionaries can be merged with `+`:
```
dict{"":""} a { "x": "1" };
dict{"":""} b { "y": "2" };
dict{"":""} c = a + b;
```

Keys and values can be strings, integers, booleans, or any other non-object type. Reading is by key with `[key]`, and a `d{}` literal can be indexed on the spot:

```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    dict{"":""} g { "en": "Hello", "es": "Hola" };
    println(g["es"]);                                   // Hola

    dict{int:int} sq { 1: 1, 2: 4, 3: 9 };
    println(f"{sq[3]}");                                // 9

    byte* s = d{true:"Logged In", false:"Guest"}[true];
    println(s);                                         // Logged In
    -> 0;
};
```

<a id="inline-dict-literals-with-d"></a>
### Inline dict literals with `d{}`

A `d{}` expression creates an anonymous dict inline without declaring a named variable. The result can be immediately accessed with `[key]`:

`byte* status = d{true:"Logged In", false:"Guest"}[a.logged_in];`

When all keys and values are compile-time constants, the entire expression folds at compile time and is baked directly into the binary with no runtime cost.
```
// Compile-time constant -- no runtime dict lookup
byte* msg = d{///some computed dictionary///}[///some computed result index///];
```

The `[key]` access on a `d{}` expression is handled by the existing array access postfix, so the inline dict participates naturally in any expression context.

---

<a id="functions"></a>
## **Functions**

Functions are where everything happens in your programs at runtime. You cannot define a function within a function. They must be module, namespace, object, or top level. The compiler performs dead code elimination (DCE) after parsing and before any subsequent passes like type checking which reduces the overall work the later passes have to perform.

<a id="prototype-functions"></a>
### Prototypes:
```
// Single declaration
def name(parameters) -> void;

// Multi-declaration
def name(int) -> bool,
    name(float) -> void,
    name(char*) -> int;   // Can prototype multiple functions at once, comma separated signatures.
```
Prototype signatures do not need a variable name, only types like `def foo(int,int,void*)->bool;`

Signature:
```
calling_convention name (parameters) -> return_type
{
    return return_value;
};
```

Example:
```
cdecl myAdd(int x, int y) -> int
{
    return x + y;
};
```
Definitions require a variable name.

Overloading (same name, different parameters and/or return types) example:
```
def myAdd(int x, int y) -> int
{
    return x + y;
};

def myAdd(float x, float y) -> float
{
    return x + y;
};
```

**How an overload is chosen at a call site:**
1. **Filter by argument count.** Only overloads whose parameter count matches the call's
   argument count are considered.
2. **Prefer an exact type match.** Among the count-matching candidates, the compiler looks for
   one whose parameter types are an exact match to the arguments' actual types, in declaration
   order.
3. **Otherwise, fall back to the first count-matching overload declared**, and adapt the
   arguments to fit its parameter types rather than treating the mismatch as an error.

This means overload selection is driven by argument count first and exact type match second; it
does not attempt the kind of best-match ranking among multiple inexact candidates that C++ does.
If none of the overloads for a given arity match exactly, you get whichever one was declared
first, with its arguments coerced to fit - so when overloading on type for the same arity
actually matters, declaration order matters too.

**Argument coercion at call sites.** Once an overload is selected, arguments that don't already
match the parameter types exactly are adapted automatically:
- **`void*` is a universal pointer type at call boundaries.** Passing any pointer where a `void*`
  parameter is expected bitcasts automatically (decaying through an array-to-pointer step first
  if needed), and passing a `void*` argument where a concrete pointer type is expected does the
  reverse. Neither direction requires an explicit cast at the call site.
- **Arrays decay to pointers automatically** when passed to a parameter declared as a pointer to
  the array's element type - you can pass an `int[8]` directly where an `int*` parameter is
  expected.
- **Integer width mismatches are adjusted, not rejected.** Passing a narrower or wider integer
  than the parameter declares truncates or extends it to fit (sign- or zero-extending based on
  the argument's known signedness). Unlike the array/integer packing casts described under
  "Casting", there is no "sizes must match exactly or it's an error" rule for ordinary function
  arguments - a call site adapts silently, because passing a value into a parameter is about
  *conveying* a value, not *reinterpreting* a fixed memory layout the way an explicit pack/unpack
  cast is.

Built-in *operator* overloads (see "Custom infix operators and overloading") follow a stricter
rule than ordinary functions: an operator overload is only used when its parameter types are an
exact match for the operands. There is no fall-back-and-coerce step for operators - if nothing
matches exactly, the native operation runs instead, since silently falling back to the wrong
user-defined overload for a built-in symbol would be far more surprising than just doing the
default thing.

<a id="shorthand-functions"></a>
### **Shorthand Functions**

First, it is good to know that the return arrow itself `->` can take the place of the `return` keyword.
Example:
```
def foo(int x) -> int
{
    -> x / 2;
};
```
It should also be known that `def` does not mean define but actually means default, and is located in the [calling convention](#calling-conventions) position.  
Because of this, `def` can be omitted:
```
foo(int x) -> int
{
    -> x / 2;
};
```

This function if written on one line would look like this (and kind of ugly):  
`foo(int x) -> int { -> x / 2; };`

If a function is return-only and has no other statements but that one, it can be reduced.
IDEKA already has a lot of semicolons, and braces. Like an `if` that has one statement, we can eliminate the braces and write:  
`foo(int x) -> int -> x / 2;`

This creates a very nice, almost mathematical-looking line of code.

---

<a id="istrings-and-fstrings"></a>
### **i-Strings and f-Strings**

**f-string Example**
```
#import <standard.idk>;

using standard::io::console,
      standard::strings;

def main() -> int
{
    string h = "Hello";
    string w = "World!";
    print(f"{h} {w}");
    return 0;
};
```
Result:
`Hello World!`

**i-string Example**  
The brackets are replaced with the results of the statements in order respective to the statements' position in the statement array in i-strings.  
This allows you to write clean interpolated strings without strange formatting. It keeps code out of the string making them easier to read.  
```
#import <standard.idk>; // imports types.idk

using standard::io::console;

def bar() -> noopstr { return "World"; };    // We get the non-OOP string type from the types library

def main() -> int
{
    println(i"Hello {} {}" : {bar() + "!"; "test";});

    x = i"Bar {}":{bar()};     // "Bar World!"

    noopstr a = "Hello", b = "World!",
            c = f"{a} {b}";    // "Hello World!"

    println(c);

    return 0;
};
```
Result:
`Hello World!`

---

<a id="enumerated-lists"></a>
## **Enumerated Lists**

Definition: `enum myEnum {val1, val2, val3, val4, ...};`  
Instance: `myEnum newEnum;`
Member access: `newEnum.val1;`

Enumerated lists are type `int` by default. Each item in an enumerated list has an associated ordinality if no value is set. Imagine we want to name index values so we don't have to remember the indexes themselves.

```
enum Skills
{
    FIREBOLT,    // 0
    ICE_SHARD,   // 1
    THUNDERSTORM // 2
    //...
    // 999
};
```

Now say we need something more specific, like named pointers. We can't use `int` on a 64 bit system to store a 64 bit address, so we use a typed enum by putting a type before the `enum` keyword:
```
u64 enum PointerMap
{
    DedupSchedule   = 0xDEADBEEFCAFEFOOD,
    ReallocEntities = 0xFFFF00000037EADC,
    _Function3      = 0xF000000000000001,
    //...
    //
};
```

Then we can create a function pointer to that function:
```
PointerMap pm;

def foo() -> void = (@)pm.DedupSchedule; // (@) treats the value as an address

foo();
```

---

<a id="unions"></a>
## **Unions**

Prototype: `union myUnion;`  
Definition: `union myUnion {int iVal; float fVal;};`  
Insance: `myUnion newUnion;`  
Instance with assignment: `myUnion newUnion {iVal = 10};`  
Member access: `newUnion.iVal;`

Unions are similar to structs, the difference is only one of its members can be initialized at any time.  
Initializing another member changes the actively initialized member.  
Attempting to access an uninitialized member results in garbage data for that member.

A union must have at least 2 members. A union with a single member is just that member, so it is a compile error:
```
union U
{
    int x;   // error: a union needs at least 2 members
};
```
Members of the same type can share one declaration, each name being its own member: `int x, y, z;` declares three members.

Example:

```
union myUnion
{
    int iVal;
    float fVal;
};

myUnion u {iVal = 10};

def main() -> int
{
    u.iVal = 10;   // iVal is the active member
    u.fVal = 3.14; // iVal overwritten by fVal in memory
};
```

<a id="switching"></a>
## **Switching**
`switch` is static, value-based, and non-flexible. Switch statements are for speed.
```
switch (e)
{
    case (0)
    {
        // Do something
    }
    case (1)
    {
        // Another thing
    }
    default
    {
        // Something else
    };
};
```

If a case contains only one statement, the braces can be omitted, similar to a single-statement `if`.

- Every switch is a jump table.
There are no exceptions. A switch is never lowered to a chain of comparisons, never to a binary search, and a switch with one case is still a table. Case values form a table over their range and the holes go to `default`. A range too wide for one table is split into nested tables that each index by one byte of the value, which is still a table dispatch. The same holds on x86-64, ARM64 and in the IDKVM.
- Every case label must be a constant integer.
A switch that cannot be a jump table is a compile error: a case label that is not a constant integer, a switch on a string, and a `switch (typeof(...))` with a case that is not a `typeof`. Use `if` / `elif`, or a [dictionary](#dictionaries), for those.

- Switch bodies are never optimized away.  
DCE never removes code inside a `switch` body. This is not a conservative optimization setting you can turn off. It follows from how IDEKA values work. In IDEKA, a literal is a stack object with an address. `switch (5)` does not branch on the compile-time constant 5; it branches on whatever currently occupies the stack slot holding 5. The address of that slot can be taken with `@`, passed to a function, handed to another thread, and written through. Once anything else can reach that address, the value at the slot is no longer known to the compiler, regardless of what it was initialized to. Constant-folding a `switch` operand would therefore be unsound under IDEKA's pointer model, not merely aggressive. A `switch` body is a DCE root for the same reason volatile memory is: something outside the compiler's model may have written to the operand. The optimizer cannot prove a `case` is unreachable, so it does not pretend to.

<a id="tagged-unions"></a>
### **Tagged unions**
[Switch](#switching) is exhaustive for tagged unions.

A tagged union has exactly one member per element of its tag enum. The union dictates the enum, so the enum has to match the union and the compiler never adds or drops members to fit it. A count that differs in either direction is a compile error.
```
enum E { RED, GREEN, BLUE };

union Bad
{
    int x;           // error: 1 member, but E has 3 elements
} # E;

union Good
{
    int x, y, z;     // 1 member per enum element
} # E;
```

```
#import <standard.idk>;

using standard::io::console;

enum ErrorUnionEnum
{
    INT_ACTIVE,
    LONG_ACTIVE,
    BOOL_ACTIVE,
    CHAR_ACTIVE,
    FLOAT_ACTIVE,
    DOUBLE_ACTIVE   
};

union ErrorUnion
{
    int  iRval;
    long lRval;
    bool bRval;
    char cRval;
    float fRval;
    double dRval;
} # ErrorUnionEnum; // # is the 'tag' operator


def foo() -> ErrorUnion
{
    ErrorUnion err;

    err.bRval = false; // Set bool to active element, tag becomes BOOL_ACTIVE automatically

    return err;
};


def main() -> int
{
    ErrorUnion e = foo();

    switch (e.#)
    {
        case (ErrorUnionEnum.INT_ACTIVE) -> print("Integer active in error union!\n");

        case (ErrorUnionEnum.LONG_ACTIVE) -> print("Long active in error union!\n");

        case (ErrorUnionEnum.BOOL_ACTIVE) -> print("Bool active in error union!\n");

        case (ErrorUnionEnum.CHAR_ACTIVE) -> print("Char active in error union!\n");

        case (ErrorUnionEnum.FLOAT_ACTIVE) -> print("Float active in error union!\n");

        case (ErrorUnionEnum.DOUBLE_ACTIVE) -> print("Double active in error union!\n");
    };

    return 0;
};
```

---

<a id="Control Flow"></a>
# Control Flow

<a id="logic-with-ifelifelse"></a>
## **Logic with if/elif/else**
```
if (condition1)
{
    doThis();
}
elif (condition2)      // You can also use `else if`
{
    doThat();
}
else if (condition 3)  // Equivalent to `elif`
{
    doAnythingElse();
}
else
{
    doThings();
};
```

You can also do `if` expressions:
```
int x = 0;
int y = x if (x > 5) else noinit;
```

You can also use `if` expressions in the following manner:
```
#import <standard.idk>;

using standard::io::console;

foo() -> int
{
    return 10;
};

main() -> int
{
    int* px @= 5;  // Take value of the integer literal 5 on the stack at runtime.

    print(foo()) if (px); // if (pointer) is a validity check, true if pointer not null

    -> 0;
};
```
You may also use groups of statements in a block before an if:
```
#import <standard.idk>;

using standard::io::console;

foo() -> int
{
    print("Hello");
};
bar() -> void
{
    print(" World!");
};

main() -> int
{
    { foo(); bar(); } if (true);

    -> 0;
};
```

Ternary logic with the standard ternary `?:`:
```
#import <standard.idk>;

using standard::io::console;

main() -> int
{
    int x = 0,
        y = 5;

    int z = x < y ? y : 0; // if x < y then y else 0

    if (z is 5)
    {
        print("Success!");
    };
    -> 0;
};
```

Ternary assignment `?=` (if LHS is null):
```
#import <standard.idk>;

using standard::io::console;

main() -> int
{
    int x = 10,
        y;

    x ?= 50; // x = 50 if x == 0
    y ?= x;  // y =  x if y == 0

    if (x == y) { println("Success!"); };

    -> 0;
};
```

Null coalesce `??` operator (result is RHS if LHS is null):
```
#import <standard.idk>;

using standard::io::console;

main() -> int
{
    int x = 0,
        y = 5;

    int z = y ?? 20; // result 20 if y is null

    if (z is 5)
    {
        print("Success!");
    };
    -> 0;
};
```

Not null `!?` operator (boolean unary postfix - is LHS not null):
```
#import <standard.idk>;

using standard::io::console;

main() -> int
{
    int* px;
    int* py @= px;

    if (px!?) { println("px may be live!"); };

    if (py!?) { println("py is definitely live!"); };

    -> 0;
};
```

<a id="loops"></a>
## **Loops**

### For Loops
```
for (x in y)                     // Array iteration
{
    // ... code ...
};
```

```
for (int c = 0; c < 10; c++)     // init ; cond ; expr
{
    // ... code ...
};
```

### A "forever" `for` loop:  
`for (;;) {};`

### `do` loops:
```
do
{
    // some code;
};
```

### `do`-`while` loops:
```
do
{
    y[i--] = void;     // Nulled out of array
}
while (x in y & i > 0);
```

### `while` loops
```
while (condition)
{
    // ... code ...
};
```

### Infinite `while` loops:
```
while (true)
{
    // ...
};

while (1)
{
    // ...
};
```

### `switch` loops:
```
#import <standard.idk>;

using standard::io::console;

byte*[] words = ["Hello", "World"];

main() -> int
{
    switch (x in words)
    {
        case ("Hello")
        {
            println("Is this thing on?");
        }
        case ("World")
        {
            println("No man is an island.");
        }
        default {};
    };
    -> 0;
};
```


<a id="recursion"></a>
### Recursion:
```
def rsub(int x, int y) -> int
{
    switch (x == 0 | y == 0)
    {
    };

    rsub(--x,--y);
};
```

<a id="strict-recursion-with"></a>
### Strict Recursion with `<~`:
Functions that have the recurse return operator will always return to themselves. Their stack frame never grows because they become tail calls, and get optimized as such.
```
#import <standard.idk>;

using standard::io::console;

noopstr m1 = "[recurse ",
        m2 = "]";

def recurse1(int x) <~ int
{
    singinit int y;
    print(m1); print(y); println(m2);
    return ++y;
};


def recurse2() <~ void
{
    singinit int z;
    print(m1); print(++z); println(m2);
};


def main() -> int
{
    recurse2(); // Step into tail function
    return 0;
};
```

#### Error returns in `<~` functions

A `<~` function may have a dual return type, `T ^| E`. A function with no parameters or with a single parameter has exactly one thing to take in, so its single parameter is the dual value itself, written as the dual type followed by the two names, success first:
```
def count(int ^| bool i, b) <~ int ^| bool
{
    if (b!?) { escape done(); };   // entered through an error return: leave
    println(i);
    if (i >= 3) { error -> true; };
    return i + 1;
};
```
- `i` is the success half and `b` the error half of the value the function was entered with. `b!?` tests the error half the way it does after `T ^| E ok, err = f();`.
- `return v;` re-enters the function with `v` as the success half, and `error -> e;` re-enters it with `e` as the error half. An error return acts like `return`: the function is entered again, it does not hand the error to a caller.
- The type before `^|` equals the return type before `^|`, and likewise after it. The parameter and the return type must be dual together.
- The dual parameter form is only valid as the single parameter of a `<~` function.
- A call passes a plain value as the success half, `count(0);`, or a dual value as it is, `count(f());`.
- `escape` leaves the function with the result of its call, so for a dual return type the called function returns the same dual type.

<a id="escaping-strict-recursion-with-escape"></a>
### **Escaping strict recursion with `escape`**
`escape` can only be used inside a strictly-recursive function defined with a recurse arrow `<~`. Example:
```
def recurse2() <~ void
{
    if (!entered_flag) {entered_flag = true;};
    singinit int z;
    print(m1); print(++z); println(m2);
    if (z >= 10) { escape main(); }; // or any other function
};
```

<a id="singleinitialized-variables-with-singinit"></a>
### **Single-initialized variables with `singinit`**
A `singinit` variable is declared inside a function but is not re-created on each call. It is initialized once, and the same variable, with whatever value it holds, is used by every later call. With no initializer it starts at zero.
```
singinit int count;                 // starts at 0, survives across calls
singinit int n = 10;                // initializer runs once
```

Since it is not allocated again, `singinit` is the way to keep a variable inside a loop body or a hot function without the in-loop allocation warning.

```
#import <standard.idk>;

using standard::io::console;

def hits() -> int
{
    singinit int n = 10;    // initialized once, on the first call only
    n += 1;
    -> n;
};

def main() -> int
{
    hits();
    hits();
    println(f"hits={hits()}");        // hits=13
    -> 0;
};
```

```
#import <standard.idk>;

using standard::io::console;

def foo() -> void
{
    singinit int x;
    x += 1;
    print(x); print();
};

def call(int y) -> void
{
    if (y == 0) { return; };
    foo();
    call(--y);
};

def main() -> int
{
    call(10);
    return 0;
};
```

<a id="goto-and-label"></a>
## **`goto` and `label`**

`label name:` marks a position in a function. `goto name;` transfers execution to it.

- The label is local to the function that declares it.
- A `goto` may name a label declared later in the function (forward) or earlier (backward).
- A `goto` to a label that does not exist is a compile error.
- A label may be declared inside a loop body.

```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    int total = 0;
    for (int i = 0; i < 3; i++)
    {
        for (int j = 0; j < 3; j++)
        {
            if (j == 1) { continue; };      // next iteration of the inner loop
            if (i == 2) { goto done; };     // leave both loops
            total += 1;
        };
    };

    label done:                             // forward reference is fine
    println(f"total={total}");              // total=4
    -> 0;
};
```

A backward `goto` makes a loop:
```
int i = 0;
label top:
i++;
if (i < 3) { goto top; };
```

Named `comptime` blocks can also be targets of `goto`, see [Named blocks, `goto` and scope](#comptime-named-scope). A `goto` whose target is neither a label of the function nor a visible named block is a compile error.

<a id="jump"></a>
## **`jump`**

`jump expr;` sets execution to the address `expr`. It is not a call: no return address is pushed, and control does not come back to the statement after it.

The operand is any expression that yields an address:
```
jump fp;                            // a function pointer
jump @target;                       // the address of a function
jump addr;                          // any integer is treated as an address
```

Jumping to an address that holds no executable memory crashes the program. Use `goto` to move to a `label` inside the current function, and `jump` when the destination is an address.

```
#import <standard.idk>;

using standard::io::console;

def target() -> void
{
    println("reached target\0");
    exit(0);
};

def main() -> int
{
    def{}* fp() -> void = @target;
    jump fp;                    // execution continues at target, nothing returns here
    println("never printed\0");
    -> 0;
};
```

And with an integer address:

```
#import <standard.idk>;

using standard::io::console;

def target() -> void
{
    println("reached\0");
    exit(0);
};

def main() -> int
{
    ulong addr = (ulong)@target;
    jump addr;                  // any integer is treated as an address
    -> 1;
};
```

<a id="break-and-continue"></a>
## **`break` and `continue`**

`break;` leaves the nearest enclosing loop. `continue;` skips the rest of the current iteration and moves to the next one. Both apply to loops only. Inside a `switch` that is itself inside a loop they act on the loop, not on the `switch`. Outside of any loop, `break` is a compile error.

```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    for (int j = 0; j < 10; j++)
    {
        if (j == 2) { continue; };          // skip 2
        if (j == 5) { break; };             // stop the loop at 5
        println(f"j={j}");                  // j=0 j=1 j=3 j=4
    };
    -> 0;
};
```

For their behavior across nested loops see [Nested Loops with Break/Continue](#nested-loops-with-breakcontinue).

<a id="return-and-noreturn"></a>
## **`return` and `noreturn`**

`return expr;` and `-> expr;` are the same statement. In a function that returns `void`, leave the expression out or use `void`:
```
def a() -> void { return; };
def b() -> void { ->; };
def c() -> void { return void; };
```

In a strictly recursive function (`<~`) every `return` re-enters the function, see [Recursion](#recursion).

`noreturn;` marks a point that execution can never reach. It lowers to the backend's `unreachable` instruction, so the optimizer may assume nothing follows it. Place it after a call that never returns, an unconditional `jump`, or an infinite loop. Reaching a `noreturn` at run time is undefined behavior.

```
#import <standard.idk>;

using standard::io::console;

def die() -> void
{
    println("fatal\0");
    exit(1);
    noreturn;                   // exit() never comes back, nothing follows
};

def main() -> int
{
    die();
    -> 0;
};
```

<a id="memory-layout-and-alignment-tricks"></a>
## **Memory Layout and Alignment Tricks**

<a id="classic-bitfield-manipulation"></a>
### Classic Bit-Field Manipulation
```
// 13-bit signed value, 16-bit aligned
signed data{13:16} as strange13;

strange13 value = 0x0FFF;  // Max positive value for 13 bits
print(value);              // 4095

value = 0x1000;            // Sign bit set (bit 12)
print(value);              // -4096 (two's complement)

// Extract specific bit ranges
u32 packed = 0x12345678;

// The Classic Way
def extract_bits(uint32 value, int start, int length) -> uint32
{
    uint32 mask = ((1 << length) - 1) << start;
    return (value & mask) >> start;
};

uint32 nibble0 = extract_bits(packed, 0, 4);   // 0x8
uint32 nibble3 = extract_bits(packed, 12, 4);  // 0x5
uint32 byte1 = extract_bits(packed, 8, 8);     // 0x56
```

<a id="advanced-data-manipulation-techniques"></a>
### **Shrinking Bitwise Shift & Mask Operations**
**C**:
```C
len_block[0]  = (byte)((aad_bits    >> 56) & 0xFF);
len_block[1]  = (byte)((aad_bits    >> 48) & 0xFF);
len_block[2]  = (byte)((aad_bits    >> 40) & 0xFF);
len_block[3]  = (byte)((aad_bits    >> 32) & 0xFF);
len_block[4]  = (byte)((aad_bits    >> 24) & 0xFF);
len_block[5]  = (byte)((aad_bits    >> 16) & 0xFF);
len_block[6]  = (byte)((aad_bits    >>  8) & 0xFF);
len_block[7]  = (byte)( aad_bits           & 0xFF);
len_block[8]  = (byte)((cipher_bits >> 56) & 0xFF);
len_block[9]  = (byte)((cipher_bits >> 48) & 0xFF);
len_block[10] = (byte)((cipher_bits >> 40) & 0xFF);
len_block[11] = (byte)((cipher_bits >> 32) & 0xFF);
len_block[12] = (byte)((cipher_bits >> 24) & 0xFF);
len_block[13] = (byte)((cipher_bits >> 16) & 0xFF);
len_block[14] = (byte)((cipher_bits >>  8) & 0xFF);
len_block[15] = (byte)( cipher_bits        & 0xFF);
```

**IDEKA Equivalent:**
```idk
len_block[0..7]  = (byte[8])(u64)aad_bits;
len_block[8..15] = (byte[8])(u64)cipher_bits;
```



<a id="reworking-a-loop"></a>
### **Reworking a loop**
**C:**
```
for (i = 0; i < 4; i++)
{
    hash[i] = (byte)((ctx.state[0] >> (24 - i * 8)) & 0xFF);
    hash[i + 4] = (byte)((ctx.state[1] >> (24 - i * 8)) & 0xFF);
    hash[i + 8] = (byte)((ctx.state[2] >> (24 - i * 8)) & 0xFF);
    hash[i + 12] = (byte)((ctx.state[3] >> (24 - i * 8)) & 0xFF);
    hash[i + 16] = (byte)((ctx.state[4] >> (24 - i * 8)) & 0xFF);
    hash[i + 20] = (byte)((ctx.state[5] >> (24 - i * 8)) & 0xFF);
    hash[i + 24] = (byte)((ctx.state[6] >> (24 - i * 8)) & 0xFF);
    hash[i + 28] = (byte)((ctx.state[7] >> (24 - i * 8)) & 0xFF);
};
```
**IDEKA Equivalent:**
```idk
hash[0..3]   = (byte[4])(be32)ctx.state[0];
hash[4..7]   = (byte[4])(be32)ctx.state[1];
hash[8..11]  = (byte[4])(be32)ctx.state[2];
hash[12..15] = (byte[4])(be32)ctx.state[3];
hash[16..19] = (byte[4])(be32)ctx.state[4];
hash[20..23] = (byte[4])(be32)ctx.state[5];
hash[24..27] = (byte[4])(be32)ctx.state[6];
hash[28..31] = (byte[4])(be32)ctx.state[7];
```
**If you wanna get really slick:**
```idk
hash[0..31] = (byte[32])(be32)ctx.state[0..7];
```

<a id="bit-slices"></a>
### **Bit Slices**
The bit-slice operator is a double backtick, **\`\`**, addresses individual bits of a value using one consistent
numbering scheme: **bit 0 is the most significant bit of the entire value, and bit numbers
increase moving toward the least significant bit.** This numbering runs across the whole
source - for a struct, it continues across field boundaries in declaration order, exactly as if
the struct's fields had been concatenated into one big-endian buffer. Because struct members
are packed tightly with no padding between them (see "Structs"), bit numbering never has to skip
over hidden padding bits when it crosses from one member into the next - member N's last bit is
immediately followed by member N+1's first bit.

A slice written with the start index greater than the end index (as in the example below) reads
the same bit range but reverses the order of the bits in the result. Bit slices may span up to
the full width of a native integer type (8 through 64 bits).

Bit slices are distinct from array slices: `x[a:b]` selects elements of an array by index, while `` x[a``b] `` selects bits of a value.
```
#import <standard.idk>;

using standard::io::console;

main() -> int
{
    byte x = 55;

    x[0``7] = x[7``0]; // Reverse the bits

    println(int(x)); // 236

    return 0;
};
```

<a id="taking-bit-slices-from-structs"></a>
### ***Taking bit slices from structs***
Bit slicing structs can cross member boundaries, because structs members are packed tightly in memory.  
If a type inside the struct has an alignment greater than its width, there will be padding in the struct.  
Padding from alignment is filled with zeros.
```
#import <standard.idk>;

using standard::io::console;

struct xx { int a, b; };

main() -> int
{
    data{4} as u4;
    xx yy = {5,10};
    u4 a = yy[60``63]; // 10 because 0b1010

    print((int)a);

    return 0;
};
```

<a id="bit-slices-of-bit-slices"></a>
### ***Bit slices of bit slices***
```
#import <standard.idk>;

using standard::io::console;

struct xx { int a, b; };

main() -> int
{
    data{4} as u4;
    data{2} as u2;
    xx yy = {5,10};
    u4 a = yy[60``63]; // 10 because 0b1010
    u2 b = a[0``1];

    print(int(b)); // 2, because 0b10

    return 0;
};
```
Bit-slice results are ordinary integer values of the slice's width, so a bit slice can itself be
the source of another bit slice - there's no special chaining logic, it falls out naturally.

Assigning into a bit slice (` x[a``b] = value;`) replaces just that bit range in place,
leaving every other bit of the target untouched:
```
u32 packed = 0x12345678;
packed[24``31] = 0xFF;   // replace just the lowest byte
// packed == 0x123456FF
```
The assignment target must be a plain variable, and the start/end indices must be compile-time
constants.

<a id="bit-indexing"></a>
### **Bit Indexing**
Let's say you want to mess with individual bits without storing it in a new 1 bit type variable.  
Bit indexing lets you target a specific bit of a value, or even a struct!
```
#import <standard.idk>;

using standard::io::console;

main() -> int
{
        byte b;

        b[`7] = 1;

        print("Success!") if (b == 1);
        -> b[`0];
};
```

<a id="bitwise-iteration"></a>
### **Bit Iteration**
To iterate over the bits of a value or struct, use bitwise iteration. Here's what that looks like:
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    int i = 420691337;

    for (`x in i)  // "for bit x in i"
    {
        print((int)x);  // x is a data{1} type
    };

    -> 0;
};
```
Output:
```
00011001000100110011110110001001
```

This iterates through the bits of `i`, where `x` equals the bit at **i[`current_iteration]**.

<a id="bit-pointers"></a>
### Bit Pointers  
A bit pointer holds the address of a single bit. It is the addressable counterpart to bit indexing: **val[\`n]** reads bit n as a value, while **@val[`n]** produces a pointer to that bit that can be stored, passed, and written through later. The pointee type names the storage the bit lives in, not the width of the read or write - a bit pointer always addresses exactly one bit.

```
type`* iden;      // declare a bit pointer
iden = @val[`n];  // take the address of bit n of val
`*iden;           // read the bit
`*iden = val[`n]; // write a bit value through the pointer
```
<a id="numbering"></a>
#### Numbering:
Bit pointers use the same numbering as bit indexing and bit slicing: bit 0 is the leftmost bit of the value, and numbering increases moving right. Because all reads are left-to-right, bit n means the same thing regardless of the width of the value it lives in - `0x0500` and `0x0005` both number their bits from their leftmost bit, and bit 3 is the fourth bit from the left in either case. This is a read-order convention, not a byte-order one; a single byte has no endianness.

For a struct, numbering continues across member boundaries in declaration order, exactly as it does for bit slicing. Members are packed tightly with no padding, so member `N's` last bit is immediately followed by member `N+1`'s first bit, and a bit pointer can address a bit that sits across a member boundary without any special syntax.

Reading and writing. \`\*iden reads the bit as a `data{1}` value. \`\*iden = v writes the low bit of v to the pointed-to bit, leaving every other bit of the storage untouched. The write is in-place: the storage the pointer was taken from sees the change immediately.

Example:

```
#import <standard.idk>;

def main() -> int
{
    char c = 'C';  // 01000011

    char`* bpc = @c[`6];

    if (`*bpc == 1)
    {
        println("Bit pointer working!");
    };

    `*bpc = 0;

    println(f"{c++}");
    #";
    return 0;
};
```
Output:
```
Bit pointer working!
A
B
```

`'C'` is `01000011`, bit 6 (the seventh bit from the left) is 1. Writing 0 through the pointer turns `'C'` into `'A'` (`01000001`), and the two `c++` statements print `'A'` and `'B'`.

<a id="the-ditto-operator"></a>
## **The Ditto Operator `#"`**
The ditto operator repeats the previous initializer expression in a multi-declarator variable declaration. It is shorthand for writing the same expression again.

```
ulong p0 = alloc_stub_page(),
      p1 = alloc_stub_page(),
      p2 = alloc_stub_page(),
      p3 = alloc_stub_page(),
      p4 = alloc_stub_page(),
      p5 = alloc_stub_page();
```
Is identical to:
```
ulong p0 = alloc_stub_page(),
      p1 = #",
      p2 = #",
      p3 = #",
      p4 = #",
      p5 = #";
```

This works for any initializer expression, including those with side effects:
```
int i;
int x = ++i,   // 1
    y = #",    // 2
    z = #";    // 3
```
Each `#"` produces an independent evaluation of the repeated expression - it is not a reference to the prior variable's value.

`#"` must be followed immediately by `,` or `;` in variable declarations. It is not valid as part of a larger expression (for now).

<a id="repeating-statements-with-ditto"></a>
### **Repeating Statements With Ditto**  
Using `#"` on its own line will repeat the statement previous to it.  
Here's a simple example that should be straightforward enough to understand in all applications. Try not to invent edge cases, they don't exist. If the parser would error, it's not an edge case, it's an error.
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    println("Hello!");
    #";
    return 0;
};
```
Result:
```
Hello!
Hello!
```

---

### **Repeating An Assignment Target With Ditto**

`#" = value;` at the start of a statement repeats the target of the previous assignment statement and assigns a new value to it. The target is copied and evaluated again, so side effects such as `nl++` happen each time.

```
libs[nl++] = "legacy_stdio_definitions.lib\0";
#" = "kernel32.lib\0";
#" = "ucrt.lib\0";
```
Is identical to:
```
libs[nl++] = "legacy_stdio_definitions.lib\0";
libs[nl++] = "kernel32.lib\0";
libs[nl++] = "ucrt.lib\0";
```
The previous statement must be an assignment, or it is a compiler error. This form is only valid at the start of a statement.

---

<a id="parameterized-ditto-in-function-calls"></a>
### **Parameterized Ditto in Function Calls**

`#"` may also appear as a function call argument, where it repeats the argument at the same position from the immediately preceding statement, provided that statement was a call to the same function with the same arity.

```
foo(x, y, z);
foo(y, #", z);   // identical to foo(y, y, z)
```

Each `#"` is replaced by a copy of the corresponding positional argument from the previous call - independently evaluated, not a reference.

```
foo(x, y, z);
foo(#", #", #");  // identical to foo(x, y, z)
```

The previous statement must satisfy all of the following, or it is a compiler error:

- It must be a function call statement (not an expression like `a + b`, a variable declaration, a control statement, etc.)
- It must be a call to the same function name
- It must have the same number of arguments

```
foo(x, y, z);
bar();
foo(x, #", #");   // error: previous statement was bar, not foo

foo(x, y);
foo(x, #", #");   // error: arity mismatch (2 vs 3)

foo(x, y, z);
a + b;
foo(x, #", #");   // error: previous statement is not a function call
```

Ditto in argument lists always refers to the **previous statement**, not the previous argument. Chaining across multiple calls works naturally:

```
foo(x, y, z);   // prints "1 2 3"
foo(#", #", #"); // prints "1 2 3"
foo(#", #", #"); // prints "1 2 3"
```

Example program:
```
#import <standard.idk>;

using standard::io::console;


def foo(int a, int b, int c) -> void
{
    println(f"{a} {b} {c}");
};

def main() -> int
{
    int i;
    int x = ++i,
        y = #",
        z = #";

    foo(x, y, z);
    foo(y, #", #");
    foo(z, #", #");

    return 0;
};
```
Output:
```
1 2 3
2 2 3
3 2 3
```

<a id="expressionbased-macros-with-macro"></a>
## **Expression-based macros with `macro`**
```
#import <standard.idk>;

using standard::io::console;

macro xyz(a,b,c)
{
    (a + b) ^ c
};

def main() -> int
{
    int x, y, z = 1, 2, 3;

    println(f"xyz(abc) = {xyz(x,y,z)}");

    return 0;
};
```
- The `println` string turns into:
```
println(f"xyz(abc) = {(1 + 2) ^ 3}");
```
Result:
`xyz(abc) = 27`

---

<a id="error-returns"></a>
## **Error Returns**

IDEKA supports dual return-type functions, the most common use case is in error returns.
```
#import <standard.idk>;

using standard::io::console;

struct LogError { /// ... /// };
// LogFile omitted

def Logger(LogFile* lf) -> int ^| LogError // definition, return type is L xor R, either L or R.
{
    if (some_bad_thing_happened)
    {
        // LogError e;
        // set values
        error -> e;
    };

    -> 0;
};

def main() -> int
{
    LogFile lf("/path/to/file.log");
    int ^| LogError result,err = Logger(@lf);

    if (err!?)      { println(err.message); }
    elif (result!?) { println(result); }

    -> 0;
};
```

<a id="the-error-statement"></a>
### The `error` statement

`L ^| R` as a return type means the function returns either an `L` or an `R`, never both. By convention `L` is the normal result and `R` is the error.

- `-> value;` returns `value` as the normal result.
- `error -> value;` returns `value` as the error, and the function exits there.
- The caller binds both halves with `T ^| E result, err = f();` and tests which one is set with the not-null test `!?`. Exactly one of the two is set.

```
#import <standard.idk>;

using standard::io::console;

def checked(int x) -> int ^| int
{
    if (x < 0) { error -> 7; };         // the error side
    -> x * 2;                           // the normal side
};

def main() -> int
{
    int ^| int ok, err = checked(4);
    if (err!?) { println("failed\0"); } elif (ok!?) { println(f"ok={ok}"); };    // ok=8

    int ^| int ok2, err2 = checked(-1);
    if (err2!?) { println(f"err={err2}"); };                                      // err=7
    -> 0;
};
```

---

<a id="chaining-functions"></a>
## **Chaining functions**

The chain operator `<-` is a binary operator, like `A <- B`.
Chaining with `<-` passes the right operand into the function call's param on the LHS.
This only works with single-parameter functions.
```
def foo(int x) -> int
{
    return x / 2;
};

def bar () -> int
{
    return 0xFF;
};

int z = foo() <- bar(); // identical to writing int z = foo(bar());
```

---

<a id="variadic-functions"></a>
## **Variadic functions**
Variadics in IDEKA are very straightforward, and use the `...` elipse operator.  
You can index the elipse operator to yield the arguments passed, example:
```
#import <standard.idk>;

using standard::io::console;

def variadic(...) -> void
{
    print(...[0]); print();
    print(...[1]); print();
    print(...[2]); print();
    print(...[3]); print();
};


def main() -> int
{
    variadic(1,2,3,4);

    return 0;
};
```
Result:
```
1
2
3
4
```

<a id="volatile-functions"></a>
## Volatile Functions
A volatile function is a function that can only be called once. They are self-destructing. On x86_64 the function's machine bytes are overwritten with `INT3`, and `BRK #0` on ARM64. Here's an example from `examples/volatile_func.idk`:
```
///

        Volatile Function Example
        File: examples/volatile_func.idk
        Author: Karac V. Thweatt

        A volatile function can only be called once.
        Calling it a second time is a runtime error.

        Use Cases:
            Security, anti-tamper, & RE defense
            In-memory unpacking / decryption stubs
            Ephemeral key derivation & licensing checks
            Anti-replay & single-shot auth gates
            Reclaiming .text footprint on microcontrollers
            Eliminating ROP gadgets
            Self destructing code for whatever reason

///

#import <standard.idk>;

using standard::io::console;

volatile foo() -> void
{
    println("Hello World!");
};

main() -> int
{
    foo();
    // compiler inserts a call to overwrite foo's machine bytes with 0xCC on x86_64 after calling
    foo(); // now calling debugger trap
    // inserted here as well but unreachable
    ->0;
};
```

<a id="function-pointers"></a>
## Function pointers

A function pointer is declared with `def{}*`, followed by a name, the parameter types, and the return type. Assign a function to it with `@`. A function pointer is called directly by name; it is dereferenced automatically.

```
def{}* p_add(int,int)->int = @add;
def{}* p_sub(int,int)->int = @sub;

print(p_add(0,3)); // 3
print(p_sub(5,2)); // 3
```

Example:
```
#import <standard.idk>;

using standard::io::console;

def foo(int x) -> int
{
    print("Inside foo!\n");
    return 0;   
};


def main() -> int
{
    def{}* pfoo(int)->int = @foo;
    print("Function pointer created.\n");
    print();

    pfoo(0); // Compiler auto dereferences

    return 0;
};
```

<a id="callbacks"></a>
## **Callbacks**
One of a few ways you can set up callbacks:
```
#import <standard.idk>;

using standard::io::console;

def foo() -> void
{
    println("In foo()!");
};

def callback(long x) -> int
{
    def{}* cb()->void = x;
    cb();
    return 0;
};

def main() -> int
{
    callback(long(@foo));
    return 0;
};
```

<a id="inline-functions"></a>
## **Inline Functions**

`inline` asks the compiler to expand a function at its call sites instead of emitting a call. It goes before `def`, or before the name in the bare form. It is a guarantee, and it never changes what the function means.

```
#import <standard.idk>;

using standard::io::console;

inline def sq(int x) -> int { -> x * x; };
inline add(int a, int b) -> int { -> a + b; };      // bare form

def main() -> int
{
    println(f"{sq(6)} {add(2, 3)}");                // 36 5
    -> 0;
};
```

---

<a id="functions-and-contract"></a>
## **Functions and `contract`**
Contracts are compile time function modification.  
They prepend or append the code contained to a function's body.

Pre-contract form puts the contract's statements before the function's code.  
Post-contract form puts the contract's statements before the function's return.

Currently post-contracts insert before all return points, including error returns. There will be an update soon for post-contract return sites.

Contracts are not specifically `assert`-only, they can contain any statement.
They are similar to macros and expand before type checking and semantic analysis.
```
#import <standard.idk>;

using standard::io::console;

contract NonZero
{
    assert(x > 0, "x must be positive");
};

contract rValGT10
{
    assert(x > 10, "x must be greater than 10");
};

def foo(int x) -> int : NonZero
{
    x = x / 2;
    return x;
} : rValGT10;

def main() -> int
{
    int y = foo(30);   // 30 / 2 = 15, passes both contracts

    return 0;
};
```
`foo()` turns into:
```
def foo(int x) -> int
{
    assert(x > 0, "x must be positive");
    x = x / 2;
    assert(x > 10, "x must be greater than 10");
    return x;
};
```
The contracts disappear from the compilation unit after transformation.

---

<a id="contract-binding"></a>
### Contract `# binding`

A contract may declare a **binding** that the compiler enforces at every function that attaches it.
The binding specifies which other contracts must (or must not) appear as pre- or post-contracts on
the same function, and in what order. This lets a contract author express relationships between
contracts and catch misuse at compile time rather than at runtime.

<a id="contract-binding-syntax"></a>
#### Syntax

```
contract Name(params)
{
    // body
} # binding { pre_side : post_side };
```

The binding block is written after the contract body, before the terminating `;`.

**`pre_side`** describes what must or must not appear as a pre-contract on any function that
attaches `Name`:

| Form | Meaning |
|---|---|
| `!` | No pre-contracts are allowed on that function. |
| `this` | `Name` itself must be used as a pre-contract (not post). |
| `OtherContract` | `OtherContract` must also be a pre-contract on the function. |
| `this, OtherContract` | Both requirements apply, in that order. |

**`post_side`** describes what must or must not appear as a post-contract:

| Form | Meaning |
|---|---|
| `!` | No post-contracts are allowed on that function. |
| `this` | `Name` itself must be used as a post-contract (not pre). |
| `A, B` | Both `A` and `B` must be post-contracts, in that order (`,`). |
| `A \| B` | Any subset of `A`, `B` that is present must appear in that order (`\|`). |
| `A & B` | Both `A` and `B` must be post-contracts, in any order (`&`). |
| `!A` | `A` must **not** be a post-contract on the function. |
| `A(2)` | Specifically the two-parameter overload of `A` is required. |

The pre and post sides are separated by `:`.

<a id="contract-binding-examples"></a>
#### Examples

**Require the contract itself to be a pre-contract only (never post):**
```
contract Validated(x)
{
    assert(x != 0, "x must not be zero");
} # binding { this : ! };

// OK -- Validated is pre
def foo(int x) -> int : Validated(x) { return x * 2; };

// ERROR -- Validated is post, binding requires it to be pre
def bar(int x) -> int { return x; } : Validated(x);
```

**Require a companion post-contract whenever this contract is used as pre:**
```
contract CheckInput(x)
{
    assert(x > 0, "input must be positive");
} # binding { this : CheckOutput };

contract CheckOutput
{
    assert(rval > 0, "output must be positive");
};

// OK
def process(int x) -> int : CheckInput(x) { return x + 1; } : CheckOutput;

// ERROR -- CheckOutput is missing
def process2(int x) -> int : CheckInput(x) { return x + 1; };
```

**Forbid any pre-contracts when this contract is used as post:**
```
contract Finalize
{
    cleanup();
} # binding { ! : this };

// OK -- no pre-contracts, Finalize is post
def shutdown() -> void { do_work(); } : Finalize;

// ERROR -- SomeSetup is a pre-contract, binding forbids pre-contracts
def shutdown2() -> void : SomeSetup { do_work(); } : Finalize;
```

**Require two post-contracts in order:**
```
contract Stage1
{
    log("stage 1");
} # binding { this : Stage2, Stage3 };

contract Stage2 { log("stage 2"); };
contract Stage3 { log("stage 3"); };

// OK
def pipeline() -> void : Stage1 { work(); } : Stage2 : Stage3;

// ERROR -- wrong order
def pipeline2() -> void : Stage1 { work(); } : Stage3 : Stage2;
```

<a id="contract-binding-forward-declarations"></a>
#### Forward declarations

Contracts may be forward-declared before their body is defined, including in comma-separated lists:

```
contract A, B(x, y), C;
```

A binding may only be placed on the definition, not the forward declaration.

<a id="contract-binding-compiler-errors"></a>
#### Compiler errors

When a function violates a binding, the compiler emits an error at the function definition naming
the contract whose binding was violated, which side (`pre` or `post`) was violated, and what was
required vs. what was found.

<a id="defining-type-functions"></a>
## **Defining Type Functions**:
IDEKA has the ability to define functions for a given type, allowing `.` call notation on a value or variable of that type.
Inside of a type function `_` is reserved, and acts as the `this` parameter.
```
// noopstr is alias for byte*
noopstr.add_world() -> noopstr
{
    return _ + ", World!";  //  "Hello".add_world() == return "Hello" + ", World!"
};

/// Alternatively, you may use "" - Note this is special for type functions ///
"".add_world() -> ""
{
    return _ + ", World!";
};
```

You can use plain types or pointer types, and named struct types, like so:
```
struct MyStru
{
    // .. members ..
};

MyStru.mystru_func1() -> MyStru
{
    // impl
};
```

You may also use tied ~types:
```
~byte*.sub11() -> ~byte*
{
    return _[0] - 11; // set first char - 11, _ is tied type, no need for explicit move
};
```

You can make literal modifiers as well by using `0` with an appropriate suffix:
```
0.my_int_func() -> int   // 55.my_int_func()
{
    return _;
};

0l.my_long_func() -> long
{
    return _;
};

0d.my_double_func() -> double
{
    return _;
};

struct.my_struct_func() -> struct
{
    // impl for your arbitrary struct func
};
```

<a id="functionless-types"></a>
## Functionless Types

To forbid a type from having functions, you can declare it with `data!` like so:
```
#import <standard.idk>;

using standard::io::console;

data!{32} as u32i;

u32i.foo() -> u32i { return 0u; };

def main() -> int
{
    return 0;
};
```

The compiler will error with:  
`✗ Compilation failed: Type u32i is non-functional (declared with data!) and cannot have type functions defined on it at x:y`

<a id="templates"></a>
## <**Templates**>  
Templates in IDEKA are extremely simple.

There are no keywords for templates, only syntax, and involve only type substitution.  
There is no SFINAE, so templates are not subject to the pitfalls SFINAE allows.  

Templates can be applied to functions, structs, objects, and custom operator definitions.

Here's an example of using a template:
```
#import <standard.idk>;


def foo<T>(T x) -> T
{
    return x;
};


def main() -> int
{
    float y = foo<float>(5.5f);
    int z = foo<int>(3);

    println(y);
    println(z);

    system("pause");
    return 0;
};
```

The compiler can also infer templates at call sites, so you don't end up with a mess of angle brackets:
```
#import <standard.idk>;

using standard::io::console;

struct myStru<T>
{
    T a, b;
};

def foo<T, U>(T a, U b) -> U
{
    return a.a * b;
};

def bar(myStru<int> a, int b) -> int
{
    return foo(a, 3); // inferred from signature via 'a'
};

def main() -> int
{
    myStru<int> ms = {10,20};

    //int w = foo<myStru<int>, int>(ms, 3); // <brackets> at call site

    int x = foo(ms, 3); // inferred locally

    int y = bar(ms, 3);

    println(x == y);
    return 0;
};
```

<a id="template-constraints"></a>
### Template Constraints:
You can add constraints to template parameters on their allowed types like so:
```
<T: int | i32, U: long | i64>
```
The syntax is `Param: type (| type)*` comma separated.

Here's an example:
```
#import <standard.idk>;
 
using standard::io::console;

"".idk<T: "", U: "">(T x, U y) -> ""
{
    return _ + f"{x} {y}";
};

def main() -> int
{
    byte* new = "Hello".idk(",", "World!");
    println(new);
    return 0;
};
```
"new" isn't a keyword in IDEKA, so this is fine.

To set a default type constraint, use `+` before the type like so:
```
<T: +float | int>
```
To enforce no default constraint, use `!+` before your parameter like so:
```
<!+T: float | int>
```
Using `+` on any constraint type when the parameter has no default set with `!+` will throw a compiler error.

<a id="templates-and-type-relationships"></a>
### Templates and Type Relationships
IDEKA allows ways to describe how a type - or pair of types - can behave.

There is a dedicated type relationships operator set specifically to describe relations between types.  
Since all operators are binary, to perform a unary operation, you do `A <op> A`, which is type self-referential.  
All template type relationships operators are distinct and not related to regular operators and cannot be overloaded.

See the [Algebraic Types](https://github.com/kvthweatt/IDEKA/blob/main/docs/algebraic_types.md) documentation for more details on the operators.

To use type relationships expressions, they must be constrained in a set.

Here's the same example using `~=`, the "must be compatible" operator, and the `:{}` set constraint.
```
#import <standard.idk>;
 
using standard::io::console;

"".idk<T: "", U: "", :{T ~= U}>(T x, U y) -> ""
{
    return _ + f"{x} {y}";
};

def main() -> int
{
    byte* new = "Hello".idk(",", "World!");
    println(new);
    return 0;
};
```

You can separate expressions with a comma like:
```
#import <standard.idk>;
 
using standard::io::console;

"".idk<T: "", U: "", :{T ~= U, T !`< U}>(T x, U y) -> ""
{
    return _ + f"{x} {y}";
};

def main() -> int
{
    byte* new = "Hello".idk(",", "World!");
    println(new);
    return 0;
};
```

However, you do not have to comma separate, and can instead write them circularly.  
Circular expressions can be very long, terse, and carry a lot of meaning.  
Example:
```
D !~= B & [A !@ A] !~= C !`< D !-= A
```
This reads as (inner most []):  
- Values of type A cannot have an address taken of them  
- D must be incompatible with B and A  
- B and A must be incompatible with C  
- C and D independently cannot be used in an expression where bit lowering would occur  
- D cannot be used in signed operations with A

There is a similar relationship here, `D !~= A & B !~= C`. This means `D ~= C` by relation, and doesn't need to be explicitly defined.  
This is the type geometry of IDEKA.

This can be hard to see if you do not write your expression with care, because you may intend `D !~= C`. See the following:
```
C !~= D !~= B & [A !@ A] !~= C !`< D !-= A
```

Just place the relationship in an open position.

No one wants to see that long expression in their template definition, that's why `constraint` exists.  
`constraint` creates named, generic and parameterized relational expression sets that can be used with a template like so:
```
#import <standard.idk>;
 
using standard::io::console;

constraint MyCS(A)
{
    A !`< A    // This is a unary expression, read as the relation !`< "between A types"
};

def foo<T: int, :{MyCS}>(T x) -> byte
{
    return 5 + x; // lowering would occur here, violating MyCS
};

def main() -> int
{
    foo(10);
    return 0;
};
```
Compiler will output:
```
✗ Compilation failed: Type relation T !`< T violated: illegal truncation on int at 12:5
    return 5 + x;
----^ // 5 + x will lower to byte
```

**The complete type-relationship operator set** and what each one enforces once a template is
instantiated with concrete types:

| Operator | Meaning | Scope |
|---|---|---|
| `~=` | The two types must be **compatible** | pairwise |
| `!~=` | The two types must be **incompatible** | pairwise |
| `!@` | A variable of this type must never have its address taken (`@`) anywhere in the template body | independent |
| `` !`< `` | This type must never appear as either side of a narrowing (truncating) conversion in the body | independent |
| `` !`<= `` | A narrowing conversion specifically **between these two named types** is forbidden | between |
| `` !`> `` | This type must never appear as either side of a widening conversion in the body | independent |
| `` !`>= `` | A widening conversion specifically **between these two named types** is forbidden | between |

"Compatible" (for `~=`/`!~=`) means: both types are pointers or both are non-pointers; if both
are pointers, their pointer depth matches; and if both have a known bit width, the widths are
equal.

The **independent** vs **between** distinction matters once more than two parameters are in
play. `` T !`< T `` (independent, self-referential, as in the `MyCS` example above) forbids `T`
from ever being narrowed by *anything* - any cast or implicit arithmetic narrowing involving
`T`'s width is a violation, regardless of what the other side of that conversion is.
`` T !`<= U `` (between) only forbids narrowing conversions where *both* the source and
destination widths belong to `{T, U}` specifically - narrowing `T` to some unrelated third type
is still allowed.

These checks aren't purely static type comparisons - for the truncation/widening operators, the
compiler walks the instantiated function body looking for the actual operations that would
violate the constraint: explicit casts (`(Type)expr`), `return` statements whose expression is
wider or narrower than the declared return type, and ordinary arithmetic where an implicit
narrowing happens because one operand is wider than the other. This is exactly how the `MyCS`
example above produces a violation from `return 5 + x;` with no explicit cast in sight - the `+`
between an `int` literal and a `byte`-constrained `x` implicitly narrows the result, and that
narrowing context is what gets flagged.

**Joining multiple names with `&`** lets one relation apply to a whole group of parameters at
once: `T & U ~= V` requires *both* `T` and `U` to individually satisfy `~= V`. This reuses the
ordinary `&` (logical AND) token, but inside a constraint set it's a list-joiner for the
relation's operands, not a boolean evaluation of two relation results.

You can comma separate named constraints in your template definition like so:  
`<T: int, :{MyCS1, MyCS2, MyCS3}>`

Template constraints can be used in any template, including operator, struct, and object templates.

**Named constraint sets can be merged**, combining the relations of two or more existing sets
into a new one:
```
constraint MyCS3 = MyCS1 + MyCS2;
```
All sources must declare the same number of parameters. The merged set adopts the first
source's parameter names unless you supply your own rename list before the `=`:
```
constraint MyCS3(M, N) = MyCS1 + MyCS2;
```
Relations from every source are carried over into the merged set, with each source's own
parameter names remapped to the merged set's names.

```
struct myStru<A,B>
{
    A ax, ay, az;
    B bx, by, bz;
};
```
Composition and templates can be combined, however they **will** shadow.
```
struct myStru1<A,B>
{
    A a1x, a1y;
    B b1x, b1y;
};

struct myStru2<A,B,C> : myStru1
{
    A a2x, a2y, a2z;
    B b2x, b2y, b2z;
};

// Becomes,

struct myStru2<A,B,C>
{
    A a1x, a1y;
    B b1x, b1y;
    A a2x, a2y, a2z;
    B b2x, b2y, b2z;
};
```
If you intended for `a1x` to be a different type than `a2x`, you must use different parameter names.

Structs cannot contain objects, but objects can contain structs. This means struct template parameters cannot be `object` type.

---

<a id="external-functions-ffi"></a>
## **External Functions (FFI)**
Single-line:
```
extern def foo() -> void;
extern def !!foo() -> void;  // !! tells the compiler do not mangle this function name
```
Block-based:
```
extern
{
    def foo() -> void;
    def bar() -> void;
    def !!zed() -> void;
};
```
Or multiple prototypes at once:
```
extern
{
    // Memory allocation
    def !!
        malloc(size_t) -> void*,
        memcpy(void*, void*, size_t) -> void*,
        free(void*) -> void,
        calloc(size_t, size_t) -> void*,
        realloc(void*, size_t) -> void*,
        memcpy(void*, void*, size_t) -> void*,
        memmove(void*, void*, size_t) -> void*,
        memset(void*, int, size_t) -> void*,
        memcmp(void*, void*, size_t) -> int,
        abort() -> void,
        exit(int) -> void,
        atexit(void*) -> int;
};
```
String-literal based function name support to target any compiled library function:
```
def "??foo@"()->void;
```

`extern` declares something that is defined somewhere else, in another object file or a library. Only prototypes and variable declarations are allowed in an `extern` block, never bodies.
```
extern
{
    def !!getpid() -> int;
    int some_external_int;
};
```

- `!!` turns off name mangling, so the symbol matches the C name exactly.
- Every `extern` function is implicitly tagged `!@Unsafe.FFI`, which cannot be attenuated and propagates to every caller. See [The Effect System](#IDEKA-effect-system).
- `extern` and `export` are mutually exclusive.

<a id="external-symbols-with-lext"></a>
### **Compiler-defined external symbols with `lext`**
`lext` is `extern` turned around. An `extern` symbol is defined by someone else and the linker finds it. A `lext` symbol is defined by the compiler, as a placeholder that something else is expected to replace at run time: a hook, a patcher, an injected module.
```
lext
{
    def !!on_packet(byte*, int) -> int;   // function
    int hook_counter;                      // variable
} #[function_stub_bytes] = 16;             // optional, see below
```
Single items work as with `extern`: `lext def !!foo() -> void;`.

**What the compiler emits**

- **Function.** A stub whose body traps (`ud2` on x86-64, `brk #0` on ARM64). Calling a `lext` function that nothing has hooked faults instead of jumping to garbage.
- **Variable.** Zeroed storage in the image.
- **Pointer slot.** Each `lext` symbol also gets a pointer slot named `__lext_slot_<name>`. For a function the slot starts out pointing at the stub, and for a variable it holds the variable's address. Every call to a `lext` function goes through its slot, so a hook can either overwrite the slot or patch the stub bytes.
- **`.lext` section.** The object file lists each `lext` symbol in a `.lext` section (kind byte, symbol name, slot name). The linker reads it and does not load it into the image.

**Stub size.** The stub is 14 bytes by default, the size of a detour patch (`jmp [rip+0]` plus an 8 byte address). A block can raise it with the tag `#[function_stub_bytes] = N` after the closing brace. `N` must be an integer of at least 14 and applies to every function in that block. On ARM64 the size is rounded up to a multiple of 4. The tag is only valid on a `lext` block, and any other tag name is an error.

**Rules**

- A program never defines a `lext` symbol. A definition of the same symbol is a compile error (`lext symbol 'foo' has a definition, a lext symbol is never defined by the program`). The linker reports the same error when a symbol that an object lists in `.lext` is defined by another object.
- Like `extern`, a `lext` block holds prototypes and variable declarations only. A variable cannot have an initializer.
- Use `!!` on `lext` functions you want hooked by name, so the symbol is not mangled.

**Where it lives in the compiler**

| Part | Location |
|---|---|
| Token `lext` | `TokenType.LEXT` in `src/compiler/ilexer.idk` |
| Block flag `NF_LEXT` | `src/compiler/iast.idk`, set on the `EXTERN_BLOCK` node |
| Parsing, `#[function_stub_bytes]` | `extern_statement`, `extern_item` and `lext_tags` in `src/compiler/iparser.idk` (the stub size is stored in the block's `ival`) |
| Stub, slot and call routing | `lext_function`, `lext_variable` and `call_target` in `src/compiler/icodegen.idk` |
| Definition check | the `lext symbol ... has a definition` failure in `declare_function` in `icodegen.idk` |
| `.lext` section | `lext_add` in `src/compiler/ibackend.idk`, `ss_emit_lext` in `src/compiler/issa_types.idk` |
| Link time check | `le_lext_has` in `ilink_elf.idk`, `pe_fail_lext` in `ilink_pe.idk` |

`lext` is implemented in the native compiler. The Python bootstrap compiler does not support it, so compiler source that must build under Python cannot use it.

<a id="exporting-functions-with-export"></a>
## **Exporting Functions with `export`**
Using `export` will cause a function to be marked as external for linkage.  
Use this when writing libraries, or to allow a function to be "seen".
```
#import "types.idk";

export
{
    def !!stub() -> void {};
};
```
This is a valid library and will compile if you do:
`idkc tests\testlib.idk --library -o mylib.dll` on Windows,
and
`idkc tests/testlib.idk --library -o testlib.so` on Linux.

`export` is the opposite of `extern`: the function is defined here, and its symbol is made visible to the linker so other code can call it. A single function can be exported without a block:
```
export def !!one() -> int { -> 1; };
```

Here a program uses an `extern` function and an `export`ed one together:

```
#import <standard.idk>;

using standard::io::console;

extern
{
    def !!abs(int) -> int;          // libc, !! = do not mangle
};

export
{
    def !!add_one(int x) -> int { -> x + 1; };
};

def main() -> int
{
    println(f"{abs(-5)} {add_one(1)}");           // 5 2
    -> 0;
};
```

---

<a id="namespaces"></a>
## **Namespaces**

Prototype: `namespace myNamespace;`
Definition: `namespace myNamespace {};`  
Scope access: `myNamespace::myMember;`

Example:

```
namespace myNamespace
{
    def myFoo() -> void; // Legal
};

namespace myNamespace
{
    def myBar() -> void;        // namespace myNamespace now has myFoo() and myBar()
};

namespace myNamespace
{
    namespace myNestedNamespace
    {
        def myFooBar() -> void;
    };
};
```

Duplicate namespace definitions do not redefine the namespace, the members of both combine as if they were one namespace. This is so the standard library or any library can have a core namespace across multiple files.  
Namespaces are the only container that have this functionality.

<a id="namespace-elimination-with-using-or-not-using"></a>
### **Namespace elimination with `!using` or `not using`**

This is a very heavy-duty form of DCE. By doing `!using` you are totally removing a namespace, which in most cases will cause a number of compiler errors from any code still relying on that namespace being available.
Once `!using` is used somewhere, it is permanent. This is not recommended for code elimination unless you know what you're doing and intend this.
```
!using standard::io::file; // anything that was written with `standard::io::file` available will now error.

not using some::specific::namespace;
```

<a id="deprecation-with-deprecate"></a>
### **Deprecation with `deprecate`**
```
#import <standard.idk>;

namespace test1
{
    namespace test2
    {
        def foo() -> void {};
    };
};

deprecate test1::test2;

def main() -> int
{
    test1::test2::foo();

    return 0;
};
```
Compiling gives this output:
```
✗ Compilation failed: Deprecated namespace 'test1::test2' is still referenced:
Function call test1__test2__foo()
```

You may also use `deprecate` to tag a function like so:
```
#import <standard.idk>;

using standard::io::console;

foo() -> void
{
    println("This is deprecated!");
} # deprecate;

main() -> int
{
    foo(); // calling this will result in a compiler error
    -> 0;
};
```

---

<a id="objects"></a>
## **Objects**

Prototype / forward declaration: `object myObj;`  
Definition: `object myObj {};`  
Instance: `myObj newObj();`  
Member access: `newObj.x`

Objects are functional with behavior and are "executable" as opposed to structs which are pure data-only.

**Object Methods**  
`this` never needs to be a parameter as it is always local to its object.

<a id="this"></a>
### `this`

Inside an object's methods, `this` is a pointer to the instance the method was called on. It is never declared as a parameter. Reach members through it with `this.member`.

- `__init` returns `this` (`-> this`), which is what hands the finished object back to the declaration.
- A method that returns `this` lets calls chain.
- `(void)this;` in `__exit` releases the instance.

```
#import <standard.idk>;

using standard::io::console;

object Counter
{
    int n;

    def __init() -> this { this.n = 0; -> this; };
    def __expr() -> Counter* { -> this; };
    def __exit() -> void { (void)this; };

    bump() -> Counter* { this.n++; -> this; };      // returning this allows chaining
    get() -> int { -> this.n; };
};

def main() -> int
{
    Counter c();
    c.bump().bump().bump();
    println(f"n={c.get()}");                          // n=3
    -> 0;
};
```

<a id="required-methods"></a>
### Required methods:
```
__init()       -> this               Example: thisObj newObj();            // Constructor
__exit()       -> void               Example: newObj.__exit();             // Destructor
__expr()       -> any
```

`__init` is always called on object instantiation.  
`__exit` called manually to destroy the object.
`__expr` is the instance's expression context method. This method cannot take arguments.

If an object's `__init` method takes **only one parameter**, you may instance it like sO:
```
#import <standard.idk>;

using standard::io::console;

object SomeOBJ
{
    int val;

    def __init(int x) -> this { this.val = x; return this; };

    def __exit() -> void {};

    def __expr() -> int { return this.val; };
};

def main() -> int
{
    SomeOBJ sobj = 5;

    println(sobj.val);   // Direct access

    println(sobj);  // Compiler detects object instance, emits print(sobj.__expr());

    println(sobj + sobj); // 10

    return 0;
};
```
It is syntactic sugar for `SomeObj sobj(5);`

<a id="deferred-object-cleanup-with-defer"></a>
### Deferred object cleanup with `defer`:
Deferred statements execute in LIFO order.  
Deferred calls execute after post-contract code, immediately before the function returns.
```
#import <standard.idk>;

using standard::io::console;

object SomeOBJ
{
    int val;
    def __init(int x) -> this
    {
        this.val = x;
        return this;
    };

    def __exit() -> void { print("Cleaning up!"); };

    def __expr() -> int { return this.val; };
};

def main() -> int
{
    SomeOBJ sobj = 5;
    defer sobj.__exit();

    print(sobj);
    // deferred statements injected here
    return 0;
};
```

<a id="you-can-also-defer-in-blocks"></a>
#### You can also `defer` in blocks:
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    println("Hello!");
    defer
    {
        println("Test1!");
        println("Test2!");
    };
    return 0;
};
```
Result:
```
Hello!
Test2!
Test1!
```

<a id="inheritance"></a>
### **Inheritance**  
Object inheritance follows simple rules which eliminate the diamond problem. It will not permit the diamond problem to exist.  

Inheritance syntax is: `object B : A`, which means B inherits from A.

- A child object will not inherit mandatory methods (`__init`, `__expr`, `__exit`)
- If two parents have a function, and signatures match but implementation doesn't, the compiler will error
- The child will inherit all structure and members, excluding private members, unless the parent has `private : your_child, other_child`
- The child will not inherit member symbols that already exist in the child

**Multiple inheritance** is: `object C : A, B`

Here's an example:
```
#import <standard.idk>;

using standard::io::console;

object A
{
    int a1, a2, a3;
    def __init() -> this { return this; };
    def __expr() -> A*   { return this; };
    def __exit() -> void { (void)this;  };
};

object B
{
    int b1, b2, b3;
    def __init() -> this { return this; };
    def __expr() -> A*   { return this; };
    def __exit() -> void { (void)this;  };
};

object C : A, B
{
    int c1, c2, c3;
    def __init() -> this { return this; };
    def __expr() -> A*   { return this; };
    def __exit() -> void { (void)this;  };
};
```

You may use `!+` before `def` to indicate no override, like so:
```
object B
{
    int b1, b2, b3;
    def __init() -> this { return this; };
    def __expr() -> A*   { return this; };
    def __exit() -> void { (void)this;  };

    !+ def foo() -> void {};
};

object C : B
{
    +  def foo() -> void {}; // compiler will error, child must inherit foo from parent
}
```

---

<a id="traits"></a>
### Traits
Traits are contracts imposed on objects dictating they __must__ implement the defined prototypes.

A trait is declared with `object trait Name`. The two keywords go together, in that order. A bare `trait Name` is a compile error. This leaves a bare `trait` free to follow a type name, as in [union traits](#union-traits).
```
object trait Drawable
{
    def draw() -> void;
};


// Implementation
Drawable object myObj
{
    // ... required methods ...

    def draw() -> void
    {
        // Implementation code, if the block is empty the compiler throws an error.
        return void;
    };

    // ... other methods ...
};
```

You may have multiple traits to apply such as:
```
Drawable Deletable Resizable object Square
{
    /// ... ///
};
```

This can get hard to read fast, so you can compose traits together:
```
object trait GeomT1 = Drawable & Deletable & Resizable;

GeomT1 object Square
{
    /// ... ///
};
```

<a id="union-traits"></a>
#### Union traits
A trait can also be attached to a `union`. Instead of imposing methods on an object, a union trait states that a function consuming the union must exist and must be used.
```
union Num { int i; float f; };

Num trait { show(Num,) -> int; };

def show(Num n, int k) -> int { return n.i + k; };
```

The form is `UnionName trait { name(pattern) -> rtype; ... };`. The return type is optional.

An empty slot in the parameter pattern is a wildcard that matches any number of parameters, including none:

| Pattern | Matches |
| --- | --- |
| `show(Num,)` | `Num` first, anything after |
| `show(,Num)` | `Num` last, anything before |
| `show(,Num,)` | `Num` anywhere |
| `show(,)` | any signature |

Rules:
- The union must appear in at least one parameter of the matching function. A requirement that does not mention the union is a compile error.
- The trait target must be a union. A trait on a struct or any other type this way is a compile error.
- A free function or a type function can satisfy a requirement. The receiver of a type function counts as parameter 0.
- If a type function and a free function have identical signatures, the match is ambiguous and is a compile error. With different signatures they are overloads.
- **Existence check:** compilation fails if no function matches a requirement. This runs before dead code elimination.
- **Used check:** compilation fails if the matching function is not reachable from live code. This runs after dead code elimination, so a function that exists but is eliminated fails it. Prototypes and type functions always pass, since they are never eliminated.
- Trait declarations produce no code. They are removed after the checks.

Compiler: `src/compiler/itypetrait.idk` (`TypeTraits`, run from `idkc.idk` around dead code elimination), parsed by `type_trait_def` in `iparser.idk` into `TYPE_TRAIT_DEF` and `TYPE_TRAIT_REQ` nodes. The Python bootstrap compiler does not support union traits.

<a id="is-and-has"></a>
## **Comparison Words: `is` and `has`**

`is` is another spelling of `==`. Use whichever reads better.
```
if (a is 5) { ... };                // identical to: if (a == 5) { ... };
```

`has` asks whether an object satisfies a trait. The answer is known at compile time and resolves to `true` or `false`. The left side must be an object variable or an object type name, the right side a trait name.
```
if (myShape has Drawable) { ... };
if (!(rock has Drawable)) { ... };
```

```
#import <standard.idk>;
using standard::io::console;

object trait Drawable { def draw() -> void; };

Drawable object Circle
{
    def __init() -> this { -> this; };
    def __expr() -> Circle* { -> this; };
    def __exit() -> void { (void)this; };
    def draw() -> void { println("circle\0"); return void; };
};

object Rock
{
    def __init() -> this { -> this; };
    def __expr() -> Rock* { -> this; };
    def __exit() -> void { (void)this; };
};

def main() -> int
{
    Circle c;
    Rock r;
    if (c has Drawable) { println("circle has Drawable\0"); };
    if (!(r has Drawable)) { println("rock does not\0"); };
    -> 0;
};
```

`in` and `not in` are covered under [Membership testing with `in`](#membership-testing-with-in).

<a id="interfaces"></a>
### **Interfaces**
An interface is a compile-time rule set describing which methods two objects may use on each other. Interfaces generate no code: they exist only to make the compiler reject calls that the interface does not sanction.

An interface has a name and a list of **roles**. Each role is bound to a trait, and a role stands for "any object that implements that trait". Inside the body, **protocol blocks** list the methods allowed between two roles.

Why are they called interfaces? Because computer science is flooded with absolutely terrible naming conventions and people who can't name something properly even if a gun was to their head (hot take, I know). All dictionaries define an interface to be some thing that sits between two other things.

<img width="673" height="436" alt="image" src="https://github.com/user-attachments/assets/7681b99f-9b25-4b1a-bc2e-099bcd6e4301" />

As we can clearly see:  
- A surface forming a common boundary of two bodies, spaces, or phases.

As computer science currently defines the word interface, it may as well just be called a method list, or method manifest, or ANYTHING ELSE.

This is why Ideka has a low learning curve, the semantic primitives are grounded in physical reality; the syntactic sugar is descriptive portmanteau. An interface is a binary relationship. In computer science, it is given a unary relationship and isn't even accurately defined.

```
interface Name(RoleA: TraitA, RoleB: TraitB)
{
    RoleA : RoleB   { method() -> type, ... };   // call permission
    RoleB(RoleA)    { method() -> type, ... };   // pass-into permission
    RoleA -> RoleB  { method() -> type, ... };   // return-to permission
};
```

- Every role must declare a trait. A bare role name (`interface X(A, B)`) is a compile error.
- Each protocol block lists method prototypes in the form `name(Type param, ...) -> ReturnType`, separated by commas, and ends with `;`.
- A protocol block names two roles. The first is the caller (or provider) side and the second the callee (or consumer) side, as described below.

<a id="attaching-an-interface"></a>
#### Attaching an interface

An interface takes effect when it is attached to an object, after the closing brace of the object definition:

```
object Client { /// ... /// } : Database(this, Store);
```

The arguments bind to the interface roles in declaration order: `Database(this, Store)` binds `A` to `Client` (`this`) and `B` to `Store`. Several interfaces may be attached by separating them with commas: `} : Database(this, Store), Audit(this, Log);`. Attaching with the wrong argument order is a compile error if the resulting role bindings violate trait constraints.

When an interface is attached, the compiler:

1. Adds each role's trait to the object it is bound to, so an object bound to a role must implement every method of that trait.
2. Checks that the attaching object and every named partner object implement their role's trait. A partner is checked even if it never attaches the interface itself.
3. Checks that the number of attachment arguments matches the number of roles, and that the interface is defined.
4. Builds the method lists for each protocol block, keyed by the concrete pair of objects.

Failing any of these is a compile error. An interface may be attached to either or both participants; one attachment registers the rules for the pair.

<a id="protocol-relationship-operators"></a>
#### Protocol relationship operators

| Syntax | Meaning |
|---|---|
| `A : B { methods }` | Code inside `A` may call these methods on a `B` instance |
| `B(A) { methods }` | The return value of these `A` methods may be passed as an argument into `B` |
| `A -> B { methods }` | These `A` methods may be called from inside a `B` method body |
| `A <: B { methods }` | `A` may call these `B` methods when they read `B` data |
| `A >: B { methods }` | `A` may call these `B` methods when they write `B` data |
| `A @ B { methods }` | `A` may take a pointer to `B` data only through these `B` methods |
| `A !@ B { methods }` | `A` may not take a pointer to `B` data, except through these `B` methods |
| `A +~ B { methods }` | `A` may take ownership of `B` data only through these `B` methods |
| `A !~ B { methods }` | `A` may not take ownership of `B` data, except through these `B` methods |
| `A :+ B { methods }` | `A` may construct `B` instances only through these constructors |
| `A :- B { methods }` | `A` may destruct `B` instances only through these destructors |
| `A :*: B { methods }` | Every use of these `B` methods by `A` must be atomic |

All of them may coexist for the same pair of roles. Each is enforced independently. The first three are described below; the capability operators (everything from `<:` down) are described under [Capability operators](#protocol-capability-operators).

For every pair of objects that a protocol block governs, the listed methods form a whitelist. Once a pair is governed, **any method not on the list is rejected**, even if it is public. A pair with no protocol block of a given kind is unrestricted in that direction.

<a id="a-b-call-permission"></a>
#### `A : B` - call permission

Restricts which methods of `B` may be called from inside `A`'s method bodies.

```
interface Link(A: Sender, B: Receiver)
{
    A : B { accept(byte* data) -> bool };
};
```

If `Sender` code calls `Receiver.accept(...)` it compiles. If it calls any other method on a `Receiver` (for example `Receiver.flush()`), the compiler reports:

```
Interface violation: Sender is not permitted to call flush from Receiver
```

This check applies to calls made inside object method bodies. Calls made from free functions such as `main` are not covered by `A : B`.

<a id="ba-pass-into-permission"></a>
#### `B(A)` - pass-into permission

Controls what may be fed into `B`. When a call to a `B` method has an argument that is itself a method call on an `A` instance, the `A` method must be listed in the `B(A)` block.

```
interface Pipe(A: Source, B: Sink)
{
    B(A) { read() -> byte* };
};

// OK: read is listed
sink.write(src.read());

// Error: peek is not listed
sink.write(src.peek());
// Interface violation: return value of 'Source.peek' is not permitted to be passed as an argument into 'Sink'
```

The check looks at arguments that are direct method calls on a named variable (`src.read()`). A value first stored in a variable and then passed is tracked as well.

<a id="a-b-return-to-permission"></a>
#### `A -> B` - return-to permission

Controls which `A` methods may be called from inside `B`'s method bodies.

```
interface Report(A: Meter, B: Logger)
{
    A -> B { value() -> int };
};

object Logger
{
    def log(Meter* m) -> void
    {
        int v = m.value();    // OK: value is listed in A -> B
        int r = m.reset();    // Error: reset is not listed
    };
};
// Interface violation: 'Meter.reset' is not permitted to be called from inside 'Logger'
```

<a id="protocol-capability-operators"></a>
#### Capability operators

The capability operators describe what `A` does to the data of `B` when it calls a method of `B`. They use the same `{ methods }` signature lists as the other protocol blocks. Like the others they apply to calls made inside `A`'s method bodies, and once a capability is governed for a pair of objects (any block for that capability exists), a `B` method that does that thing and is not listed is rejected.

What a call does is derived from the method it calls, not from the call site:

| Capability | A call of a `B` method counts when |
|---|---|
| `<:` read | the method body reads a member of `this` |
| `>:` write | the method body assigns to, or increments, a member of `this` |
| `@` / `!@` pointer | the method returns a pointer (`pointer_depth > 0`) |
| `+~` / `!~` steal | the method returns a tied result (`-> ~T`), consuming its receiver |
| `:+` construct | `A` declares a local or temporary `B` with a constructor, or calls `__init` |
| `:-` destruct | `A` declares a local `B` (it is destructed at the end of its scope), or calls `__exit` |

`@this.x` is a pointer take, not a read. A method that both reads and writes must satisfy every governed capability it has.

The negative forms are whitelists of exemptions: `A !@ B { grab() -> int* }` forbids pointer-returning `B` methods except `grab`.

```
interface Access(A: Reader, B: Holder)
{
    A <: B  { value() -> int };
    A >: B  { set(int v) -> void };
    A @ B   { addr() -> int* };
    A :+ B  { __init() -> this };
};

// Interface violation: User is not permitted to write Box through other
```

<a id="protocol-atomic"></a>
##### `A :*: B` - atomicity

Every `B` method listed in an atomic block must introduce [`Sync.Atomic`](#effects) when `A` calls it. This is checked by the effect pass, because it depends on the callee's effects:

```
interface Shared(A: Reader, B: Holder)
{
    A :*: B { inc() -> void };
};

// [effect error] interface violation
//   Function User.bad must use Box.plain atomically (interface :*:) but it does not introduce Sync.Atomic
```

<a id="protocol-combined-operators"></a>
##### Combining operators

Capability operators combine into one block. The operator is a run of the symbols `:` `<` `>` `*` `+` `-` `@` `!@` `+~` `!~`, and each symbol switches on one capability: `<` read, `>` write, `*` atomic, `+` construct, `-` destruct, `@` pointer, `!@` no pointer, `+~` steal, `!~` no steal. Colons are separators and may overlap, so `:*:` and `<:` share their colons. The symbols may be run together or spaced out:

```
A <:*:+- B   { methods };        // read, atomic, construct, destruct
A <: :*: :- :+ !~ B { methods }; // the same idea, spaced out
```

A symbol may appear once per operator, `@` and `!@` cannot be combined, and neither can `+~` and `!~`. A bare `:` is the call operator and `->` the return operator; neither combines with the others. A greedy match applies, so `+~` always reads as steal; write `:+` and `~` apart if both are meant.

Limits: read and write are derived from the direct accesses in the method body, not from methods it calls, and the capability checks cover calls (and constructor or destructor sites) inside object method bodies only.

<a id="protocol-precedence"></a>
#### Precedence

Inside a method body, `A -> B` is checked before `B : A`. If a call is explicitly allowed by an `A -> B` list, the `B : A` list is not consulted for that call. This lets one interface permit a call in one direction while restricting the reverse direction.

<a id="protocol-full-example"></a>
#### Full example

```
object trait Queryable   { def query(byte* sql) -> byte*; };
object trait Connectable { def connect() -> bool; };

interface Database(A: Connectable, B: Queryable)
{
    A : B
    {
        disconnect() -> void
    };

    B(A)
    {
        result() -> byte*
    };

    A -> B
    {
        result() -> byte*
    };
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

    // Allowed: result() is listed in B(A), so its value may be passed into Store
    byte* out = s.query(c.result());

    c.connect();

    return 0;
};
```

Here `Client` is bound to role `A` (it must implement `Connectable`) and `Store` to role `B` (it must implement `Queryable`). Attaching `Database(this, Store)` to `Client` also checks `Store` against `Queryable`.

<a id="attachment-rules"></a>
#### Attachment rules

- An interface may be attached to either or both participants. A single attachment is sufficient to register all protocol rules for the pair.
- Argument order must match the interface parameter declaration: `Database(Client, this)` binds the first role to `Client` and the second to `this`.
- Attaching with the wrong argument order is a compile error if the resulting role bindings violate trait constraints.
- A partner type named in an attachment (e.g. `Store` in `Database(this, Store)`) is checked against its role's required trait even if it never attaches the interface itself.

---


<a id="publicprivate-with-objects"></a>
### **Public/Private with Objects**  
Public and private are used for scope access control for objects.  
Object members are public by default.

Members are grouped in blocks. A `public { ... };` or `private { ... };` block holds any number of fields and methods, and a member cannot be marked on its own outside of a block. Both blocks may appear any number of times in one object, and the same blocks group members inside a `struct`.
```
object Foo
{
    public  { int value; };
    private { int secret; };
};
```

`private : ChildName { ... };` is a private block that is also visible to the named child object, see [Inheritance](#inheritance). A plain private member is visible only to the object's own methods, so calling a private method from outside the object is a compile error.

```
#import <standard.idk>;

using standard::io::console;

struct Account
{
    public  { int id; };
    private { int pin; };
};

object Lock
{
    private { int code; };
    public  { int opens; };

    def __init() -> this { this.code = 7; this.opens = 0; -> this; };
    def __expr() -> Lock* { -> this; };
    def __exit() -> void { (void)this; };

    private { check(int c) -> bool { -> c == this.code; }; };

    try_open(int c) -> bool
    {
        bool ok = this.check(c);        // private methods are callable from inside
        if (ok) { this.opens++; };
        -> ok;
    };
};

def main() -> int
{
    Lock l();
    l.try_open(7);
    println(f"opens={l.opens}");          // opens=1
    -> 0;
};
```

Here's an example of a lock object:
```
#import <standard.idk>;

using standard::io::console;

object Lock
{
    private
    {
        byte* password = "i-love-coding";
        bool locked;
    };

    def __init() -> this { -> this; };
    def __expr() -> Lock* { -> this; };
    def __exit() -> void { (void)this; };
    
    lock() -> void
    {
        this.locked = true if (this.locked == false) else ->;
    };

    password(byte* pass) -> void
    {
        if (pass != this.password) println("Bad password.");

        this.unlock() if (this.locked == true) else ->;
    };

    private
    {
        unlock() -> void
        {
            this.locked = false if (this.locked == true) else ->;
        };
    };
};

main() -> int
{
    Lock myLock;

    myLock.unlock(); // compile error, unlock() is private and cannot be called directly

    -> 0; // can use the return arrow -> in place of the keyword return
};
```

<a id="pointers-to-objects-and-structs"></a>
#### Pointers to objects, and structs

```
object    myObj {};                 // Definition
object* p_myObj = @myObj;           // Pointer

struct    myStruct {};              // Definition
struct* p_myStruct = @myStruct;     // Pointer
```

---

<a id="error-handling-with-trythrowcatch"></a>
## **Error handling with `try`/`throw`/`catch`**
```
unsigned data{8}[] as string;  // Basic string with no functionality (non-OOP string)

object ERR
{
    string e;

    def __init(string e) -> this
    {
        this.e = e;
        return this;
    };

    def __expr() -> string
    {
        return this.e;
    };
};

def myErr(int e) -> void
{
    switch (e)
    {
        case (0)
        {
            ERR myErrObj("Custom error from object myE");
            throw(myErrObj);
        }
        default
        {
            throw("Default error from function myErr()");
        };                                                  // Semicolons only follow the default case.
    };
};

def thisFails() -> bool
{
    return true;
};

def main() -> int
{
    string error = "";
    try
    {
        try
        {
            if(thisFails())
            {
                myErr(0);
            };
        }
        catch (ERR e)                                     // Specifically catch our ERR object
        {
            string err = e.e;
        }                                                 // No semicolon here because this is not the last catch in the try statement
        catch (string x)                                  // Only catch a primitive string (unsigned data{8}[]) thrown
        {
        }                                                 // No semicolon here because this is not the last catch in the try statement
        catch (auto x)
        {
        };                                                // Semicolon follows because it's the last catch in the try/catch sequence.
    }
    catch (string x)
    {
        error = x;  // "Thrown from nested try-catch block."
    };

    return 0;
};
```

---

<a id="assertion-with-assert"></a>
## **Assertion with `assert()`**
`assert` automatically performs `throw` if the condition is false if it's inside a try/catch block,
otherwise it writes the message to standard error output and aborts the program.
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    int x;
    try
    {
        assert(x == 0, "Something is fatally wrong with your computer.");
    }
    catch (string e)
    {
        println(e);
        return -1;
    };
    return x;
};
```

---

<a id="custom-operators-and-overloading"></a>
# **Custom Pperators and Overloading**

IDEKA allows you to define many types of operators.  
| Form | Definition | Usage |
|---|---|---|
| Binary | `operator (int L, i32 R) [+++] -> int { ... };` | `a +++ b` |
| Unary, prefix | `operator (i32 a) [!!] -> int { ... } # binding {this:};` | `!!a` |
| Unary, postfix | `operator (i32 a) [&] -> int { ... } # binding {:this};` | `a&` |
| Ternary | `operator (int a, i32 b, byte c) [$%][%$] -> int { ... };` | `a $% b %$ c` |
| Circumfix | `operator (i32 x) [|][|] -> int { ... };` | `|x|` |
| Variadic | See [Variadic Operators](#variadic-operators) |

```
operator (int L, int R) [+++] -> int
{
    return ++L + ++R;
};
```
Usage: `a +++ b`

- Identifier-based:
```
operator (int L, int R) [NOPOR] -> bool
{
    return !L | !R;
};
```
Usage: `a NOPOR b`

- Overloading:
Overloading built-in operators is allowed, with rules.
1. One parameter must not be a built-in type.  
2. The precedence and associativity cannot be changed.
```
operator (int L, BigInt R) [+] -> bool
{
    // Implementation for adding an int and a BigInt
};
```

Each symbol is either a bare identifier or a run of the language's existing punctuation tokens. Identifier symbols such as `NOPOR` read as word operators.

**Unary.** A one-parameter operator is unary only when it carries `# binding` after the body, written before the closing `;`. `{this:}` makes it prefix (the operand follows the symbol) and `{:this}` makes it postfix (the operand precedes the symbol). `# binding` is only valid on an operator with exactly one parameter. A prefix operator takes a unary expression as its operand, like built-in `-x` or `*p`.

```
operator (i32 a) [&] -> int
{
    return ++a;
} # binding {:this};

int y = 9&;      // 10
```

**Ternary.** Two bracket groups and three parameters. The left symbol sits between the first and second operands and the right symbol between the second and third. Both symbols are required at the use site; a missing right symbol is a compile error.

```
operator (int a, int b, byte c) [$%][%$] -> int
{
    return a + b * c;
};

int x = 1 $% 2 %$ 3;   // 7
```

**Circumfix.** Two bracket groups and one parameter. The operand sits between the left and right symbols, and the two symbols may be identical. A missing closing symbol is a compile error.

```
operator (int x) [|][|] -> int -> x < void ? -x : x;

int m = 5 * |a|;
```

**Binding to an existing function.** A function may be declared as an operator with `as operator[...]`, written after the return type and before the body or `;`. The function is then usable with that symbol. The same forms apply: one bracket group for binary, two for ternary or circumfix, and `# binding {...}` for unary.

```
add(int a, i32 b) -> int as operator[\]
{
    return a + b;
};

int s = 5\2;   // 7
```

**Precedence.** Binary, ternary, and variadic custom operators share one tier between `+`/`-` and `*`/`/`/`%`, always left-associative, and their operands are parsed at the `*` tier. Prefix and circumfix operators bind at the unary tier, and postfix operators at the postfix tier, alongside `[]`, `.` and `++`. Parenthesize to get any other grouping.

**How this actually works under the hood:**

A symbol that isn't already one of IDEKA's built-in operators (anything not found in the
"Operator list") is registered as a **new piece of grammar**. From that point on, the parser
recognizes that exact token sequence anywhere an expression is expected and rewrites it directly
into a call to the operator's generated function. This rewrite happens at one single, fixed
precedence tier - between `+`/`-` and `*`/`/`/`%`/`^`, always left-associative - no matter what
the symbol looks like or what a programmer might expect a symbol like `<=>` or `**` to bind like
in another language. If you want a custom operator to behave as though it binds tighter or
looser than that tier, parenthesize at the call site.

A custom symbol can be either a single bare identifier (`NOPOR`, used like a word-operator) or a
sequence of the language's existing punctuation tokens glued together (`+++`, `<=>`, `??=` are
all legal, since `+`, `<`, `=`, `>`, `?` are each already meaningful punctuation on their own).

When the bracketed symbol *is* one of the language's built-in operators, nothing changes about
how that symbol parses - `+` still parses as ordinary addition, at its normal precedence,
because the parser never rewrites built-in symbols into function calls the way it does for new
ones. **This is the actual mechanism behind rule 2 above**: there is no separate code path for
an overloaded `+` to take at parse time. Resolution happens later, during code generation: for
every `+` expression, the compiler checks whether a registered overload exists whose two
parameter types exactly match the operands' types, and calls that function instead of emitting
the native add instruction if so. If no overload matches the operand types, the built-in
behavior runs as normal.

Rule 1 above ("one parameter must not be a built-in type") is enforced as a compile error, not
just a convention: an attempt to overload `+` for two plain primitives (`int` and `int`, `float`
and `double`, etc.) is rejected, specifically so that user overloads can never silently hijack
ordinary primitive arithmetic everywhere it's used. A non-built-in parameter is a struct, an
object, a custom `data` type alias, or a pointer.

**Templated operators** declare their concrete instantiation lazily:
```
operator<T> (T L, T R) [+] -> T
{
    // ...
};
```
Each time that operator symbol is used in an expression with operand types the compiler can
determine, it automatically generates a concrete overload for that specific pair of types (if
one hasn't already been generated). The same non-built-in-parameter restriction still applies
once concrete types are known: a templated `+` is never instantiated for an expression where
both operands turn out to be plain primitives.

Custom operators accept the exact same pre- and post-contract syntax as ordinary functions (see
"Functions and `contract`" and "Contracts on operators" below) - the contract's assertions are
spliced into the operator's generated function body at compile time, so they run on every call
that dispatches to that specific overload, whether the call arrived through the
rewritten-call-site path (new symbols) or the type-matched-dispatch path (built-in overloads).

<a id="variadic-operators"></a>
### **Variadic Operators**
A variadic operator is one symbol used in a chain of operands. Every use of the symbol and every operand is recorded, and the same operator function receives four values describing the chain:

operator count: how many times the symbol appears in the chain.
parameter count: how many operands appear in the chain.
is leading: the chain starts with the symbol, so there is no operand before the first one.
is trailing: the chain ends with the symbol, so there is no operand after the last one.

| Chain | Operator count | Parameter count | Leading | Trailing |  
|---|---|---|---|---|
| a ##; | 1 | 1 | no | yes |  
| ## a; | 1 | 1 | yes | no |  
| ## a ##; | 2 | 1 | yes | yes |  
| a ## b; | 1 | 2 | no | no |  
| ## a ## b; | 2 | 2 | yes | no |  
| a ## b ##; | 2 | 2 | no | yes |  
| ## a ## b ##; | 3 | 2 | yes | yes |  

The operator count follows from the other three values: operator count = parameter count - 1 + leading + trailing. The count alone cannot tell a ## b apart from ## a ##, because both have one fewer or equal operands than symbols. Leading and trailing are what separate them.

Here's an example of a variadic operator:
```
#import <standard.idk>;

using standard::io::console;

// varop.idk - Variadic Operator example

operator(...) [##] -> void
{
    println(f"Operator count:    {##}");
    println(f"Operand count:     {...}");
    println(f"Is {$##} leading:  " + "true" if (##.is_leading) else "false");
    println(f"Is {$##} trailing: " + "true" if (##.is_trailing) else "false");
};

main() -> int
{
    ## 0 ## 1 ## 2 ## 3 ##;
    -> 0;
};
```
Output:
```
Operator count:    5
Operand count:     4
Is ## leading:  true
Is ## trailing: true
```

<a id="contracts-on-operators"></a>
### Contracts on operators:
```
#import <standard.idk>;

using standard::io::console;

contract NonZero(a,b)
{
    assert(a != 0, "a must be nonzero");
    assert(b != 0, "b must be nonzero");
};

operator(int x, i32 y)[+] -> int : NonZero(x,y)
{
    return x+y;
};


def main() -> int
{
    0 + 4;

    return 0;
};
```
Result at runtime:
`a must be nonzero`

<a id="templating-operators"></a>
### Templating operators:
```
operator<T, K>(T t, K k)[+] -> int
{
    return t + k;
};
```

<a id="combining-templates-contracts-and-operators"></a>
### Combining templates, contracts, and operators:
```
#import <standard.idk>;

using standard::io::console;

struct myStru<T>
{
    T a, b;
};

def foo<T, U>(T a, U b) -> U
{
    return a.a * b;
};

def bar(myStru<int> a, int b) -> int
{
    return foo(a, 3); // Template inferred from parameter
};

macro macNZ(x)
{
    x != 0
};

contract ctNonZero(a,b)
{
    assert(macNZ(a), "a must be nonzero");
    assert(macNZ(b), "b must be nonzero");
};

contract ctGreaterThanZero(a,b)
{
    assert(a > 0, "a must be greater than zero");
    assert(b > 0, "b must be greater than zero");
};

operator<T, K>(T t, K k)[+] -> int : ctNonZero(t,k)
{
    return t + k;
} : ctGreaterThanZero(t,k);

def main() -> int
{
    myStru<int> ms = {10,20};

    int x = foo(ms, 3); // Template inferred from myStru<int> above

    i32 y = bar(ms, 3);

    println(x + y);

    return 0;
};
```
Result: `60`

---

<a id="advanced-data-type-features"></a>
## **Advanced Data Type Features**

<a id="unusual-bit-widths"></a>
### Unusual Bit Widths
```
// 3-bit unsigned value (0-7)
unsigned data{3} as tiny = 5;

// 17-bit signed value
signed data{17} as weird17 = -1000;

// 7-bit with 8-bit alignment (1 bit padding)
unsigned data{7:8} as aligned7 = 127;

// Array of 5-bit values
unsigned data{5}[10] as 5b_array arr;
arr[0] = 0x1F;  // Max value for 5 bits

// Casting between weird widths
unsigned data{13} as u13 a = 8191;
unsigned data{17} as u17 b = (u17)a;  // Zero-extend
signed data{13} as s13 c = (s13)a;    // Truncate LTR, losing most significant bits
```

You may take arbitrary width slices as well, stored in your arbitrarily sized types.

---

<a id="raw-bytecode-functions"></a>
## **Raw Bytecode Functions - ACE as a Feature**
Arbitrary Code Execution or ACE is normally a scary topic, and for good reason.

This is an example of one of Ideka's sharp tools. Use it carefully.
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    byte[] some_bytecode = [0x48, 0x31, 0xC0, 0xC3];  // xor rax,rax ; ret
    {}* fp()->void = @some_bytecode;
    fp();
    
    return 0;
};
```
The way this works is very straightforward. Whenever you obtain a function pointer to some target function, think about what the memory looks like at runtime. Somewhere in your program's memory space, there is an address and that address is the starting byte of the function you're targeting. It is merely a sequence of bytes that also can translate to machine instructions. The same principle is here, you obtain a function pointer to the starting machine byte, it just happens to be stored in an array.

If your program is x86_64 and you point at a run of ARM64 bytes, calling that pointer will crash your program. The bytes must be valid machine instructions for the architecture your program is running on.

This feature makes it possible to perform hot patching of code very easily, however, any code doing hot patching like this should be highly secured and guarded as best as possible. You could easily accept any bytes over the network, point to them, and call them. And if those bytes are an entire malicious payload, you're done for. The obvious solution is encryption, compression, and digitally signing and verifying any bytes destined for execution, integrity checking, trust chains, and auth updates in any application.

<a id="code-smuggling"></a>
## **Code Smuggling**
Code smuggling is achieved by hiding machine bytes in the symbol table, rather than in `.text`.  
We're going to slightly modify the previous example for ACE.
```
#import <standard.idk>;

using standard::io::console;

byte[] str_lol = g"\x48\x31\xC0\xC3";  // xor rax,rax ; ret

def f"{str_lol}"() -> void
{
    ->; // null sub
};

def main() -> int
{
    // Execute normally
    f"{str_lol}"(); // direct call

    {}*f()->void @= str_lol;

    f(); // call through pointer
    
    return 0;
};
```

Here, the real machine bytes are stored somewhere else, and disassemblers will interpret the real function as a null sub containing no instructions.

---

<a id="control-flow-edge-cases"></a>
## **Control Flow Edge Cases**

<a id="nested-switches-with-fallthrough"></a>
### Nested Switches with Fallthrough
```
def classify_value(int x, int y) -> void
{
    switch (x)
    {
        case (0)
        {
            switch (y)
            {
                case (0)
                {
                    print("Both zero");
                }
                case (1)
                {
                    print("X zero, Y one");
                }
                default
                {
                    print("X zero, Y other");
                };
            };
        }
        case (1)
        {
            print("X is one");
        }
        default
        {
            print("X is other");
        };
    };
};
```

<a id="complex-trycatch-with-multiple-types"></a>
### Complex Try/Catch with Multiple Types
```
object ErrorA
{
    int code;
    def __init(int c) -> this { this.code = c; return this; };
    def __exit() -> void {return;};
};

object ErrorB
{
    string message;
    def __init(string m) -> this { this.message = m; return this; };
    def __exit() -> void {return;};
};

def risky_operation(int mode) -> void
{
    if (mode == 1)
    {
        throw(ErrorA(100));
    }
    elif (mode == 2)
    {
        throw(ErrorB("Something failed"));
    }
    else
    {
        throw("Generic error");
    };
};

def main() -> int
{
    try
    {
        risky_operation(1);
    }
    catch (ErrorA e)
    {
        print(f"ErrorA caught: code {e.code}");
    }
    catch (ErrorB e)
    {
        print(f"ErrorB caught: {e.message}");
    }
    catch (string s)
    {
        print(f"String error: {s}");
    }
    catch (auto x)
    {
        print("Unknown error type");
    };
    
    return 0;
};
```

<a id="nested-loops-with-breakcontinue"></a>
### Nested Loops with Break/Continue
```
def find_in_matrix(int[][] matrix, int target) -> bool
{
    for (int i = 0; i < 10; i++)
    {
        for (int j = 0; j < 10; j++)
        {
            if (matrix[i][j] == target)
            {
                print(f"Found at [{i}][{j}]");
                return true;  // Break out of both loops
            };
            
            if (matrix[i][j] < 0)
            {
                continue;  // Skip negative values
            };
        };
    };
    
    return false;
};

// Do-while with complex condition
def wait_for_ready(int* status_reg) -> void
{
    int timeout = 1000;
    do
    {
        if (*status_reg & 0x01)  // Ready bit
        {
            break;
        };
        timeout--;
    }
    while (timeout > 0 & !(*status_reg & 0x80));  // Not error bit
};
```

---

<a id="simple-packet-parser"></a>
### Simple Packet Parser
```

struct IPHeader
{
    nybble version, ihl;
    byte tos;
    be16 total_length, identification, flags_offset;
    byte ttl, protocol;
    be16 checksum;
    be32 src_addr, dst_addr;
};

def parse_ip_header(bytes* packet) -> IPHeader
{
    IPHeader* header = (IPHeader*)packet;
    return *header;
};

def format_ip(be32 addr) -> string
{
    bytes* bp = (bytes*)@addr;
    return f"{bp[0]}.{bp[1]}.{bp[2]}.{bp[3]}";
};

// Usage
bytes packet_data = [
    0x45, 0x00, 0x00, 0x3c,  // Version=4, IHL=5, ToS=0, Length=60
    0x1c, 0x46, 0x40, 0x00,  // ID, Flags
    0x40, 0x06, 0xb1, 0xe6,  // TTL=64, Protocol=TCP, Checksum
    0xc0, 0xa8, 0x01, 0x01,  // Source: 192.168.1.1
    0xc0, 0xa8, 0x01, 0x02   // Dest: 192.168.1.2
];

IPHeader hdr = parse_ip_header(@packet_data[0]);
print(f"Source: {format_ip(hdr.src_addr)}");
print(f"Dest: {format_ip(hdr.dst_addr)}");
```

<a id="fixedpoint-math"></a>
### Fixed-Point Math
```
// 16.16 fixed-point format
signed data{32} as fixed16_16;

def to_fixed(float value) -> fixed16_16
{
    return (fixed16_16)(value * 65536.0);
};

def from_fixed(fixed16_16 value) -> float
{
    return (float)value / 65536.0;
};

def fixed_mul(fixed16_16 a, fixed16_16 b) -> fixed16_16
{
    i64 temp = ((i64)a * (i64)b) >> 16;
    return (fixed16_16)temp;
};

def fixed_div(fixed16_16 a, fixed16_16 b) -> fixed16_16
{
    i64 temp = ((i64)a << 16) / (i64)b;
    return (fixed16_16)temp;
};

// Usage
fixed16_16 a = to_fixed(3.14159),
           b = to_fixed(2.0);
fixed16_16 result = fixed_mul(a, b);
print(from_fixed(result));  // approx 6.28318
```

---

<a id="calling-conventions"></a>
# **Calling Conventions**
IDEKA allows you to use different calling conventions at the language level.
```
stdcall foobar() -> void;
```
`def` is `fastcall` by default. You may change this in the configuration.
You may also create function pointers of different calling conventions:
```
vectorcall{}* someSIMDfunc() -> u64*;
```

---


<a id="stringification-with"></a>
## Stringification with `$`:
The stringify operator `$` turns a name into a string literal holding that name's spelling. It is resolved at compile time, so `$Hello` costs the same as writing `"Hello"` by hand, and unlike the hand-written string it follows the name when you rename it.
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    int Hello = 5;

    println($Hello);
    return 0;
};
```
Result:
`Hello`

### What can be stringified
The operand must be a name the compiler knows. Naming something that does not exist is a compile error, which makes `$` safer than a typed string for diagnostics and logging.

| Form | Result |
| --- | --- |
| `$x` | `x`, for a local or global variable (the value is not read) |
| `$P` | `P`, for a struct, object, enum or union type name |
| `$obj.member` | `obj.member`, a variable and a member joined with a dot |
| `$Colors.Red` | `Colors.Red`, an enum and one of its members |
| `$int`, `$float`, `$double`, `$bool`, `$byte`, `$uint`, `$long`, `$ulong` | the keyword's spelling: `int`, `float`, and so on |

```
#import <standard.idk>;

using standard::io::console;

struct P { int x; int y; };
enum Colors { Red, Green };

def main() -> int
{
    P pt;

    println($pt);          // pt
    println($pt.x);        // pt.x
    println($P);           // P
    println($Colors.Red);  // Colors.Red
    println($int);         // int
    return 0;
};
```
Stringification does not apply to functions: `$add` for a function `add` is an error, because the operand has to be a variable, a type or an enum.

A stringified name is an ordinary string literal, so it can be used anywhere one can, including inside an f-string:
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    int Hello = 5;

    println(f"{$Hello} = {Hello}");
    return 0;
};
```
Result:
`Hello = 5`

Inside a [variadic operator](#variadic-operators) body `$##` stringifies the operator's own symbol.

<a id="codification"></a>
## Codification:
Codification is the inverse of stringification, using the codify operator `~$`. Where `$` turns code into text, `~$` turns text back into code: the text is parsed and spliced into the program at the point where the `~$` appears, as if you had typed it there.
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    byte* test = "int x = 5;";

    ~$test;

    println(x);
    
    return 0;
};
```
Result: `5`

Codification happens while the program is being parsed, before any code runs. Nothing is evaluated at run time, and no interpreter is involved: the spliced text compiles exactly like source you wrote yourself.

### Where the text comes from
`~$` accepts four sources:

| Form | Text that is spliced |
| --- | --- |
| `~$"int x = 5;";` | the string literal itself |
| `~$name;` | the string literal that `name` was declared with |
| `~$f"int {name} = 7;";` | the f-string, with each `{name}` replaced by the string `name` was declared with |
| `~$i"{} {} = 4;":{a; b;};` | the i-string, with each `{}` replaced in order by the strings the listed identifiers were declared with |

```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    byte* ty = "int";
    byte* nm = "k";

    ~$f"{ty} {nm} = 12;";

    println(k);
    return 0;
};
```
Result: `12`

The text may hold more than one statement or declaration, so `~$"int a = 1; int b = 2;";` declares both. Whatever it declares is visible from that point on in the enclosing scope, and a `~$` at file scope can declare globals and functions.

### Which variables can be codified
A name used with `~$` has to be a `byte*` variable that is declared with a string literal initializer:
```
byte* name = "...";
```
This is what makes codification resolvable at parse time. The value the compiler uses is the literal in the declaration. Assigning to the variable later does not change what `~$` sees, and a variable initialized from another variable or from a function call has no known value. The variable is a normal run-time string as well, so it can still be printed or passed around. Both locals and globals work.

Anything else is a compile error:
```
int q;
~$q;
```
```
~$: 'q' is not a compile-time-known byte* string literal. Only variables declared as 'byte* name = "...";' are supported.
```
A `{name}` inside an f-string or i-string given to a `~$` statement has to be an identifier of this kind. Putting an expression there is an error, and so is an unknown name.

### Codify in other positions
Besides statements, `~$` can supply a name or a type where one is expected. In these positions the resolved text is used in place of the identifier.

A type, for example in a parameter list or a cast:
```
#import <standard.idk>;

using standard::io::console;

byte* ty = "int";

def f(~$ty a) -> int { return a + 1; };

def main() -> int
{
    println(f(4));
    return 0;
};
```
Result: `5`

A function name, through an f-string name:
```
#import <standard.idk>;

using standard::io::console;

byte* nm = "hello";

def f"{nm}"() -> int { return 3; };

def main() -> int
{
    println(hello());
    return 0;
};
```
Result: `3`

A statement that begins with `~$` is always read as a codify statement. To declare a variable whose type comes from a string, splice the whole declaration: `~$f"{ty} v = 9;";`.

### Combining `$` and `~$`
`$~$name` stringifies the result of a codification. It yields the text `name` resolves to, as a string literal:
```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    byte* nm = "foo";

    println($~$nm);
    return 0;
};
```
Result: `foo`

### Notes
- Codification and stringification are both compile-time. Neither can see values computed while the program runs.
- Spliced text is parsed as source, so a syntax error in it is reported like any other syntax error.
- For larger code generation, with loops and logic deciding what is emitted, use [`comptime`](#compile-time-execution-with-comptime) and `emitideka`.

---

<a id="compile-time-execution-with-comptime"></a>
# Compile-Time Execution with `comptime`
IDEKA can execute itself at compile time. It is capable of performing I/O as well.  
For now IDEKA will be limited to standard I/O and file I/O. Networking will come in a future update.

A dedicated VM was created to handle compile time execution, and is what powers the REPL (coming soon).

To perform compile time code execution in IDEKA, wrap code in a `comptime` block.

Compile-time code has no main function, the start of execution is at the first statement.  
Here's an example of programming at compile time:
```
#import <standard.idk>;

comptime
{
    def foo() -> void
    {
        compiler.io.console.print("Hello from compile time!\n");
    };
};

def main() -> int
{
    return 0;
};
```

This program will do nothing, because `foo()` was not called.  
The compiler will not automatically call a function that it sees, simply call it afterwards.

```
#import <standard.idk>;

comptime
{
    def foo() -> void
    {
        compiler.io.console.print("Hello from compile time!\n");
    };

    foo();
};

def main() -> int
{
    return 0;
};
```
Result:
```
[INFO] ====================================
[INFO]   Preprocessing IDEKA file: test.idk
[INFO] ====================================
[INFO] [lexer] ► Lexical analysis
[INFO] [parser] ► Parsing
[INFO] [parser] ► AST generated.
[INFO] [DCE] ► Dead Code Elimination
[DCE] Eliminated 280 unreferenced namespace declaration(s).
[INFO] [effects] ► Effect analysis
[INFO] [codegen] ► x86_64 assembly generation
Hello from compile time!
[AST] Begining codegen for IDEKA program ...
[AST] Total statements in AST: 93
[AST] Namespace definitions: 12
[AST] Pass 1: Processing using statements...
[AST] Pass 2: Processing not using statements...
[AST] Pre-pass: Registering all object types and extern blocks...
[AST] Pass 3: Processing all other statements...
[AST] Pass 4: Re-emitting pending bodies...
[INFO] [compiler] ► Compiling to object file (Windows)
[INFO] [assembler] ► Assembling with iasm
[INFO] [linker] ► Linking executable: build\test\test.exe
✓ Compilation completed: build\test\test.exe
✓ Compilation successful: build\test\test.exe (executable)
```

You can spread functions across `comptime` blocks like so:
```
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
Result:
```
[INFO] ======================================
[INFO]   Preprocessing IDEKA file: test.idk
[INFO] ======================================
[INFO] [lexer] ► Lexical analysis
[INFO] [parser] ► Parsing
[INFO] [parser] ► AST generated.
[INFO] [DCE] ► Dead Code Elimination
[DCE] Eliminated 280 unreferenced namespace declaration(s).
[INFO] [effects] ► Effect analysis
[INFO] [codegen] ► x86_64 assembly generation
comptime foo!!!
Hello from comptime! 108
[AST] Begining codegen for IDEKA program ...
[AST] Total statements in AST: 94
[AST] Namespace definitions: 12
[AST] Pass 1: Processing using statements...
[AST] Pass 2: Processing not using statements...
[AST] Pre-pass: Registering all object types and extern blocks...
[AST] Pass 3: Processing all other statements...
[AST] Pass 4: Re-emitting pending bodies...
[INFO] [compiler] ► Compiling to object file (Windows)
[INFO] [assembler] ► Assembling with iasm
[INFO] [linker] ► Linking executable: build\test\test.exe
✓ Compilation completed: build\test\test.exe
✓ Compilation successful: build\test\test.exe (executable)
```

You may use any keyword inside `comptime` blocks except for `comptime` itself.  
Yes, you may write an infinite loop at compile time.  

<a id="emitideka"></a>
# `emitideka` - Compile-Time Code Generation

`emitideka` is used inside a `comptime` block to inject IDEKA source code into the surrounding scope. The emitted definitions are deferred and finalized during **Pass 4** ("Re-emitting pending bodies"), so they do not need to be written contiguously - you can build up a single logical definition across multiple `emitideka` calls within one or more `comptime` blocks.

Basic usage:
```
comptime
{
    int x = 42;

    emitideka
    {
        def get_x() -> int { return ~$f"{x}"; };
    };
};

// get_x() is now available at runtime
def main() -> int
{
    return get_x();   // returns 42
};
```

`~$f"..."` and `~$i"..."` expand comptime variables into identifiers or expressions inside an `emitideka` block.

<a id="splice-terminators"></a>
### Splice Terminators

By default the closing `};` of an `emitideka` block ends emission and returns control to the surrounding `comptime` context. Two special terminators allow you to interleave comptime logic with emitted code - splicing a single logical construct across multiple `emitideka` calls:

<a id="exit-emitideka-stay-in-comptime"></a>
### `}#` - exit emitideka, stay in comptime

`}#` terminates the current `emitideka` block and returns to the surrounding `comptime` context, leaving the emitted construct open. This lets you run arbitrary comptime code (loops, conditionals, I/O) between emitted chunks.

<a id="close-a-brace-inside-emitideka-without-ending-it"></a>
### `#}` - close a brace inside emitideka without ending it

`#}` emits a closing brace into the generated IDEKA source without being interpreted as the closing brace of the `emitideka` block itself. Use this to close `switch`, `if`, function bodies, or any other braced construct inside emitted code when the bare `}` would prematurely end the `emitideka`.

<a id="how-to-tell-them-apart"></a>
### How to tell them apart

Both terminators are the same two characters in a different order. The position of the `#` says which brace it belongs to:

```
#};   // # is on the inside: it closes an inner brace of the emitted code (do not end the splice yet)
}#;   // # is on the outside: it attaches to the `{` of the emitideka block itself, leaving the emitted construct open
```

Braces opened in one `emitideka` fragment are closed by `#};` in a later fragment, so the spliced construct is balanced across the whole splice even though no single fragment is balanced on its own.

<a id="spliced-code-generation-example"></a>
### Spliced code generation example

The following generates a `dispatch` function whose `switch` body is built case-by-case in a comptime loop:

```
#def NUM_OPS 4;

comptime
{
    byte*[NUM_OPS] op_names = ["add", "sub", "mul", "div"];

    // Step 1: open the function and switch, then exit emitideka with }#
    emitideka
    {
        def dispatch(int id, int a, int b) -> int
        {
            switch (id)
            {
    }#;

    // Step 2: comptime loop emits one case per op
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

    // Step 3: close switch and function using #}; to avoid ending emitideka
    emitideka
    {
                default { return -1; };
           #};   // closes switch body
       #};       // closes function body
    };
};
```

Pass 4 collects all of the emitted fragments in order and finalizes `dispatch` as a single coherent function. The comptime loop runs during Pass 3 and is never present in the output binary.

<a id="copmtime-execution-order"></a>
### `comptime` Execution Order

- Blocks run in program order, once each, before the program is typed and code is generated.
- What a block emits with `emitideka` is spliced into the program at the position of the block, before the next block runs. A later block sees the definitions an earlier block emitted.
- A block sees the program as parsed up to its own position, including imported files. Definitions further down the source are not visible to it.
- Scalar, `data` and pointer locals of a top-level block are kept for the blocks that follow, so a later block can read them. Locals whose names start with `__` are internal and are not kept. Strings, arrays and structs are not carried over.
- Output from `compiler.io.console.print` and `println` appears in the compiler's output while it compiles.

```
comptime { int k = 7; emitideka { def foo() -> int { return 5; }; }; };

comptime
{
    // sees foo, emitted above, and k, kept from the block above
    IDKC_SYMENTRY e = compiler.symbol_table.lookup("foo");
    compiler.io.console.println(f"{e.kind} {k}");     // function 7
};
```

<a id="comptime-placement"></a>
### Where `comptime` can appear

A `comptime` block can be written anywhere a block of code or a list of members can be written: at the top level, in namespaces, in function bodies and any block or loop inside them, and among the members of a `struct`, `union` or `object`. What the block emits with `emitideka` takes the place of the block.

In a function body the emitted text is statements. Among the members of a `struct`, `union` or `object` the emitted text is members, so it can declare data members and, in an object, methods:

```
struct S
{
    int a;
    comptime { emitideka { int b; }; };    // S has a, b and c
    int c;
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
```

The emitted members of an object are added after the object is parsed. They take part in code generation like written members, but are not seen by the inheritance merge of the parser.

<a id="comptime-named-scope"></a>
### Named blocks, `goto` and scope

A `comptime` block can be given a name, and `goto name;` runs it. The scope of the name follows where the block is written:

- A named block at the top level is global. A `goto` to it is valid from any body, and runs the block there: the block executes at compile time and what it emits is placed where the `goto` stands.
- A named block written inside a function body is local to that body. A `goto` in another body, or in a global block, cannot see it, and is a compile error.
- A `label` of the same name inside a body is a plain `goto` target and takes precedence over a block of that name.

```
comptime A
{
    // goto B;   // error: B is local to main, a global block cannot see into it
    emitideka { println("A"); };
};

main() -> int
{
    goto A;                  // valid, A is global: "A" is emitted here
    comptime B { emitideka { println("B"); }; };
    goto B;                  // valid, B is local to main
    return 0;
};
```

A global named block still runs once at its own position as well, like any other top level block.

<a id="compiler-namespace-anywhere"></a>
### The `compiler` namespace outside `comptime`

`compiler.` can be written in runtime code too, not only inside `comptime` blocks. Once all `comptime` blocks have run, every expression that starts at `compiler` is executed at compile time and replaced by its value, a constant in the program:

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
- In an expression, its value must be a number, bool, char or string; the program then holds that constant.
- Everything the expression uses must itself be known at compile time. A runtime variable inside it is a compile error.
- A function body is folded once, when the program is finished, so a function that is called from a `comptime` block still runs its `compiler.` code there, at the time of that call.

<a id="idkvm-blocks"></a>
### Dumping the VM and running it again: `idkvm`

The compile-time VM (IDKVM) can write its program out as text, and an `idkvm` block can run text back in. Together with `compiler.idkvm.stack.print()` this lets compile-time code save, read, inspect and re-execute the VM program it is part of:

```
comptime
{
    compiler.io.console.println("\nHello during comptime inside main()!\n");   // first hello
    compiler.idkvm.dump("helloworld.ivm");                                      // the VM program as text
    byte* code = compiler.io.file.readall("helloworld.ivm");
    compiler.idkvm.stack.print();                                               // frames, locals, operand stack
    idkvm
    {
        ~$code;                                                                 // run the dumped text here
    };
};

!!FRTStartup()->int->0;
```

The output is, in this order: the first hello, the `[IDKVM STACK]` report, then the hello again. The dump holds the `comptime` block's own program, so running it replays its output. The report goes to the error output, and the console output is flushed before it is written so the two stay in order.

An `idkvm` block is written inside a `comptime` block and ends with `;`. Each non-empty line of its body is one of:

- **`~$name;`** runs the IDKVM assembly text held by the local `name`, which must be a local of the surrounding block. The text is a `.ivm` dump, as written by `compiler.idkvm.dump`. Its main block runs at this point on top of the current frames, and its `HALT` ends only that run. This `~$` assembles text at compile time in the VM. It does not parse IDEKA source, which is what [codification](#codification) does outside an `idkvm` block.
- **An instruction**: an opcode name followed by its operands, one instruction per line. An operand is an integer, a type tag name such as `INT` or `BOOL`, a quoted string, or the name of a local of the surrounding block, which stands for its slot number. `PUSH value [TAG]` pushes a value, and the tag defaults to `INT` for integers, `BYTES` for strings and `DOUBLE` for numbers with a decimal point. `//` starts a comment.

```
comptime
{
    int x = 0;
    idkvm
    {
        PUSH 41 INT      // push 41
        PUSH 1
        ADD
        LOCAL_SET x      // x is slot-resolved
    };
    compiler.io.console.println(f"{x}");     // 42
};
```

An unknown opcode, an operand that is not valid for its instruction, or a `~$` of a name that is not a local is a compile error.

---

<a id="you-can-also-use-inline-assembly-directly"></a>
## You can also use in-line assembly directly:
Assembly in IDEKA is done AT&T style.  
The constraints follow the block in the pattern `outputs : inputs : clobbers`
Here's an example:
```
_exchange64(i64* ptr, i64 value, i64* out) -> void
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
    .retry_xchg64:
        ldaxr x0, [$0]
        stlxr w3, x1, [$0]
        cbnz  w3, .retry_xchg64
        str   x0, [$2]
    } : : "r"(ptr), "r"(value), "r"(out) : "x0", "w3", "memory";
    #endif;
};
```
Here, the clobber list is `"r"(ptr), "r"(value), "r"(out) : "x0", "w3", "memory";`  
Using `volatile` tags the assembly block for the compiler, saying do not touch this for any reason.

<a id="volatile-asm"></a>
### `volatile asm`

An `asm` block has this shape:
```
asm { instructions } : outputs : inputs : clobbers;
```

- The body is AT&T syntax.
- Operands are numbered `$0`, `$1`, ... in order, outputs first and then inputs. Write a literal dollar sign as `$$`, as in `roll $$16, %eax`.
- Each output and input is a constraint string with the value in parentheses: `"=r"(r)` is an output in a register, `"r"(x)` an input in a register.
- Clobbers name the registers the body overwrites, plus `"memory"` if it writes memory behind the compiler's back.
- Any section may be empty, but the colons stay.

`volatile` tells the optimizer the block has effects it cannot see. Without it, a block whose outputs are unused may be removed, merged with an identical one, or moved. With `volatile` the block is emitted exactly where it is written, every time it runs. A block with side effects only, such as a barrier or a system call, must be `volatile`.

An `asm` block is tagged `Unsafe.ASM` by the effect system.

```
#import <standard.idk>;

using standard::io::console;

def swap_halves(uint x) -> uint
{
    uint r;
    volatile asm
    {
        movl $1, %eax
        roll $$16, %eax
        movl %eax, $0
    } : "=r"(r) : "r"(x) : "eax", "memory";
    -> r;
};

def main() -> int
{
    println(f"{swap_halves(0x00010002u)}");       // 131073 (0x00020001)
    -> 0;
};
```

---

<a id="atomic-operators"></a>
# Atomic Operators

Atomic operators read and write memory as one indivisible step, so several threads can use the same variable without a lock. Every atomic operation is sequentially consistent. Atomic operators are spelled with `@`, the bitwise ones with a backtick first and then `@`, exactly like the plain bitwise operators start with a backtick.

<a id="atomic-types"></a>
## Atomic types

`@` in front of a built-in type makes it atomic. It works anywhere a type works: variables, parameters, return types, pointers.

```
@int counter = 0;
foo(@int, @byte) -> @int;
@int* p = @counter;    // pointer to an atomic int, see Atomic pointers
```

`@` followed by a variable is still address-of (`@x`). `@` followed by a type is the atomic prefix: a built-in type (`int`, `long`, `byte`, `signed`, `unsigned`, ...) or a struct type (`@P p;`).

Integers, `bool`, `char`, `byte`, `data` up to 64 bits, pointers, arrays of these and structs can be atomic. There is no atomic `float` or `double`: `@float x;` is an error.

### Atomic structs

`@` in front of a struct type makes the variable atomic, and `@struct` declares a struct whose members are all atomic:

```
struct P { int x; long y; };
@struct Q { int a; long b; };

@P p;             // every member of p is atomic
p.x @+= 3;        // fine
Q q;              // members of Q are always atomic
q.a @+= 5;
long old = q.b @>< p.y;
// p.x += 1;      // error, p.x is atomic, use @+=
// p.x + 1;       // error, use @+
// q.a++;         // error, use q.a @++
```

An atomic struct is atomic per member: each member access is one atomic operation of the member's width, and the struct as a whole is not read or written as one unit. Every operation on a member follows the rules for atomic values below. Members that are structs or arrays are atomic in turn, down to their integer and pointer elements. There is no atomic float, so using a `float` or `double` member of an atomic struct is an error.

### Atomic arrays

`@int[8] a;` is an array whose elements are atomic. Element operations such as `a[i] @+= 1` are atomic. The array as a whole is not one atomic unit: `b = a` is a plain copy of the elements.

### Rules for atomic values

| Code | Result |
|---|---|
| `int y = 10 @+ x;` | fine, the result of an atomic operator is a plain `int` |
| `int y = 10 + x;` | error, `x` is atomic, use `@+` |
| `x += 1;` / `x++;` | error, use `x @+= 1;` / `x @++;` |
| `x = 5;`, `int y = x;` | plain store and read of an atomic variable, allowed |
| `x == 5`, `x < y` | comparisons are allowed |

A plain read or store of an atomic variable is a single aligned access and is allowed. Only the operators that read, change and write back (`+`, `-`, `++`, compound assignment, the bitwise forms) are refused on an atomic operand.

### Atomic pointers

A pointer type has two places that can be atomic, the value it points to and the pointer itself, and each has its own mark:

| Type | The pointee | The pointer |
|---|---|---|
| `int* p` | plain | plain |
| `@int* p` | atomic | plain |
| `int@* p` | plain | atomic |
| `@int@* p` | atomic | atomic |

`@T*` is a pointer to an atomic `T`. The pointer is an ordinary pointer, so it can be changed with plain operators, and every operation through it on the `T` has to be atomic. `T@*` is an atomic pointer: every operation on the pointer itself has to be atomic. `@T@*` is both. The `@` before `*` is the same symbol as the atomic load operator `@*`, so `@*` right after a type is read as the atomic pointer mark.

```
@int  v = 7;
@int* p = @v;       // pointer to atomic int
p++;                // fine, the pointer is plain
*p @+= 1;           // the int is atomic
// *p += 1;         // error, use *p @+= 1

@int@* q = @v;      // atomic pointer to atomic int
q @+= 1;            // atomic pointer arithmetic, steps by sizeof(int)
q = q @+ 2;         // fine
int* r = q;         // reading the pointer is fine
// q++;             // error, use q @++
// q + 1            // error, use q @+ 1
```

The mark belongs to the type, so `@int@* t, u;` declares two atomic pointers to atomic ints. Every pointer of a type can carry its own mark: `@int@*@* pp` is an atomic pointer to an atomic pointer to an atomic int, `@int*@* p` is an atomic pointer to a plain pointer to an atomic int. The marks follow the type, so `@*pp` yields an `@int@*` and `@*@*pp` yields the `int`. Taking the address of a variable of type `@int@*` gives a pointer to an atomic pointer. There is no atomic `float` or `double`, so `@float* p` is an error, and `float@* p` is an atomic pointer to a plain float.

The reflection record of a type (`IDKC_TYPESYS`) has `atomic_val`, set when the value or the pointee is atomic (`@T`, `@T*`), and `atomic_ptr`, set when the pointer itself is atomic (`T@*`). `atomic_ptr` describes the outermost pointer.

Atomic pointer arithmetic counts elements, like plain pointer arithmetic, so `p @+ 2` moves by `2 * sizeof(int)` bytes.

<a id="atomic-ops-list"></a>
## Operators

### Arithmetic

| Operator | Meaning | Plain equivalent |
|---|---|---|
| `a @+ b` `a @- b` `a @* b` `a @/ b` `a @% b` | atomic arithmetic | `+ - * / %` |
| `x @++` `x @--` | atomic increment and decrement, postfix gives the old value | `++ --` |
| `@++x` `@--x` | prefix gives the new value | |
| `x @+= v` `x @-= v` `x @*= v` `x @/= v` `x @%= v` | atomic in place, gives the new value | `+= -= *= /= %=` |

`a @+ b` reads both operands atomically and then adds. It does not write anything. `x @+= v` is one locked read-modify-write of `x`.

`@+ @-` bind like `+ -`, `@* @/ @%` bind like `* / %`.

### Bitwise

| Operator | Meaning |
|---|---|
| `` a `@& b `` | atomic bitwise and |
| `` a `@\| b `` | atomic bitwise or |
| `` a `@^\| b `` | atomic bitwise xor |
| `` a `@!& b `` | atomic bitwise nand |
| `` a `@!\| b `` | atomic bitwise nor |
| `` a `@^!\| b `` | atomic bitwise xnor |
| `` x `@&= v `` and the other five with `=` | atomic in place |

The bitwise atomic operators bind like their plain counterparts.

<a id="tied-atomic-types"></a>
### Tied atomic types

`~@int x;` is a tied atomic `int`: the value is owned by `x` (see [Ownership with the tie operator `~`](#ownership-with-the-tie-operator)) and every operation on it is atomic. `~@` is one token, the tie always comes first and the order is never `@~`:

```
~@int x = 5;
int r = take(~x);     // moves the value out
// @~int y = 5;       // error, the tie goes first, write ~@int
```

`@~int` is an error and the diagnostic shows `~@int` as the fix.

Untying a tied atomic, `~x`, moves the value out with one atomic exchange that leaves zero in `x`, so two threads can never both take the value. Like any moved value, `x` cannot be used afterwards.

An atomic swap cannot involve a tied value. In `~@int z = x @>< y;` where `x` and `y` are tied, `z` would get the old value of `x` while `y` also holds it, which is two copies of one owned value, so `@><` with a tied operand is an error.

### Swap

`x @>< y` swaps `x` and `y` and gives the old value of `x`:

```
int x = 5, y = 10;
int z = x @>< y;    // z == 5, x == 10, y == 5
```

Both operands of `@><` must have the same bit width: swapping an `@int` with an `@long` is an error.

`@><` binds looser than every other binary operator. It is two atomic exchanges, one on each operand, not one step on both. Another thread can see the moment between them. If `y` is not a variable (a literal or an expression) only `x` is written.

### Atomic load

Prefix `@*p` loads the value `p` points to atomically, and loads chain: `@*@*pp` loads the pointer `pp` points to and then loads the value that pointer points to, which is how a lock-free list is walked from an `@Node@*@* head`. `a @* b` with a left operand is multiplication, `@*p` with nothing on the left is the load. Taking the address of a dereference is redundant, so `@*p` is never address-of.

**An integer is an address.** `*x` and `@*x` also work on an integer: the integer is the address, and the value read there has the integer's own type, so `*0xFFFFFFFF` reads a `uint` at that address and `@*@*x` on a `ulong` reads a `ulong` at the address `x` holds and then a `ulong` at the address that value holds. Every scalar type except `float` and `double` can be dereferenced this way (integers, `byte`, `char`, `bool`, `data{N}`, enums). A `float` or `double` is not an address, so `*f` and `@*f` are compile errors. Whether the address is valid is the programmer's concern. A value narrower than a pointer is zero extended.

### Where atomic operators cannot be used

| Case | Result |
|---|---|
| `^` (power), `<<`, `>>`, `` `^\|!& `` | no atomic form, error inside atomic code |
| float or double operands, `@float`, `@double`, a float member of an atomic struct | error, there is no atomic float |
| a plain operator on an atomic struct member (`p.x += 1`, `q.a * 2`) | error, use the atomic form |

Everything else works the same on x86_64, i386, ARM64, ARM32 and Thumb-2. The atomic operations are lowered by each target's backend: lock prefixed instructions and compare exchange loops on x86, load acquire / store release exclusive loops on ARM64, load / store exclusive loops between full barriers on ARM32 and Thumb-2. Atomic accesses are as wide as the type, and a pointer is as wide as the target's pointer.

<a id="atomic-loops"></a>
## Atomic loops

`@for`, `@while` and `@do` are loops where every operation is made atomic by the compiler, so the loop body is written with plain operators. `@do` takes both `do` forms, `@do { ... };` and `@do { ... } while (cond);`:

```
@int total = 0;
@for (int i = 0; i < 1000000; i++)
{
    total += i;           // total @+= i
};
```

Inside an atomic loop each `+ - * / %` and bitwise operator becomes its atomic operator, `++` and `--` become `@++` and `@--`, and compound assignments become their atomic compound form. Comparisons, plain stores and plain reads stay as they are. If an operation cannot be made atomic the compiler reports an error: `^`, shifts, `` `^|!& ``, and operands that are not integers or pointers.

### Calls inside atomic loops

A function called from an atomic loop must already be atomic, all the way down. The compiler does not rewrite it and generates nothing for it. It checks the body of the called function and of every function that one calls in turn, and any plain operation in them is an error: `+ - * / %` and the bitwise operators, `++` and `--`, and compound assignments. They have to be written in their atomic forms. Comparisons, plain stores and plain reads are fine, and so is everything inside an `@for`, `@while` or `@do` in the callee.

```
bump() -> void { counter @+= 1; };
step() -> void { bump(); bump(); };

@for (int i = 0; i < 1000000; i++) { step(); };    // counter gains 2000000 atomically
```

```
bump() -> void { counter += 1; };                   // error when called from an atomic loop, use @+=
```

It is an error to call, inside atomic code, anything that has no body the compiler can follow:

- a function pointer
- an `extern` function or other prototype without a body
- a variadic function
- a constructor call, a type function call or a compiler built-in

Recursive functions are fine, each function is checked once.

Inside `comptime` the same rules are checked by the IDKVM code generator, which runs atomic code as its plain operations on its one thread. Plain operations in a function called from an atomic loop are an error there too, and so is an `@><` on a tied value.

## Effects

Using an atomic operator, an atomic compound assignment, `@for`, `@while` or `@do` introduces [`Sync.Atomic`](#effects) in the function that contains it. A function that calls such a function inherits the effect, so `# effect {!Sync.Atomic}` rejects both.

## Comptime

The IDKVM runs one thread, so inside `comptime` every atomic operator runs as its plain operator. `@><` swaps simple variables, the same restriction as compound assignment and `++` in comptime.

---

<a id="async-functions"></a>
# Async Functions

An `async` function is declared with `async` before the calling convention position. Async is colorless: the function is called like any other function, and the compiler decides when a call becomes a concurrent task. There is no `await` keyword and no future type in the source. The future is implicit.

The validation of async tagging is performed by the borrow checker. To validate your async code, use `--borrowcheck` at the command line when compiling. You can always use `--borrowcheck-warn` instead to continue ensuring overall compilation still succeeds.

```
async fill(i32* table, i32 lo, i32 hi) -> void
{
    i32 i = lo;
    while (i < hi) { table[i] = i + 1; i++; };
};
```

Example of `async` used with a calling convention:
```
async vectorcall some_simd_func(...) -> SIMDResult*;
```

<a id="when-a-call-launches-a-task"></a>
### When a Call Launches a Task

A call to an async function launches a task only in one of these positions:

| Position | Example |
|----------|---------|
| Statement expression | `fill(@t[0], 0, 512);` |
| Variable initializer | `i64 s = sum_range(@t[0], 0, 512);` |
| Right-hand side of an assignment | `s = sum_range(@t[0], 0, 512);` |

Any other position (an argument, an operand, a condition) is an ordinary synchronous call.

```
fill(@t[0], 0, 512);                      // launches a task
i64 s = sum_range(@t[0], 0, 512);         // launches a task
print(sum_range(@t[0], 0, 512));          // synchronous: the call is an argument
```

<a id="when-an-async-task-is-joined"></a>
### When an Async Task is Joined

A task is joined at the earliest of:

1. The first use of its result variable.
2. The end of the enclosing block.

Joins at block end are emitted through `defer`, so they run in reverse order of launch (free first, then join). A task that returns `void` has no result variable and is joined at block end.

<a id="async-requirements"></a>
### Async Requirements

Async lowering uses the threading library and the heap runtime, so the program must import it:

```
#import <standard.idk>, <atomics.idk>, <threading.idk>;
```

Without it the compiler reports: `[ASYNC] error: async lowering needs the threading library; add #import <threading.idk>;`

<a id="async-methods"></a>
### Async Methods

A method of an object can be `async`. It is written inside the object body without `def`, and its tag is attached after the body with `this` naming the method itself:

```
object Pool
{
    i32 base;
    def __init(i32 b) -> this { this.base = b; return this; };
    def __exit() -> void { return; };
    def __expr() -> i32 { return this.base; };

    async fill(i32* t, i32 lo, i32 hi) -> void
    {
        i32 i = lo;
        while (i < hi) { t[i] = i + this.base; i++; };
    } #<Disjoint>(this);
};

def main() -> int
{
    Pool p(10);
    i32[8] t;
    p.fill(@t[0], 0, 8);        // launches a task; the receiver is passed to it by address
    return 0;
};
```

A method call launches a task in the same positions as a function call (see [When a Call Launches a Task](#when-a-call-launches-a-task)). The receiver is the first argument of the task. For the borrow checker the method is a function whose first parameter is `this`.

A method call is lowered to a thread when the object is declared at the top level and the receiver is a plain variable or `this`. Any other receiver (a member access, an array element) or an object inside a namespace keeps the call synchronous.

<a id="async-tags"></a>
## Async Tags

By default the compiler infers what each async function reads and writes and orders conflicting tasks sequentially. A **tag** states relations between calls so that independent work can overlap.

<a id="defining-an-async-tag"></a>
### Defining an Async Tag

```
async Tag(a, b)
{
    a # b;
    b > a;
};
```

A tag has a name, a list of formal parameters, and a body of relation statements. Each statement is `lhs OP rhs` where `lhs` and `rhs` are formal parameters.

<a id="asyncs-relation-operators"></a>
### Async's Relation Operators

| Operator | Meaning | Kind |
|----------|---------|------|
| `a # b` | Disjoint: `a` and `b` touch disjoint memory | Claim, checked |
| `a ~ b` | Commute: overlapping accesses are atomic, any order is correct | Claim, checked |
| `a ! b` | Mutual exclusion: never run at the same time, any order | Enforced with a mutex |
| `x > y` | `y` waits for `x`: `x` must finish before `y` starts | Ordering |

`#` and `~` are claims about the code. The compiler verifies them and rejects a contradicted claim. `!` is enforced: each `!` group gets a global `Mutex` that the task holds while it runs. `>` is an ordering edge between two calls.

A relation between a parameter and itself (`a # a`) applies between two calls of the same function.

Every relation operator introduces an effect on the functions it binds. See [Async and effects](#async-and-effects).

<a id="attaching-an-async-tag"></a>
### Attaching an Async Tag

A tag is attached after the function body with `#<Tag>(targets)`:

```
async sum_range(i32* table, i32 lo, i32 hi) -> i64
{
    ...
} #<After>(this, fill);
```

The targets bind positionally to the tag's formal parameters. A target is one of:

| Target | Binds to |
|--------|----------|
| `this` | The function being defined |
| `name` | The async function `name` |
| `name(types)` | The overload of `name` with those parameter types |
| `name(types)->ret` | The overload with those parameter types and return type |

Several clauses may be attached to one function: `} #<A>(this) #<B>(this, other);`

<a id="footprints-and-checking"></a>
### Footprints and checking

For each async function the compiler computes a footprint: a set of `(param, const)` terms over half-open ranges with read, write or free modes. Reads never conflict with reads. Operations from `standard::atomic` count as atomic accesses.

| Situation | Result |
|-----------|--------|
| A `#` or `~` claim is contradicted by the code | `async_contradiction`, always fatal, printed even in warn mode |
| Two calls conflict and no relation covers them | `async_conflict`: downgraded to sequential execution in warn mode, an error under `--borrowcheck` |

<a id="static-errors"></a>
### Static errors

- A tag attached to a function that is not `async`.
- An unknown tag name.
- A target count that does not match the tag's arity.
- A target that is unknown or not async.
- A target type list that matches no overload.

<a id="async-and-effects"></a>
### Async and effects

Async work introduces effects, so it can be tracked and excluded like any other effect. See [The Effect System](#IDEKA-effect-system).

**Launching a task.** A call to an async function in a launching position introduces all of:

| Effect | Because |
|--------|---------|
| `Mem.Heap` | the frame is allocated with `fmalloc` |
| `Process.Spawn` | the task is a thread |
| `Sync.Wait` | the task is joined |
| `Deferral` | the join and the free are emitted as `defer` |

A call to the same function in a position that does not launch (an argument, an operand, a condition) is synchronous and introduces only the function's own effects. The launch effects apply to methods in the same way.

`# attenuate` on a task contains the effects of the task's body. It does not hide the launch effects from the function that launches it.

**Relations.** Each relation operator introduces an effect on the functions it binds:

| Operator | Effect | Functions that get it |
|----------|--------|-----------------------|
| `a # b` | `Sync.Disjoint.Partition` | both sides |
| `a ~ b` | `Sync.Atomic` | both sides |
| `a ! b` | `Sync.Lock` | both sides |
| `b > a` | `Sync.Wait` | the waiting side (`b`) |

A function bound to a relation by a tag therefore carries the effect to its callers. A caller that excludes the effect, such as `# effect {!Sync}`, is reported when it calls such a function.

```
async Disjoint(a) { a # a; };

async fill(i32* t, i32 lo, i32 hi) -> void { ... } #<Disjoint>(this);   // introduces Sync.Disjoint.Partition

def rt_step(i32* t) -> void
{
    fill(t, 0, 8);          // Sync.Disjoint.Partition, plus the launch effects
} # effect {!Sync};         // reported
```

<a id="async-lowering"></a>
### Async Lowering

For each launched call the compiler generates a frame struct `__af_N` holding the arguments and result, a trampoline `__af_N_run`, and a `thread_create` call. For a method call the receiver is the first member of the frame and the trampoline calls the method on it. Each `!` group gets a global `Mutex __am_i`. The threading and heap runtime functions are added as DCE roots.

<a id="async-example"></a>
## Example

```
async Disjoint(a) { a # a; };
async After(a, b) { b > a; };

async fill(i32* table, i32 lo, i32 hi) -> void { ... } #<Disjoint>(this);
async sum_range(i32* table, i32 lo, i32 hi) -> i64 { ... } #<After>(this, fill);

def main() -> int
{
    i32[1024] table;
    fill(@table[0], 0, 512);          // runs concurrently with the next call
    fill(@table[0], 512, 1024);       // disjoint ranges, no conflict
    i64 lo = sum_range(@table[0], 0, 512);     // waits for fill
    i64 hi = sum_range(@table[0], 512, 1024);
    return (int)(lo + hi != (i64)524800);      // joins at first use of lo and hi
};
```

---

<a id="modules-and-build-blocks"></a>
# Modules and Build Blocks

A module is a named unit of a program with its own build settings. Modules let one file hold several programs, let modules be pulled in from other files with `from`, and let each module opt in to checks such as borrow checking.

A module is either **defined** in place or **referenced** from a source file.

<a id="defining-a-module"></a>
## Defining a module

```
module Name
{
    def main() -> int { ... };
}
# build
{
    #[entrypoint] = this,
    #[name] = prog,
    #[borrow_check] = true,
    #[requires] = {Logging, Net},
};
```

- The body accepts every top-level statement except `module`. A module cannot declare a module or a module reference inside itself.
- The `# build { ... };` block follows the body. Entries are comma-separated `#[tag] = value`.
- `module Name;` with no body and no `from` is an error.

<a id="referenceing-a-module-with-from"></a>
### Referencing a module with `from`

```
module TargetName from "target_source.idk";   // module from a file
module TargetName from <target_source.idk>;   // module from the standard library
```

This declares `TargetName` as the module of that name found in the given source.  
Quotes give a path resolved relative to the including file, then relative to the working directory; angle brackets name a standard library module.  
A missing file or an include cycle is an error.

A referenced module is not part of a build until a module lists it in `#[requires]`.

<a id="using-modules-with-requires"></a>
### Using modules with `#[requires]`

`#[requires] = {M1, M2, M3, ...}` lists the modules a module uses. Each name must be a module defined in the same file or declared with `module ... from`.

```
module Logging from "logging.idk";
module Net     from <net.idk>;

module App
{
    def main() -> int { ... };
}
# build
{
    #[requires] = {Logging, Net},
};
```

<a id="module-placement"></a>
## Placement

- `module` is contextual: it is a module only in the form `module IDENT { ...`, `module IDENT from ...;` or `module IDENT;` at top level.
- Modules are top-level only. It is an error inside a function, a namespace or another module.

<a id="build-tags"></a>
## Build tags

A tag is written `#[name] = value`. The value forms are:

| Form | Used by |
|---|---|
| `name` | `entrypoint`, `name`, `target`, `subsystem`: a single name |
| `true` / `false` | `debug`, `borrow_check`, `effect_check`, `dce` |
| `{A, B, ...}` | `requires`, `using`, `platform`: a list |
| `{ #[subtag], ... }` | `test`: a block of test subtags |

| Tag | Default | Values |
|-----|---------|--------|
| `entrypoint` | `this` | `this` or a module name |
| `name` | module name | Output name |
| `target` | `executable` | `executable`, `bootloader`, `compact`, `library`, `driver` (validated only, other targets are not yet routed) |
| `subsystem` | the config's `subsystem` | `console`, `windows` or `gui` (the same as `windows`). Overrides the config for this module, so one program can be a GUI program without a console while the compiler stays a console program. Windows output only |
| `debug` | `false` | bool |
| `borrow_check` | `false` | bool |
| `effect_check` | `false` | bool |
| `dce` | `true` | bool, `false` makes every function of the module a DCE root |
| `requires` | `{}` | List of module names this module uses |
| `using` | `{}` | List of namespaces, acts as a global `using` |
| `platform` | `{}` (any) | List such as `{Windows, Linux, Darwin}`, case-insensitive |
| `test` | none | Block of test subtags, see [`#[test]`](#build-test) |

An unknown tag is an error. Every tag except the `test` subtags needs a value, so a bare `#[borrow_check]` is a parse error.

```
#import <standard.idk>;
using standard::io::console;

module Main
{
    def main() -> int
    {
        println("hi\0");
        -> 0;
    };
}
# build
{
    #[name] = hello,
    #[borrow_check] = true,
    #[dce] = false,
    #[platform] = {Linux, Windows},
    #[using] = {standard::io::console}
};
```

<a id="build-test"></a>
### `#[test]`

`#[test] = { ... }` holds subtags that describe what a build is expected to do, so the compiler's own test programs can check failures. The only subtag is `#[expect_build_fail]`. A bare subtag means `true`, and `= false` is also accepted.

With `#[expect_build_fail]` the build is expected to fail. A failed build is reported as `Failed as expected` and exits with code 0. A build that succeeds is reported as an error and exits with code 1. An unknown subtag is an error.
```
# build
{
    #[borrow_check] = true,
    #[test] =
    {
        #[expect_build_fail]
    }
};
```

<a id="overrides-and-locks"></a>
### Overrides and locks

A module can set tags on other modules:

```
#[override for {Logging}] = { #[borrow_check] = true },
```

Overrides are applied breadth-first from the entry module, so the override closest to the entry wins. The override target must be a known module. `entrypoint` cannot be overridden, and an override block cannot itself be locked.

`!+` before a tag locks it: `!+#[borrow_check] = false`. A locked tag ignores overrides.

The command line flags `--borrowcheck` and `--effects` force the checks on for every module, including locked ones.

<a id="modular-programs"></a>
### Modular Programs

A module in the root file is a program if it defines `main` or sets `#[entrypoint] = this`. A file with several programs builds each one separately (one subprocess per program, equivalent to `--module NAME`). Only the entry module of a build keeps its `main`. If no program is found, the compiler reports an error. If `platform` does not include the current platform, the build reports a platform mismatch.

Modules in the same file see each other without `from`. A sibling that is not reached through `#[requires]` is not in the entry's module graph, so its checks are off for that build.

Flatten order is dependencies first, then siblings, then the entry module last.

<a id="per-module-checks"></a>
### Per-module checks

The borrow checker, the effects checker and dead code elimination are applied per module. Violations are attributed to the function that owns them and filtered to the modules with the check enabled. Violations with an unknown owner are kept. Each live checked module prints one line:

```
[INFO] [FBC] ► Borrow checking Name
```

<a id="output"></a>
## Output

```
build/<name>/<Platform>/Release/<name>[.exe]
build/<name>/<Platform>/Debug/<name>[.exe]
```

When a file builds several programs the last line is `Compilation successful: build/{A, B} (executable)`.

<a id="command-line"></a>
## Command line

| Flag | Meaning |
|------|---------|
| `--module NAME` | Build only the named program |
| `--borrowcheck` | Force the borrow checker on for every module |
| `--effects` | Force the effects checker on for every module |

<a id="module-errors"></a>
## Errors

| Error | Cause |
|-------|-------|
| cycle | `from` references form a cycle |
| missing file | `from` names a file that is not found |
| no program | No module defines `main` or sets `#[entrypoint] = this` |
| platform mismatch | `platform` excludes the current platform |
| unknown tag | A `#[tag]` that does not exist |
| unknown override target | `override for {M}` names an unknown module |
| cannot override `entrypoint` | Override sets `entrypoint` |
| cannot lock an override | `!+` on an override entry |
| nesting | Module or module reference inside a function, namespace or module |

---

<a id="IDEKA-effect-system"></a>
# The Effect System - Algebraic Effect Tracking

See [IDEKA Effect System](https://github.com/kvthweatt/IDEKA/blob/main/docs/effect_system.md) for a more thorough explanation of effects.

Effects are compile-time properties of computation. They describe what a function does beyond its return value - whether it allocates, touches IO, modifies memory, hooks into running code, or any other observable behavior.  
The compiler tracks these properties statically, enforces constraints across call chains, and erases them entirely before codegen and has zero runtime cost.

---

<a id="effect-overview"></a>
## Overview

An effect is a label. An effect is a set of relationships between other effects.  
The algebra is what makes it possible for the compiler to reason about functions without inherently knowing what the labels mean.

There are two annotation sites: origin and boundary.

**Origin** (`# effect {}`) declares what effects a function introduces.

**Boundary** (`# attenuate {}`) declares what effects are contained and cannot
escape a function's interface.

Everything in between is inferred. Effects propagate transitively up the call chain
without annotation. If `a` calls `b` calls `c`, and `c` introduces `Mem.Heap`,
then `a`'s transitive effect set includes `Mem.Heap` even if `b` has no annotation.
The compiler computes this through fixed-point propagation over the full call graph.

<a id="effect-syntax"></a>
## Syntax

<a id="effect-declaration"></a>
### Effect declaration

```
effect Name { expr };
effect Name.Sub { expr };
```

Declares a user-defined named effect. The body is an effect algebra expression.
Effect names may be dot-separated to express namespacing. User-defined effects
compose on top of built-in effects.

```
effect ShadowStack { *Hook & !@Unsafe & !Mem.Heap };
effect RealTime    { !Mem.Heap & !IO & !Throw };
effect NetworkIO   { *IO.Socket & [Mem.Write | Mem.Read] };
```

<a id="origin-annotation"></a>
### Origin annotation

```
def foo() -> void # effect { expr };
def foo() -> void { ... };
```

Declares that `foo` introduces the effects described by `expr`. The annotation goes
on the prototype. Definitions inherit it -- you do not need to repeat the tag on the
definition site.

Tags may be chained in any order after contracts:

```
def foo() -> void : SomeContract # effect {*Mem.Heap} # attenuate {IO};
def foo() -> void { ... };
```

Tags may also appear after the closing brace of a definition body:

```
def foo() -> void
{
    ...
} # effect {*IO.Console};
```

<a id="effect-operator-set"></a>
## Operator Set

All operators are only valid inside `effect {}` and `# attenuate {}` blocks.

<a id="effect-unary-operators"></a>
### Unary operators

| Operator | Meaning |
|----------|---------|
| `*X` | Implies X -- X propagates upward through the call chain |
| `!X` | Excludes X -- X must not be present |
| `~X` | Requires X -- X must already be present |
| `?X` | Weak propagation -- X propagates but can be suppressed |
| `@X` | Explicitly marks X as attenuatable at a boundary |
| `!@X` | Permanently non-attenuatable -- X can never be stripped |
| `^X` | Suppresses X even if something else implies it |
| `..X` | Propagates exactly one level up, then stops |
| `...X` | Propagates indefinitely (this is the default behavior) |
| `<*X` | Propagates to the caller only, not further up the chain |

<a id="effect-binary-operators"></a>
### Binary operators

| Operator | Meaning |
|----------|---------|
| `X & Y` | Both X and Y must hold |
| `X \| Y` | At least one of X or Y must hold |
| `X > Y` | X takes priority over Y at conflict boundaries |
| `X -> Y` | If X is present then Y must also be present |
| `X ^| Y` | Exactly one of X or Y -- exclusive or |
| `X <-> Y` | Mutual implication -- both present or neither |
| `X <-> !Y` | If X present then Y must be absent, and vice versa |

<a id="effect-grouping"></a>
### Grouping

Parentheses `()` and brackets `[]` both group subexpressions and are interchangeable.

<a id="propagation-rules"></a>
## Propagation Rules

1. Effects propagate implicitly up the call chain through fixed-point analysis.
   No annotation is needed at intermediate functions.

2. Only two annotation sites exist: origin (`# effect {}`) and boundary
   (`# attenuate {}`).

3. `*X` in an effect definition means introducing that effect also introduces X.

4. `!@X` means X cannot be stripped at any boundary. The compiler rejects any
   `# attenuate {X}` attempt on a `!@` effect.

5. `?X` propagates unless explicitly suppressed with `^X` somewhere in the chain.

6. `..X` stops propagating after one level up from the annotated function.

7. `...X` propagates indefinitely. This is the default for unannotated effects.

8. `<*X` propagates to the immediate caller only, not further up.

9. Parent effects imply all children. `IO` implies `IO.Console`, `IO.File`, etc.

10. Attenuating a parent blocks all children. `# attenuate {IO}` blocks all `IO.*`.

11. Attenuating a child is precise. `# attenuate {IO.Socket}` only blocks network IO,
    leaving `IO.File` and all other `IO.*` to propagate normally.

12. Attenuation applies to transitive effects too. If `foo` calls `bar` which
    introduces `IO.Console`, and `foo` declares `# attenuate {IO}`, then callers
    of `foo` see no IO effect regardless of what `bar` does internally.

<a id="conflict-detection"></a>
## Conflict Detection

When a function's transitive effect set violates a constraint declared by a
user-defined effect it references, the compiler reports a conflict.

<a id="conflict-exclusive-or"></a>
### Exclusive or (`^|`)

`X ^| Y` means exactly one of X or Y may be present in the function's transitive
set. If both are found, it is a conflict.

```
effect ExclusiveIO { IO.Console ^| IO.File };

// Conflict: introduces both sides of the exclusive-or.
def bad() -> void # effect {ExclusiveIO};
def bad() -> void
{
    write_console("x");
    read_file("y");
};

// OK: introduces only one side.
def good() -> void # effect {ExclusiveIO};
def good() -> void
{
    write_console("x");
};
```

<a id="conflict-mutual-implication"></a>
### Mutual implication (`<->`)

`X <-> Y` means both or neither must be present. `X <-> !Y` means if X is present
then Y must be absent.

```
effect ReadOnly { *Mem.Read <-> !Mem.Write };

// Conflict: both Mem.Read and Mem.Write present, violating <-> !Mem.Write.
def bad() -> void # effect {ReadOnly};
def bad() -> void
{
    read_process_memory(addr);
    write_exec_memory(addr, 0);
};

// OK: only Mem.Read present.
def good() -> void # effect {ReadOnly};
def good() -> void
{
    read_process_memory(addr);
};
```

<a id="pure-enforcement"></a>
## Pure Enforcement

`Pure` is a special anchor effect. A function declaring `Pure` must not
transitively introduce any of: `IO`, allocation (`Mem.Heap`, `Mem.Pool`, `Mem.Stack`, `Mem.Virtual`, `Mem.Shared`), `Mem.Write`, `Throw`, `State.Global.Write`. The compiler
verifies this against the full transitive call graph.

```
// OK: only calls other Pure functions.
def add(int a, int b) -> int { -> a + b; } # effect {Pure};

// Violation: calls heap allocator, which introduces Mem.Heap.
def bad() -> int
{
    void* p = allocate_something();
    -> 0;
} # effect {Pure};
```

<a id="built-in-effects"></a>
## Built-in Effects

Built-in effects are defined by the compiler and cannot be redefined or made
self-referential. They are namespaced with `.` -- capital letter distinguishes
effect namespaces from code namespaces (`IO.Socket` vs `standard::io::socket`).

<a id="io-family"></a>
### IO family

| Effect | Description |
|--------|-------------|
| `IO` | Any external communication |
| `IO.Console` | stdin / stdout / stderr |
| `IO.File` | Filesystem read or write |
| `IO.Socket` | Network communication |
| `IO.Pipe` | IPC and named pipes |
| `IO.Device` | Hardware device communication |
| `IO.Serial` | Serial port |
| `IO.USB` | USB device IO |
| `IO.GPU` | GPU command submission |

<a id="alloc-family"></a>
### Mem family

| Effect | Description |
|--------|-------------|
| `Mem` | Any allocation |
| `Mem.Heap` | Standard heap allocation |
| `Mem.Pool` | Pool or arena allocator |
| `Mem.Stack` | Stack allocation (VLAs etc.) |
| `Mem.Virtual` | VirtualMem / mmap -- page-level |
| `Mem.Shared` | Shared memory allocation |

<a id="unsafe-family"></a>
### Unsafe family

All `Unsafe.*` effects carry `!@` -- they are permanently non-attenuatable.

| Effect | Description |
|--------|-------------|
| `Unsafe` | Any unsafe operation |
| `Unsafe.Ptr` | Raw pointer dereference |
| `Unsafe.Cast` | Unsafe type cast |
| `Unsafe.ASM` | Inline assembly |
| `Unsafe.FFI` | Calling foreign functions |
| `Unsafe.Uninit` | Reading uninitialized memory |

<a id="mem-family"></a>
### Mem family

| Effect | Description |
|--------|-------------|
| `Mem` | Any memory operation |
| `Mem.Read` | Any memory read |
| `Mem.Read.Process` | Reading another process |
| `Mem.Read.Kernel` | Kernel memory read |
| `Mem.Read.Mapped` | Mapped file or shared memory read |
| `Mem.Write` | Any memory write |
| `Mem.Write.Process` | Writing another process |
| `Mem.Write.Kernel` | Kernel memory write |
| `Mem.Write.Exec` | Writing executable memory |
| `Mem.Write.Mapped` | Mapped file or shared memory write |
| `Mem.Exec` | Executing memory directly |
| `Mem.Exec.JIT` | JIT-compiled execution |
| `Mem.Exec.Shellcode` | Raw shellcode execution |
| `Mem.Volatile` | A [`volatile asm`](#volatile-asm) block |
| `Mem.Heap` | Standard heap allocation |
| `Mem.Heap.Allocator` | Returns a fresh allocation that must be released (read by the borrow checker) |
| `Mem.Heap.Deallocator` | Releases the pointer it is given. Both tags on one function make a reallocation |
| `Mem.Pool` | Pool or arena allocator |
| `Mem.Stack` | Stack allocation (VLAs etc.) |
| `Mem.Stack.Allocator` / `Mem.Stack.Deallocator` | Roles for stack allocators |
| `Mem.Virtual` | VirtualAlloc / mmap, page-level |
| `Mem.Virtual.Allocator` / `Mem.Virtual.Deallocator` | Roles for page-based allocators |
| `Mem.Shared` | Shared memory allocation |

There is no separate allocation family: everything that allocates or releases memory lives under `Mem`. The borrow checker decides what allocates and what releases from the `.Allocator` and `.Deallocator` labels, not from function names, so a function you tag as an allocator is tracked for leaks, double free, and use after free.

<a id="sync-family"></a>
### Sync family

| Effect | Description |
|--------|-------------|
| `Sync` | Any synchronization operation |
| `Sync.Lock` | Mutex or critical section |
| `Sync.Atomic` | Atomic operations |
| `Sync.Signal` | Signals or events |
| `Sync.Wait` | Blocking wait |
| `Sync.Disjoint` | Work on disjoint data, no synchronization needed |
| `Sync.Disjoint.Partition` | Disjoint partitions of data: the `#` async relation |

The async relation operators and task launches introduce these effects. See [Async and effects](#async-and-effects).

<a id="control-family"></a>
### Control family

Control effects describe how a function's control flow is built. `!Control` states a function with no branches, no loops and no jumps.

| Effect | Description |
|--------|-------------|
| `Control` | Any control flow construct |
| `Control.Branch` | `if`, `elif`, `else`, `if` expressions, the ternary `?:`, the null coalesce `??`, and the short-circuiting logical `&`, `|`, `!&`, `!|` |
| `Control.Branch.Direct` | A branch whose target is fixed, the counterpart of `Control.Branch.Indirect` |
| `Control.Branch.Indirect` | A call through a function pointer |
| `Control.Loop` | Any loop |
| `Control.Loop.For` | `for (init; cond; update)` and `for (x in y)` |
| `Control.Loop.While` | `while`, `do` and `do`-`while` |
| `Control.Loop.Switch` | A switch loop, `for switch (x in y)` |
| `Control.JumpTable` | `switch`. Every `switch` generates a jump table |
| `Control.Jump` | `goto` and `jump` |
| `Control.Diverge` | `noreturn` |

A switch loop introduces `Control.Loop.Switch` and `Control.JumpTable`, the second because the loop is built from a `switch`.

<a id="state-family"></a>
### State family

| Effect | Description |
|--------|-------------|
| `State` | Any program state |
| `State.Global` | Any access to a global variable |
| `State.Global.Read` | Reading a global variable |
| `State.Global.Write` | Writing a global variable |

Writing a global means assigning to it or to a member or element of it, a compound assignment, `++` or `--`, and taking its address with `@`. A compound assignment is also a read. A dereference of a global pointer reads the pointer; what it points at is not tracked. A local variable or parameter with the same name as a global hides it.

`!State.Global.Write` states a function that never changes global state, however deep the call chain.

<a id="crypto-family"></a>
### Crypto family

| Effect | Description |
|--------|-------------|
| `Crypto` | Any cryptographic operation |
| `Crypto.Hash` | Hashing |
| `Crypto.Encrypt` | Encryption |
| `Crypto.Decrypt` | Decryption |
| `Crypto.Random` | Random number generation |
| `Crypto.Key` | Key generation or management |

<a id="process-family"></a>
### Process family

| Effect | Description |
|--------|-------------|
| `Process` | Any process operation |
| `Process.Spawn` | Creating processes |
| `Process.Kill` | Terminating processes |
| `Process.Inject` | Code injection |
| `Process.Suspend` | Suspending or resuming threads |
| `Process.Token` | Token or privilege manipulation |

<a id="hook-family"></a>
### Hook family

| Effect | Description |
|--------|-------------|
| `Hook` | Any hooking operation |
| `Hook.Detour` | Inline detour or trampoline |
| `Hook.IAT` | Import address table hook |
| `Hook.SSDT` | SSDT hook (kernel) |
| `Hook.Vtable` | Vtable hook |
| `Hook.Exception` | Exception handler hook |

<a id="privilege-family"></a>
### Privilege family

| Effect | Description |
|--------|-------------|
| `Privilege` | Any privilege operation |
| `Privilege.Elevate` | Privilege escalation |
| `Privilege.Drop` | Privilege dropping |
| `Privilege.Check` | Privilege checking |

<a id="time-family"></a>
### Time family

| Effect | Description |
|--------|-------------|
| `Time` | Any time-sensitive operation |
| `Time.RealTime` | Hard real-time constraint |
| `Time.Sleep` | Thread sleep or delay |
| `Time.Timer` | Timer creation or management |

<a id="anchor-effects"></a>
### Anchor effects

| Effect | Description |
|--------|-------------|
| `Pure` | No side effects -- implies `!IO & !Mem & !Mem.Write & !Throw & !State.Global.Write` |
| `Throw` | Can raise exceptions |
| `Deferral` | Defers work to scope exit: `defer` statements, and the join and free of an async launch |
| `Assertion` | Can abort on a failed [`assert`](#assertion-with-assert) |
| `Inline` | Calls an `inline` function. See [Effects given to callers](#effects-given-to-callers) |
| `Deprecated` | Calls a function tagged `# deprecate`. See [Effects given to callers](#effects-given-to-callers) |

`Deferral` is flat: it has no children. It propagates through the call graph like any other effect, so `# effect {!Deferral}` states a function in which no call leaves deferred work behind.

<a id="built-in-implication-rules"></a>
## Built-in Implication Rules

Some effects automatically imply others when introduced. These implications are
applied transitively by the compiler without requiring explicit annotation.

| Effect | Implies |
|--------|---------|
| `Hook.Detour` | `Hook`, `Unsafe`, `Mem.Write.Exec` |
| `Hook.IAT` | `Hook`, `Mem.Write` |
| `Hook.SSDT` | `Hook`, `Privilege`, `Mem.Write.Kernel`, `Unsafe` |
| `Hook.Vtable` | `Hook`, `Mem.Write` |
| `Process.Inject` | `Process`, `Mem.Virtual`, `Mem.Write.Exec`, `Hook`, `Unsafe` |
| `Crypto.Key` | `Crypto` |

<a id="primitive-effect-sources"></a>
## Primitive Effect Sources

Certain language constructs introduce effects implicitly without requiring
annotation. The compiler seeds these into the call graph automatically.

| Source | Effect introduced |
|--------|------------------|
| `heap` allocation | `Mem.Heap` |
| Inline `asm` block | `Unsafe.ASM` |
| Raw pointer dereference | `Unsafe.Ptr` |
| `throw` statement | `Throw` |
| Unsafe cast | `Unsafe.Cast` |
| FFI call | `Unsafe.FFI` |
| `volatile asm` block | `Mem.Volatile`, in addition to `Unsafe.ASM` |
| `defer` statement | `Deferral` |
| `assert` statement | `Assertion` |
| `if`, `elif`, `else`, `if` expression, `?:`, `??`, logical `&` `|` `!&` `!|` | `Control.Branch` |
| Call through a function pointer | `Control.Branch.Indirect` |
| `for (;;)`, `for (x in y)` | `Control.Loop.For` |
| `while`, `do`, `do`-`while` | `Control.Loop.While` |
| `for switch (x in y)` | `Control.Loop.Switch` and `Control.JumpTable` |
| `switch` | `Control.JumpTable` |
| `goto`, `jump` | `Control.Jump` |
| `noreturn` | `Control.Diverge` |
| Reading a global variable | `State.Global.Read` |
| Writing a global variable | `State.Global.Write` |
| Async task launch | `Mem.Heap`, `Process.Spawn`, `Sync.Wait`, `Deferral` |
| Async relation (`#`, `~`, `!`, `>`) | `Sync.Disjoint.Partition`, `Sync.Atomic`, `Sync.Lock`, `Sync.Wait` |
| Call to an `inline` function | `Inline` |
| Call to a function tagged `# deprecate` | `Deprecated` |

The statement effects are introduced on the function that contains the statement. The last two rows are introduced on the caller. See [Effects given to callers](#effects-given-to-callers).


### Branchless Guarantee

A function that excludes `Control.Branch` is branchless itself, not only in the functions it calls. The guarantee is checked twice, on the source and on the machine code. This is not by any means a guarantee of constant-time execution, merely branchless.

**Source.** Any construct written directly in the function that introduces `Control.Branch` is an effect error: `if`, `elif`, `else`, the `if` expression, the ternary `?:`, the null coalesce `??`, and the logical `&`, `|`, `!&`, `!|`. The function has to say what it means without them, with arithmetic and the bitwise operators `` `& ``, `` `| ``, `` `^| ``. This holds even where the compiler could have lowered the construct without a jump.

```
[effect error] exclusion
  Function foo excludes effect Control.Branch but contains a logical & which introduces it
  function foo declared effect !Control.Branch
```

**Machine code.** The backend compiles such a function as one straight run of code. Any condition the compiler itself introduces becomes a conditional move or a flag operation, and every return becomes a select of the value its path produced. After register allocation the backend checks the emitted instructions, on x64 and on ARM64, and the function is a compile error if a conditional jump is left. This is possible when the code that runs on only one side of a condition is safe to run on both: integer and pointer arithmetic, comparisons, casts and address computation. It is not possible for:

- a loop whose trip count is not a constant, since its exit is a conditional jump
- a call, a store, or a load that only runs on one side of a condition, since running it on both sides changes behavior or can fault
- floating point values chosen by a condition

The error names the function and the block that needs the jump:

```
x64 backend: unsupported in lp: the function excludes Control.Branch but the code needs a conditional jump (block vr.head), a loop needs a constant trip count to be written out, and data dependent control flow has no branchless form
```

#### Loops

A counted loop whose start, step and bound are constants is written out once per trip, so `for (int i = 0; i < 8; i++)` and `while (i < 5)` with a constant start are allowed in such a function, nested or not. The limit is 1024 trips and 16384 instructions of unrolled code; a loop past either limit is a compile error. A loop with a runtime bound, or a `break` or `return` under a condition, is a compile error. A loop with no condition at all (`do`, `for (;;)`, `while (1)`) is a single unconditional jump back and is allowed; it never exits.
---

<a id="effect-complete-example"></a>
## Complete Example

```
// Real-time constraint: no allocation, no IO, no exceptions.
effect RealTime { !Mem.Heap & !IO & !Throw };

// Shadow stack: uses hooks, permanent Unsafe, no allocation.
effect ShadowStack { *Hook & !@Unsafe & !Mem.Heap };

// Pure math -- no side effects.
def dot_product(float* a, float* b, uint n) -> float # effect {Pure};
def dot_product(float* a, float* b, uint n) -> float
{
    float acc;
    uint  i;
    while (i < n) { acc += a[i] * b[i]; i++; };
    -> acc;
};

// Real-time safe: only calls Pure functions.
def rt_update(float* state, float* input, uint n) -> void # effect {RealTime};
def rt_update(float* state, float* input, uint n) -> void
{
    float v = dot_product(state, input, n);
    state[0] = v;
};

// Attenuates its own IO -- callers see no IO effect from this function.
def log_event(byte* msg) -> void # attenuate {IO};
def log_event(byte* msg) -> void
{
    write_to_ring_buffer(msg);
};

// Shadow stack install: uses detour hook, permanent Unsafe, zero allocation.
def install_shadow_stack(void* target) -> void # effect {ShadowStack};
def install_shadow_stack(void* target) -> void
{
    hook_detour(target, (@)void);
};
```

---

<a id="effect-notes"></a>
## Notes

Effect annotations on prototypes are inherited by definitions. You do not repeat
the tag at the definition site.

User-defined effects compose freely on top of built-ins. An effect body is
evaluated by the same algebra engine as all other effect expressions -- there is no
separate language for defining effects.

The `>` priority operator inside an effect definition resolves conflicts at
boundaries deterministically. Without it, two conflicting effects at a boundary
produce a conflict diagnostic. With it, the compiler applies the declared ordering
and proceeds.

<a id="effects-given-to-callers"></a>
**Effects given to callers.** `Inline` and `Deprecated` are introduced on the caller of the function, not on the function itself. An `inline` function is inlined into its caller, so the caller carries `Inline`; `inline foo() ... # effect {!Inline}` is allowed, and states that `foo` calls no inline function. `# effect {!Inline}` on a function therefore prevents inline functions from being inlined into it. In the same way `!Deprecated` bans calls to deprecated functions.

**Methods, constructors and destructors.** A method is tracked as `Object.method`. Calling a method introduces its effects. Declaring a local object value introduces the effects of its constructor, and the effects of its `__exit` at the end of its scope. An inherited method resolves to the object that declares it.

Known limits: a function pointer is recognized by its `def{}*` declaration, which is how a pointer stored in a struct or object member is called; overloaded methods share one effect set; an array of objects and a global or nested object do not introduce destructor effects.

The effect system is purely compile-time. Nothing is emitted. Effects disappear
before codegen. The binary is affected only indirectly -- through what the effect
system proves, which feeds optimizer signals like `Pure` and `!Mem`.

---

<a id="tags"></a>
# Tags with `#`

A `#` that follows a declaration, instead of starting a line, is a tag. Tags attach compile-time information to the thing they follow.

| Follows | Tag | Meaning | See |
|---|---|---|---|
| function body | `# deprecate` | Marks the function deprecated; calling it is reported by the compiler | [Deprecation](#deprecation-with-deprecate) |
| function body | `# naked` | No prologue or epilogue is emitted; the body must do everything itself, including the return | below |
| function body | `# effect { ... }` | Declares the function's effect set | [Effect System](#IDEKA-effect-system) |
| function body | `# attenuate { ... }` | Removes effects at this function's boundary | [Effect System](#IDEKA-effect-system) |
| function body | `# <Tag>(...)` | Uses an async tag | [Async tags](#async-tags) |
| contract or operator | `# binding { ... }` | Contract pairing, or operator fixity | [Contract `# binding`](#contract-binding) |
| union body | `# EnumName` | Makes the union tagged | below |
| module body | `# build { ... }` | Build configuration made of `#[name] = value` entries | [Modules and Build Blocks](#modules-and-build-blocks) |

Function tags chain, and a single `;` ends them:
```
def stub() -> void { volatile asm { ret }; } # naked;
def old() -> void { ... } # naked # deprecate;
```

`#` has other meanings that are not tags: a directive at the start of a line such as `#import` ([The Preprocessor](#the-preprocessor)), the ditto operator `#"` ([The Ditto Operator](#the-ditto-operator)), and the `#` relation between async claims ([Async tag relations](#operator-list)).

<a id="naked-functions"></a>
## `# naked`

A naked function is emitted without the compiler's prologue and epilogue: no stack frame is set up, no arguments are spilled, and no `ret` is added. The body is usually a `volatile asm` block that does all of it, so it is how you write interrupt entry points, context switches, trampolines and stubs.

<a id="tagged-union-tag"></a>
## `# EnumName` on a union

Placing an enum's name after a union gives each member of the union one value of the enum. The union then remembers which member was written last, and `x.#` reads that value. Switching on `x.#` must cover every enum value and must not have a `default`, see [Tagged unions](#tagged-unions).

Writing a member sets the tag, so the written member is the active one. Reading a member that is not the active one is a compile error. The compiler follows the member each tagged union variable was last written with through the code: a branch that leaves it different on two paths, a loop, a `try`, a label, a whole-union assignment and `@x.member` all make it unknown. Where the active member is not known (a parameter, the result of a call, a variable that was never written), a member can only be read inside a case of a switch on `x.#` for that member. Only a plain variable is followed, a member read through a pointer, a struct field or an array element is not checked.

```
Bits b;
b.f = 1.0f;
println(b.f);      // fine, f is active
println(b.i);      // error: 'i' is not active here, 'f' is
```

```
#import <standard.idk>;

using standard::io::console;

def stub() -> void
{
    volatile asm { ret };
} # naked;                                   // no prologue or epilogue is emitted

def noisy() -> void
{
    println("noisy");
} # naked # deprecate;                       // tags chain, one ; ends them

enum Colors { RED, GREEN, BLUE };

union UX
{
    int red;
    bool green;
    char blue;
} # Colors;                                  // tagged union: one tag value per member

def main() -> int
{
    UX ux;
    ux.red = 10;

    switch (ux.#)                            // read the active tag
    {
        case (Colors.RED)   { println("red active"); }
        case (Colors.GREEN) { println("green active"); }
        case (Colors.BLUE)  { println("blue active"); }
    };
    -> 0;
};
```

---

<a id="keyword-list"></a>
# Keyword list:
```
and, as, asm, assert, async, auto, bool, break, byte, case, catch,
cdecl, char, comptime, const, constraint, continue, contract, data, def, default, defer,
deprecate, dict, do, double, effect, elif, else, emitideka, enum, error, escape, export, extern,
false, fastcall, float, for, from, global, goto, has, heap, if, in, inline, int, interface, is,  
jump, label, lext, local, long, macro, module (contextual, top level only), namespace, noinit, noreturn, not, object,
operator, or, private, public, register, return, signed, singinit,
stack, stdcall, struct, switch, this, thiscall, throw, trait, true,
try, uint, ulong, union, unsigned, using, vectorcall, void,
volatile, while, xor
```

<a id="compiler-builtins"></a>
# Compiler Built-Ins:
- `typeof()`  
- `sizeof()`  
- `alignof()`  
- `endianof()`  


<a id="the-compiler-namespace"></a>
## The `compiler.` namespace:

The `compiler.` namespace is available inside `comptime` blocks and, folded to constants, in runtime code (see [The `compiler` namespace outside `comptime`](#compiler-namespace-anywhere)).

**Console**

| Call | Description |
|---|---|
| `compiler.io.console.print(value)` | Prints to the compiler's output without a newline. |
| `compiler.io.console.println(value)` | Prints followed by a newline. |
| `compiler.io.console.input() -> byte*` | Reads a line from standard input. |

**Files**

| Call | Description |
|---|---|
| `compiler.io.file.readall(path) -> byte*` | Reads a whole file as bytes. A failure stops the compile with the system error. Also spelled `compiler.io.readfile`. |
| `compiler.io.file.write(path, content, flags)` | Writes `content` (bytes, a string, or any other value as its decimal text) to `path`. Also spelled `compiler.io.writefile`. |

`flags` for `write`: `"w"` (also the default) writes and truncates in binary mode, `"wt"` the same in text mode, `"a"` and `"at"` append, `"r"` and `"rt"` open for reading, `"rw"` and `"rwt"` read and write without truncating.

**Imports**

| Call | Description |
|---|---|
| `compiler.import.stdlib(filename)` | Imports a standard library file, like `#import <filename>;`. |
| `compiler.import.local(filename)` | Imports a file relative to the program source, like `#import "filename";`. |
| `compiler.fpm.package(package-name)` | Imports a package from the local FPM registry. |

**IDKVM**

| Call | Description |
|---|---|
| `compiler.idkvm.dump(path)` | Writes the IDKVM program of the compile-time code as text (`.ivm`). |
| `compiler.idkvm.bindump(path)` | Writes it as an `.idkb` binary image. |
| `compiler.idkvm.loadlib(lib_name, type)` | Loads a shared library so its symbols can be called from compile-time code, for example `("kernel32", "dll")`. |
| `compiler.idkvm.setbp()` | Prints a breakpoint report (function, instruction pointer, locals, stack) to the error output. |
| `compiler.idkvm.trace.begin()`, `compiler.idkvm.trace.end()` | Starts and stops an instruction trace. |
| `compiler.idkvm.stack` | An `IDKC_STACK` snapshot of the operand stack and the call frames with their locals. |
| `compiler.idkvm.heap` | An `IDKC_HEAP` snapshot of every block the VM heap has handed out. |
| `compiler.idkvm.stack.print()` | Prints the frames, their locals and the top of the stack to the error output. |
| `compiler.idkvm.heap.print()` | Prints every heap block with its address, size and whether it is live. |

`stack` and `heap` are storage-class keywords and are accepted as member names only directly after `compiler.idkvm`. The snapshot structs (`IDKC_STACK`, `IDKC_FRAME`, `IDKC_STACKENTRY`, `IDKC_HEAP`, `IDKC_HEAPBLOCK`) are defined in `runtime.idk`, which `standard.idk` imports.

```
comptime
{
    IDKC_HEAP hp = compiler.idkvm.heap;
    compiler.io.console.println(f"{hp.count} blocks, {hp.bytes_used} bytes in use");
};
```

**Reflection: `compiler.symbol_table`**

The symbol table as queryable structs, read when the block starts executing: everything parsed so far, including imports and what earlier blocks emitted.

| Access | Result |
|---|---|
| `compiler.symbol_table` | An `IDKC_SYMTABLE` (`entries`, `entry[]`) of all entries. |
| `compiler.symbol_table.functions`, `.structs`, `.objects`, `.traits`, `.interfaces`, `.namespaces`, `.variables`, `.enums`, `.unions`, `.effects`, `.constraints`, `.contracts` | The table filtered to one kind. |
| `compiler.symbol_table.lookup(name)` | The first `IDKC_SYMENTRY` (`name`, `kind`, `type`, `ns`) matching a bare or qualified name, or a zeroed entry with `kind == ""`. |
| `compiler.symbol_table.funcinfo(name)` | An `IDKC_FUNCINFO` for a function: `param_count`, `params`, `return_type`, `calling_conv`, `is_variadic`, `is_recursive`, `is_inline`, `no_mangle`, `has_effect`, `has_attenuate`, `pre_contracts`, `post_contracts`. Flags are OR'd across overloads and the parameters come from the first. A name that is not a function gives all zeros. |

**Target: `compiler.target`**

| Property | Type | Meaning |
|---|---|---|
| `arch` | `byte*` | `"x86_64"`, `"arm64"`, `"x86"` |
| `os` | `byte*` | `"windows"`, `"linux"`, `"macos"`, `"freestanding"` |
| `abi` | `byte*` | `"msvc"`, `"gnu"`, `"musl"` |
| `ptr_width` | `int` | pointer width in bits, `64` or `32` |
| `endian` | `byte*` | `"little"` or `"big"` |
| `cache_line`, `page_size` | `int` | sizes in bytes |
| `has_sse`, `has_sse2`, `has_sse4`, `has_avx`, `has_avx2`, `has_avx512`, `has_aes`, `has_popcnt`, `has_bmi2` | `bool` | x86 instruction sets, all `false` on other targets |


<a id="operators"></a>
# Operators

This section lists every operator in the base operator set. The effect operators (see [The Effect System](#IDEKA-effect-system)), the template constraint operators (see [Template Constraints](#template-constraints)), and the async operators (see [Async Functions](#async-functions)) are documented in their own sections and are not repeated here. The token spellings are collected in the [Operator list](#operator-list), and binding strength is in [Operator Precedence and Associativity](#operator-precedence-and-associativity).

Bitwise operators are written with a leading backtick so they never collide with the logical operators of the same shape: `&` is logical and `` `& `` is bitwise. A comparison result is a `bool`.

<a id="operators-arithmetic"></a>
## Arithmetic operators

| Operator | Name | Meaning |
|---|---|---|
| `+` | add | `a + b` |
| `-` | subtract / negate | `a - b`, or `-a` as a prefix |
| `*` | multiply | `a * b`. As a prefix, `*p` dereferences a pointer (see [Pointer operators](#operators-pointer)) |
| `/` | divide | `a / b`, integer division for integer operands |
| `%` | modulo | remainder of `a / b` |
| `^` | power | `a ^ b`, `a` raised to `b`. Binds at the same level as `*` (see precedence) |
| `++` | increment | adds one. Prefix `++a` yields the new value, postfix `a++` yields the old value |
| `--` | decrement | subtracts one. Prefix and postfix like `++` |

```
#import <standard.idk>;

using standard::io::console;

def main() -> int
{
    int a = 7, b = 2;
    int sum = a + b;
    int diff = a - b;
    int prod = a * b;
    int quot = a / b;
    int rem = a % b;
    int neg = -a;
    int c = a;
    c++;
    int d = a;
    d--;
    println(f"{sum} {diff} {prod} {quot} {rem} {neg} {c} {d}");
    return 0;
};
```
Result:
`9 5 14 3 1 -7 8 6`

<a id="operators-comparison"></a>
## Comparison operators

| Operator | Name | Meaning |
|---|---|---|
| `==` | equal | true when both sides are equal |
| `!==` | not equal | true when the sides differ |
| `<` | less than | |
| `<=` | less or equal | |
| `>` | greater than | |
| `>=` | greater or equal | |

`!==` is the inequality comparison. `!=` is not a comparison, it is the not-assign operator (see [Assignment operators](#operators-assignment)).

```
bool e  = a == b;   // false
bool n  = a !== b;  // true
bool l  = a < b;    // true
bool le = a <= 3;   // true
bool g  = a > b;    // false
bool ge = a >= b;   // false
```

The word operators `is` and `in` are comparisons as well, see [Comparison Words: `is` and `has`](#is-and-has) and [Membership testing with `in`](#membership-testing-with-in).

<a id="operators-logical"></a>
## Logical operators

| Operator | Word form | Name | Meaning |
|---|---|---|---|
| `&` | `and` | logical and | true when both operands are true. The right operand is not evaluated when the left is false |
| `\|` | `or` | logical or | true when either operand is true. The right operand is not evaluated when the left is true |
| `!` | `not` | logical not | inverts a truth value |
| `!&` | | logical nand | `!(a & b)` |
| `!\|` | | logical nor | `!(a \| b)` |
| `^\|` | `xor` | logical xor | true when exactly one operand is true |

```
bool r1 = f & touch();   // false, touch() is never called
bool r2 = t | touch();   // true, touch() is never called
bool r3 = t ^| t;        // false
bool r4 = !t;            // false
bool r5 = t and f;       // false
bool r6 = t or f;        // true
bool r7 = t xor f;       // true
bool r8 = not t;         // false
```

<a id="operators-bitwise"></a>
## Bitwise operators

| Operator | Name | Meaning |
|---|---|---|
| `` `& `` | bitwise and | each result bit is 1 when both bits are 1 |
| `` `\| `` | bitwise or | each result bit is 1 when either bit is 1 |
| `` `^\| `` | bitwise xor | each result bit is 1 when the bits differ |
| `` `! `` | bitwise not | prefix, flips every bit |
| `` `!& `` | bitwise nand | `` `!(a `& b) `` |
| `` `!\| `` | bitwise nor | `` `!(a `\| b) `` |
| `` `^!\| `` | bitwise xnor | `` `!(a `^\| b) ``, each result bit is 1 when the bits are equal |
| `` `^\|! `` | bitwise xnot | `` `!(a `^\| b) ``, xor then not. Same result as xnor |
| `` `^\|!& `` | bitwise xnand | `` `!(a `& b) `^\| b ``, nand then xor with the right operand |

```
int a = 12, b = 10;
int r1 = a `& b;     // 8
int r2 = a `| b;     // 14
int r3 = a `^| b;    // 6
int r4 = `!a;        // -13
int r5 = a `!& b;    // -9
int r6 = a `!| b;    // -15
int r7 = a `^!| b;   // -7
int r8 = a `^|!& b;  // -3
```

<a id="operators-atomic"></a>
## Atomic operators

`@+ @- @* @/ @%`, `@++ @--`, `@+= @-= @*= @/= @%=`, the backtick forms `` `@& `@| `@^| `@!& `@!| `@^!| `` with their `=` forms, the swap `@><` and the atomic load `@*p`. Full description in [Atomic Operators](#atomic-operators).

<a id="operators-shift"></a>
## Shift operators

| Operator | Name | Meaning |
|---|---|---|
| `<<` | shift left | `a << n` moves the bits of `a` left by `n`, filling with zeros |
| `>>` | shift right | `a >> n` moves the bits of `a` right by `n` |

```
int a = 12;
int s1 = a << 2;   // 48
int s2 = a >> 1;   // 6
```

<a id="operators-assignment"></a>
## Assignment operators

| Operator | Name | Meaning |
|---|---|---|
| `=` | assign | store the right value in the left operand |
| `!=` | not-assign | `x != y` stores `!y` in `x` (logical not) |
| `` `!= `` | bitwise not-assign | `` x `!= y `` stores `` `!y `` in `x` |
| `+=` `-=` `*=` `/=` `%=` `^=` | arithmetic compound | `x op= y` is `x = x op y` |
| `&=` `\|=` `^\|=` | logical compound | `x op= y` is `x = x op y` for the logical operator |
| `` `&= `` `` `\|= `` `` `^\|= `` | bitwise compound | `x op= y` is `x = x op y` for the bitwise operator |
| `` `!&= `` `` `!\|= `` `` `^!\|= `` | bitwise negated compound | nand, nor and xnor forms of the bitwise compound |
| `<<=` `>>=` | shift compound | `x <<= n`, `x >>= n` |
| `@=` | address-assign | rebinds a pointer, see [Pointer operators](#operators-pointer) |
| `?=` | assign if null | stores the right value only when the left operand is null (zero) |

`!=` is an assignment, not a comparison. `x = !y;` and `x != y;` mean the same thing.

```
int a = 10;
a += 5;           // 15
int f = 6;
f `&= 3;          // 2
int g = 6;
g `|= 9;          // 15
int h = 6;
h `^|= 3;         // 5
int i = 6;
i `!&= 3;         // -3
int j = 6;
j `!|= 3;         // -8
int k = 3;
k <<= 2;          // 12
int l = 12;
l >>= 2;          // 3
int m = 7;
m != 3;           // 0
int n = 2;
n `!= 0;          // -1
```

<a id="operators-pointer"></a>
## Pointer operators

| Operator | Name | Meaning |
|---|---|---|
| `@` | address-of | `@x` is the address of `x`. Also takes the address of a function, see [Function pointers](#function-pointers) |
| `*` | dereference | prefix `*p` reads or writes the value `p` points at |
| `@=` | address-assign | `p @= x` makes the pointer `p` point at `x` instead of writing through it |
| `(@)` | address cast | converts an integer to a pointer, see [Address casting `(@)`](#address-casting) |

```
int x = 4;
int y = 7;
int* q = @y;
q @= x;     // q now points at x
*q = 20;    // x is now 20, y is still 7
```

<a id="operators-ternary-null"></a>
## Ternary and null operators

| Operator | Name | Meaning |
|---|---|---|
| `? :` | ternary | `c ? a : b` is `a` when `c` is true, otherwise `b` |
| `??` | null coalesce | `a ?? b` is `a` when `a` is not null, otherwise `b` |
| `?=` | assign if null | `a ?= b` stores `b` in `a` only when `a` is null |
| `!?` | not-null test | postfix, true when the operand is not null. Mostly used on pointers |

```
int t = x == 20 ? 1 : 2;   // 1
int v = 0;
v ?= 10;                   // 10
int w = 0;
w = w ?? 7;                // 7
bool nn = p!?;             // true
bool zn = z!?;             // false, z is a null pointer
```

<a id="operators-arrows"></a>
## Arrow operators

| Operator | Name | Meaning |
|---|---|---|
| `->` | return arrow | declares a return type in a signature and returns a value in a body, see [Functions](#functions) |
| `<-` | chain arrow | `foo() <- bar()` passes the right operand into the call on the left, see [Chaining functions](#chaining-functions) |
| `<~` | strict recursion arrow | declares a function that must recurse as a tail call, see [Strict Recursion with `<~`](#strict-recursion-with) |

```
def twice(int x) -> int { -> x * 2; };
def inc(int x) -> int { -> x + 1; };

int r = twice() <- inc(3);   // twice(inc(3)) is 8
```

<a id="operators-scope-member"></a>
## Scope and member operators

| Operator | Name | Meaning |
|---|---|---|
| `::` | scope | selects a name from a namespace or object type, `ns::name` |
| `.` | member | selects a field or method, `x.field` |
| `[ ]` | index | selects an element of an array or pointer, `a[i]` |

```
namespace ns { int k = 4; };

int v = ns::k;   // 4
```

<a id="operators-range-slice"></a>
## Range and slice operators

| Operator | Name | Meaning |
|---|---|---|
| `..` | range | `a..b` is every value from `a` through `b`, inclusive on both ends, see [Static array comprehension](#static-array-comprehension) |
| `[a : b]` | array slice | elements `a` through `b` of an array |
| `` [a``b] `` | bit slice | bits `a` through `b` of a value, bit 0 is the most significant bit, see [Bit Slices](#bit-slices) |

```
int[4] sq = [x * x for (int x in 1..4)];   // 1, 4, 9, 16
int big = 0xFF;
int top = big[28``31];                      // 15, the low four bits of a 32 bit value
```

<a id="operators-string-code"></a>
## String and code operators

| Operator | Name | Meaning |
|---|---|---|
| `$` | stringify | `$name` is the text of the identifier `name`, see [Stringification with `$`](#stringification-with) |
| `~$` | codify | turns text back into code, see [Codification](#codification) |
| `#"` | ditto | repeats the previous statement or expression, see [The Ditto Operator `#"`](#the-ditto-operator) |

<a id="operators-type"></a>
## Type and ownership operators

| Operator | Name | Meaning |
|---|---|---|
| `(Type)` | cast | converts the value after it to `Type`, see [Casting](#casting) |
| `(void)` | void cast | discards a value, see [`void` semantics](#void-semantics) |
| `~` | tie | transfers ownership, see [Ownership with the tie operator `~`](#ownership-with-the-tie-operator) |
| `~@` | tied atomic | one token, `~@int x;` is a tied atomic `int`, see [Tied atomic types](#tied-atomic-types) |
| `T@*` | atomic pointer | `@*` right after a type makes the pointer atomic, `@int*` is a pointer to an atomic `int`, `@int@*` is both, see [Atomic pointers](#atomic-pointers) |
| `!!` | no-mangle | written between `def` and a function name, prevents the compiler from mangling it, see [External Functions (FFI)](#external-functions-ffi) |
| `{}*` | function pointer | marks a function pointer type, `def{}* p(int)->int`, see [Function pointers](#function-pointers) |
| `...` | variadic | marks a variadic parameter list, see [Variadic functions](#variadic-functions) |

```
int v = 3;
println($v);                          // v
def{}* fp(int)->int = @callme;
int r = fp(4);                        // 5
int* p = @v;
ulong k = (ulong)p;
int* q = (@)k;                        // q points at v again
```

---

<a id="operator-list"></a>
# Operator list:
```
ADD = "+"
SUB = "-"
INCREMENT = "++"
DECREMENT = "--"
MUL = "*"
DIV = "/"
MOD = "%"
NOT = "!"
POWER = "^"
# Logical
AND = "&"
OR = "|"
NAND = "!&"
NOR = "!|"
XOR = "^|"
# Comparison
EQUAL = "=="
NOT_EQUAL = "!=="
LESS_THAN = "<"
LESS_EQUAL = "<="
GREATER_THAN = ">"
GREATER_EQUAL = ">="
# Assignment
ASSIGN = "="
NOT_ASSIGN = "!="
PLUS_ASSIGN = "+="
MINUS_ASSIGN = "-="
MULTIPLY_ASSIGN = "*="
DIVIDE_ASSIGN = "/="
MODULO_ASSIGN = "%="
POWER_ASSIGN = "^="
# Bitwise operators
# Logical
BITNOT = "`!"
BITAND = "`&"
BITOR = "`|"
BITNAND = "`!&"
BITNOR = "`!|"
BITXOR = "`^|"
BITXNOT = "`^|!"
BITXNAND = "`^|!&"
BITXNOR = "`^!|"
# Atomic
ATOMIC_ADD = "@+"
ATOMIC_SUB = "@-"
ATOMIC_MUL = "@*"
ATOMIC_DIV = "@/"
ATOMIC_MOD = "@%"
ATOMIC_INC = "@++"
ATOMIC_DEC = "@--"
ATOMIC_SWAP = "@><"
ATOMIC_BITAND = "`@&"
ATOMIC_BITOR = "`@|"
ATOMIC_BITXOR = "`@^|"
ATOMIC_BITNAND = "`@!&"
ATOMIC_BITNOR = "`@!|"
ATOMIC_BITXNOR = "`@^!|"
ATOMIC_ADD_ASSIGN = "@+="
ATOMIC_SUB_ASSIGN = "@-="
ATOMIC_MUL_ASSIGN = "@*="
ATOMIC_DIV_ASSIGN = "@/="
ATOMIC_MOD_ASSIGN = "@%="
ATOMIC_BITAND_ASSIGN = "`@&="
ATOMIC_BITOR_ASSIGN = "`@|="
ATOMIC_BITXOR_ASSIGN = "`@^|="
ATOMIC_BITNAND_ASSIGN = "`@!&="
ATOMIC_BITNOR_ASSIGN = "`@!|="
ATOMIC_BITXNOR_ASSIGN = "`@^!|="
# Assignment
AND_ASSIGN = "&="
OR_ASSIGN = "|="
XOR_ASSIGN = "^|="
BITAND_ASSIGN = "`&="
BITOR_ASSIGN = "`|="
BITNAND_ASSIGN = "`!&="
BITNOR_ASSIGN = "`!|="
BITXOR_ASSIGN = "`^|="
BITXNOT_ASSIGN = "`^|!="
BITXNAND_ASSIGN = "`^|!&="
BITXNOR_ASSIGN = "`^!|="

# Ternary operators / Null-oriented operators
TERN_ASSIGN = "?="  // Assign if LHS is null
NOT_NULL = "!?"     // unary boolean postfix operator, primary use for pointers `if (px!?) {...};`
NULL_COALESCE = "??"

# Async tag relations (inside `async Tag(...) { }` bodies)
ASYNC_DISJOINT = "#"   // a # b : disjoint footprints (claim)
ASYNC_COMMUTE = "~"    // a ~ b : overlapping accesses commute (claim)
ASYNC_EXCLUDE = "!"    // a ! b : mutual exclusion (mutex)
ASYNC_BEFORE = ">"     // x > y : y waits for x

# Async tag use and module build locks
ASYNC_TAG_USE = "#<Tag>(...)"  // after an async function body
BUILD_LOCK = "!+"              // prefix on a build entry, locks it against overrides

# Shift
BITSHIFT_LEFT = "<<"
BITSHIFT_RIGHT = ">>"
BITSHIFT_LEFT_ASSIGN = "<<="
BITSHIFT_RIGHT_ASSIGN = ">>="

BITSLICE = "``"

ADDRESS_OF = "@"
ADDRESS_ASSIGN = "@="
ADDRESS_CAST = "(@)"
RANGE = ".."
SCOPE = "::"
QUESTION = "?"
COLON = ":"
TIE = "~"
STRINGIFY = "$"
RETURN_ARROW = "->"
CHAIN_ARROW = "<-"
RECURSE_ARROW = "<~"      // def foo() <~ void;  // Emits musttail, 0 stack growth
NO_MANGLE = "!!"          // prevent the compiler from mangling the function name
FUNCTION_POINTER = "{}*"
DITTO =  #"
```

---

<a id="operator-precedence-and-associativity"></a>
# Operator Precedence and Associativity

IDEKA's operators bind in the following order, from **loosest** (evaluated last) to **tightest**
(evaluated first):

| Level | Operators | Associativity |
|---|---|---|
| 1 | `=` `+=` `-=` `*=` `/=` `%=` `^=` `&=` `\|=` `!=` `^\|=` `` `&= `` `` `\|= `` `` `!&= `` `` `!\|= `` `` `^\|!= `` `<<=` `>>=` `@=` `?=` `@+=` `@-=` `@*=` `@/=` `@%=` and the `` `@&= `` family | right |
| 2 | `?:` (ternary) | right |
| 3 | `??` (null-coalesce) | right |
| 4 | `or` / `\|` | left |
| 5 | `and` / `&` | left |
| 6 | `xor` / `^\|` (logical xor) | left |
| 7 | `` `\| `` `` `!\| `` (bitwise or / nor) | left |
| 8 | `` `& `` `` `!& `` (bitwise and / nand) | left |
| 9 | `` `^\| ``, `` `^\|! ``, `` `^\|!& `` and `` `^!\| `` (bitwise xor / xnot / xnand / xnor) | left |
| 10 | `==` `!==` `is` `in` | left |
| 11 | `<-` (chain arrow) | right |
| 12 | `<` `<=` `>` `>=` | left |
| 13 | `<<` `>>` (shift) | left |
| 14 | `..` (range) | n/a |
| 15 | `+` `-` (additive) | left |
| 16 | user-defined operators (`operator`) | left |
| 17 | `*` `/` `%` `^` (multiplicative, **including power**) | left |
| 18 | `(Type)expr` (cast) | right (prefix) |
| 19 | unary `-` `+` `*` (deref) `@` (address-of) `++` `--` `` `! `` `not` `is not` | right (prefix) |
| 20 | postfix `[i]` `[a : b]` `` [a ` ` b] `` `.field` postfix `++`/`--` | left |

A few rules worth calling out individually, since they differ from the C-family languages IDEKA
otherwise resembles:

- **Atomic operators bind like the plain operator they match** (`@+` like `+`, `@*` like `*`,
  `` `@& `` like `` `& ``). `@><` is the loosest binary operator, looser than `or` and `|`. See
  [Atomic Operators](#atomic-operators).
- **`^` is the power operator, and it binds at the same precedence as `*`, `/`, and `%`,
  evaluated left to right.** `2 * 3 ^ 2` is `(2 * 3) ^ 2`, not `2 * (3 ^ 2)`. If you want
  exponentiation to bind tighter than multiplication, parenthesize explicitly.
- **Bitwise `` `& ``, `` `\| ``, and `` `^| `` bind tighter than the comparison operators**
  (`==`, `!==`, `<`, `<=`, `>`, `>=`). `a == b `&` c` means `a == (b `&` c)`. This is the opposite
  of C, where bitwise operators are notoriously looser than comparisons - in IDEKA you do not
  need extra parentheses to get the intuitive reading.
- `xor`/`^|` is a **logical** connective, sitting with `and`/`or` above the bitwise tier. It is
  a different operator from the bitwise `` `^| ``, which lives down with the other bitwise
  operators.
- The range operator `..` wraps an arithmetic expression on each side, so `1 + 2 .. 3 + 4` is
  valid and means `(1+2)..(3+4)`. A range cannot directly be the left or right operand of a
  shift or relational operator without parentheses, since those sit at a looser level than `..`.
- User-defined infix operators (declared with `operator`) always bind tighter than `+`/`-` and
  looser than `*`/`/`/`%`/`^`, and are always left-associative, regardless of what the operator
  symbol "looks like" it should do mathematically. See "Custom infix operators and overloading"
  for how this is enforced and how it differs for overloads of *built-in* operator symbols.
- Casts (`(Type)expr`) bind tighter than every binary operator, including multiplication, and
  chain right to left: `(byte[8])(u64)x` first casts `x` to `u64`, then casts that result to
  `byte[8]`. Each cast in a chain applies to everything written after it.

---

<a id="primitive-types"></a>
# Primitive types:

| Type | Value(s) |
|-|-|  
| `bool` | `true` or `false` |
| `byte` | `0` to `255` |
| `char` | `0` to `255` // `'x'` as literal |
| `int` | `-2,147,483,648` to `2,147,483,647` |
| `uint` | `0` to `4,294,967,295` |
| `long` | `-9,223,372,036,854,775,808` to `9,223,372,036,854,775,807` |
| `ulong` | `0` to `18,446,744,073,709,551,615` |
| `float` | |
| `double` | |
| `void` | `0` |
| `enum` | |
| `union` | |
| `struct` | |
| `object` | |

<a id="preprocesor-directives"></a>
# Preprocesor directives:

| Directive | Meaning |
|---|---|
| `#import` | Include a file, once. `<name>` searches the library paths, `"name"` is relative |
| `#package` | Import a package by name |
| `#dir` | Add a path to the preprocessor's search list |
| `#def` | Define a text substitution constant |
| `#psub` | Define a parameterized text substitution |
| `#ifdef NAME` | True when `NAME` is defined |
| `#ifndef NAME` | True when `NAME` is not defined |
| `#ifpsub NAME` | True when the `#psub` `NAME` is defined |
| `#ifnpsub NAME` | True when the `#psub` `NAME` is not defined |
| `#elif NAME` | Else-if branch of a conditional |
| `#else` | Else branch of a conditional |
| `#endif;` | Closes a conditional |
| `#segment NAME` | Begin a code segment within a file |
| `#endsegment NAME;` | End a named segment |
| `#endsegment;` | End the most recent segment |
| `#warn` | Prints a warning and continues |
| `#stop` | Stops compilation with a message |

Predefined names include `__WINDOWS__`, `__LINUX__`, `__ARCH_X86_64__`, `__ARCH_X86__` and `__ARCH_ARM64__`.