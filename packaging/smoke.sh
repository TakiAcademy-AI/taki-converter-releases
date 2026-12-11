#!/bin/bash
# Chạy thử bản TAKI Converter đã đóng gói (Windows chạy bằng Git Bash).
#   bash packaging/smoke.sh <tệp CLI taki-converter> [window]
# Kiểm: --version, doctor (đủ thư viện đóng gói), chuyển CSV → XLSX và PDF → TXT, PDF → DOCX (pdf2docx, OpenCV) với tên
# tiếng Việt qua tiến trình worker của bản đóng gói, dịch vụ giao diện trả trang chủ và đòi mã phiên.
# Thêm "window": mở cửa sổ ứng dụng thật (pywebview) và kiểm ứng dụng không phải lùi về trình duyệt.
# GUI_EXE=<tệp>: chuyển thêm một tệp bằng tệp chạy dạng cửa sổ (Windows: "TAKI Converter.exe", worker không có console).
# Chỉ in nhật ký của ứng dụng khi có bước hỏng.
set -euo pipefail
BIN=$1; WINDOW=${2:-}
PY=${PYTHON:-python}   # python của máy build (actions/setup-python), có pymupdf để tạo PDF mẫu
T=$(mktemp -d)
if command -v cygpath >/dev/null 2>&1; then T=$(cygpath -m "$T"); fi
export TAKI_CONVERTER_HOME="$T/home"
PID=

stop_app() {
  [ -n "$PID" ] || return 0
  if [ "${OS:-}" = Windows_NT ]; then
    taskkill //F //T //IM "$(basename "$BIN")" >/dev/null 2>&1 || true
  else
    kill "$PID" 2>/dev/null || true; sleep 1; kill -9 "$PID" 2>/dev/null || true
  fi
  wait "$PID" 2>/dev/null || true   # thu tiến trình nền để bash không in "Terminated" vào log
  PID=
}
trap stop_app EXIT
fail() { echo "::error::$1"; [ -n "${2:-}" ] && [ -f "$2" ] && cat "$2"; exit 1; }
free_port() { "$PY" -c "import socket; s = socket.socket(); s.bind(('127.0.0.1', 0)); print(s.getsockname()[1])"; }
wait_http() { for _ in $(seq 1 90); do curl -sf "$1" -o "$2" && return 0; sleep 1; done; return 1; }
convert() { # $1 = nhật ký, còn lại = tham số convert
  local log=$1; shift
  "$BIN" convert "$@" > "$log" 2>&1 || fail "convert $* lỗi" "$log"
}

echo "== Phiên bản: $("$BIN" --version)"

echo "== Thành phần"
"$BIN" doctor > "$T/doctor.out" 2>/dev/null || true   # mã 1 khi máy chưa có LibreOffice: bình thường trên máy build
"$PY" - "$T/doctor.out" <<'EOF'
import json, sys
raw = open(sys.argv[1], encoding="utf-8").read()
i = raw.find("{")
if i < 0:
    sys.exit("doctor không in ra JSON")
if raw[:i].strip():
    print("::warning::doctor in dòng lạ trước JSON (CLI --json sẽ hỏng): " + raw[:i].strip()[:200])
eng = json.loads(raw[i:])["engines"]
print("Có:", ", ".join(k for k, v in eng.items() if v["available"]))
print("Chưa có trên máy build:", ", ".join(k for k, v in eng.items() if not v["available"]) or "không")
miss = [k for k in ("pymupdf", "pdfplumber", "pdf2docx", "openpyxl", "python-docx", "python-pptx", "pillow")
        if not eng[k]["available"]]
if miss:
    sys.exit("Bản đóng gói thiếu thư viện: " + ", ".join(miss))
EOF

echo "== Chuyển đổi qua worker"
printf 'Mã,Họ tên,Điểm\n00123,Nguyễn An,8.5\n' > "$T/Danh sách.csv"
convert "$T/c1.log" "$T/Danh sách.csv" --to xlsx --out "$T/out"
test -s "$T/out/Danh sách.xlsx" || fail "không có Danh sách.xlsx" "$T/c1.log"
"$PY" -c "import pymupdf, sys; d = pymupdf.open(); d.new_page().insert_text((72, 72), 'Xin chao TAKI CONVERTER', fontsize=14); d.save(sys.argv[1])" "$T/Tài liệu.pdf"
convert "$T/c2.log" "$T/Tài liệu.pdf" --op pdf.to_txt --out "$T/out"
grep -q "TAKI CONVERTER" "$T/out/Tài liệu.txt" || fail "PDF → TXT sai nội dung" "$T/c2.log"
convert "$T/c3.log" "$T/Tài liệu.pdf" --op pdf.to_docx --out "$T/out"
test -s "$T/out/Tài liệu.docx" || fail "không có Tài liệu.docx (pdf2docx)" "$T/c3.log"
if [ -n "${GUI_EXE:-}" ]; then
  "$GUI_EXE" convert "$T/Danh sách.csv" --to json --out "$T/out-gui" || true   # bản cửa sổ không in gì ra
  test -s "$T/out-gui/Danh sách.json" || fail "bản cửa sổ ($GUI_EXE) không chuyển được tệp"
fi
echo "Đạt: CSV → XLSX, PDF → TXT, PDF → DOCX"

echo "== Dịch vụ giao diện"
P=$(free_port)
"$BIN" gui --no-window --port "$P" > "$T/gui.log" 2>&1 &
PID=$!
wait_http "http://127.0.0.1:$P/" "$T/index.html" || fail "dịch vụ giao diện không trả lời" "$T/gui.log"
grep -q "TAKI CONVERTER" "$T/index.html" || fail "trang chủ sai nội dung" "$T/gui.log"
curl -sf -o /dev/null "http://127.0.0.1:$P/static/designs/manifest.json" || fail "thiếu tệp tĩnh của giao diện" "$T/gui.log"
CODE=$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$P/api/status")
[ "$CODE" = 401 ] || fail "API không đòi mã phiên (HTTP $CODE)" "$T/gui.log"
stop_app
echo "Đạt: trang chủ, tệp tĩnh, API đòi mã phiên"

if [ "$WINDOW" = window ]; then
  echo "== Cửa sổ ứng dụng"
  P=$(free_port)
  "$BIN" gui --port "$P" > "$T/window.log" 2>&1 &
  PID=$!
  wait_http "http://127.0.0.1:$P/" "$T/index.html" || fail "dịch vụ giao diện không trả lời" "$T/window.log"
  sleep 8
  # desktop.py in câu này khi pywebview không mở được cửa sổ và lùi về trình duyệt
  if grep -q "Không mở được cửa sổ riêng" "$T/window.log"; then fail "cửa sổ ứng dụng không mở được, app lùi về trình duyệt" "$T/window.log"; fi
  kill -0 "$PID" 2>/dev/null || fail "ứng dụng thoát ngay sau khi mở cửa sổ" "$T/window.log"
  stop_app
  echo "Đạt: cửa sổ pywebview mở, không lùi về trình duyệt"
fi
