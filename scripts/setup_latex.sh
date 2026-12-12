#!/bin/zsh
# setup_latex.sh — kiểm tra/cài xelatex + font STIX Two + poppler + pandoc. Chạy 1 lần trên máy mới.
set -e
need=()
command -v xelatex >/dev/null || need+=(latex)
command -v pdftotext >/dev/null || need+=(poppler)
command -v pandoc >/dev/null || need+=(pandoc)
if [ ${#need[@]} -eq 0 ]; then echo "xelatex, poppler, pandoc: có sẵn"; else
  command -v brew >/dev/null || { echo "Thiếu Homebrew: cài tại https://brew.sh rồi chạy lại"; exit 1; }
  for n in $need; do case $n in
    latex)  brew install --cask mactex-no-gui || brew install --cask basictex ;;
    poppler) brew install poppler ;;
    pandoc) brew install pandoc ;;
  esac; done
  eval "$(/usr/libexec/path_helper)" 2>/dev/null || true
  export PATH="/Library/TeX/texbin:$PATH"
fi
# gói LaTeX cần dùng (BasicTeX thiếu)
if command -v tlmgr >/dev/null; then
  for p in tabularx unicode-math fontspec amsmath geometry enumitem booktabs; do
    kpsewhich $p.sty >/dev/null 2>&1 || sudo tlmgr install $p || true
  done
fi
# font STIX Two (macOS có sẵn trong Supplemental; Linux cài qua gói fonts-stix hoặc tải từ stixfonts.org)
if fc-list 2>/dev/null | grep -q "STIX Two Text"; then echo "font STIX Two: có sẵn"
else
  case "$(uname)" in
    Darwin) brew install --cask font-stix ;;
    Linux)  sudo apt-get install -y fonts-stix || echo "Tải STIX Two tại https://github.com/stipub/stixfonts" ;;
  esac
fi
xelatex --version | head -1
