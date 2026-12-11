# TAKI Converter — bản cài đặt

Ứng dụng tiếng Việt để **chuyển tài liệu hàng loạt ngay trên máy**: Word, Excel, PowerPoint, PDF và ảnh. Gộp, tách, nén PDF, OCR tiếng Việt, trích bảng ra Excel trong cùng một lô. Không cần tài khoản, tệp không rời khỏi máy, tệp gốc luôn được giữ nguyên.

Thả cả thư mục vào, xem trước từng tệp và kết quả dự kiến rồi mới bấm chuyển. Tệp nào lỗi thì chạy lại riêng tệp đó, các tệp khác vẫn chạy bình thường.

![Trang chủ TAKI Converter](anh/01-trang-chu.png)

## ⬇️ Tải về

**[Tải bản mới nhất](https://github.com/TakiAcademy-AI/taki-converter-releases/releases/latest)**, rồi chọn tệp ở mục **Assets**:

| Máy | Tệp |
|---|---|
| Windows 10/11 (64-bit) | `TAKI-Converter-<phiên bản>-Windows-x64-Setup.exe` (bộ cài) hoặc `TAKI-Converter-<phiên bản>-Windows-x64-portable.zip` (giải nén là chạy, không cần cài) |
| macOS, máy chip Apple (M1–M4) | `TAKI-Converter-<phiên bản>-macOS-arm64.dmg` |
| macOS, máy Intel | `TAKI-Converter-<phiên bản>-macOS-x86_64.dmg` |
| Ubuntu, Debian, Linux Mint | `taki-converter_<phiên bản>_amd64.deb` |
| Các bản Linux khác | `TAKI-Converter-<phiên bản>-x86_64.AppImage` |

Không biết máy Mac dùng chip gì: menu Apple → **About This Mac**, dòng **Chip** ghi "Apple M…" thì tải bản arm64, ghi "Intel" thì tải bản x86_64.

Cần macOS 12 trở lên, Ubuntu 22.04 trở lên (hoặc bản Linux tương đương).

## Làm được gì

- **Văn phòng sang PDF:** Word, Excel, PowerPoint, ODT, RTF sang PDF cả lô; Excel theo từng sheet, vùng in, vừa trang ngang.
- **PDF sang định dạng khác:** Word (giữ bố cục hoặc ưu tiên dễ sửa), TXT, HTML, Markdown, ảnh PNG/JPG.
- **Bảng tính và dữ liệu:** Excel, CSV, TSV, JSON qua lại, giữ đúng mã có số 0 ở đầu như `00123`.
- **Slide và ảnh:** slide thành ảnh theo độ phân giải, ảnh hoặc TIFF nhiều trang thành PDF.
- **Sắp xếp PDF:** gộp PDF với Word và ảnh kèm bookmark, tách theo khoảng trang hoặc bookmark, kéo thả đổi thứ tự, xoay, bỏ, chèn trang trắng.
- **Hoàn thiện PDF:** nén theo mức hoặc theo dung lượng mong muốn, đóng dấu, đánh số trang, đặt mật khẩu, che thông tin nhạy cảm rồi kiểm lại xem đã che sạch chưa.
- **OCR tiếng Việt và tiếng Anh:** soát và sửa từng dòng ngay cạnh ảnh gốc, xuất PDF tìm kiếm được.
- **Trích bảng** từ PDF (kể cả bảng có ô gộp) ra Excel hoặc CSV.
- **PDF/A, EPUB, metadata:** tạo PDF/A, chuyển EPUB, xem và sửa thông tin tài liệu.
- **Làm việc với lô lớn:** kiểm trước khi chạy, chạy thử, tạm dừng, chạy lại tệp lỗi, báo cáo CSV; preset dùng lại; thư mục theo dõi tự xử lý tệp mới bỏ vào.

Tên tệp tiếng Việt có dấu được giữ đúng. Lần đầu mở có sẵn bộ tệp mẫu để thử ngay.

## Ảnh chụp ứng dụng

| | |
|---|---|
| [![Bàn làm việc ba vùng](anh/02-ban-lam-viec.png)](anh/02-ban-lam-viec.png) **Bàn làm việc**: danh sách tệp, xem trước, chọn đầu ra | [![Tổ chức và gộp PDF](anh/03-to-chuc-gop-pdf.png)](anh/03-to-chuc-gop-pdf.png) **Tổ chức và gộp PDF** từ nhiều loại tệp |
| [![Soát và sửa OCR](anh/04-soat-ocr.png)](anh/04-soat-ocr.png) **Soát và sửa OCR** cạnh ảnh gốc | [![Kết quả lô](anh/05-ket-qua-lo.png)](anh/05-ket-qua-lo.png) **Kết quả lô**, mở thư mục đầu ra, xuất báo cáo |
| [![Kiểm tra thành phần](anh/06-kiem-tra-thanh-phan.png)](anh/06-kiem-tra-thanh-phan.png) **Kiểm tra thành phần** cho biết máy còn thiếu gì | |

## Cài thêm công cụ chuyển đổi

Một số loại chuyển đổi dùng phần mềm miễn phí cài riêng trên máy, bản cài không đóng kèm. Mở ứng dụng, vào màn hình **Kiểm tra thành phần** để xem máy còn thiếu gì. Thiếu công cụ nào thì chỉ các loại chuyển đổi cần nó bị ẩn đi, phần còn lại vẫn dùng bình thường.

| Công cụ | Cần cho |
|---|---|
| LibreOffice | Word, Excel, PowerPoint sang PDF; slide thành ảnh |
| Tesseract (kèm gói tiếng Việt) | OCR |
| Pandoc | Word sang Markdown, HTML; tạo EPUB |
| Ghostscript | Nén PDF mạnh, tạo PDF/A |

Không cài gì thêm vẫn dùng được: công cụ PDF (gộp, tách, xoay, nén, đóng dấu, đánh số, mật khẩu, che thông tin), PDF sang Word, TXT, ảnh, trích bảng từ PDF có chữ, bảng tính sang CSV và JSON, ảnh sang PDF.

- **Windows:** Start menu → **Cài engine (LibreOffice, Tesseract, Pandoc, Ghostscript)** (cần mạng một lần). Khi cài Tesseract, chọn thêm gói **Vietnamese**. Nếu đã cài Ghostscript mà ứng dụng vẫn báo thiếu, thêm thư mục `C:\Program Files\gs\gs<phiên bản>\bin` vào biến môi trường PATH.
- **macOS:** tải LibreOffice ở [libreoffice.org](https://www.libreoffice.org/download/download/) rồi kéo vào Applications. Các công cụ còn lại cài bằng Homebrew: `brew install tesseract tesseract-lang pandoc ghostscript`. Ứng dụng mở từ Launchpad hay Finder tìm thấy LibreOffice và Tesseract; muốn dùng cả Pandoc và Ghostscript thì mở ứng dụng từ Terminal bằng lệnh `"/Applications/TAKI Converter.app/Contents/MacOS/taki-converter"`.
- **Linux:** `sudo apt install libreoffice-writer libreoffice-calc libreoffice-impress tesseract-ocr tesseract-ocr-vie pandoc ghostscript`

Gói ngôn ngữ OCR (`.traineddata`) cũng cài được không cần mạng trong **Cài đặt → Gói OCR**.

## Cài đặt trên Windows

1. Mở tệp `TAKI-Converter-<phiên bản>-Windows-x64-Setup.exe`. Mặc định bộ cài cài cho tài khoản đang dùng, không cần quyền quản trị (muốn cài cho mọi người dùng trên máy thì chọn ở bước đầu).
2. Bộ cài chưa ký số nên Windows hiện "Windows protected your PC": bấm **More info** rồi **Run anyway**.
3. Ở bước chọn thêm, có thể tạo biểu tượng trên màn hình nền và thêm lệnh `taki-converter` vào PATH để dùng dòng lệnh.

Bản `portable.zip`: giải nén vào một thư mục rồi mở `TAKI Converter.exe`.

Ứng dụng mở trong cửa sổ riêng nhờ Microsoft Edge WebView2 (Windows 11 có sẵn, Windows 10 thường đã có). Máy thiếu WebView2 thì ứng dụng tự mở trong trình duyệt.

Gỡ cài đặt: **Settings → Apps → Installed apps → TAKI Converter → Uninstall**.

## Cài đặt trên macOS

1. Mở tệp `.dmg` vừa tải, kéo **TAKI Converter** vào thư mục **Applications**.
2. Lần đầu mở: chuột phải vào **TAKI Converter** trong Applications → **Open**, rồi bấm **Open** lần nữa. Bản cài chưa được Apple ký nên macOS hỏi xác nhận một lần.
3. Nếu macOS vẫn chặn: vào **System Settings → Privacy & Security**, kéo xuống, bấm **Open Anyway**.

Gặp thông báo ứng dụng "is damaged and can't be opened": mở Terminal và chạy

```bash
xattr -dr com.apple.quarantine "/Applications/TAKI Converter.app"
```

## Cài đặt trên Linux

- Ubuntu, Debian, Linux Mint: `sudo apt install ./taki-converter_<phiên bản>_amd64.deb`, rồi mở **TAKI Converter** từ menu ứng dụng hoặc gõ lệnh `taki-converter`. Gỡ: `sudo apt remove taki-converter`.
- Bản Linux khác: cho phép chạy tệp AppImage (`chmod +x TAKI-Converter-*.AppImage`) rồi mở nó. Máy báo thiếu FUSE thì cài `libfuse2` (Ubuntu 22.04) hoặc `libfuse2t64` (Ubuntu 24.04).

## Dòng lệnh

Mọi loại chuyển đổi đều chạy được bằng lệnh, tiện cho việc tự động hoá, ví dụ `taki-converter convert ~/HoSo --to pdf --out ~/KetQua`. Xem các loại chuyển đổi bằng `taki-converter routes`, hướng dẫn đầy đủ bằng `taki-converter --help`.

Lệnh nằm ở: Windows `taki-converter.exe` trong thư mục cài; macOS `"/Applications/TAKI Converter.app/Contents/MacOS/taki-converter"`; Linux `taki-converter`.

## Riêng tư

- Mọi xử lý chạy trên máy, ứng dụng không gửi tệp hay dữ liệu sử dụng đi đâu và không cần tài khoản.
- Giao diện chạy qua một dịch vụ chỉ mở trong máy (`127.0.0.1`), có mã phiên riêng cho mỗi lần mở.
- Mật khẩu PDF không được ghi vào lịch sử. Báo cáo lô có thể ẩn đường dẫn tệp.
- Dữ liệu ứng dụng (preset, lịch sử, cài đặt) nằm ở `%APPDATA%\TAKI Converter` (Windows), `~/Library/Application Support/TAKI Converter` (macOS), `~/.local/share/taki-converter` (Linux). Cài bản mới đè lên vẫn giữ nguyên.

## Kiểm tra tệp tải về

Mỗi bản phát hành kèm tệp `SHA256SUMS.txt`. Trên Windows, mở PowerShell ở thư mục chứa tệp vừa tải rồi chạy:

```powershell
Get-FileHash .\TAKI-Converter-1.0.0-Windows-x64-Setup.exe -Algorithm SHA256
```

Trên macOS, Linux: `shasum -a 256 <tên tệp>`. Kết quả phải trùng với dòng tương ứng trong `SHA256SUMS.txt`.

## Mã nguồn và giấy phép

Mã nguồn TAKI Converter công khai tại https://github.com/TakiAcademy-AI/taki-converter, theo giấy phép GNU AGPL-3.0. Mỗi bản phát hành ở đây được dựng từ đúng một commit của repo đó (ghi trong ghi chú phát hành).

## Thành phần bên thứ ba

Ứng dụng dùng PyMuPDF / MuPDF (GNU AGPL-3.0 hoặc giấy phép thương mại của Artifex), pdf2docx (MIT), OpenCV (Apache-2.0), NumPy (BSD-3-Clause), pdfplumber và pdfminer.six (MIT), pypdfium2 / PDFium (Apache-2.0, BSD-3-Clause), openpyxl (MIT), python-docx (MIT), python-pptx (MIT), Pillow (MIT-CMU), lxml (BSD-3-Clause), Beautiful Soup (MIT), FastAPI (MIT), Uvicorn (BSD-3-Clause) và pywebview (BSD-3-Clause). Bản Windows thêm pythonnet (MIT), bản macOS thêm PyObjC (MIT), bản Linux thêm PySide6 / Qt 6 (LGPL-3.0).

Công cụ chuyển đổi cài riêng, không đóng kèm: LibreOffice (MPL-2.0), Tesseract (Apache-2.0), Pandoc (GPL-2.0+), Ghostscript (GNU AGPL-3.0).
