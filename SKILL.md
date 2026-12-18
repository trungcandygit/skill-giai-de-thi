---
name: giai-de-thi
description: Giải đề thi đại học (NEU, PTIT, EHOU... trắc nghiệm, đúng/sai giải thích, tự luận, bài tập tính toán, tình huống luật, định khoản kế toán) theo đúng bài giảng của môn, viết gọn đủ như bài thi thật và xuất LaTeX → PDF. Cũng dùng để soạn tài liệu ôn thi mang vào phòng thi. Dùng khi user gửi ảnh đề, nói "làm đề", "giải đề", "tiếp đề", "đề số", "đáp án", "bài làm", "theo bài giảng", "tài liệu ôn thi", hoặc gửi file bài giảng kèm đề. Luôn nạp shoulders-of-giants: người khổng lồ ở đây là bài giảng/giáo trình của môn và đề mẫu.
---

# Giải đề thi theo bài giảng → LaTeX PDF

S = `~/.claude/skills/giai-de-thi/scripts`, T = `~/.claude/skills/giai-de-thi/templates`

## ⚡ Quy trình TỐC ĐỘ CAO (user 18/12/2026 — mặc định cho mọi đề)

Ưu tiên số 1 là **nhanh**: AGY làm phần tìm và đọc, Claude chỉ quyết định đáp án và viết bài.

1. **Tìm bài giảng trong máy trước** (không tốn token, vài giây): `$S/find_lectures.sh "<tên môn>" "<viết tắt>" "<cụm từ đặc trưng trong đề>"` → txt ở `$TMPDIR/giai_de_src`. Chỉ khi máy không có mới xin user hoặc tìm web.
2. **Điều phối AGY ngay, song song** (chạy nền trong lúc Claude xem ảnh đề):
   `python3 $S/agy_prep.py --images <ảnh đề...> [--web]` → `$TMPDIR/giai_de_agy/de.json` (đề chép lại) + `tra.json` (đáp án gợi ý, căn cứ file:dòng, độ chắc). Model rẻ nhất trước (gemini-4-neon-low → carbon-low → …), ≤8 tiến trình agy tổng, `nice`. Đề luật/thuế dùng `--web` để AGY tìm văn bản mới nhất. Có đề dạng text thì ghi de.json tay rồi `--de de.json`.
3. **Claude quyết định**: đọc ảnh đề + tra.json; câu `chac_chan` khác `cao` hoặc không có căn cứ → tự grep kiểm lại (bước 1 cũ). Không tin nguyên AGY ở số điều luật, số TK, con số.
4. **Gửi ẢNH ĐÁP ÁN NGAY** khi đã chốt, trước khi viết bài đầy đủ: ghi `dap_an.txt` (mỗi dòng "Câu 1: B" / "Câu 2: Sai – căn cứ ngắn" / kết quả bài tính) rồi `$S/quick_answer.sh dap_an.txt DapAn_<De>` → PNG tự mở cho user; đồng thời in bảng đáp án 1 dòng trong chat.
5. Sau đó mới viết bài đầy đủ (mục 2–3), build PDF.
6. **Xong là dọn**: `$S/finalize.sh ~/Downloads/BaiLam_<Môn>` → chuyển hết .tex/.aux/.log/bản v1/PNG sang `$TMPDIR/giai_de_tex_bak/` (sửa lại thì lấy từ đó), thư mục chỉ còn file giải PDF, **tự mở thư mục** cho user.

Không chạy lại pipeline nặng (ARS/academic-pipeline) cho đề thi: đây không phải bài báo.

## 0. Nạp skill và môi trường (bắt buộc, mỗi phiên)

1. `Skill("shoulders-of-giants")` — áp quy tắc O-74 cho đề thi: **người khổng lồ = bài giảng, giáo trình, ngân hàng đề có lời giải, đề mẫu của chính môn đó.** Lấy khung, thuật ngữ, cách phân loại, công thức, thứ tự bước của bài giảng; không chép nguyên đoạn dài (trừ định nghĩa, điều luật, đáp án trắc nghiệm).
2. `$S/setup_latex.sh` — nếu máy chưa có xelatex / poppler / pandoc / font STIX Two thì tự cài (Homebrew: mactex-no-gui hoặc basictex; Linux: apt). Không có LaTeX thì không được giao bài dạng khác; cài xong mới làm.

## 1. Tìm và đọc nguồn (độ chính xác cao)

