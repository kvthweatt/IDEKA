# ipm - the Ideka package manager

`ipm` installs packages from a registry into a per-user store and lets a program import them with `#package`.
Every package is signed by its publisher and every index is signed by the registry. `ipm` checks both before it
unpacks anything. The registry server is `src/ipm/ipm_registry.idk`, see `ipm_registry.md`.

The standard library lives in `src/stdlib` and is never touched by `ipm`.

## Contents

1. Quick start
2. Using a package in a program
3. Commands
4. Packages and requirements
5. The manifest, `package.idk`
6. Resolution and `ipm.lock`
7. Sources
8. Publishing
9. What is checked on install
10. Where things are stored
11. Environment
12. Messages and what they mean

## 1. Quick start

```
ipm source add main https://packages.idekaspl.org:8443 <registry public key>
ipm install boost
```

The registry public key is pinned when the source is added. It is published on the registry site and at
`https://packages.idekaspl.org:8443/key`. Compare the two before trusting it.

Packages can also be browsed at `https://packages.idekaspl.org`.

`ipm` is built from `src/ipm/ipm_main.idk` and is an optional component of `IDEKA_Installer` (`--comp P`).

`ipm` needs a file of trusted root certificates (PEM) even for a plain http source. By default it is
`$IDEKA_SRCDIR/cacert.pem`, see section 11.

## 2. Using a package in a program

```
#import <standard.idk>;
#package hello-pkg;

using standard::io::console;

def main() -> int
{
    println(f"{hello_pkg::greet()}");
    return 0;
};
```

`#package` takes one or more package names, separated by commas, ended by a semicolon. It imports the package's
entrypoint (the `#[entrypoint]` of its manifest) at that place, the way `#import` imports a file. Imports inside the
package resolve from the package's own directory first.

Which version is used:

1. the version listed in `ipm.lock` in the directory of the source file, when the file lists the package;
2. otherwise the installed version.

If the package is not installed the compiler stops with `Package '<name>' is not installed, run: ipm install <name>`.
The compiler finds the store the same way `ipm` does, through `IPM_ROOT`, so set the same value for both.

## 3. Commands

```
ipm install [package ...]      no package: the #[requires] of ./package.idk (ipm.lock is used when present)
ipm remove [--force] <name>    refused while an installed package requires it
ipm update [name]              no name: every installed package
ipm list [--available]
ipm info <name>
ipm search <text>
ipm lock                       write ipm.lock for the project in the current directory
ipm verify                     every installed package is still in the store and matches its record
ipm keygen [file]              new publisher key, prints the public key
ipm publish <source> [dir]     pack, sign and upload
ipm source add <name> <url> <registry key>
ipm source remove <name>
ipm source list
```

| Command | What it does |
|---|---|
| `install` | Resolves the requirements, downloads, verifies and unpacks in dependency order. Prints `installing <name> <version>` for each. |
| `remove` | Deletes an installed package. Without `--force` it is refused while another installed package requires it. |
| `update` | Installs the highest available version of one package, or of every installed package. |
| `list` | The installed packages. `--available` lists what the sources offer. |
| `info <name>` | Whether it is installed and which versions the sources have. |
| `search <text>` | Packages whose name contains the text, or `nothing matches <text>`. |
| `lock` | Records the resolved versions and hashes of this project in `ipm.lock`. |
| `verify` | Checks every installed package against its recorded hash. Prints `ok <name> <version>` per package. A broken one ends with `some installed packages are broken, reinstall them` and exit code 1. |
| `keygen` | Makes a publisher key. An existing key file is never overwritten. |
| `publish` | Packs the current directory (or `dir`), signs it with your key, uploads it to the named source. |

`ipm` exits with 0 on success and 1 on any error.

## 4. Packages and requirements

A package argument is one of:

- `name`: any version, the highest is chosen;
- `name@1.2.0`: exactly that version;
- a quoted requirement: `"name >= 1.0.0"`.

Names are lowercase letters, digits and `-`. Versions are `major.minor.patch`.

Requirement operators: `=`, `<`, `<=`, `>`, `>=`. Several can be joined, for example `name >= 1.0.0 < 2.0.0`.

## 5. The manifest, `package.idk`

A package has a `package.idk` at its root. Only the `#[key] = value` tags are read, and all values are strings.

```
module superTypes { ... }
# build
{
    #[name] = "super-types",
    #[version] = "1.2.0",
    #[license] = "MIT",
    #[description] = "...",
    #[entrypoint] = "types.idk",
    #[files] = {"types.idk", "util/*.idk"},
    #[requires] = {"boost >= 1.0.0", "other < 2.0.0"}
};
```

| Tag | Meaning |
|---|---|
| `name` | The package name. |
| `version` | `major.minor.patch`. |
| `license`, `description` | Shown by `info` and kept in the index. |
| `entrypoint` | The file `#package` imports. Always included in the archive. |
| `files` | Paths relative to the package root. `*` matches within the last path part. Up to 64 entries, each at most 128 characters. |
| `requires` | Requirements of this package. Up to 32. |

