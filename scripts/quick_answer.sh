#!/bin/zsh
# quick_answer.sh <dap_an.txt> [ten]  — ẢNH ĐÁP ÁN GỬI NGAY (trước khi viết bài đầy đủ).
# dap_an.txt: mỗi dòng "Câu 1: B" hoặc "1. Sai – căn cứ ngắn" (UTF-8). Xuất PNG 150 dpi rồi mở luôn cho user.
in=$1; name=${2:-DapAn}
d=${TMPDIR:-/tmp}/giai_de_quick; mkdir -p "$d"; cd "$d"
python3 - "$in" > "$name.tex" <<'PY'
import sys,re
esc=lambda s: re.sub(r'([&%$#_{}])',r'\\\1',s)
L=[l.rstrip() for l in open(sys.argv[1],encoding='utf8') if l.strip()]
print(r"""\documentclass[12pt,border=10pt,varwidth=17cm]{standalone}
\usepackage{fontspec}\setmainfont{STIX Two Text}
\begin{document}\setlength{\parskip}{3pt}""")
for l in L: print(esc(l)+r"\par")
print(r"\end{document}")
PY
xelatex -interaction=nonstopmode "$name.tex" >/dev/null || { grep -m3 "^!" "$name.log"; exit 1; }
pdftoppm -r 150 -png -singlefile "$name.pdf" "$name"
echo "ANH=$d/$name.png"; open "$d/$name.png"
