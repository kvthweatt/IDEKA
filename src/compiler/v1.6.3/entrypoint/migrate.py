#!/usr/bin/env python3
"""Rewrite the not-equals operator '!=' to '!==' in IDEKA source, outside strings, chars and comments."""
import sys, os, re

def scan(src):
    """Yield (kind, start, end) code positions of '!=' operator occurrences and in-string ones."""
    i, n = 0, len(src)
    ops, instr = [], []
    while i < n:
        c = src[i]
        two = src[i:i+2]
        if src.startswith('///', i):
            j = src.find('///', i + 3)
            i = n if j < 0 else j + 3
            continue
        if two == '//':
            j = src.find('\n', i)
            i = n if j < 0 else j
            continue
        if two == '#"':
            i += 2
            continue
        if c == '"':
            j = i + 1
            while j < n and src[j] != '"':
                if src[j] == '\\':
                    j += 1
                j += 1
            seg = src[i:j+1]
            for m in re.finditer(r'!=', seg):
                instr.append(i + m.start())
            i = j + 1
            continue
        if c == "'":
            j = i + 1
            while j < n and src[j] != "'":
                if src[j] == '\\':
                    j += 1
                if src[j] == '\n':
                    break
                j += 1
            i = j + 1
            continue
        if two == '!=':
            prev = src[i-1] if i > 0 else ''
            nxt = src[i+2] if i + 2 < n else ''
            ops.append((i, prev, nxt))
            i += 2
            continue
        i += 1
    return ops, instr

def main():
    apply = '--apply' in sys.argv
    roots = [a for a in sys.argv[1:] if not a.startswith('--')]
    tot_ops = tot_str = 0
    odd = []
    for root in roots:
        for dp, dn, fn in os.walk(root):
            dn[:] = [d for d in dn if d not in ('build', '.git', '__pycache__')]
            for f in fn:
                if not f.endswith('.idk'):
                    continue
                p = os.path.join(dp, f)
                try:
                    src = open(p, encoding='utf-8').read()
                except Exception as e:
                    print('SKIP', p, e); continue
                ops, instr = scan(src)
                for pos, prev, nxt in ops:
                    if prev in ('`', '|', '&') or nxt == '=':
                        odd.append((p, pos, src[max(0,pos-30):pos+30].replace('\n','\\n')))
                for pos in instr:
                    odd.append((p, pos, 'STR ' + src[max(0,pos-40):pos+40].replace('\n','\\n')))
                if ops:
                    tot_ops += len(ops)
                    if apply:
                        out, last = [], 0
                        for pos, prev, nxt in ops:
                            if prev in ('`', '|', '&') or nxt == '=':
                                continue
                            out.append(src[last:pos]); out.append('!=='); last = pos + 2
                        out.append(src[last:])
                        open(p, 'w', encoding='utf-8', newline='').write(''.join(out))
                tot_str += len(instr)
    print('operators', tot_ops, 'in-string', tot_str)
    for o in odd:
        print(o)

main()