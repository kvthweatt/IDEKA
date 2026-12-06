#!/usr/bin/env python3
"""
ast_histogram.py

Scans the CWD recursively for .idk files, parses them into an AST, and counts
the frequency of every AST node type (FunctionDef, IfStatement, Block, etc.).
"""

import sys
import os
from pathlib import Path
from collections import Counter

import numpy as np
import matplotlib.pyplot as plt

# Bump recursion limit for deeply nested ASTs
sys.setrecursionlimit(10000)

# ============================================================
# LOCATE THE COMPILER MODULES (scan DOWN from CWD)
# ============================================================
def find_compiler_dir(root: Path) -> Path:
    for candidate in sorted(root.rglob("iparser.py")):
        return candidate.parent
    raise FileNotFoundError(f"Could not find iparser.py anywhere under {root}")

ROOT = Path.cwd()

try:
    COMPILER_DIR = find_compiler_dir(ROOT)
except FileNotFoundError as e:
    print(f"Error: {e}")
    sys.exit(1)

if str(COMPILER_DIR) not in sys.path:
    sys.path.insert(0, str(COMPILER_DIR))

print(f"Using compiler modules from: {COMPILER_DIR}\n")

try:
    from iparser import IDEKAParser
except ImportError as e:
    print(f"Error: could not import iparser from {COMPILER_DIR}: {e}")
    sys.exit(1)


# ============================================================
# FILE DISCOVERY & PARSING
# ============================================================
def find_idk_files(root: Path):
    # Exclude common build and package directories to avoid parsing generated/vendor code
    exclude_dirs = {'.fpm', 'build', '.git', '__pycache__'}
    files = []
    for p in root.rglob("*.idk"):
        if not any(part in exclude_dirs for part in p.parts):
            files.append(p)
    return sorted(files)


def parse_file(path: Path):
    try:
        # Use the parser's built-in from_file to automatically run the preprocessor!
        parser = IDEKAParser.from_file(str(path))
        return parser.parse()
    except Exception as e:
        print(f"  [!] Parse error in {path}: {e}")
        return None


# ============================================================
# AST WALKER
# ============================================================
def walk_ast(node, counter, depth, max_depth_tracker, visited):
    """
    Recursively walks an AST node, counting the type of every node encountered.
    Uses a `visited` set to prevent infinite recursion on circular references.
    """
    if node is None:
        return

    # Prevent cycles
    node_id = id(node)
    if node_id in visited:
        return
    visited.add(node_id)

    if max_depth_tracker is not None:
        max_depth_tracker[0] = max(max_depth_tracker[0], depth)

    # 1. Count this node
    node_type_name = type(node).__name__
    counter[node_type_name] += 1

    # 2. Recurse into attributes if this is an object (AST node)
    if hasattr(node, '__dict__'):
        for attr_name, attr_value in vars(node).items():
            # Skip back-references to the symbol table or parser
            if attr_name in ('symbol_table', 'parser'):
                continue
                
            if isinstance(attr_value, list):
                for item in attr_value:
                    walk_ast(item, counter, depth + 1, max_depth_tracker, visited)
            elif hasattr(attr_value, '__dict__'):
                walk_ast(attr_value, counter, depth + 1, max_depth_tracker, visited)


# ============================================================
# PLOTTING HELPER
# ============================================================
def plot_distribution(counter, title, x_label, filename, files_count):
    if not counter:
        print(f"No nodes found for {title}.")
        return

    symbols = [name for name, _ in counter.most_common()]
    counts = np.array([c for _, c in counter.most_common()], dtype=float)

    fig, ax = plt.subplots(figsize=(max(25, len(symbols) * 0.6), 8))
    ax.bar(range(len(symbols)), counts, color="#2ca02c", edgecolor="black", alpha=0.85)
    
    ax.set_yscale('log') 

    ax.set_xticks(range(len(symbols)))
    ax.set_xticklabels(symbols, rotation=90, fontsize=9)
    plt.subplots_adjust(bottom=0.40)

    ax.set_ylabel("Occurrences (Log Scale)")
    ax.set_xlabel(x_label, labelpad=15)
    ax.set_title(f"{title} across {files_count} .idk file(s)")
    
    ax.grid(axis="y", linestyle="--", alpha=0.5, which="both")

    out_png = ROOT / filename
    plt.savefig(out_png, dpi=150)
    print(f"\nChart saved to: {out_png}")
    plt.show()


# ============================================================
# MAIN
# ============================================================
def main():
    print(f"Scanning for .idk files under: {ROOT}\n")

    files = find_idk_files(ROOT)
    if not files:
        print("No .idk files found.")
        return

    print(f"Found {len(files)} .idk file(s).\n")

    ast_counts = Counter()
    total_nodes = 0
    max_depth_global = 0

    for path in files:
        rel = path.relative_to(ROOT)
        print(f"Parsing {rel} ...")
        program = parse_file(path)
        if program is None:
            continue

        file_max_depth = [0]
        # Pass a fresh visited set per file
        walk_ast(program, ast_counts, depth=0, max_depth_tracker=file_max_depth, visited=set())
        
        if file_max_depth[0] > max_depth_global:
            max_depth_global = file_max_depth[0]

    total_nodes = sum(ast_counts.values())

    print("\n" + "=" * 70)
    print("AST NODE HISTOGRAM")
    print("=" * 70)
    print(f"Total AST nodes parsed: {total_nodes}")
    print(f"Distinct AST node types: {len(ast_counts)}")
    print(f"Max AST nesting depth (blockiness): {max_depth_global}\n")
    
    if ast_counts:
        for node_name, count in ast_counts.most_common():
            print(f"  {node_name:<30} {count:>8}")

    plot_distribution(
        ast_counts, 
        "AST Node Frequency", 
        "AST Node Type (sorted by frequency)", 
        "ast_node_frequency.png",
        len(files)
    )


if __name__ == "__main__":
    main()