The manifest and the entrypoint are always included in the archive. A project that only uses packages (and is not
published) has the same `package.idk` with `#[requires]`, and `ipm install` with no argument installs those.

## 6. Resolution and `ipm.lock`

One version of each package per build. `ipm` picks the highest version that satisfies every requirement and
installs in dependency order. A conflict, or a dependency cycle, is an error that names the packages involved.

`ipm lock` writes `ipm.lock` next to the project's `package.idk`, one line per package:

```
name <TAB> version <TAB> sha256
```

With an `ipm.lock` present, `ipm install` installs exactly those versions, and each download must match the hash in
the lock. Commit `ipm.lock` to make installs repeatable.

## 7. Sources

A source is a registry: a name, an address and the registry's public key.

```
ipm source add main https://packages.idekaspl.org:8443 <64 hex digits>
ipm source add local http://localhost:8080 <64 hex digits>
ipm source list
ipm source remove local
```

The address is `http://` or `https://`, an optional port, and an optional base path. Several sources can be
configured: `install`, `search`, `list --available` and `update` ask all of them. A source that cannot be reached
prints `source <name>: the index could not be downloaded` and the others are still used. `ipm publish` names the
source to upload to.

Use `https://` for any registry that is not on your own machine. Plain `http://` is for local tests only, the
signatures still protect what is installed, but nothing hides the traffic.

## 8. Publishing

```
ipm keygen                      once; keep the key file secret
ipm publish main                from the project directory
```

`keygen` prints your public key. It is not secret, send it to the registry operator if asked. The key file is
`IPM_KEY`, default `<root>/publisher.key`.

`publish` reads `package.idk`, builds a `.ipk` (a tar.gz) from `#[files]`, signs the name, version and hash with
your key and uploads it. The registry accepts it when:

- the archive is a valid package and its manifest names the name and version being published;
- the signature is valid;
- the name is not bound to another publisher key. **The first publish of a name binds it to your key.**
- that version has not been published before. A published version never changes: publish a new version.

A package is at most 64 MiB.

| Registry answer | Message |
|---|---|
| 201 | `published` |
| 409 | `the registry refused it: that version is already published and never changes` |
| 403 | `the registry refused it: this name belongs to another publisher key` |
| 400 | `the publisher signature is not valid for this package` or `not a valid package archive` |
| 413 | `packages are limited to 64 MiB` |

## 9. What is checked on install

1. The index carries a valid signature from the pinned registry key.
2. The download has the size and SHA-256 listed in the index.
3. The publisher key matches the key this name was first installed with. A changed key is refused.
4. The publisher signature over name, version and hash is valid.
5. The archive holds only files and directories, no unsafe paths (absolute, a `..` part, a drive letter), and its
   `package.idk` names the same package and version.

Nothing is unpacked before all of these pass.

## 10. Where things are stored

Everything is under the root, default `$IDEKA_SRCDIR/.ipm`:

| Path | Content |
|---|---|
| `store/<name>/<version>/` | the unpacked package |
| `sources` | one line per source: name, address, registry key (tab separated) |
| `state` | installed packages: name, version, sha256, publisher key |
| `keys` | the publisher key each installed name was first seen with |
| `publisher.key` | your publisher key, when made by `ipm keygen` |
| `tmp/` | where a package is unpacked, then moved into `store/` in one step |

The registry key is stored with the source, and the publisher key per package name, so a changed key shows up
instead of being accepted.

## 11. Environment

| Variable | Meaning | Default |
|---|---|---|
| `IPM_ROOT` | the root above, also read by the compiler for `#package` | `$IDEKA_SRCDIR/.ipm` |
| `IPM_CACERT` | PEM file of trusted root certificates | `<root>/../cacert.pem`, which is `$IDEKA_SRCDIR/cacert.pem` |
| `IPM_KEY` | publisher key file used by `keygen` and `publish` | `<root>/publisher.key` |

`IPM_CACERT` must exist and hold at least one certificate or `ipm` stops with
`cannot start ipm (root or certificate file)`, even when every source is plain http. For `https://packages...`
use a bundle of public roots (the Mozilla bundle, `cacert.pem`). For a registry you run yourself with its own
certificate, the certificate file can be the bundle, see `ipm_registry.md`.

## 12. Messages and what they mean

| Message | Cause |
|---|---|
| `cannot start ipm (root or certificate file)` | `IPM_CACERT` does not exist or holds no certificate, or the root cannot be created |
| `source <name>: the index could not be downloaded` | the source is down, the address is wrong, or the certificate is not trusted |
| `source <name>: the index was rejected (bad signature or malformed)` | the pinned registry key does not match the registry |
| `no source gave a usable index` | every source failed |
| `no package named <name>` | no source has it |
| `<name> is not installed` | `remove` of something that is not installed |
| `<name>: the publisher key is not the one this name was first published with` | the name was first installed with another publisher key. The key is kept in the `keys` file of the `ipm` root, and `remove` does not clear it. |
| `bad source url`, `the registry key is 64 hex digits` | bad `source add` arguments |
| `Package '<name>' is not installed, run: ipm install <name>` | `#package` of a package that is not in the store (compiler message) |