- Dùng file user gửi trước. Nếu không có hoặc thiếu chương: tìm trong máy
  `mdfind -name "<tên môn>"`, `mdfind "<cụm từ trong đề>"`, `find ~/Downloads ~/Documents -iname "*<viết tắt môn>*"`, kể cả `.zip`, `.docx`, thư mục Zalo Received Files.
- Chuyển sang txt: `$S/lecture2txt.sh <file...>` (pdf/docx/pptx/zip). 0 từ = PDF scan → OCR (tesseract `-l vie`) hoặc tìm bản OCR có sẵn.
- **grep từng câu** theo từ khóa đặc trưng của đề (`grep -n -i -E "..."`), đọc đoạn quanh kết quả bằng `sed -n a,bp`. Câu nào trùng ngân hàng đề có lời giải → lấy đáp án đó và ghi nhận "trùng nguyên văn".
- Văn bản pháp luật, thuế, chuẩn mực: dùng **bản mới nhất còn hiệu lực**. Không có trong máy thì WebSearch (thuvienphapluat, luatvietnam, chinhphu.vn) để xác nhận số hiệu, điều, khoản. Môn dạy theo luật cũ thì viết theo bài giảng và thêm 1 câu về luật mới.
- Không tìm thấy căn cứ → làm theo lý thuyết chuẩn và **báo rõ cho user** câu nào không đối chiếu được. Không bịa số điều.

## 2. Viết bài làm: gọn đủ như bài thi thật

Văn phong (theo `feedback_exam_answer_style`): văn xuôi như sinh viên viết tay, mở thẳng "Câu 1." — **không dòng tiêu đề** ("BÀI LÀM – …"), không header trang trí, không bullet trong tự luận, không in đậm rải rác.

| Dạng câu | Cách viết |
|---|---|
| Trắc nghiệm | Đề chỉ ghi "lựa chọn phương án đúng/khoanh" (không ghi "giải thích") → **chỉ ghi đáp án**, dồn độ dài sang tự luận (user 12/12, đề NHTW). Đề ghi "giải thích" → "Câu 1. Đáp án D." + 1–2 câu lý do theo bài giảng. User nói "chỉ chọn đáp án" → chỉ ghi đáp án (vd KTQT). Nhiều câu → có thể gom bảng đáp án. |
| Mọi dạng | Không viết "theo giáo trình", "theo bài giảng", "giáo trình xác định/nhấn mạnh" trong bài làm (thừa, user 12/12). Nêu thẳng nội dung; nguồn chỉ báo cho user ngoài PDF. |
| Đúng/Sai giải thích | "Nhận định Sai/Đúng." + căn cứ (bài giảng/điều luật) + 1 ví dụ hoặc ngoại lệ. 60–120 từ/ý. |
| Tự luận lý thuyết | Khái niệm (đúng định nghĩa bài giảng) → các ý/đặc điểm theo thứ tự bài giảng → liên hệ thực tiễn/ví dụ ngắn. |
| Tình huống luật | Xác định vấn đề → căn cứ **Điều, khoản, điểm, số hiệu văn bản** → áp dụng vào tình tiết → kết luận. Bắt buộc trích điều. |
| Bài tập tính toán | **Công thức tổng quát trước, rồi thay số, rồi kết quả** (đơn vị). Giả định ghi rõ 1 câu. Số liệu do Python tính, không tính nhẩm. |
| Phép tính trong bài | **Mỗi phép tính một dòng riêng** (đoạn riêng hoặc công thức hiển thị), không viết nhiều phép tính nối nhau trong một đoạn văn (user 13/12, TCDN, kiểm toán). Đề yêu cầu chọn mẫu/chọn phương án → phải **chọn ra cụ thể** (liệt kê phần tử được chọn), không chỉ mô tả cách chọn. |
| Định khoản | `\No{635}{175.000}` / `\Co{335}{175.000}` → "Nợ TK 635: 175.000", dòng Có thụt 1 tab. Chỉ số hiệu TK, không ghi tên TK. |
| Bảng | Kẻ lưới đủ (`|`, `\hline`), trải hết chiều ngang (`tabularx` với `\linewidth`). Không kẻ bảng ở môn lý luận/tự luận thuần trừ khi user muốn. |

### Độ dài chuẩn (cập nhật 12/12 theo các bài user duyệt "đúng độ dài", `pdftotext | wc -w`)

Mục tiêu: **đủ ý, không dài**. Mặc định viết ngắn hơn bảng cũ khoảng 10–15% (user 12/12: "ngắn đi 10–15%, đủ ý là ok").

