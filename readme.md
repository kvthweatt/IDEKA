<h1 align="center">IDEKA v3.0.6 "Gracious Guillotine - Phantom"</h1>

<p align="center">
    <img width="512" height="512" alt="IDEKA Logo" src="https://github.com/user-attachments/assets/58da57a7-1924-48a2-ba29-c2040d9343eb" />
</p>

<p align="center">
  <a href="https://discord.gg/Y9RhdWThmB">Discord</a> ·
  <a href="https://idekaspl.org/ide">Online Compiler</a> ·
  <a href="docs/Specs/language_specification.md">Language Specification</a> ·
  <a href="docs/learn_IDEKA_intro.md">Getting Started</a> ·
  <a href="about.md">About</a>
</p>

---

**IDEKA is a systems language where you tell the compiler what your code can do and what your data looks like, and it won't let you break either.**

There's no runtime and no garbage collector, and the compiler's written in IDEKA.

---

## Say what a function can't do, and the compiler enforces it

Tag a function with `# effect {!IO}` and it can't do I/O. Not directly, and not through anything it calls:

```
def checksum(int a, int b) -> int
{
    println("debug");
    return a + b;
} # effect {!IO};
```

```
[effect error] exclusion
  checksum.idk:6:12  Function checksum excludes effect IO but calls function println which introduces it
  caller checksum declared effect !IO
  callee println declared effect IO.Console
```

Effects are just labels you define and combine, so the same thing works for I/O, allocation, unsafe code, locking, or whatever else you want to keep out of a code path. The borrow checker's built on them too, which is how it learns about your own allocators.

---

## Stop doing byte math by hand

This is the length block of an AEAD tag, the kind of code every crypto library has. In C it's sixteen lines of shifting and masking. In IDEKA:

```
len_block[0..7]  = (byte[8])(u64)aad_bits;
len_block[8..15] = (byte[8])(u64)cipher_bits;
```

The cast splits the integer into bytes in the order its type declares. `u64` and `be64` come out high byte first, `le64` low byte first, and putting `(be32)` in front asks for big-endian outright. No shifts, no masks, no loop. Endianness is part of the type (`be32`, `le16`), and bytes only get swapped when you assign across an endianness boundary. That's why the SHA-256 finish is one line, `hash[0..31] = (byte[32])(be32)ctx.state[0..7];`, with no `htonl` anywhere.

---

## What it's like to use

**Your data is exactly what you wrote.** No hidden padding. Bit width, alignment and endianness live in the type. You can pull bits straight out of the middle of a struct, and parse a packet by laying a struct over the bytes without copying anything.

**Safety's something you turn on, where you want it.** No garbage collector, no runtime. The borrow checker and opt-in ownership are there when you ask for them, and you can teach the checker about your own allocator with a tag. A module can lock the checks on for everything that depends on it.

**The compiler can run your code.** There's a VM built into it that runs IDEKA at build time, so you generate code with ordinary loops instead of macros. And there's no token-level macro hook, so every IDEKA file parses the same way, no matter whose code it is.

**You set the rules between the parts of your program.** Interfaces say which objects can call which. Effects track what a function's allowed to do, all the way up the call graph. The compiler enforces both.

**Your C isn't wasted.** `cit.py` translates C, and the headers it includes, into IDEKA.

Want real code for each of these? [**IDEKA by example**](docs/showcase.md) goes through them one at a time.

---

## Try it

Grab the installer from [idekaspl.org/downloads](https://idekaspl.org/downloads), or try the compiler in your browser first at the [online IDE](https://idekaspl.org/ide). The installer sets up the compiler, the VM, the Praetor IDE and the standard library. You don't need Python or LLVM, and it's there for Windows and Linux on x86-64 and ARM64. There's no macOS installer yet. If you can't run an installer, `scripts/setup.py` in the repo bootstraps from source. The [setup guides](docs/SetupGuides) cover it.

Then start with the [Getting Started tutorial](docs/learn_IDEKA_intro.md).

---

## Where it stands

The compiler's written in IDEKA and builds itself, with its own backend, assembler and linkers (ELF, PE, Mach-O) for x86-64 and ARM64. The syntax and grammar are stable, and there are over 300 test programs in [`tests/`](tests/).

It ships with a [language specification](docs/Specs/language_specification.md), beginner and adept tutorials, a language server, a package manager (FPM), the Praetor IDE and a C-to-IDEKA translator. The standard library, build tooling and IDE are still growing.

---

## Come talk to us

- **Discord:** [discord.gg/Y9RhdWThmB](https://discord.gg/Y9RhdWThmB)
- **Online IDE:** [idekaspl.org/ide](https://idekaspl.org/ide)
- **GitHub:** [github.com/kvthweatt/IDEKA](https://github.com/kvthweatt/IDEKA)

IDEKA stands for "I Don't Even Know Anymore". It used to be called Flux, so you might still run into that name and the `.fx` extension in old code and in a few spots inside the compiler.

---

[![Star History Chart](https://api.star-history.com/svg?repos=kvthweatt/IDEKA&type=date&legend=top-left)](https://www.star-history.com/#kvthweatt/IDEKA&type=date&legend=top-left)

*Copyright (C) 2024 Karac Von Thweatt. All rights reserved.*