USE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO


DROP TRIGGER IF EXISTS dbo.trg_KiemTraSiSo;
GO

CREATE TRIGGER dbo.trg_KiemTraSiSo
ON dbo.DANGKYHOCPHAN
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @MaSV     NVARCHAR(20),
            @MaLHP    NVARCHAR(30),
            @TrangThai NVARCHAR(50),
            @LoaiDK   NVARCHAR(50),
            @NgayDk   DATETIME,
            @MaDK     NVARCHAR(30);

    SELECT  @MaDK      = MaDK,
            @MaSV      = MaSV,
            @MaLHP     = MaLHP,
            @TrangThai = TrangThai,
            @LoaiDK    = LoaiDangKy,
            @NgayDk    = NgayDk
    FROM    inserted;

    -- Lấy thông tin lớp
    DECLARE @SoLuong  INT, @SiSoToiDa INT, @MaHK NVARCHAR(10), @MaHP NVARCHAR(10);
    SELECT  @SoLuong   = SoLuongDangKy,
            @SiSoToiDa = SiSoToiDa,
            @MaHK      = MaHK,
            @MaHP      = MaHP
    FROM    LOPHP WITH (UPDLOCK, ROWLOCK) -- UPDLOCK: khóa dòng, ROWLOCK: khóa dòng
    WHERE   MaLHP = @MaLHP;

    -- 1) KIỂM TRA SĨ SỐ (ĐÃ BỊ VÔ HIỆU HÓA ĐỂ TẠO LỖI LOST UPDATE)
    /*
    IF @SoLuong >= @SiSoToiDa
    BEGIN
        RAISERROR(N'50001:Lớp học phần đã hết chỗ. Vui lòng chọn lớp khác.', 16, 1);
        RETURN;
    END
    */

    -- 2) Kiểm tra đăng ký trùng HP trong cùng HK
    IF EXISTS (
        SELECT 1
        FROM   DANGKYHOCPHAN DK2
               JOIN LOPHP L2 ON L2.MaLHP = DK2.MaLHP
        WHERE  DK2.MaSV      = @MaSV
          AND  L2.MaHK       = @MaHK
          AND  L2.MaHP       = @MaHP
          AND  DK2.TrangThai != N'DaHuy'
    )
    BEGIN
        RAISERROR(N'50001:Bạn đã đăng ký học phần này trong học kỳ hiện tại rồi.', 16, 1);
        RETURN;
    END

    -- 3) Kiểm tra tiên quyết
    IF dbo.fn_KiemTraTienQuyet(@MaSV, @MaHP) = 0
    BEGIN
        RAISERROR(N'50001:Bạn chưa hoàn thành học phần tiên quyết. Không thể đăng ký.', 16, 1);
        RETURN;
    END

    -- 4) Kiểm tra song hành
    IF dbo.fn_KiemTraSongHanh(@MaSV, @MaHP, @MaHK) = 0
    BEGIN
        RAISERROR(N'50001:Bạn chưa đăng ký hoặc hoàn thành học phần song hành.', 16, 1);
        RETURN;
    END

    -- 5) Kiểm tra trùng lịch
    IF dbo.fn_KiemTraTrungLich(@MaSV, @MaLHP) = 1
    BEGIN
        RAISERROR(N'50001:Lịch học bị trùng với một lớp bạn đã đăng ký. Vui lòng chọn lớp khác.', 16, 1);
        RETURN;
    END

    -- 6) Kiểm tra tổng tín chỉ
    DECLARE @TongTC INT, @SoTinChiMoi INT;
    SELECT @SoTinChiMoi = HP.SoTinChi FROM HOCPHAN HP JOIN LOPHP L ON L.MaHP = HP.MaHP WHERE L.MaLHP = @MaLHP;
    SET @TongTC = dbo.fn_TinhTongTinChi(@MaSV, @MaHK);

    IF (@TongTC + @SoTinChiMoi) > 24
    BEGIN
        RAISERROR(N'50001:Tổng tín chỉ vượt quá 24. Không thể đăng ký thêm.', 16, 1);
        RETURN;
    END

    -- ✅ Qua hết kiểm tra → thực hiện INSERT
    INSERT INTO DANGKYHOCPHAN (MaDK, MaSV, MaLHP, TrangThai, LoaiDangKy, NgayDk)
    VALUES (@MaDK, @MaSV, @MaLHP, @TrangThai, @LoaiDK, @NgayDk);

    -- Tăng SoLuongDangKy
    UPDATE LOPHP SET SoLuongDangKy = SoLuongDangKy + 1 WHERE MaLHP = @MaLHP;

