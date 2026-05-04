# Hệ thống Quản lý Đăng ký Học phần Tín chỉ

Ứng dụng desktop Python + PyQt5 kết nối SQL Server, hỗ trợ 2 vai trò (**Nhà trường** & **Sinh viên**), có thể chạy nhiều instance song song để demo các lỗi xung đột dữ liệu (Concurrency Anomalies).

---

## Yêu cầu hệ thống

| Thành phần | Phiên bản |
|---|---|
| Python | 3.11+ |
| SQL Server | 2019+ (hoặc Express) |
| ODBC Driver | 17 hoặc 18 for SQL Server |

---

## Cài đặt môi trường

```bash
# 1. Tạo virtual environment (khuyến nghị)
python -m venv venv
venv\Scripts\activate

# 2. Cài dependencies
pip install -r requirements.txt
```

---

## Thiết lập Database

1. Mở **SQL Server Management Studio (SSMS)** hoặc Azure Data Studio.
2. Chạy các script theo thứ tự:
   ```
   database/data.sql         ← Tạo DB + Tables + Data mẫu
   database/functions.sql    ← Tạo Functions
   database/views.sql        ← Tạo Views
   database/triggers.sql     ← Tạo Triggers
   database/procedures.sql   ← Tạo Stored Procedures
   ```
3. Cập nhật thông tin kết nối trong file `.env`:
   ```
   server=TEN_SERVER\SQLEXPRESS
   database=HeThongQuanLySinhVienDangKyHocPhanTinChi
   user=ten_user
   password=mat_khau
   driver={ODBC Driver 18 for SQL Server}
   ```

---

## Chạy ứng dụng

```bash
python main.py
```

### Tài khoản mặc định

| Vai trò | Tài khoản | Mật khẩu |
|---|---|---|
| Nhà trường (Admin) | `admin` | `1234` |
| Sinh viên | Mã SV (VD: `SV0001`) | `1234` |

---

## Cấu trúc thư mục

```
HQTCSDL_draft/
├── main.py                    # Entry point
├── config.py                  # Cấu hình kết nối DB
├── .env                       # Biến môi trường (không commit lên Git)
├── requirements.txt
├── build.bat                  # Script build file .exe
├── README.md
├── bug.md                     # Tài liệu kịch bản demo lỗi Concurrency
├── implementation_plan.md     # Kế hoạch triển khai
├── database/
│   ├── connection.py          # Quản lý kết nối SQL Server
│   ├── data.sql               # Script tạo database + tables + data mẫu
│   ├── functions.sql          # Các scalar function
│   ├── views.sql              # Các view (dùng NOLOCK cho Dirty Read demo)
│   ├── triggers.sql           # Các trigger kiểm tra nghiệp vụ
│   └── procedures.sql         # Stored Procedures (có WAITFOR để demo)
├── models/
│   ├── sinh_vien.py           # Class SinhVien – login + đăng ký / hủy
│   ├── admin.py               # Class AdminModel – quản lý HK/HP + demo
│   └── method.py              # HocKyModel, HocPhanModel, LopHocPhanModel, DangKyModel
├── ui/
│   ├── login_window.py        # Cửa sổ đăng nhập
│   ├── student_window.py      # Cửa sổ Sinh viên (4 bảng + demo buttons)
│   └── school_window.py       # Cửa sổ Nhà trường (Tab HK / HP / Thống kê)
├── concurrency/
│   ├── transaction_handler.py # Retry logic khi gặp Deadlock (Error 1205)
│   └── error_display.py       # Ánh xạ error_code → thông báo thân thiện cho UI
└── assets/
    └── icon.ico               # Icon ứng dụng
```

---

## Demo các lỗi Concurrency

Hệ thống được thiết kế để demo 5 lỗi xung đột dữ liệu. Xem chi tiết kịch bản trong [`bug.md`](bug.md).

| Lỗi | Nút demo | Cách tạo |
|---|---|---|
| **Lost Update** | `[✅ ĐĂNG KÝ]` (2 instance SV cùng bấm) | Chạy 2 cửa sổ SV, cùng chọn lớp còn 1 chỗ |
| **Dirty Read** | `[🔄 Cập nhật (Dirty Read Demo)]` | NT bấm Cập nhật HP → SV bấm Làm mới trước khi NT Commit/Rollback |
| **Non-Repeatable Read** | `[Làm mới]` trên Tab Thống kê | Admin xem DS → SV hủy ĐK → Admin bấm Làm mới |
| **Phantom Read** | `[➕ Thêm mới]` (Tab QL Học phần) | SV xem danh sách → Admin thêm môn → SV bấm Làm mới |
| **Deadlock** | `[Cập nhật HK (Deadlock Demo)]` + `[Đăng ký (Deadlock Demo)]` | Admin và SV bấm gần như đồng thời |

> **Lưu ý:** Trigger `trg_KiemTraSiSo` và các WAITFOR trong Stored Procedures đang được cấu hình ở chế độ **demo lỗi** (xem `procedures.sql` và `triggers.sql`). Để sử dụng bình thường (không demo), cần bật lại trigger và xóa các WAITFOR.

---

## Build file .exe

```bash
build.bat
```

Hoặc chạy thủ công:

```bash
pip install -r requirements.txt
pyinstaller --noconfirm --onedir --windowed ^
    --add-data "assets;assets" ^
    --icon="assets/icon.ico" ^
    --name "QLSV_DangKyHocPhan" ^
    main.py
```

File `.exe` sẽ nằm trong thư mục `dist/QLSV_DangKyHocPhan/`.

---

## Nhóm phát triển

Đề tài: **Hệ Quản trị Cơ sở Dữ liệu** — Demo Concurrency Anomalies với PyQt5 + SQL Server.
