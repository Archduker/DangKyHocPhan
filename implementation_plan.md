# Hệ thống Quản lý Sinh viên Đăng ký Học phần Tín chỉ

## 1. Tổng quan

Xây dựng ứng dụng desktop bằng **Python + CustomTkinter** kết nối **SQL Server**, hỗ trợ 2 vai trò (Giảng viên & Sinh viên), có thể chạy 2 cửa sổ song song để demo các trường hợp xung đột dữ liệu. Đóng gói thành file `.exe` bằng PyInstaller.

### Công nghệ sử dụng

| Thành phần | Công nghệ |
|---|---|
| Ngôn ngữ | Python 3.11+ |
| UI Framework | CustomTkinter (giao diện đẹp, hiện đại) |
| Database | SQL Server 2019+ (hoặc Express) |
| DB Driver | pyodbc + ODBC Driver 17/18 |
| Đóng gói .exe | PyInstaller |
| Icon/Assets | Pillow |

---

## 2. Mô hình Cơ sở dữ liệu

### 2.1 Các đối tượng (Entities)

```mermaid
erDiagram
    KHOA ||--o{ NGANH : has
    NGANH ||--o{ SINHVIEN : belongs_to
    KHOA ||--o{ GIANGVIEN : has
    MONHOC ||--o{ HOCPHAN : has
    GIANGVIEN ||--o{ HOCPHAN : teaches
    HOCPHAN ||--o{ DANGKY : has
    SINHVIEN ||--o{ DANGKY : registers
    HOCPHAN }|--|| HOCKY : in

    KHOA {
        varchar MaKhoa PK
        nvarchar TenKhoa
    }
    NGANH {
        varchar MaNganh PK
        nvarchar TenNganh
        varchar MaKhoa FK
    }
    SINHVIEN {
        varchar MaSV PK
        nvarchar HoTen
        date NgaySinh
        nvarchar Email
        varchar MaNganh FK
        varchar MatKhau
    }
    GIANGVIEN {
        varchar MaGV PK
        nvarchar HoTen
        nvarchar Email
        varchar MaKhoa FK
        varchar MatKhau
    }
    MONHOC {
        varchar MaMH PK
        nvarchar TenMH
        int SoTinChi
    }
    HOCKY {
        int MaHK PK
        nvarchar TenHK
        date NgayBatDau
        date NgayKetThuc
    }
    HOCPHAN {
        int MaHP PK
        varchar MaMH FK
        varchar MaGV FK
        int MaHK FK
        int SiSoToiDa
        int SoLuongDaDangKy
        nvarchar LichHoc
        nvarchar PhongHoc
    }
    DANGKY {
        int MaDK PK
        varchar MaSV FK
        int MaHP FK
        datetime NgayDK
        nvarchar TrangThai
    }
```

### 2.2 Các ràng buộc quan trọng

- `SoLuongDaDangKy <= SiSoToiDa` (CHECK constraint trên HOCPHAN)
- Sinh viên không được đăng ký trùng học phần trong cùng học kỳ
- Sinh viên không được đăng ký quá số tín chỉ tối đa mỗi học kỳ (ví dụ: 24 tín chỉ)
- Trạng thái đăng ký: `DaDangKy`, `DaHuy`, `ChoXacNhan`

---

## 3. Cấu trúc thư mục dự án

```
HQTCSDL/
├── main.py                    # Entry point - chọn vai trò & chạy app
├── config.py                  # Cấu hình kết nối DB
├── database/
│   ├── connection.py          # Quản lý kết nối SQL Server
│   ├── setup_db.sql           # Script tạo database, tables
│   ├── seed_data.sql          # Dữ liệu mẫu
│   ├── triggers.sql           # Các trigger
│   ├── views.sql              # Các view
│   ├── functions.sql          # Các function
│   └── procedures.sql         # Các stored procedure
├── models/
│   ├── sinh_vien.py           # Model Sinh viên
│   ├── giang_vien.py          # Model Giảng viên
│   ├── hoc_phan.py            # Model Học phần
│   └── dang_ky.py             # Model Đăng ký
├── ui/
│   ├── app.py                 # App chính (CTk)
│   ├── login_page.py          # Trang đăng nhập
│   ├── student/
│   │   ├── dashboard.py       # Trang chính sinh viên
│   │   ├── course_list.py     # Danh sách học phần
│   │   ├── register.py        # Đăng ký học phần
│   │   ├── my_courses.py      # Học phần đã đăng ký
│   │   └── profile.py         # Thông tin cá nhân
│   └── teacher/
│       ├── dashboard.py       # Trang chính giảng viên
│       ├── manage_courses.py  # Quản lý học phần
│       ├── student_list.py    # Danh sách sinh viên
│       └── grade.py           # Nhập điểm
├── concurrency/
│   ├── demo_launcher.py       # Khởi chạy 2 cửa sổ song song
│   ├── lost_update.py         # Demo Lost Update
│   ├── dirty_read.py          # Demo Dirty Read
│   ├── non_repeatable_read.py # Demo Non-Repeatable Read
│   ├── phantom.py             # Demo Phantom Read
│   └── deadlock.py            # Demo Deadlock
├── assets/
│   └── icon.ico               # Icon ứng dụng
├── requirements.txt           # Dependencies
├── build.bat                  # Script build .exe
└── README.md
```

