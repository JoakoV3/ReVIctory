"""Query folded stacks.
q.py FOLDED children FUNC [n]   -> what FUNC spends its inclusive time in (direct callees + self)
q.py FOLDED callers LEAF [n]    -> first frames above LEAF (for samples whose leaf matches)
q.py FOLDED within FUNC [n]     -> exclusive leaf functions in samples under FUNC
"""
import sys
from collections import Counter

path, mode, func = sys.argv[1], sys.argv[2], sys.argv[3]
n = int(sys.argv[4]) if len(sys.argv) > 4 else 40
total = 0
under = 0
c = Counter()
for line in open(path, encoding='utf-8', errors='replace'):
    k, _, cnt = line.rstrip('\n').rpartition(' ')
    cnt = int(cnt)
    total += cnt
    fr = k.split(';')
    if mode == 'children':
        idx = [i for i, f in enumerate(fr) if f == func]
        if not idx:
            continue
        i = idx[0]
        under += cnt
        c[fr[i + 1] if i + 1 < len(fr) else '<self>'] += cnt
    elif mode == 'within':
        if func not in fr:
            continue
        under += cnt
        c[fr[-1]] += cnt
    elif mode == 'callers':
        if not fr[-1].startswith(func):
            continue
        under += cnt
        j = len(fr) - 1
        while j > 0 and not ('::' in fr[j] and not fr[j].endswith('.dll')) :
            j -= 1
        c[' <- '.join(fr[max(0, j - 1):j + 1][::-1])] += cnt
print(f'total={total} matched={under} ({under * 100 / total:.2f}% of process)')
for k, v in c.most_common(n):
    print(f'{v * 100 / max(under, 1):6.2f}%  {v * 100 / total:5.2f}%p  {v:8}  {k[:170]}')
