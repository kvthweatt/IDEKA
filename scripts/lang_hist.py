#!/usr/bin/env python3
"""
op_histogram.idk

Scans the CWD recursively for .idk files, lexes each with the IDEKA lexer,
and plots log-scale frequency charts for:
  1. Symbolic operators / delimiters
  2. Non-symbolic tokens (keywords, identifiers, literals)

The lexer (ilexer.py) is located by scanning DOWNWARD from the CWD.
"""

import sys
from pathlib import Path
from collections import Counter

import numpy as np
import matplotlib.pyplot as plt


# ============================================================
# LOCATE THE LEXER (scan DOWN from CWD for ilexer.py)
# ============================================================
def find_lexer_dir(root: Path) -> Path:
    for candidate in sorted(root.rglob("ilexer.py")):
        return candidate.parent
    raise FileNotFoundError(
        f"Could not find ilexer.py anywhere under {root}"
    )


ROOT = Path.cwd()

try:
    LEXER_DIR = find_lexer_dir(ROOT)
except FileNotFoundError as e:
    print(f"Error: {e}")
    sys.exit(1)

if str(LEXER_DIR) not in sys.path:
    sys.path.insert(0, str(LEXER_DIR))

print(f"Using lexer from: {LEXER_DIR}\n")

try:
    from ilexer import IDEKALexer, TokenType, _TOKEN_TYPE_TO_STR
except ImportError as e:
    print(f"Error: could not import ilexer from {LEXER_DIR}: {e}")
    sys.exit(1)


# ============================================================
# CLASSIFY TOKENS
# ============================================================
SYMBOLIC_TOKENS = set()
NON_SYMBOLIC_TOKENS = set()

for token_type, text in _TOKEN_TYPE_TO_STR.items():
    if text.startswith("<") and text.endswith(">"):
        NON_SYMBOLIC_TOKENS.add(token_type)
    elif text.isalpha():
        NON_SYMBOLIC_TOKENS.add(token_type)
    else:
        SYMBOLIC_TOKENS.add(token_type)


# ============================================================
# FILE DISCOVERY
# ============================================================
def find_idk_files(root: Path):
    return sorted(root.rglob("*.idk"))


def lex_file(path: Path):
    try:
        source = path.read_text(encoding="utf-8-sig")
    except Exception as e:
        print(f"  [!] Could not read {path}: {e}")
        return None
    try:
        return IDEKALexer(source).tokenize()
    except Exception as e:
        print(f"  [!] Lexer error in {path}: {e}")
        return None


# ============================================================
# PLOTTING HELPER
# ============================================================
def plot_distribution(counter, title, x_label, filename, files_count, vertical_labels=False):
    if not counter:
        print(f"No tokens found for {title}.")
        return

    symbols = [_TOKEN_TYPE_TO_STR.get(t, t.name) for t, _ in counter.most_common()]
    counts = np.array([c for _, c in counter.most_common()], dtype=float)

    # Make width scale with number of items. 
    # We make it slightly narrower per-item if they are vertical.
    width_scale = 0.35 if vertical_labels else 0.6
    fig, ax = plt.subplots(figsize=(max(25, len(symbols) * width_scale), 8))
    
    ax.bar(range(len(symbols)), counts, color="#4C72B0", edgecolor="black", alpha=0.85)
    ax.set_yscale('log') 

    ax.set_xticks(range(len(symbols)))
    
    if vertical_labels:
        # Vertical text
        ax.set_xticklabels(symbols, rotation=90, fontsize=9)
        # Push the plot up to make room for the long vertical labels
        plt.subplots_adjust(bottom=0.40)
    else:
        # Horizontal, staggered text (for the short operators)
        labels = ax.set_xticklabels(symbols, rotation=0, fontsize=10)
        for i, label in enumerate(labels):
            if i % 2 == 0:
                label.set_y(-0.03)
            else:
                label.set_y(-0.08)
        plt.subplots_adjust(bottom=0.25)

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

    symbolic_counts = Counter()
    non_symbolic_counts = Counter()
    
    total_symbolic = 0
    total_non_symbolic = 0

    for path in files:
        rel = path.relative_to(ROOT)
        print(f"Lexing {rel} ...")
        tokens = lex_file(path)
        if tokens is None:
            continue

        for tok in tokens:
            if tok.type == TokenType.EOF:
                continue
                
            if tok.type in SYMBOLIC_TOKENS:
                total_symbolic += 1
                symbolic_counts[tok.type] += 1
            elif tok.type in NON_SYMBOLIC_TOKENS:
                total_non_symbolic += 1
                non_symbolic_counts[tok.type] += 1

    # --------------------------------------------------------
    # Terminal Summary: Symbolic
    # --------------------------------------------------------
    print("\n" + "=" * 70)
    print("SYMBOLIC OPERATOR / DELIMITER HISTOGRAM")
    print("=" * 70)
    print(f"Total symbolic tokens: {total_symbolic}")
    print(f"Distinct symbolic types: {len(symbolic_counts)}\n")
    
    if symbolic_counts:
        for tok_type, count in symbolic_counts.most_common():
            name = _TOKEN_TYPE_TO_STR.get(tok_type, tok_type.name)
            print(f"  {name:<20} {count:>6}")

    # --------------------------------------------------------
    # Terminal Summary: Non-Symbolic
    # --------------------------------------------------------
    print("\n" + "=" * 70)
    print("NON-SYMBOLIC TOKEN HISTOGRAM (Keywords, Identifiers, Literals)")
    print("=" * 70)
    print(f"Total non-symbolic tokens: {total_non_symbolic}")
    print(f"Distinct non-symbolic types: {len(non_symbolic_counts)}\n")
    
    if non_symbolic_counts:
        for tok_type, count in non_symbolic_counts.most_common():
            name = _TOKEN_TYPE_TO_STR.get(tok_type, tok_type.name)
            print(f"  {name:<20} {count:>6}")

    # --------------------------------------------------------
    # Plots
    # --------------------------------------------------------
    # Keep symbols horizontal because they are short (1-5 chars)
    plot_distribution(
        symbolic_counts, 
        "Symbolic Token Frequency", 
        "Symbolic operator / delimiter (sorted by frequency)", 
        "symbolic_token_frequency.png",
        len(files),
        vertical_labels=False
    )
    
    # Use vertical labels for non-symbolics because they are long words
    plot_distribution(
        non_symbolic_counts, 
        "Non-Symbolic Token Frequency", 
        "Keyword / Identifier / Literal (sorted by frequency)", 
        "non_symbolic_token_frequency.png",
        len(files),
        vertical_labels=True
    )


if __name__ == "__main__":
    main()