---

## 4. SQL Server Objects

### 4.1 Triggers

| Trigger | Bảng | Mô tả |
|---|---|---|
| `trg_CapNhatSoLuong_Insert` | DANGKY | Tự tăng `SoLuongDaDangKy` khi INSERT |
| `trg_CapNhatSoLuong_Delete` | DANGKY | Tự giảm `SoLuongDaDangKy` khi DELETE/Hủy |
| `trg_KiemTraSiSo` | DANGKY | Chặn đăng ký khi hết chỗ |d

### 4.2 Views

| View | Mô tả |
|---|---|
| `vw_DanhSachHocPhan` | Hiển thị học phần + tên MH + tên GV + còn chỗ |
| `vw_DangKySinhVien` | Danh sách đăng ký kèm thông tin SV, HP |
| `vw_ThongKeDangKy` | Thống kê số lượng đăng ký theo HP |

### 4.3 Functions

| Function | Mô tả |
|---|---|
| `fn_TinhTongTinChi(@MaSV, @MaHK)` | Tính tổng tín chỉ SV đã đăng ký trong HK |
| `fn_KiemTraTrungLich(@MaSV, @MaHP)` | Kiểm tra trùng lịch học |
| `fn_SoChoConLai(@MaHP)` | Tính số chỗ còn lại |

### 4.4 Stored Procedures

| Procedure | Mô tả |
|---|---|
| `sp_DangKyHocPhan` | Xử lý đăng ký (dùng TRANSACTION) |
| `sp_HuyDangKy` | Hủy đăng ký (dùng TRANSACTION) |
| `sp_ThemHocPhan` | Thêm học phần mới |
| `sp_CapNhatHocPhan` | Cập nhật thông tin học phần |

---

## 5. Demo Xung đột Dữ liệu (Chạy 2 Window Song Song)

> [!IMPORTANT]
> Đây là phần CORE của đề tài. Mỗi demo sẽ có nút bấm "Bắt đầu Demo" trên cả 2 cửa sổ, sử dụng `time.sleep(5)` để giả lập delay.

### 5.1 Lost Update
- **Kịch bản**: 2 SV cùng đăng ký 1 học phần (còn 1 chỗ)
- **Window 1**: Đọc `SoLuongDaDangKy = 29`, sleep 5s, cập nhật = 30
- **Window 2**: Đọc `SoLuongDaDangKy = 29`, sleep 5s, cập nhật = 30
- **Kết quả**: Chỉ có 1 lần cập nhật, mất 1 đăng ký
- **Giải pháp**: Dùng `SERIALIZABLE` hoặc `sp_DangKyHocPhan` với lock

### 5.2 Dirty Read
- **Kịch bản**: SV1 đăng ký (chưa commit), SV2 đọc dữ liệu uncommitted
- **Window 1**: BEGIN TRAN → INSERT DANGKY → sleep 5s → ROLLBACK
- **Window 2**: SET READ UNCOMMITTED → SELECT → thấy dữ liệu "bẩn"
- **Giải pháp**: Dùng `READ COMMITTED` (mặc định)

### 5.3 Non-Repeatable Read
- **Kịch bản**: SV đọc số chỗ 2 lần → kết quả khác nhau
- **Window 1**: BEGIN TRAN → SELECT → sleep 5s → SELECT lại (khác!)
- **Window 2**: UPDATE SoLuongDaDangKy trong lúc W1 đang sleep
- **Giải pháp**: Dùng `REPEATABLE READ`

### 5.4 Phantom Read
- **Kịch bản**: GV đếm số SV đăng ký → có SV mới xuất hiện
- **Window 1**: BEGIN TRAN → SELECT COUNT → sleep 5s → SELECT COUNT (tăng!)
- **Window 2**: INSERT SV mới đăng ký trong lúc W1 đang sleep
- **Giải pháp**: Dùng `SERIALIZABLE`

### 5.5 Deadlock
- **Kịch bản**: 2 giao dịch khóa chéo tài nguyên
- **Window 1**: Lock HocPhan A → sleep → Lock HocPhan B
- **Window 2**: Lock HocPhan B → sleep → Lock HocPhan A
- **Kết quả**: SQL Server chọn 1 victim, rollback
- **Giải pháp**: Retry logic + ordering lock

---

## 6. Các trang UI (CustomTkinter)

### Trang chung
1. **Login Page** — Đăng nhập (chọn Sinh viên / Giảng viên)

