#!/usr/bin/env python3
"""
migrate_traits.py - Ideka trait syntax migration helper

This script rewrites Ideka source files between the v2.4.2 trait grammar
and the v1.6.2-compatible grammar that the legacy Python compiler understands.

    Forward (default):  "object trait"  ->  "trait"
                        "union trait"   ->  "trait"

    Inverse (--inverse): "trait"        ->  "object trait"

The legacy compiler (Ideka v1.6.2 spec) only knows `trait` (directly tied to
objects), whereas the newer v2.4.2 grammar introduced `object trait` and
`union trait`. The stdlib itself does not use advanced trait features; it was
only rewritten to satisfy the newer grammar, so downgrading these keywords is
sufficient to compile it with the old Python-based compiler.

Usage:
    python migrate_traits.py              # rewrite to old grammar
    python migrate_traits.py --inverse    # rewrite back to new grammar

The script walks recursively from the current working directory and rewrites
all `.ideka` files (adjust EXTENSIONS if your source files differ).

After running, compile from the compiler root directory with:

    python scripts/setup.py
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

EXTENSIONS = {".ideka"}

# Word-boundary regexes so we don't touch identifiers or comments that
# happen to contain the substrings.
_FORWARD_PATTERN = re.compile(r"\b(?:object|union)\s+trait\b")
_INVERSE_PATTERN = re.compile(r"\btrait\b")


def migrate_text(text: str, inverse: bool) -> tuple[str, int]:
    """Return (new_text, number_of_replacements)."""
    if inverse:
        new_text, count = _INVERSE_PATTERN.subn("object trait", text)
    else:
        new_text, count = _FORWARD_PATTERN.subn("trait", text)
    return new_text, count


def iter_source_files(root: Path):
    for path in root.rglob("*"):
        if path.is_file() and path.suffix in EXTENSIONS:
            yield path


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        prog="migrate_traits.py",
        description=__doc__.splitlines()[0],
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument(
        "--inverse",
        action="store_true",
        help='change "trait" back to "object trait" (restore new grammar)',
    )
    parser.add_argument(
        "root",
        nargs="?",
        default=".",
        help="root directory to scan recursively (default: current directory)",
    )
    args = parser.parse_args(argv)

    root = Path(args.root).resolve()
    if not root.is_dir():
        print(f"error: {root} is not a directory", file=sys.stderr)
        return 2

    direction = "trait -> object trait (inverse)" if args.inverse else "object/union trait -> trait"
    print(f"migrate_traits.py: direction = {direction}")
    print(f"scanning {root} ...")

    total_files = 0
    total_subs = 0
    for path in iter_source_files(root):
        try:
            original = path.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError) as exc:
            print(f"  skip {path}: {exc}", file=sys.stderr)
            continue

        updated, count = migrate_text(original, inverse=args.inverse)
        if count:
            path.write_text(updated, encoding="utf-8")
            total_files += 1
            total_subs += count
            print(f"  {path}: {count} replacement(s)")

    print(f"\nDone. {total_subs} replacement(s) across {total_files} file(s).")

    if args.inverse:
        print("\nInverse: source is now in the newer v2.4.2 grammar "
              '(uses "object trait"/"union trait" where applicable).')
    else:
        print("\nSource is now in the legacy v1.6.2-compatible grammar "
              "(uses plain \"trait\").")
        print("Next step, from the compiler root directory:\n")
        print("    python scripts/setup.py\n")

    return 0


if __name__ == "__main__":
    sys.exit(main())