# 08 — Standard Library Map

Canonical per-module: the `.idk` file's own header/source in `src/stdlib/`,
plus `docs/StandardLibrary/standard_library_v2.3.md` (5,226 lines — **grep**
the module/function name; never guess an API from another language).
**Never guess signatures from memory in another ecosystem** — IDEKA stdlib
namespaces and function names are its own.

## How importing works

```idk
#import <standard.idk>;                 // entry: pulls runtime unless IDEKA_RUNTIME=0
#import <math.idk>, <threading.idk>;     // <…> searches src/stdlib (+ #dir paths)
using standard::io::console;            // then open the namespaces you use
```
- `src/stdlib/standard.idk` — header: "Do not modify", guard `IDEKA_STANDARD`,
  imports `<runtime\runtime.idk>` when `IDEKA_RUNTIME` (default 1) is on.
- Platform split pattern (style guide): unconditional imports, then
  `#ifdef __WINDOWS__ #import <net_windows.idk>; #endif;` /
  `#ifdef __LINUX__ … <net_linux.idk> …` blocks.
- Minimal runtime lives in `src/stdlib/runtime/` (its own README-less headers
  are the docs): `runtime.idk` (startup `FRTStartup`, IDKVM snapshot structs),
  `memory.idk`, `allocators.idk` (`fmalloc` family, `threaded::tfmalloc`),
  `atomics.idk`, `threading.idk`, `timing.idk`, `ffifio.idk` (foreign-file IO
  used by tools), `exceptions.idk`, `operators.idk`, `shadowstack.idk`
  (security), `sharedmemory.idk`, `softfloat.idk`, `doslib.idk`, `libc32.idk`.
- `builtins/` raw objects: `string_object_raw.idk`, `file_object_raw.idk`,
  `socket_object_raw.idk`, `default_main_stub.idk`.

## Module groups (import name = file name; namespace shown where confirmed in-tree)

| Group | Modules (`#import <…>`) |
|---|---|
| Core | `standard` (entry) · `types` · `sys` · `io` (`standard::io::console`, `::file`) · `math` (`standard::math`) · `format` · `console` · `filesystem` · `streams` · `argparse` · `dotenv` · `testing` · `search` · `sorting` · `datetime` |
| Strings/text/data | `utility/string_utilities` · `encodings` · `regex` · `json` · `toml` · `xml` · `csv` · `rle` · `gzip/gzip` · `tar` · `uuid` |
| Containers/maths objects | `collections` · `containers` · `vectors` · `matrices` · `tensors` · `bigint` · `decimal` · `autograd`(+`autograd_vis`) · `neuralnet`(+`_vis`) · `fourier` · `physics` |
| Crypto/security | `cryptography` · `crc32` · `detour` · `runtime/shadowstack` · `runtime/exceptions` |
| Concurrency | `concurrency` · `eventloop` · `watchdog` · `runtime/threading` · `runtime/atomics` |
| Network/OS/FFI | `net_linux` / `net_windows` (platform pair) · `tls` · `webclient` · `discord` (doc: `docs/discord.idk.md`) · `linux` · `windows` · `dostypes`+`runtime/doslib` · `sqlite`(+`sqlite_core`,`sqlite_sql`,`sqlite_write`) · `disasm`(+`disasm_x86-64`) |
| Graphics/GUI | `idkgui`(+`idkgui_font`; doc `docs/idkgui.md`) · `graphing` · `oglgraphing` · `d2d_graphing` · `opengl` · `vulkan` · `directx` · `x11` · `platform/wayland` · `wasapi` · `raycasting` · `raytracing` |
| Subpackages | `fhf/*` (IDEKA Hotpatch Framework: bundle/cli/crypto/engine/remote/runtime/sym/threads/tramp/types + own readme/package.json) · `fpm/fpm` |

Extras: `stdlib/package.json` (package metadata), `libc32.idk` top-level
beside `runtime/libc32.idk` (check which your target needs — headers say).

## Usage rules for agents adding stdlib code

1. Copy the shape of a neighbouring module: header comment w/ author block,
   include guard, `using` conventions, namespace layout (see `io.idk`/`math.idk`).
2. Effect-tag primitives honestly at the definition (IO/Mem/… §06) — downstream
   borrowcheck/effects depend on it; a wrong tag is worse than none.
3. Platform code goes behind `#ifdef` with a sibling file per platform
   (the `net_linux`/`net_windows` precedent), never runtime `if (OS==…)`.
4. Add/extend the entry in `docs/StandardLibrary/standard_library_v2.3.md`
   and a test in `tests/` (playbooks P2/P6); register nothing else — imports
   are by filename.
5. `standard.idk` itself: **do not modify** (its header). Runtime changes belong
   in `runtime/*.idk` and need compiler-level care (everything links it).
