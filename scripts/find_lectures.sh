#!/bin/zsh
# find_lectures.sh "<tên môn / viết tắt>" ["cụm từ trong đề"]... — tìm bài giảng TRONG MÁY trước (nhanh, không tốn token),
# chuyển hết sang txt ở $TMPDIR/giai_de_src qua lecture2txt.sh, in danh sách + số từ.
S=${0:A:h}
typeset -U hits
for kw in "$@"; do
  hits+=("${(@f)$(mdfind -name "$kw" 2>/dev/null | grep -v -E '/(Library|\.Trash|node_modules|\.git)/' | grep -i -E '\.(pdf|docx?|pptx|zip|txt)$')}")
  hits+=("${(@f)$(mdfind "$kw" 2>/dev/null | grep -v -E '/(Library|\.Trash|node_modules|\.git)/' | grep -i -E '\.(pdf|docx?|pptx|txt)$' | head -15)}")
  hits+=("${(@f)$(find ~/Downloads ~/Documents ~/Desktop "$HOME/Library/Containers/com.vng.zalo/Data/Library/Application Support/Zalo/Received Files" -maxdepth 4 -iname "*$kw*" \( -name '*.pdf' -o -name '*.doc*' -o -name '*.pptx' -o -name '*.zip' -o -name '*.txt' \) 2>/dev/null)}")
done
hits=(${hits:#})
[ ${#hits} -eq 0 ] && { echo "KHONG THAY bai giang trong may -> xin user file hoac WebSearch"; exit 1; }
echo "== ${#hits} file ung vien =="; printf '%s\n' "${hits[@]}" | head -40
txt=(${(M)hits:#*.txt}); oth=(${hits:#*.txt})
out=${TMPDIR:-/tmp}/giai_de_src; mkdir -p "$out"
for t in "${txt[@]}"; do cp -n "$t" "$out/" 2>/dev/null; done
[ ${#oth} -gt 0 ] && "$S/lecture2txt.sh" "${oth[@]}" | tail -n +1
