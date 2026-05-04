USE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO

-- Danh sách Lớp HP  
CREATE OR ALTER VIEW dbo.vw_DanhSachLopHP
AS
SELECT
    L.MaLHP,
    L.MaHP,
    HP.TenHP,
    HP.SoTinChi,
    HP.BatBuoc,
    L.MaHK,
    HK.TenHK,
    HK.NamHoc,
    L.SoLuongDangKy,
    L.SiSoToiDa,
    L.SiSoToiDa - L.SoLuongDangKy          AS SoChoConLai,
    CAST(
        CASE WHEN L.SiSoToiDa = 0 THEN 0
             ELSE L.SoLuongDangKy * 100.0 / L.SiSoToiDa
        END AS DECIMAL(5,1)
    )                                        AS PhanTramDaDangKy,
    dbo.fn_LayDieuKienHP(L.MaHP)            AS DieuKienDangKy
FROM
    LOPHP  L WITH (NOLOCK) -- Dirty Read
    JOIN HOCPHAN HP ON HP.MaHP = L.MaHP
    JOIN HOCKY   HK ON HK.MaHK = L.MaHK;
GO

--Học phần SV có thể đăng ký trong HK 
CREATE OR ALTER VIEW dbo.vw_HocPhanChoDangKy
AS
SELECT
    HP.MaHP,
    HP.TenHP,
    HP.SoTinChi,
    HP.BatBuoc,
    dbo.fn_LayDieuKienHP(HP.MaHP)           AS DieuKienDangKy,
    ISNULL(
        STUFF((
            SELECT ', ' + D2.MaHP_TienQuyet + N' (tiên quyết)'
            FROM DIEUKIENHOCPHAN D2
            WHERE D2.MaHP = HP.MaHP
              AND D2.LoaiDieuKien = N'Tiên quyết'
            FOR XML PATH(''), TYPE
        ).value('.','NVARCHAR(MAX)'), 1, 2, ''),
        ''
    )                                        AS TienQuyet,
    ISNULL(
        STUFF((
            SELECT ', ' + D3.MaHP_TienQuyet + N' (song hành)'
            FROM DIEUKIENHOCPHAN D3
            WHERE D3.MaHP = HP.MaHP
              AND D3.LoaiDieuKien = N'Song hành'
            FOR XML PATH(''), TYPE
        ).value('.','NVARCHAR(MAX)'), 1, 2, ''),
        ''
    )                                        AS SongHanh
FROM HOCPHAN HP WITH (NOLOCK); -- LỖI: Đọc bẩn (Dirty Read)
GO

-- Đăng ký của Sinh viên 
CREATE OR ALTER VIEW dbo.vw_DangKySinhVien
AS
SELECT
    DK.MaDK,
    DK.MaSV,
    SV.HoTen         AS TenSinhVien,
    DK.MaLHP,
    L.MaHP,
    HP.TenHP,
    HP.SoTinChi,
    L.MaHK,
    HK.TenHK,
    DK.TrangThai,
    DK.LoaiDangKy,
    DK.NgayDk   
FROM
    DANGKYHOCPHAN DK WITH (NOLOCK)
    JOIN SINHVIEN SV WITH (NOLOCK) ON SV.MaSV = DK.MaSV
    JOIN LOPHP    L  WITH (NOLOCK) ON L.MaLHP  = DK.MaLHP
    JOIN HOCPHAN  HP WITH (NOLOCK) ON HP.MaHP  = L.MaHP
    JOIN HOCKY    HK WITH (NOLOCK) ON HK.MaHK  = L.MaHK;
GO

--Lịch học chi tiết của Sinh viên 
CREATE OR ALTER VIEW dbo.vw_LichHocSinhVien
AS
SELECT
    DK.MaSV,
    SV.HoTen         AS TenSinhVien,
    L.MaHK,
    HK.TenHK,
    DK.MaLHP,
    HP.TenHP,
    HP.SoTinChi,
    C.Thu,
    C.Cahoc,
    C.PhongHoc,
    C.NgayBatDau,
    C.NgayKetThuc,
    DK.TrangThai
FROM
    DANGKYHOCPHAN DK WITH (NOLOCK)
    JOIN SINHVIEN   SV WITH (NOLOCK) ON SV.MaSV  = DK.MaSV
    JOIN LOPHP       L WITH (NOLOCK)  ON L.MaLHP  = DK.MaLHP
    JOIN HOCPHAN    HP WITH (NOLOCK) ON HP.MaHP   = L.MaHP
    JOIN HOCKY      HK WITH (NOLOCK) ON HK.MaHK   = L.MaHK
    JOIN CHITIETLHP C  WITH (NOLOCK) ON C.MaLHP   = DK.MaLHP
WHERE  DK.TrangThai != N'DaHuy';
GO

-- Thống kê đăng ký theo lớp HP (Nhà trường)
CREATE OR ALTER VIEW dbo.vw_ThongKeDangKy
AS
SELECT
    L.MaLHP,
    L.MaHP,
    HP.TenHP,
    L.MaHK,
    HK.TenHK,
    L.SiSoToiDa,
    L.SoLuongDangKy,
    L.SiSoToiDa - L.SoLuongDangKy                       AS SoChoConLai,
    CAST(
        CASE WHEN L.SiSoToiDa = 0 THEN 0
             ELSE L.SoLuongDangKy * 100.0 / L.SiSoToiDa
        END AS DECIMAL(5,1)
    )                                                     AS PhanTramDaDangKy,
    COUNT(DK.MaDK)                                        AS SoLuongDaDangKyHienTai
FROM
    LOPHP  L WITH (NOLOCK) -- (Dirty Read)
    JOIN HOCPHAN HP WITH (NOLOCK) ON HP.MaHP = L.MaHP
    JOIN HOCKY   HK WITH (NOLOCK) ON HK.MaHK = L.MaHK
    LEFT JOIN DANGKYHOCPHAN DK WITH (NOLOCK)
           ON DK.MaLHP = L.MaLHP AND DK.TrangThai != N'DaHuy'
GROUP BY
    L.MaLHP, L.MaHP, HP.TenHP, L.MaHK, HK.TenHK,
    L.SiSoToiDa, L.SoLuongDangKy;
GO


