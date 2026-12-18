#!/bin/zsh
# finalize.sh <thư_mục_bài_làm>  — chạy KHI XONG: dọn sạch, chỉ để lại file giải (PDF), rồi tự mở thư mục.
# .tex / .aux / .log / bản *_v1_dai.* / PNG render được chuyển sang $TMPDIR/giai_de_tex_bak/<tên thư mục> (sửa lại thì lấy từ đó),
# không nằm trong thư mục của user.
d=${1:A}; [ -d "$d" ] || { echo "khong co thu muc $d"; exit 1; }
bak=${TMPDIR:-/tmp}/giai_de_tex_bak/${d:t}; mkdir -p "$bak"
setopt null_glob
junk=("$d"/*.(tex|aux|log|out|toc|xdv|fls|fdb_latexmk|synctex.gz|py|json|png) "$d"/*_v1_dai*)
for f in "${junk[@]}"; do [ -e "$f" ] && mv -f "$f" "$bak/"; done
echo "Da don ${#junk} file trung gian -> $bak"
echo "Con lai:"; ls -1 "$d"
open "$d"
