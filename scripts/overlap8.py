#!/usr/bin/env python3
"""overlap8.py a.pdf b.pdf [n=8] — liệt kê cụm n từ trùng giữa 2 bài (dùng khi làm bản cho sinh viên khác)."""
import re, subprocess, sys
def words(f):
    t = subprocess.run(['pdftotext', f, '-'], capture_output=True, text=True).stdout if f.endswith('.pdf') else open(f).read()
    return re.findall(r'\w+', t.lower())
a, b = words(sys.argv[1]), words(sys.argv[2]); n = int(sys.argv[3]) if len(sys.argv) > 3 else 8
g = lambda w: {tuple(w[i:i+n]) for i in range(len(w)-n+1)}
s = sorted(g(a) & g(b))
print(f'so cum {n} tu trung: {len(s)}')
for x in s: print(' '.join(x))
