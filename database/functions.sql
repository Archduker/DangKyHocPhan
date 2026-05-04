USE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO

-- fn_TinhTongTinChi, fn_KiemTraTrungLich, fn_SoChoConLai,
-- fn_KiemTraTienQuyet, fn_KiemTraSongHanh,
-- fn_LayDieuKienHP, fn_PhanTramDaDangKy


CREATE OR ALTER FUNCTION dbo.fn_TinhTongTinChi (
    @MaSV NVARCHAR(20),
    @MaHK NVARCHAR(10)
)
RETURNS INT
AS
BEGIN
    DECLARE @TongTC INT;

    SELECT @TongTC = ISNULL(SUM(HP.SoTinChi), 0)
    FROM   DANGKYHOCPHAN DK
           JOIN LOPHP  L  ON L.MaLHP = DK.MaLHP
           JOIN HOCPHAN HP ON HP.MaHP = L.MaHP
    WHERE  DK.MaSV      = @MaSV
      AND  L.MaHK       = @MaHK
      AND  DK.TrangThai != N'DaHuy';   -- Không tính bản ghi đã hủy

    RETURN @TongTC;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_KiemTraTrungLich (
    @MaSV  NVARCHAR(20),
    @MaLHP NVARCHAR(30)
)
RETURNS BIT
AS
BEGIN

    DECLARE @MaHK NVARCHAR(10);
    SELECT @MaHK = MaHK FROM LOPHP WHERE MaLHP = @MaLHP;

    IF EXISTS (
        SELECT 1
        FROM   DANGKYHOCPHAN DK
               JOIN LOPHP       L1 ON L1.MaLHP = DK.MaLHP
               JOIN CHITIETLHP  C1 ON C1.MaLHP = L1.MaLHP
               JOIN CHITIETLHP  C2 ON C2.MaLHP = @MaLHP
        WHERE  DK.MaSV      = @MaSV
          AND  L1.MaHK      = @MaHK
          AND  DK.TrangThai != N'DaHuy'
          AND  DK.MaLHP     != @MaLHP       
          AND  C1.Thu       = C2.Thu
          AND  C1.Cahoc     = C2.Cahoc
    )
        RETURN 1;

    RETURN 0;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_SoChoConLai (
    @MaLHP NVARCHAR(30)
)
RETURNS INT
AS
BEGIN
    DECLARE @SoChoConLai INT;

    SELECT @SoChoConLai = ISNULL(SiSoToiDa, 0) - ISNULL(SoLuongDangKy, 0)
    FROM   LOPHP WITH (NOLOCK) -- Ép Dirty Read: đọc cả dữ liệu chưa commit
    WHERE  MaLHP = @MaLHP;

    RETURN ISNULL(@SoChoConLai, 0);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_KiemTraTienQuyet (
    @MaSV NVARCHAR(20),
    @MaHP NVARCHAR(10)
)
RETURNS BIT
AS
BEGIN
    -- Có tiên quyết nào mà SV chưa hoàn thành?
    IF EXISTS (
        SELECT 1
        FROM   DIEUKIENHOCPHAN DK_DK
        WHERE  DK_DK.MaHP         = @MaHP
          AND  DK_DK.LoaiDieuKien = N'Tiên quyết'
          AND  DK_DK.MaHP_TienQuyet NOT IN (
                   -- Tập HP SV đã hoàn thành
                   SELECT L.MaHP
                   FROM   DANGKYHOCPHAN DK
                          JOIN LOPHP L ON L.MaLHP = DK.MaLHP
                   WHERE  DK.MaSV      = @MaSV
                     AND  DK.TrangThai = N'DaHoanThanh'
               )
    )
        RETURN 0;   -- Còn thiếu tiên quyết

    RETURN 1;       -- Đạt đủ hoặc không có tiên quyết
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_KiemTraSongHanh (
    @MaSV NVARCHAR(20),
    @MaHP NVARCHAR(10),
    @MaHK NVARCHAR(10)
)
RETURNS BIT
AS
BEGIN
    -- Không có điều kiện song hành → tự do ĐK
    IF NOT EXISTS (
        SELECT 1 FROM DIEUKIENHOCPHAN
        WHERE MaHP = @MaHP AND LoaiDieuKien = N'Song hành'
    )
        RETURN 1;

    -- Có điều kiện→ kiểm tra từng HP song hành
    IF EXISTS (
        SELECT 1
        FROM   DIEUKIENHOCPHAN D
        WHERE  D.MaHP         = @MaHP
          AND  D.LoaiDieuKien = N'Song hành'
          AND  D.MaHP_TienQuyet NOT IN (
                   -- 1) Đang ĐK trong cùng HK (DaDangKy)
                   SELECT L.MaHP
                   FROM   DANGKYHOCPHAN DK
                          JOIN LOPHP L ON L.MaLHP = DK.MaLHP
                   WHERE  DK.MaSV      = @MaSV
                     AND  L.MaHK       = @MaHK
                     AND  DK.TrangThai IN (N'DaDangKy', N'DaHoanThanh')

                   UNION

                   -- 2) Đã hoàn thành kỳ trước
                   SELECT L.MaHP
                   FROM   DANGKYHOCPHAN DK
                          JOIN LOPHP L ON L.MaLHP = DK.MaLHP
                   WHERE  DK.MaSV      = @MaSV
                     AND  DK.TrangThai = N'DaHoanThanh'
               )
    )
        RETURN 0;  -- Chưa đủ song hành

    RETURN 1;
END;
GO


CREATE OR ALTER FUNCTION dbo.fn_LayDieuKienHP (
    @MaHP NVARCHAR(10)
)
RETURNS NVARCHAR(500)
AS
BEGIN
    DECLARE @KetQua NVARCHAR(500) = '';

    SELECT @KetQua = @KetQua +
        CASE WHEN @KetQua = '' THEN '' ELSE ', ' END +
        MaHP_TienQuyet +
        CASE LoaiDieuKien
            WHEN N'Tiên quyết' THEN N'(a)'
            WHEN N'Song hành'  THEN N'(b)'
            ELSE ''
        END
    FROM DIEUKIENHOCPHAN
    WHERE MaHP = @MaHP
    ORDER BY LoaiDieuKien, MaHP_TienQuyet;

    RETURN @KetQua;
END;
GO

-- Phần trăm đã đăng ký
CREATE OR ALTER FUNCTION dbo.fn_PhanTramDaDangKy (
    @MaLHP NVARCHAR(30)
)
RETURNS DECIMAL(5,1)
AS
BEGIN
    DECLARE @Pct DECIMAL(5,1);

    SELECT @Pct =
        CASE WHEN SiSoToiDa = 0 THEN 0
             ELSE CAST(SoLuongDangKy * 100.0 / SiSoToiDa AS DECIMAL(5,1))
        END
    FROM LOPHP
    WHERE MaLHP = @MaLHP;

    RETURN ISNULL(@Pct, 0);
END;
GO

