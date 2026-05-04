USE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO

-- Đăng ký Học phần 
CREATE OR ALTER PROCEDURE dbo.sp_DangKyHocPhan
    @MaSV      NVARCHAR(20),
    @MaLHP     NVARCHAR(30),
    @LoaiDK    NVARCHAR(50) = N'Mới'
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @MaDK NVARCHAR(30) =
        'DK_' + @MaSV + '_' + @MaLHP + '_' + CAST(DATEDIFF(SECOND, '2000-01-01', GETDATE()) AS VARCHAR);
    BEGIN TRY
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED; 
        BEGIN TRANSACTION;

            DECLARE @CurrentSiSo INT;
            SELECT @CurrentSiSo = SoLuongDangKy FROM LOPHP WHERE MaLHP = @MaLHP;

            WAITFOR DELAY '00:00:05';  -- chờ 5s

            INSERT INTO DANGKYHOCPHAN (MaDK, MaSV, MaLHP, TrangThai, LoaiDangKy, NgayDk)
            VALUES (@MaDK, @MaSV, @MaLHP, N'DaDangKy', @LoaiDK, GETDATE());

            UPDATE LOPHP SET SoLuongDangKy = @CurrentSiSo + 1 WHERE MaLHP = @MaLHP;

        COMMIT TRANSACTION;
        SELECT 1 AS Success, N'Đăng ký thành công!' AS Message, @MaDK AS MaDK;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        DECLARE @ErrMsg NVARCHAR(500) = ERROR_MESSAGE();
        IF CHARINDEX('50001:', @ErrMsg) > 0
            SET @ErrMsg = SUBSTRING(@ErrMsg, CHARINDEX('50001:', @ErrMsg) + 6, LEN(@ErrMsg));
        SELECT 0 AS Success, @ErrMsg AS Message, NULL AS MaDK;
    END CATCH;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END;
GO

-- Hủy đăng ký học phần
CREATE OR ALTER PROCEDURE dbo.sp_HuyDangKy
    @MaDK NVARCHAR(30),
    @MaSV NVARCHAR(20)  
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
        BEGIN TRANSACTION;
            -- Kiểm tra bản ghi tồn tại và thuộc về SV 
            IF NOT EXISTS (
                SELECT 1 FROM DANGKYHOCPHAN
                WHERE MaDK = @MaDK AND MaSV = @MaSV AND TrangThai != N'DaHuy'
            )
            BEGIN
                RAISERROR(N'Không tìm thấy đăng ký hợp lệ để hủy.', 16, 1);
                RETURN;
            END

            -- Cập nhật → trigger trg_CapNhatSoLuong_Update sẽ giảm SoLuongDangKy
            UPDATE DANGKYHOCPHAN
            SET    TrangThai = N'DaHuy'
            WHERE  MaDK = @MaDK AND MaSV = @MaSV;

        COMMIT TRANSACTION;
        SELECT 1 AS Success, N'Hủy đăng ký thành công!' AS Message;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message;
    END CATCH;
END;
GO

-- Thêm Lớp học phần mới 
CREATE OR ALTER PROCEDURE dbo.sp_ThemLopHP
    @MaLHP     NVARCHAR(30),
    @MaHP      NVARCHAR(10),
    @MaHK      NVARCHAR(10),
    @SiSoToiDa INT,
    @NgayBatDau  DATETIME     = NULL,
    @NgayKetThuc DATETIME     = NULL,
    @Thu         NVARCHAR(20) = NULL,
    @Cahoc       NVARCHAR(20) = NULL,
    @PhongHoc    NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;
            -- Kiểm tra trùng MaLHP
            IF EXISTS (SELECT 1 FROM LOPHP WHERE MaLHP = @MaLHP)
            BEGIN
                RAISERROR(N'Mã lớp học phần đã tồn tại.', 16, 1);
                RETURN;
            END
            -- Insert lớp HP
            INSERT INTO LOPHP (MaLHP, MaHP, MaHK, SoLuongDangKy, SiSoToiDa)
            VALUES (@MaLHP, @MaHP, @MaHK, 0, @SiSoToiDa);
            -- Insert chi tiết lịch học nếu có
            IF @Thu IS NOT NULL AND @Cahoc IS NOT NULL
            BEGIN
                DECLARE @MaCTLHP NVARCHAR(30) = 'CT_' + @MaLHP;
                INSERT INTO CHITIETLHP (MaCTLHP, MaLHP, NgayBatDau, NgayKetThuc, Thu, Cahoc, PhongHoc)
                VALUES (@MaCTLHP, @MaLHP, @NgayBatDau, @NgayKetThuc, @Thu, @Cahoc, @PhongHoc);
            END

        COMMIT TRANSACTION;
        SELECT 1 AS Success, N'Thêm lớp học phần thành công!' AS Message;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message;
    END CATCH;
END;
GO

