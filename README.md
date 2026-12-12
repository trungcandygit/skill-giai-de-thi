# giai-de-thi — Claude Code skill

Giải đề thi đại học theo đúng bài giảng của môn, viết gọn đủ như bài thi thật, xuất LaTeX → PDF (STIX Two, A4).
Nạp kèm `shoulders-of-giants` (người khổng lồ = bài giảng, giáo trình, đề mẫu).

Cài: `git clone <repo> ~/.claude/skills/giai-de-thi && ~/.claude/skills/giai-de-thi/scripts/setup_latex.sh`

- `SKILL.md` — quy trình, văn phong, độ dài chuẩn theo loại đề
- `templates/pre.tex`, `pre_math.tex` — preamble (có macro định khoản `\No`, `\Co`)
- `scripts/setup_latex.sh` — cài xelatex/poppler/pandoc/font nếu thiếu
- `scripts/lecture2txt.sh` — bài giảng pdf/docx/pptx/zip → txt
- `scripts/build.sh` — biên dịch, đếm trang/từ, kiểm Overfull, render PNG
- `scripts/overlap8.py` — so trùng cụm 8 từ giữa 2 bài
