#!/bin/bash
# Đóng gói bản PyInstaller của TAKI Converter cho Linux thành .deb và AppImage.
#   bash packaging/linux/package.sh <thư mục "taki-converter" do PyInstaller tạo> <phiên bản> <icon 256px .png> <thư mục ra>
# Ra: taki-converter_<phiên bản>_amd64.deb, TAKI-Converter-<phiên bản>-x86_64.AppImage
set -euo pipefail
SRC=$(cd "$1" && pwd); VER=$2; ICON=$3; OUT=$(mkdir -p "$4" && cd "$4" && pwd)
HERE=$(cd "$(dirname "$0")" && pwd)
[ -x "$SRC/taki-converter" ] || { echo "Không thấy taki-converter trong $SRC"; exit 1; }
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# Không có %F và MimeType: CLI của TAKI Converter không nhận đường dẫn tệp để mở trong giao diện
# (taki-converter <tệp> hay gui <tệp> đều báo lỗi tham số), nên lối tắt chỉ mở ứng dụng.
desktop_entry() { # $1 = Exec, $2 = Icon
  cat <<EOF
[Desktop Entry]
Type=Application
Name=TAKI Converter
GenericName=Chuyển đổi tài liệu
Comment=Chuyển tài liệu hàng loạt, xử lý PDF và OCR tiếng Việt ngay trên máy
Exec=$1
Icon=$2
Terminal=false
Categories=Office;
Keywords=pdf;word;excel;powerpoint;docx;xlsx;ocr;chuyển đổi;tài liệu;
StartupWMClass=taki-converter
EOF
}

# ---------- .deb: cài vào /opt/taki-converter, lệnh taki-converter trong /usr/bin ----------
D="$WORK/deb"
mkdir -p "$D/DEBIAN" "$D/opt" "$D/usr/bin" "$D/usr/share/applications" "$D/usr/share/icons/hicolor/256x256/apps"
cp -a "$SRC" "$D/opt/taki-converter"
ln -s /opt/taki-converter/taki-converter "$D/usr/bin/taki-converter"
cp "$ICON" "$D/usr/share/icons/hicolor/256x256/apps/taki-converter.png"
desktop_entry /opt/taki-converter/taki-converter taki-converter > "$D/usr/share/applications/taki-converter.desktop"
# Depends: thư viện hệ cho cửa sổ ứng dụng (pywebview + QtWebEngine). Công cụ chuyển đổi ngoài (LibreOffice, Tesseract,
# Pandoc, Ghostscript, qpdf) để ở Suggests: apt không tự cài, ứng dụng chỉ ẩn các tuyến cần chúng khi máy chưa có.
cat > "$D/DEBIAN/control" <<EOF
Package: taki-converter
Version: $VER
Section: utils
Priority: optional
Architecture: amd64
Maintainer: TAKI Academy <noreply@taki.vn>
Installed-Size: $(du -sk "$D/opt" | cut -f1)
Depends: libegl1, libgl1, libxkbcommon0, libxkbcommon-x11-0, libnss3, libxcomposite1, libxdamage1, libxrandr2, libxtst6, libxkbfile1, libfontconfig1, libdbus-1-3, libxcb-cursor0, libxcb-icccm4, libxcb-keysyms1, libxcb-render-util0, libasound2 | libasound2t64
Recommends: xdg-utils
Suggests: libreoffice-writer, libreoffice-calc, libreoffice-impress, tesseract-ocr, tesseract-ocr-vie, pandoc, ghostscript, qpdf, fonts-dejavu-core
Homepage: https://github.com/TakiAcademy-AI/taki-converter-releases
Description: TAKI Converter - chuyển tài liệu hàng loạt, xử lý ngay trên máy
 Ứng dụng tiếng Việt để chuyển Word, Excel, PowerPoint, PDF và ảnh hàng loạt,
 gộp, tách, nén PDF, OCR tiếng Việt và trích bảng ra Excel, không cần tài khoản
 hay mạng.
EOF
# Ubuntu 24.04 trở lên chặn user namespace của ứng dụng không có hồ sơ AppArmor, khiến tiến trình Chromium của
# QtWebEngine không mở được. Cài hồ sơ cho phép userns như Chrome/VS Code làm (chỉ khi máy có AppArmor 4).
cat > "$D/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
if [ -f /etc/apparmor.d/abi/4.0 ] && command -v apparmor_parser >/dev/null 2>&1; then
  cat > /etc/apparmor.d/taki-converter <<'PROFILE'
abi <abi/4.0>,
include <tunables/global>

profile taki-converter /opt/taki-converter/** flags=(unconfined) {
  userns,
  include if exists <local/taki-converter>
}
PROFILE
  apparmor_parser -r /etc/apparmor.d/taki-converter || true
fi
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database -q /usr/share/applications || true
command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t /usr/share/icons/hicolor || true
exit 0
EOF
cat > "$D/DEBIAN/postrm" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = "remove" ] || [ "$1" = "purge" ]; then
  if [ -f /etc/apparmor.d/taki-converter ]; then
    command -v apparmor_parser >/dev/null 2>&1 && apparmor_parser -R /etc/apparmor.d/taki-converter 2>/dev/null || true
    rm -f /etc/apparmor.d/taki-converter
  fi
fi
exit 0
EOF
chmod 755 "$D/DEBIAN/postinst" "$D/DEBIAN/postrm"
DEB="$OUT/taki-converter_${VER}_amd64.deb"
dpkg-deb --root-owner-group --build "$D" "$DEB" >/dev/null
echo "Đã tạo $DEB"

# ---------- AppImage ----------
A="$WORK/AppDir"
mkdir -p "$A/usr/lib"
cp -a "$SRC" "$A/usr/lib/taki-converter"
cp "$ICON" "$A/taki-converter.png"
desktop_entry taki-converter taki-converter > "$A/taki-converter.desktop"
cp "$HERE/AppRun" "$A/AppRun"
chmod 755 "$A/AppRun"
TOOL="$WORK/appimagetool"
curl -fsSL -o "$TOOL" https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
chmod +x "$TOOL"
IMG="$OUT/TAKI-Converter-${VER}-x86_64.AppImage"
ARCH=x86_64 "$TOOL" --appimage-extract-and-run --no-appstream "$A" "$IMG" >/dev/null
echo "Đã tạo $IMG"