| Loại đề | Từ | Trang A4 | Bài mẫu đã duyệt |
|---|---|---|---|
| Chỉ trắc nghiệm + 1 bài tập ngắn (KTQT) | 450–550 | 1 | KTQT De1 671 |
| Trắc nghiệm có giải thích (luật HĐ tiếng Anh) | 500–600 | 1 | ContractLaw 630 |
| Triết/lý luận chính trị (2 TN + 2 tự luận, 60 phút) | 1.100–1.180 | 2 | Triết De34 1.154, De37 1.176 |
| Marketing căn bản (10 Đ/S không giải thích + 5 TN + 2 tự luận) | 850–900 | 2 | MKT De150 866 |
| Quản trị nghiệp vụ: kiểm soát, QTDN (Đ/S giải thích + tự luận) | 1.000–1.200 | 2 | Kiểm soát De02 1.003, QTDN De3 1.340 |
| Định lượng + lý thuyết (QTVH: Đ/S + tự luận + 2 bài tính) | 900–1.000 | 2 | QTVH2 De41 961 |
| Luật (tự luận + tình huống, trích điều) | 1.000–1.200 | 2 | Đấu thầu De22 1.016, LTM De02 1.200 |
| Kiểm toán, thuế (Đ/S + bài tập + bút toán) | 1.100–1.200 | 2 | |
| Tài chính tiền tệ, NHTW (TN chỉ đáp án + 2–3 tự luận phân biệt/phân tích) | 700–780 | 1–2 | TCTT De3 702 (user cắt 15% từ 824), NHTW De4 737 |
| Quản trị nhân lực (2 Đ/S giải thích + 2 tự luận liên hệ đơn vị) | 950–1.020 | 2 | QTNL De01 1.016 (user cắt 2 lần, tổng −15% từ 1.194) |
| Kế toán công/định khoản (Đ/S + 2 bài định khoản) | 800–900 | 3 | KTC De125.4 876 |

**Xu hướng user 12/12:** các bài viết ở đầu trên khoảng đều bị yêu cầu cắt thêm 10–15%. Viết lần đầu nhắm **nửa dưới** khoảng (gần sàn), không nhắm trần. Đề "liên hệ đơn vị anh/chị" → mỗi câu chỉ: thực trạng ngắn → 1 điểm nghẽn/hạn chế chính → giải pháp, không kể lể quy trình chi tiết.

**Sàn và trần số từ (bắt buộc, user 12/12):** cột "Từ" là khoảng cứng, đầu dưới là SÀN, đầu trên là TRẦN. Luôn build với tham số khoảng: `$S/build.sh X.tex TEN 1000-1200`. Script báo `VUOT TRAN`/`DUOI SAN` và thoát mã 2, khi đó chưa được giao bài.
- Vượt trần: cắt câu dẫn, câu kết lặp ý, ví dụ thứ hai, gộp câu; giữ đủ ý, đáp án, căn cứ. Lưu bản cũ `*_v1_dai.tex`.
- Dưới sàn: soát lại xem đã đủ ý đề hỏi chưa (khái niệm, căn cứ/điều luật, lập luận, ví dụ). Bổ sung ý còn thiếu, không độn chữ.
- Đề nhiều phần hơn mẫu (vd 6 Đ/S + 2 tự luận + tình huống): trần được nới tối đa +10%, ghi rõ khi báo cáo.
- Loại đề chưa có trong bảng: lấy dòng gần nhất, báo user khoảng đã dùng.

Phần đề ghi "không cần giải thích" hoặc user nói bỏ giải thích (vd trắc nghiệm Kiểm soát De02) → chỉ ghi "Câu N. Đáp án X." hoặc bảng đáp án.

Nguyên tắc: **gọn đủ nhưng không quá ngắn** — mỗi ý đề hỏi phải có căn cứ + lập luận; bỏ câu dẫn, câu lặp, ví dụ trùng. User nói "ngắn đi X%" → cắt câu chữ, **giữ đủ ý và đáp án**, báo số từ trước/sau và % thực tế; lưu bản cũ `*_v1_dai.tex`.

**Thời lượng đề (user 12/12):** phần lớn là đề **90 phút** → độ dài theo bảng trên, gọn đủ, không quá ngắn. Đề ghi **60 phút** → viết bản đủ ý rồi **tự cắt 10–20% câu chữ** (gộp câu, bỏ câu dẫn/câu kết lặp ý, bỏ ví dụ thứ hai), giữ đủ ý và đáp án. Đề không ghi thời gian → coi là 90 phút. Báo số từ khi giao.

