#!/usr/bin/env python3
"""agy_prep.py — điều phối AGY làm phần "trâu chó" TRƯỚC khi Claude giải đề.

  python3 agy_prep.py --images de1.jpg de2.jpg [--src $TMPDIR/giai_de_src] [--out DIR] [--web]

Bước A (song song): AGY đọc ảnh đề (3 ảnh/lượt) -> de.json: danh sách câu {n, dang, noi_dung, phuong_an}.
Bước B (song song, ≤8 tiến trình tổng, nice): mỗi nhóm ~5 câu, AGY tra thư mục bài giảng txt (--add-dir)
        -> tra.json: {n, dap_an_goi_y, can_cu: [{file, dong, trich}], chac_chan: cao|vua|thap}.
        --web: cho phép AGY tìm web (văn bản luật mới nhất) khi bài giảng không có.
Claude chỉ đọc de.json + tra.json, quyết định đáp án, viết bài. Câu 'thap' hoặc thiếu căn cứ -> Claude tự grep/kiểm lại.
"""
import argparse, json, os, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor

AGY = os.path.expanduser("~/.local/bin/agy")
CHAIN = ["gemini-4-neon-low", "gemini-4-carbon-low", "gemini-4-neon-medium", "gemini-4-carbon-medium"]
MAXW = 8


def call(prompt, dirs, timeout=300):
    """Gọi AGY plan mode, đổi model khi lỗi/quota; trả về chuỗi response."""
    for m in CHAIN:
        cmd = ["nice", "-n", "10", AGY, "-p", prompt, "--model", m, "--mode", "plan",
               "--output-format", "json", "--print-timeout", f"{timeout}s"]
        for d in dirs:
            cmd += ["--add-dir", d]
        try:
            r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout + 30,
                               start_new_session=True)
            j, _ = json.JSONDecoder().raw_decode(r.stdout.strip() or "{}")
            resp = j.get("response") or j.get("result", {}).get("response", "")
            if resp and j.get("status", "") != "ERROR":
                return resp
        except Exception as e:  # timeout, JSON lỗi -> thử model sau
            print(f"  [{m}] loi: {e}", file=sys.stderr)
    return ""


def jparse(s):
    s = s[s.find("["):] if s.find("[") != -1 and (s.find("{") == -1 or s.find("[") < s.find("{")) else s[s.find("{"):]
    try:
        v, _ = json.JSONDecoder().raw_decode(s)
        return v
    except Exception:
        return None


def read_images(imgs):
    groups = [imgs[i:i + 3] for i in range(0, len(imgs), 3)]
    def one(g):
        p = ("Không lập kế hoạch, không hỏi lại, in thẳng kết quả. Chép NGUYÊN VĂN đề thi trong các ảnh sau "
             "(theo thứ tự): " + "; ".join(os.path.abspath(x) for x in g) +
             ". Trả về DUY NHẤT một mảng JSON, mỗi phần tử {\"n\": số câu, \"dang\": trac_nghiem|dung_sai|tu_luan|bai_tap|tinh_huong, "
             "\"noi_dung\": đề nguyên văn, \"phuong_an\": [A..D nếu có], \"yeu_cau\": ví dụ 'giải thích' hay 'chỉ chọn'}. "
             "Ghi thêm phần tử {\"n\":0,\"noi_dung\":thời gian/tên môn/ghi chú đầu đề} nếu có. Chữ mờ ghi [?].")
        return jparse(call(p, sorted({os.path.dirname(os.path.abspath(x)) for x in g}))) or []
    with ThreadPoolExecutor(min(MAXW, len(groups))) as ex:
        res = list(ex.map(one, groups))
    out = [q for r in res if isinstance(r, list) for q in r]
    return out


def lookup(qs, src, web):
    qs = [q for q in qs if q.get("n")]
    chunks = [qs[i:i + 5] for i in range(0, len(qs), 5)]
    def one(c):
        p = ("Không lập kế hoạch, không hỏi lại, in thẳng kết quả. Thư mục " + src + " chứa bài giảng/giáo trình/ngân hàng đề "
             "dạng .txt của môn. Với MỖI câu dưới đây: tìm (grep theo từ khóa đặc trưng) đoạn bài giảng liên quan nhất, "
             "nếu có câu trùng ngân hàng đề có lời giải thì lấy đáp án đó. "
             + ("Nếu bài giảng không có hoặc là văn bản luật/thuế, tìm web văn bản MỚI NHẤT còn hiệu lực (thuvienphapluat, luatvietnam, chinhphu.vn). " if web else "Không dùng web. ")
             + "Trả về DUY NHẤT mảng JSON, mỗi phần tử {\"n\", \"dap_an_goi_y\": đáp án/kết luận ngắn, "
             "\"can_cu\": [{\"file\": tên file, \"dong\": số dòng, \"trich\": ≤60 từ nguyên văn}], \"trung_ngan_hang\": true|false, "
             "\"chac_chan\": cao|vua|thap}. Không bịa số điều/số dòng; không tìm thấy thì can_cu = [] và chac_chan = thap.\n\nCÂU HỎI:\n"
             + json.dumps(c, ensure_ascii=False))
        return jparse(call(p, [src], timeout=420)) or [{"n": q["n"], "chac_chan": "thap", "can_cu": [], "loi": "agy rong"} for q in c]
    with ThreadPoolExecutor(min(MAXW, max(1, len(chunks)))) as ex:
        res = list(ex.map(one, chunks))
    return [x for r in res if isinstance(r, list) for x in r]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--images", nargs="*", default=[])
    ap.add_argument("--de", help="de.json có sẵn (bỏ qua bước A)")
    ap.add_argument("--src", default=os.path.join(os.environ.get("TMPDIR", "/tmp"), "giai_de_src"))
    ap.add_argument("--out", default=os.path.join(os.environ.get("TMPDIR", "/tmp"), "giai_de_agy"))
    ap.add_argument("--web", action="store_true")
    a = ap.parse_args()
    os.makedirs(a.out, exist_ok=True)
    t = time.time()
    if a.de:
        de = json.load(open(a.de))
    else:
        de = read_images(a.images)
        json.dump(de, open(f"{a.out}/de.json", "w"), ensure_ascii=False, indent=1)
        print(f"A xong {time.time()-t:.0f}s: {len([q for q in de if q.get('n')])} cau -> {a.out}/de.json")
    if not os.path.isdir(a.src) or not os.listdir(a.src):
        print("Chua co bai giang txt -> chay find_lectures.sh truoc (hoac --web)"); return
    tra = lookup(de, a.src, a.web)
    json.dump(tra, open(f"{a.out}/tra.json", "w"), ensure_ascii=False, indent=1)
    low = [x.get("n") for x in tra if x.get("chac_chan") != "cao" or not x.get("can_cu")]
    print(f"B xong {time.time()-t:.0f}s: {len(tra)} cau -> {a.out}/tra.json | can Claude kiem lai: {low}")


if __name__ == "__main__":
    main()
