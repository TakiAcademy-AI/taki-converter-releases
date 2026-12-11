#!/bin/bash
# Dựng "TAKI Converter.app" và tệp .dmg trên máy macOS (GitHub Actions). Chạy trong thư mục mã nguồn:
#   bash ../packaging/macos/build.sh <thư mục ra>
# Ra: <thư mục ra>/TAKI-Converter-<phiên bản>-macOS-<arm64|x86_64>.dmg
set -euo pipefail
OUT=$(mkdir -p "$1" && cd "$1" && pwd)
HERE=$(cd "$(dirname "$0")" && pwd)
PY=${PYTHON:-python}
ARCH=$(uname -m)
MIN=12.0   # macOS thấp nhất bản cài hỗ trợ; bước cuối kiểm mọi thư viện đóng gói không đòi bản cao hơn

echo "==> Cài phụ thuộc ($ARCH)"
"$PY" -m pip install -q --upgrade pip
# pip trên máy build macOS 15 chọn wheel numpy dựng cho macOS 14 và opencv (pdf2docx dùng) dựng cho macOS 15, khiến
# app không chạy đủ trên máy cũ. Lấy wheel dựng cho macOS $MIN trở xuống rồi giữ đúng bản đó khi cài phần còn lại.
WH=$(mktemp -d)
PYV=$("$PY" -c 'import sys; print(f"{sys.version_info[0]}{sys.version_info[1]}")')
"$PY" -m pip download -q --only-binary=:all: --no-deps --platform "macosx_${MIN/./_}_$ARCH" --python-version "$PYV" \
  --implementation cp -d "$WH" numpy "opencv-python-headless==4.10.0.84"
