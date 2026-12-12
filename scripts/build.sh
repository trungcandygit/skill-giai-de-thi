#!/bin/zsh
# build.sh <file.tex> [ten_pdf_xuat] [san-tran, vd 1000-1200]  — biên dịch, đổi tên, báo số trang, số từ, dòng tràn; render PNG để soát
set -e
tex=$1; out=${2:-${tex%.tex}}; range=${3:-}
dir=$(cd "$(dirname "$tex")" && pwd); base=$(basename "$tex" .tex)
cd "$dir"
xelatex -interaction=nonstopmode "$base.tex" >/dev/null || { grep -m5 "^!" "$base.log"; exit 1; }
xelatex -interaction=nonstopmode "$base.tex" >/dev/null
of=$(grep -c "Overfull" "$base.log" || true)
[ "$base" != "$(basename "$out")" ] && mv "$base.pdf" "$(basename "$out").pdf"
pdf="$(basename "$out").pdf"
rm -f "$base.aux" "$base.log" "$base.toc" "$base.out"
pages=$(pdfinfo "$pdf" | awk '/^Pages/{print $2}')
words=$(pdftotext "$pdf" - | wc -w | tr -d ' ')
mkdir -p "${TMPDIR:-/tmp}/giai_de_render"; find "${TMPDIR:-/tmp}/giai_de_render" -name "${base}-*.png" -delete
pdftoppm -r 60 -png "$pdf" "${TMPDIR:-/tmp}/giai_de_render/${base}"
echo "PDF=$dir/$pdf | trang=$pages | tu=$words | Overfull=$of | render=${TMPDIR:-/tmp}/giai_de_render/${base}-*.png"
if [ -n "$range" ]; then
  lo=${range%-*}; hi=${range#*-}
  if [ "$words" -gt "$hi" ]; then echo "VUOT TRAN: $words > $hi tu -> cat cau chu (giu du y) roi build lai"; exit 2
  elif [ "$words" -lt "$lo" ]; then echo "DUOI SAN: $words < $lo tu -> bo sung y/can cu con thieu roi build lai"; exit 2
  else echo "SO TU OK: $lo <= $words <= $hi"; fi
fi