END;
GO

-- Tăng SoLuongDangKy khi INSERT thành công
-- Lưu ý: trg_KiemTraSiSo đã tự tăng sau khi INSERT thực.
-- trg_CapNhatSoLuong_Insert dùng như backup nếu INSERT ngoài trigger
-- Trong hệ thống này mọi INSERT đều qua INSTEAD OF, nên trigger sau đây chỉ để dự phòng
-- → COMMENT OUT để tránh tăng 2 lần
-- CREATE TRIGGER dbo.trg_CapNhatSoLuong_Insert ...

-- Giảm SoLuongDangKy khi HỦY đăng ký
DROP TRIGGER IF EXISTS dbo.trg_CapNhatSoLuong_Delete;
GO

CREATE TRIGGER dbo.trg_CapNhatSoLuong_Delete
ON dbo.DANGKYHOCPHAN
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Với mỗi bản ghi bị xóa, giảm SoLuongDangKy tương ứng
    UPDATE L
    SET    L.SoLuongDangKy = L.SoLuongDangKy - 1
    FROM   LOPHP L
           JOIN deleted D ON D.MaLHP = L.MaLHP
    WHERE  D.TrangThai != N'DaHuy';   -- Chỉ giảm nếu đang active

END;
GO

-- Giảm SoLuongDangKy khi cập nhật TrangThai = 'DaHuy'
DROP TRIGGER IF EXISTS dbo.trg_CapNhatSoLuong_Update;
GO

CREATE TRIGGER dbo.trg_CapNhatSoLuong_Update
ON dbo.DANGKYHOCPHAN
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    -- Trường hợp: từ trạng thái active → DaHuy (hủy đăng ký)
    UPDATE L
    SET    L.SoLuongDangKy = L.SoLuongDangKy - 1
    FROM   LOPHP L
           JOIN inserted I ON I.MaLHP = L.MaLHP
           JOIN deleted  D ON D.MaDK  = I.MaDK
    WHERE  I.TrangThai = N'DaHuy'
      AND  D.TrangThai != N'DaHuy';   -- Trước đó chưa bị hủy

END;
GO

-- Kiểm tra Tiên quyết (AFTER INSERT – thêm lớp bảo vệ)
-- Trigger này là lớp bảo vệ thứ 2 sau INSTEAD OF
-- (không cần thiết vì INSTEAD OF đã ngăn từ đầu,
--  nhưng giữ lại để demo trigger chain)
DROP TRIGGER IF EXISTS dbo.trg_KiemTraTienQuyet;
GO

CREATE TRIGGER dbo.trg_KiemTraTienQuyet
ON dbo.DANGKYHOCPHAN
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    -- Logic đã được thực hiện ở INSTEAD OF trigger
    -- Trigger này chỉ log hoặc dùng cho audit trail
    -- (Để trống để tránh xung đột với INSTEAD OF)
END;
GO

-- Kiểm tra Song hành (AFTER INSERT – lớp bảo vệ)
DROP TRIGGER IF EXISTS dbo.trg_KiemTraSongHanh;
GO

CREATE TRIGGER dbo.trg_KiemTraSongHanh
ON dbo.DANGKYHOCPHAN
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    -- Logic đã được thực hiện ở INSTEAD OF trigger
END;
GO

-- Kiểm tra Trùng lịch (AFTER INSERT – lớp bảo vệ)
DROP TRIGGER IF EXISTS dbo.trg_KiemTraTrungLich;
GO

CREATE TRIGGER dbo.trg_KiemTraTrungLich
ON dbo.DANGKYHOCPHAN
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    -- Logic đã được thực hiện ở INSTEAD OF trigger
END;
GO

PRINT N'✅ Tất cả Triggers đã được tạo thành công!';
GO

-- LỖI: Vô hiệu hóa trigger để demo các lỗi tương tranh không bị chặn
DISABLE TRIGGER dbo.trg_KiemTraSiSo ON dbo.DANGKYHOCPHAN;
GO