-- Cập nhật thông tin Lớp học phần (Nhà trường) 
CREATE OR ALTER PROCEDURE dbo.sp_CapNhatLopHP
    @MaLHP       NVARCHAR(30),
    @SiSoToiDa   INT          = NULL,  
    @NgayBatDau  DATETIME     = NULL,
    @NgayKetThuc DATETIME     = NULL,
    @Thu         NVARCHAR(20) = NULL,
    @Cahoc       NVARCHAR(20) = NULL,
    @PhongHoc    NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

            IF NOT EXISTS (SELECT 1 FROM LOPHP WHERE MaLHP = @MaLHP)
            BEGIN
                RAISERROR(N'Không tìm thấy lớp học phần.', 16, 1);
                RETURN;
            END

            -- Cập nhật sĩ số tối đa (nếu truyền vào)
            IF @SiSoToiDa IS NOT NULL
            BEGIN
                -- Không cho giảm sĩ số xuống dưới số đã ĐK
                IF @SiSoToiDa < (SELECT SoLuongDangKy FROM LOPHP WHERE MaLHP = @MaLHP)
                BEGIN
                    RAISERROR(N'Sĩ số tối đa không thể nhỏ hơn số sinh viên đã đăng ký.', 16, 1);
                    RETURN;
                END
                UPDATE LOPHP SET SiSoToiDa = @SiSoToiDa WHERE MaLHP = @MaLHP;

                -- LỖI: Chờ 5 giây trước khi Commit để SV khác đọc được dữ liệu bẩn (Dirty Read)
                WAITFOR DELAY '00:00:05'; 
            END

            -- Cập nhật lịch học (nếu truyền vào)
            IF @Thu IS NOT NULL OR @Cahoc IS NOT NULL OR @PhongHoc IS NOT NULL
            BEGIN
                -- Cập nhật bản ghi CHITIETLHP đầu tiên (CT_ + MaLHP)
                UPDATE CHITIETLHP
                SET    Thu         = ISNULL(@Thu,         Thu),
                       Cahoc       = ISNULL(@Cahoc,       Cahoc),
                       PhongHoc    = ISNULL(@PhongHoc,    PhongHoc),
                       NgayBatDau  = ISNULL(@NgayBatDau,  NgayBatDau),
                       NgayKetThuc = ISNULL(@NgayKetThuc, NgayKetThuc)
                WHERE  MaLHP = @MaLHP;
            END

        COMMIT TRANSACTION;
        SELECT 1 AS Success, N'Cập nhật lớp học phần thành công!' AS Message;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message;
    END CATCH;
END;
GO

-- Demo Deadlock: Cập nhật Học kỳ (Admin) 
CREATE OR ALTER PROCEDURE dbo.sp_Deadlock_Admin
    @MaHK NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
        BEGIN TRANSACTION;

            -- Bước 1: Nắm X-Lock trên bảng HOCKY
            UPDATE HOCKY 
            SET NgayDongDangKy = GETDATE() 
            WHERE MaHK = @MaHK;

            -- Giả lập trễ 5 giây để đợi SV xen vào
            WAITFOR DELAY '00:00:05';

            -- Bước 2: Xin S-Lock trên bảng LOPHP
            DECLARE @TongSoLuong INT;
            SELECT @TongSoLuong = SUM(SoLuongDangKy) 
            FROM LOPHP 
            WHERE MaHK = @MaHK;

        COMMIT TRANSACTION;
        SELECT 1 AS Success, N'Cập nhật học kỳ thành công!' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message;
    END CATCH;
END;
GO

-- Demo Deadlock: Đăng ký Học phần (Sinh Viên) 
CREATE OR ALTER PROCEDURE dbo.sp_Deadlock_SinhVien
    @MaLHP NVARCHAR(30),
    @MaHK  NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
        BEGIN TRANSACTION;

            -- Bước 1: Nắm X-Lock trên bảng LOPHP
            UPDATE LOPHP 
            SET SoLuongDangKy = SoLuongDangKy + 1 
            WHERE MaLHP = @MaLHP;

            -- Giả lập trễ 5 giây để đợi Admin xen vào
            WAITFOR DELAY '00:00:05';

            -- Bước 2: Xin S-Lock trên bảng HOCKY
            DECLARE @NgayDong DATETIME;
            SELECT @NgayDong = NgayDongDangKy 
            FROM HOCKY 
            WHERE MaHK = @MaHK;

        COMMIT TRANSACTION;
        SELECT 1 AS Success, N'Đăng ký thành công!' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT 0 AS Success, ERROR_MESSAGE() AS Message;
    END CATCH;
END;
GO

-- GRANT thực thi procedures cho user hqtcsdl 
GRANT EXECUTE ON dbo.sp_DangKyHocPhan TO hqtcsdl;
GRANT EXECUTE ON dbo.sp_HuyDangKy     TO hqtcsdl;
GRANT EXECUTE ON dbo.sp_ThemLopHP     TO hqtcsdl;
GRANT EXECUTE ON dbo.sp_CapNhatLopHP  TO hqtcsdl;
GRANT EXECUTE ON dbo.sp_Deadlock_Admin TO hqtcsdl;
GRANT EXECUTE ON dbo.sp_Deadlock_SinhVien TO hqtcsdl;

