CREATE DATABASE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO
USE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO

-- 1. Bảng Sinh Viên
CREATE TABLE SINHVIEN (
    MaSV VARCHAR(20) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE,
    Nganh NVARCHAR(100),
    ChuyenNganh NVARCHAR(100),
    BacDaoTao NVARCHAR(50),
    KhoaHoc NVARCHAR(50)
);

-- 2. Bảng Học Phần (Môn học chung)
CREATE TABLE HOCPHAN (
    MaHP VARCHAR(10) PRIMARY KEY,
    TenHP NVARCHAR(100) NOT NULL,
    SoTinChi INT NOT NULL,
    BatBuoc BIT DEFAULT 0   -- 1: bắt buộc, 0: tự chọn
);

-- 3. Bảng Điều Kiện Học Phần (Môn tiên quyết/song hành)
CREATE TABLE DIEUKIENHOCPHAN (
    MaHP VARCHAR(10),           -- Học phần chính
    MaHP_TienQuyet VARCHAR(10), -- Học phần phải học trước/song hành
    LoaiDieuKien NVARCHAR(50),  -- Tiên quyết / Song hành
    PRIMARY KEY (MaHP, MaHP_TienQuyet),
    FOREIGN KEY (MaHP) REFERENCES HOCPHAN(MaHP),
    FOREIGN KEY (MaHP_TienQuyet) REFERENCES HOCPHAN(MaHP)
);

-- 4. Bảng Học Kỳ
CREATE TABLE HOCKY(
    MaHK VARCHAR(10) PRIMARY KEY,
    TenHK NVARCHAR (50),
    NamHoc VARCHAR(10)
);

-- 5. Bảng Lớp Học Phần (Lớp cụ thể mở trong học kỳ)
CREATE TABLE LOPHP (
    MaLHP VARCHAR(30) PRIMARY KEY,
    MaHP VARCHAR(10),
    MaHK VARCHAR(10),
    SoLuongDangKy INT,
    SiSoToiDa INT,
    FOREIGN KEY (MaHP) REFERENCES HOCPHAN(MaHP),
    FOREIGN KEY (MaHK) REFERENCES HOCKY(MaHK)
);

-- 6. Bảng Chi Tiết Lớp Học Phần (Lịch học cụ thể của lớp)
CREATE TABLE CHITIETLHP (
    MaCTLHP VARCHAR(30) PRIMARY KEY,
    MaLHP VARCHAR(30),
    NgayBatDau DATETIME,
    NgayKetThuc DATETIME,
    Thu NVARCHAR(20),
    Cahoc NVARCHAR(20),
    PhongHoc NVARCHAR(50),
    FOREIGN KEY (MaLHP) REFERENCES LOPHP(MaLHP)
);

-- 7. Bảng Đăng Ký Học Phần (Kết quả sinh viên đăng ký lớp nào)
CREATE TABLE DANGKYHOCPHAN (
    MaDK VARCHAR(30) PRIMARY KEY,
    MaSV VARCHAR(20),
    MaLHP VARCHAR(30),
    TrangThai NVARCHAR(50),
    LoaiDangKy NVARCHAR(50),
    NgayDk DATETIME,
    FOREIGN KEY (MaSV) REFERENCES SINHVIEN(MaSV),
    FOREIGN KEY (MaLHP) REFERENCES LOPHP(MaLHP),
);