### Sinh viên (6 trang)
2. **Dashboard** — Tổng quan (số TC đã đăng ký, thông báo)
3. **Course List** — Danh sách học phần mở (có tìm kiếm, lọc)
4. **Register** — Đăng ký học phần (nút đăng ký + xác nhận)
5. **My Courses** — Học phần đã đăng ký (có nút hủy)
6. **Schedule** — Lịch học theo tuần
7. **Profile** — Thông tin cá nhân

### Giảng viên (5 trang)
8. **Dashboard** — Tổng quan (số HP đang dạy, SV)
9. **Manage Courses** — Quản lý học phần (CRUD)
10. **Student List** — Danh sách SV theo học phần
11. **Statistics** — Thống kê đăng ký
12. **Profile** — Thông tin cá nhân

### Demo Concurrency (1 trang)
13. **Concurrency Demo** — Panel chọn loại xung đột + 2 cửa sổ log

---

## 7. Phân công thành viên (Gợi ý cho nhóm 4-5 người)

> [!NOTE]
> Đây là phân công gợi ý. Bạn cần điều chỉnh theo số lượng và khả năng thực tế của nhóm.

### Thành viên 1 — Nhóm trưởng + Database
- Thiết kế CSDL (ERD, tables, constraints)
- Viết triggers, views, functions, stored procedures
- Viết script setup + seed data
- **File**: `database/*.sql`, `models/*.py`

### Thành viên 2 — Backend + Kết nối DB
- Module kết nối SQL Server (`connection.py`, `config.py`)
- Xử lý logic nghiệp vụ (đăng ký, hủy, kiểm tra)
- Xử lý authentication (login)
- **File**: `config.py`, `database/connection.py`, `models/*.py`

### Thành viên 3 — UI Sinh viên
- Thiết kế & code các trang UI cho Sinh viên
- Dashboard, Course List, Register, My Courses, Profile
- **File**: `ui/student/*.py`, `ui/login_page.py`

### Thành viên 4 — UI Giảng viên
- Thiết kế & code các trang UI cho Giảng viên
- Dashboard, Manage Courses, Student List, Statistics
- **File**: `ui/teacher/*.py`

### Thành viên 5 — Demo Concurrency + Build
- Code các demo xung đột dữ liệu (5 loại)
- Tạo launcher chạy 2 cửa sổ song song
- Build file .exe bằng PyInstaller
- Viết documentation
- **File**: `concurrency/*.py`, `build.bat`, `README.md`

---

## 8. Các bước triển khai (Execution Plan)

### Phase 1: Setup cơ bản (Ngay bây giờ)
- [x] Tạo cấu trúc thư mục
- [ ] Tạo `requirements.txt`
- [ ] Tạo `config.py` (cấu hình DB)
- [ ] Tạo `database/connection.py`
- [ ] Tạo SQL scripts (setup_db, seed_data, triggers, views, functions, procedures)

### Phase 2: UI Foundation
- [ ] Tạo `main.py` (entry point)
- [ ] Tạo `ui/app.py` (app shell với sidebar navigation)
- [ ] Tạo `ui/login_page.py`

### Phase 3: UI Sinh viên
- [ ] Dashboard, Course List, Register, My Courses, Profile

### Phase 4: UI Giảng viên
- [ ] Dashboard, Manage Courses, Student List, Statistics

### Phase 5: Concurrency Demo
- [ ] Lost Update, Dirty Read, Non-Repeatable Read, Phantom, Deadlock
- [ ] Demo launcher (2 windows)

### Phase 6: Build & Test
- [ ] PyInstaller build script
- [ ] Testing toàn bộ
- [ ] Viết báo cáo

---

## 9. Cách build file .exe

```bash
# 1. Cài đặt dependencies
pip install -r requirements.txt

# 2. Build exe
pyinstaller --noconfirm --onedir --windowed ^
    --add-data "assets;assets" ^
    --add-data "<PATH_TO_CUSTOMTKINTER>;customtkinter/" ^
    --icon="assets/icon.ico" ^
    --name "QLSV_DangKyHocPhan" ^
    main.py

# File exe sẽ nằm trong thư mục dist/QLSV_DangKyHocPhan/
```

---

## User Review Required

> [!IMPORTANT]
> Xin bạn xác nhận các điểm sau trước khi tôi bắt đầu code:
> 1. **Số thành viên nhóm** — Nhóm bạn có bao nhiêu người? Tôi sẽ điều chỉnh phân công cho phù hợp.
> 2. **SQL Server** — Bạn đã cài SQL Server chưa? Đang dùng phiên bản nào?
> 3. **Scope Phase 1** — Bạn muốn tôi làm ngay Phase 1 (setup cơ bản + SQL scripts + phân công) trước đúng không?

## Verification Plan

### Automated Tests
- Chạy `python main.py` để kiểm tra app khởi động
- Kết nối thử đến SQL Server
- Chạy SQL scripts kiểm tra tạo DB thành công

### Manual Verification
- Mở app, login thử với cả 2 vai trò
- Demo đăng ký học phần
- Chạy 2 cửa sổ, demo xung đột dữ liệu
- Build .exe và chạy thử