"$PY" -m pip install -q --no-deps "$WH"/*.whl
CONS="$WH/constraints.txt"
# pip freeze ghi wheel cài từ tệp thành "numpy @ file://...", nên lấy tên==phiên bản từ pip list
"$PY" -m pip list --format=freeze | grep -iE '^(numpy|opencv-python-headless)==' > "$CONS"
if [ "$ARCH" = x86_64 ]; then
  # PyMuPDF 2.x không còn wheel cho Mac Intel (và kéo onnxruntime, cũng không có bản Intel): dùng 1.28, bản cuối có wheel.
  echo 'pymupdf>=1.26.7,<2' >> "$CONS"
  # PyMuPDF 1.x in cảnh báo "fitz API is deprecated" ra stdout khi pdf2docx nạp, làm hỏng JSON của CLI trong test ac18.
  # Chỉ đẩy thông báo của PyMuPDF sang stderr cho lúc chạy test; bước chạy thử bản đóng gói vẫn báo nếu stdout bị lẫn.
  export PYMUPDF_MESSAGE=fd:2
fi
"$PY" -m pip install -q -c "$CONS" ".[desktop,dev]"
"$PY" -m pip list 2>/dev/null | grep -iE '^(pymupdf|pdf2docx|numpy|opencv-python-headless|pywebview|pyinstaller) ' || true

echo "==> Kiểm thử (test cần LibreOffice/Tesseract/Ghostscript tự bỏ qua khi máy build không có)"
"$PY" -m pytest -q --tb=line --disable-warnings -p no:cacheprovider
unset PYMUPDF_MESSAGE

echo "==> Đóng gói TAKI Converter.app"
VER=$("$PY" -c 'import taki_converter as t; print(t.__version__)')
rm -rf packaging/build packaging/dist
(cd packaging && "$PY" -m PyInstaller --noconfirm --log-level WARN taki-converter.spec)
APP="packaging/dist/TAKI Converter.app"
[ -d "$APP" ] || { echo "Không thấy $APP"; exit 1; }
if [ "$ARCH" = x86_64 ]; then
  # OpenSSL trên máy build Intel kèm provider "legacy" (MD4, RC4, DES…) dựng cho macOS 15. App không nạp provider này
  # (ssl của Python chỉ dùng provider mặc định), nên bỏ đi rồi ký lại ad-hoc để app chạy được từ macOS $MIN.
  # Có bản legacy.dylib dựng cho macOS cũ (vd của Python python.org) thì thay vào; không có thì bỏ.
  minos() { otool -l "$1" 2>/dev/null | awk '/LC_BUILD_VERSION/{b=1} b&&$1=="minos"{print $2; exit} /LC_VERSION_MIN_MACOSX/{m=1} m&&$1=="version"{print $2; exit}'; }
  GOOD=""
  while IFS= read -r c; do
    v=$(minos "$c"); [ -n "$v" ] && [ "$(printf '%s\n%s\n' "$MIN" "$v" | sort -V | tail -1)" = "$MIN" ] && { GOOD="$c"; break; }
  done < <(find "$("$PY" -c 'import sys; print(sys.base_prefix)')" -path '*ossl-modules/legacy.dylib' 2>/dev/null)
  while IFS= read -r -d '' f; do
    if [ -n "$GOOD" ]; then echo "Thay $f bằng $GOOD (macOS $(minos "$GOOD"))"; rm -f "$f"; cp "$GOOD" "$f"
    else echo "Bỏ $f"; rm -f "$f"; fi
  done < <(find "$APP" -path '*ossl-modules/legacy.dylib' \( -type f -o -type l \) -print0)
  codesign --force --deep --sign - "$APP"
fi

echo "==> Chạy thử bản đóng gói"
PYTHON="$PY" bash "$HERE/../smoke.sh" "$APP/Contents/MacOS/taki-converter" window

echo "==> Kiểm macOS thấp nhất mà các thư viện trong app đòi (phải ≤ $MIN)"
# Bỏ qua libpdfium (pypdfium2, đòi macOS 13): pdfplumber chỉ nạp nó cho page.to_image, ứng dụng không gọi tới.
LIST="$WH/minos.txt"; : > "$LIST"
while IFS= read -r -d '' f; do
  case "$f" in */pypdfium2_raw/*) continue ;; esac
  v=$(otool -l "$f" 2>/dev/null | awk '/LC_BUILD_VERSION/{b=1} b&&$1=="minos"{print $2; exit} /LC_VERSION_MIN_MACOSX/{m=1} m&&$1=="version"{print $2; exit}') || true
  if [ -n "$v" ]; then echo "$v ${f#"$APP"/}" >> "$LIST"; fi
done < <(find "$APP" -type f \( -name '*.so' -o -name '*.dylib' -o -perm -u+x \) -print0)
TOP=$(sort -V "$LIST" | tail -1 | cut -d' ' -f1)
echo "Cao nhất: macOS $TOP"
if [ "$(printf '%s\n%s\n' "$MIN" "$TOP" | sort -V | tail -1)" != "$MIN" ]; then
  sort -V "$LIST" | tail -5
  echo "::error::Có thư viện đòi macOS $TOP, cao hơn $MIN"; exit 1
fi

echo "==> Tạo .dmg"
bash packaging/macos/make_dmg.sh packaging/dist "$VER" "$ARCH" "$OUT" >/dev/null
DMG="$OUT/TAKI-Converter-$VER-macOS-$ARCH.dmg"
[ -f "$DMG" ] || { echo "Không thấy $DMG"; exit 1; }

echo "==> Mở .dmg và chạy ứng dụng bên trong"
MNT=$(hdiutil attach -nobrowse -readonly "$DMG" | tail -1 | cut -f3-)
BIN="$MNT/TAKI Converter.app/Contents/MacOS/taki-converter"
"$BIN" --version
lipo -archs "$BIN" | grep -qw "$ARCH" || { echo "::error::Sai kiến trúc: $(lipo -archs "$BIN")"; exit 1; }
TAKI_CONVERTER_HOME=$(mktemp -d) "$BIN" routes > /dev/null
hdiutil detach -quiet "$MNT" || { sleep 5; hdiutil detach -quiet -force "$MNT"; }   # app vừa chạy có thể chưa nhả ổ
ls -la "$OUT"
