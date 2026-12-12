#!/bin/zsh
# lecture2txt.sh <file.pdf|docx|zip>... — chuyển bài giảng sang txt trong $TMPDIR/giai_de_src, báo số từ (0 từ = PDF scan → OCR)
out=${TMPDIR:-/tmp}/giai_de_src; mkdir -p "$out"
for f in "$@"; do
  b=$(basename "$f"); n="${b%.*}"
  case "$f" in
    *.pdf)  pdftotext -layout "$f" "$out/$n.txt" ;;
    *.docx|*.doc) pandoc "$f" -t plain -o "$out/$n.txt" ;;
    *.pptx) python3 -c "import sys,zipfile,re;z=zipfile.ZipFile(sys.argv[1]);print('\n'.join(re.sub(r'<[^>]+>',' ',z.read(x).decode('utf8','ignore')) for x in sorted(z.namelist()) if x.startswith('ppt/slides/slide')))" "$f" > "$out/$n.txt" ;;
    *.zip)  mkdir -p "$out/$n" && unzip -o -q "$f" -d "$out/$n" && find "$out/$n" -name "*.pdf" -print0 | while IFS= read -r -d '' p; do pdftotext -layout "$p" "${p%.pdf}.txt"; done ;;
  esac
  [ -f "$out/$n.txt" ] && echo "$n: $(wc -w < "$out/$n.txt") tu"
done
echo "thu muc: $out"
