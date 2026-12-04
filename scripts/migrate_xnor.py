#!/usr/bin/env python3
"""Recursively replace '^!|' with '^!|' in every text file under the CWD."""

import os
import sys

OLD = "^|!|"
NEW = "^!|"
SKIP_DIRS = {".git", ".svn", ".hg", "node_modules", "__pycache__", "build", "dist"}
SKIP_EXTS = {".png", ".jpg", ".jpeg", ".gif", ".bmp", ".ico", ".pdf",
             ".zip", ".gz", ".tar", ".bz2", ".xz", ".7z",
             ".exe", ".dll", ".so", ".dylib", ".o", ".a", ".obj",
             ".class", ".pyc", ".wasm", ".bin"}

dry_run = "--dry-run" in sys.argv

def is_binary(path):
    try:
        with open(path, "rb") as f:
            return b"\0" in f.read(8192)
    except OSError:
        return True

changed = 0
scanned = 0

for root, dirs, files in os.walk("."):
    dirs[:] = [d for d in dirs if d not in SKIP_DIRS]

    for name in files:
        path = os.path.join(root, name)
        ext = os.path.splitext(name)[1].lower()

        if ext in SKIP_EXTS:
            continue
        if is_binary(path):
            continue

        try:
            with open(path, "r", encoding="utf-8", newline="") as f:
                text = f.read()
        except (UnicodeDecodeError, OSError) as e:
            print(f"skip {path}: {e}", file=sys.stderr)
            continue

        scanned += 1

        if OLD not in text:
            continue

        count = text.count(OLD)
        new_text = text.replace(OLD, NEW)

        print(f"{'would update' if dry_run else 'update'} {path} ({count} replacement{'s' if count != 1 else ''})")

        if not dry_run:
            tmp = path + ".tmp"
            with open(tmp, "w", encoding="utf-8", newline="") as f:
                f.write(new_text)
            os.replace(tmp, path)

        changed += 1

print(f"\n{'Would change' if dry_run else 'Changed'} {changed} file(s); scanned {scanned}.")