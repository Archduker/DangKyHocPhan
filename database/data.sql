CREATE DATABASE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO
USE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO
-- DROP DATABASE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO
-- Bảng Sinh Viên
CREATE TABLE SINHVIEN (
    MaSV VARCHAR(20) PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    NgaySinh DATE,
    Nganh NVARCHAR(100),
    ChuyenNganh NVARCHAR(100),
    BacDaoTao NVARCHAR(50),
    KhoaHoc NVARCHAR(50)
);

-- Bảng Học Phần
CREATE TABLE HOCPHAN (
    MaHP VARCHAR(10) PRIMARY KEY,
    TenHP NVARCHAR(100) NOT NULL,
    SoTinChi INT NOT NULL,
    BatBuoc BIT DEFAULT 0   -- 1: bắt buộc, 0: tự chọn
);

-- Bảng Điều Kiện Học Phần
CREATE TABLE DIEUKIENHOCPHAN (
    MaHP VARCHAR(10),           -- Học phần chính
    MaHP_TienQuyet VARCHAR(10), -- Học phần phải học trước/song hành
    LoaiDieuKien NVARCHAR(50),  -- Tiên quyết / Song hành
    PRIMARY KEY (MaHP, MaHP_TienQuyet),
    FOREIGN KEY (MaHP) REFERENCES HOCPHAN(MaHP),
    FOREIGN KEY (MaHP_TienQuyet) REFERENCES HOCPHAN(MaHP)
);

-- Bảng Học Kỳ
CREATE TABLE HOCKY(
    MaHK VARCHAR(10) PRIMARY KEY,
    TenHK NVARCHAR (50),
    NamHoc VARCHAR(10),
    NgayMoDangKy DATETIME,
    NgayDongDangKy DATETIME
);

-- Bảng Lớp Học Phần
CREATE TABLE LOPHP (
    MaLHP VARCHAR(30) PRIMARY KEY,
    MaHP VARCHAR(10),
    MaHK VARCHAR(10),
    SoLuongDangKy INT,
    SiSoToiDa INT,
    FOREIGN KEY (MaHP) REFERENCES HOCPHAN(MaHP),
    FOREIGN KEY (MaHK) REFERENCES HOCKY(MaHK)
);

-- Bảng Chi Tiết Lớp Học Phần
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

-- Bảng Đăng Ký Học Phần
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


-- Cấp quyền SELECT cho View
GRANT SELECT ON dbo.vw_DanhSachLopHP TO hqtcsdl;
GRANT SELECT ON dbo.vw_HocPhanChoDangKy TO hqtcsdl;
GRANT SELECT ON dbo.vw_DangKySinhVien TO hqtcsdl;
GRANT SELECT ON dbo.vw_LichHocSinhVien TO hqtcsdl;
GRANT SELECT ON dbo.vw_ThongKeDangKy TO hqtcsdl;

-- Cấp quyền EXECUTE cho Function
GRANT EXECUTE ON dbo.fn_TinhTongTinChi TO hqtcsdl;
GRANT EXECUTE ON dbo.fn_KiemTraTrungLich TO hqtcsdl;
GRANT EXECUTE ON dbo.fn_SoChoConLai TO hqtcsdl;
GRANT EXECUTE ON dbo.fn_KiemTraTienQuyet TO hqtcsdl;
GRANT EXECUTE ON dbo.fn_KiemTraSongHanh TO hqtcsdl;
GRANT EXECUTE ON dbo.fn_LayDieuKienHP TO hqtcsdl;
GRANT EXECUTE ON dbo.fn_PhanTramDaDangKy TO hqtcsdl;

-- Cấp quyền DML cho các bảng (INSERT, UPDATE, DELETE)
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.SINHVIEN TO hqtcsdl;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.HOCPHAN TO hqtcsdl;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.DIEUKIENHOCPHAN TO hqtcsdl;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.HOCKY TO hqtcsdl;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.LOPHP TO hqtcsdl;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.CHITIETLHP TO hqtcsdl;
GRANT SELECT, INSERT, UPDATE, DELETE ON dbo.DANGKYHOCPHAN TO hqtcsdl;