## 3. Xuất LaTeX → PDF

- Thư mục: `~/Downloads/BaiLam_<Môn>/`, file `<De>.tex` → `BaiLam_<Môn>_<De>.pdf`.
- Preamble: `cat $T/pre.tex` (chữ) hoặc `$T/pre_math.tex` (có công thức, `\No/\Co`). A4, lề 1,8 cm, STIX Two Text/Math 12pt, giãn dòng 1,1, thụt đầu dòng 1 cm, không số trang.
- Biên dịch + kiểm tra: `$S/build.sh <file.tex> <tên_pdf>` → in số trang, số từ, **Overfull phải = 0**, render PNG ở `$TMPDIR/giai_de_render/` — mở xem 1 trang (Read ảnh) để chắc không đè chữ, bảng không tràn.
- Font: dùng file tĩnh `STIXTwoText-*.otf` của TeX Live (bản `.ttf` hệ thống là font biến thiên → xelatex không in đậm được). Ký tự → ≈ ≥ ≤ ⟷ lấy từ STIX Two Math qua `newunicodechar` (preamble đã có).
- Bảng dài (> 1/2 trang) dùng `xltabular` để tự ngắt trang; cột hẹp dùng `>{\raggedright\arraybackslash}p{..}` tránh giãn chữ.
- Xong: `$S/finalize.sh <thư mục>` — xoá khỏi thư mục mọi file trung gian (tex, log, bản v1, png), chỉ để PDF bài giải, rồi tự mở thư mục.

## 4. Biến thể

- **Bản cho sinh viên khác cùng đề**: cùng đáp án, viết lại câu chữ + đổi ví dụ; `python3 $S/overlap8.py a.pdf b.pdf` → sửa đến khi chỉ còn trùng đáp án/thuật ngữ bắt buộc.
- **Tài liệu ôn thi mang vào phòng (được dùng tài liệu giấy)**: không header/footer trang trí (chỉ số trang), không dòng ghi nguồn; khổ A4, chữ 10–10,5pt, 2 cột hoặc lề hẹp 1,2 cm, mục lục đánh số; thứ tự: (1) cấu trúc đề + khung trả lời mẫu cho từng dạng, (2) mẫu theo từng chủ đề của đề mẫu, (3) tóm tắt từng chương theo slide (định nghĩa nguyên văn), (4) ngân hàng Đ/S có giải thích, (5) ngân hàng trắc nghiệm có đáp án, (6) **chép đủ các đề mẫu (câu hỏi, mọi phương án, bảng dữ liệu) kèm lời giải đầy đủ từng câu** như bài thi, không chỉ bảng đáp án, (7) bảng tra thuật ngữ. Bảng kẻ lưới, tra nhanh.

## 5. Báo cáo cho user (tiếng Việt, ngắn)

Đáp án tóm tắt (bảng 1 dòng cho TN), mỗi câu 1 dòng kết luận + căn cứ chính; **nêu rõ chỗ chưa chắc / giả định / phần không có trong bài giảng**; đường dẫn PDF. Không nhắc lại toàn bài.

## Lỗi đã gặp (đừng lặp)

- Đọc nhầm luật (file "luật đầu tư" ≠ Luật Đấu thầu) → kiểm tra tiêu đề văn bản trước khi trích.
- Trích điều theo trí nhớ → phải đánh dấu cho user rà hoặc tra web.
- Đề bị cắt ảnh → làm phần có, xin ảnh phần thiếu, ghép sau.
- Font biến thiên làm mất chữ đậm và mũi tên hiện ô vuông → dùng preamble của skill, xem render.
- Kế toán công (12/12): lấy số hiệu TK từ ngân hàng câu hỏi cũ (TT107: 3371, 36611, 014) thay vì Phụ lục I của TT24/2024 → sai. Chế độ kế toán, thuế: luôn mở **toàn văn có phụ lục hệ thống TK** (máy user: `~/Downloads/Thông tư KTC.txt` = TT24 đầy đủ; PDF "Thông tư 24_2024..." chỉ là phần thân), đối chiếu từng TK đề dùng; ngân hàng đề soạn theo văn bản cũ chỉ để tham khảo cách hỏi.
- Định khoản "Nợ 635" thiếu "TK" → luôn dùng macro `\No/\Co`.
