USE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO

-- XÓA DỮ LIỆU CŨ NẾU CÓ
DELETE FROM DANGKYHOCPHAN;
DELETE FROM CHITIETLHP;
DELETE FROM LOPHP;
DELETE FROM DIEUKIENHOCPHAN;
DELETE FROM HOCKY;
DELETE FROM HOCPHAN;
DELETE FROM SINHVIEN;
GO


INSERT INTO SINHVIEN VALUES ('SV001', N'Nguyễn Văn An',   '2004-03-15', N'Công nghệ thông tin', N'Kỹ thuật phần mềm',    N'Đại học', N'2022');
INSERT INTO SINHVIEN VALUES ('SV002', N'Trần Thị Bình',   '2004-07-22', N'Công nghệ thông tin', N'Hệ thống thông tin',   N'Đại học', N'2022');
INSERT INTO SINHVIEN VALUES ('SV003', N'Lê Minh Châu',    '2004-01-10', N'Công nghệ thông tin', N'Khoa học máy tính',    N'Đại học', N'2022');
INSERT INTO SINHVIEN VALUES ('SV004', N'Phạm Quốc Đạt',   '2004-05-20', N'Công nghệ thông tin', N'Kỹ thuật phần mềm',   N'Đại học', N'2022');
INSERT INTO SINHVIEN VALUES ('SV005', N'Hoàng Thị Emơ',   '2004-09-11', N'Công nghệ thông tin', N'Hệ thống thông tin',  N'Đại học', N'2022');
INSERT INTO SINHVIEN VALUES ('SV006', N'Vũ Thành Phúc',   '2003-12-03', N'Công nghệ thông tin', N'Kỹ thuật phần mềm',   N'Đại học', N'2021');
INSERT INTO SINHVIEN VALUES ('SV007', N'Đặng Minh Quân',  '2003-08-17', N'Công nghệ thông tin', N'Khoa học máy tính',   N'Đại học', N'2021');
INSERT INTO SINHVIEN VALUES ('SV008', N'Ngô Thị Hương',   '2004-02-28', N'Công nghệ thông tin', N'Kỹ thuật phần mềm',   N'Đại học', N'2022');
INSERT INTO SINHVIEN VALUES ('SV009', N'Bùi Văn Khoa',    '2004-06-14', N'Công nghệ thông tin', N'Hệ thống thông tin',  N'Đại học', N'2022');
INSERT INTO SINHVIEN VALUES ('SV010', N'Lý Thị Lan',      '2003-11-25', N'Công nghệ thông tin', N'Khoa học máy tính',   N'Đại học', N'2021');

DECLARE @i INT = 11;
WHILE @i <= 61
BEGIN
    INSERT INTO SINHVIEN (MaSV, HoTen, NgaySinh, Nganh, ChuyenNganh, BacDaoTao, KhoaHoc)
    VALUES (
        'SV' + RIGHT('000' + CAST(@i AS VARCHAR(3)), 3),
        N'Sinh viên ' + CAST(@i AS NVARCHAR(10)),
        DATEADD(DAY, @i % 365, '2003-06-01'),
        N'Công nghệ thông tin',
        N'Kỹ thuật phần mềm',
        N'Đại học',
        N'2022'
    );
    SET @i = @i + 1;
END
GO


INSERT INTO HOCPHAN VALUES ('IT001', N'Nhập môn lập trình',              3, 1);
INSERT INTO HOCPHAN VALUES ('IT002', N'Cơ sở dữ liệu',                   4, 1);
INSERT INTO HOCPHAN VALUES ('IT003', N'Cấu trúc dữ liệu và giải thuật',  4, 1);
INSERT INTO HOCPHAN VALUES ('IT004', N'Mạng máy tính',                   3, 0);
INSERT INTO HOCPHAN VALUES ('IT005', N'Lập trình hướng đối tượng',       4, 1);

-- IT002 và IT003 yêu cầu phải học IT001 trước
INSERT INTO DIEUKIENHOCPHAN VALUES ('IT002', 'IT001', N'Tiên quyết');
INSERT INTO DIEUKIENHOCPHAN VALUES ('IT003', 'IT001', N'Tiên quyết');
INSERT INTO DIEUKIENHOCPHAN VALUES ('IT005', 'IT003', N'Song hành');


INSERT INTO HOCKY VALUES ('HK1', N'Học kỳ 1', '2025-2026', '2025-09-01 08:00:00', '2025-09-15 17:00:00');
INSERT INTO HOCKY VALUES ('HK2', N'Học kỳ 2', '2025-2026', '2026-02-01 08:00:00', '2026-06-30 17:00:00');


-- HK1: Chỉ mở môn Nhập môn Lập trình
INSERT INTO LOPHP VALUES ('LHP_HK1_1', 'IT001', 'HK1', 61, 80);

-- HK2: Mở các môn tiếp theo
-- LHP_HK2_1 (Cơ sở dữ liệu) chỉ có 60 chỗ, hiện đã có 59 người ĐK. Còn đúng 1 chỗ trống.
INSERT INTO LOPHP VALUES ('LHP_HK2_1', 'IT002', 'HK2', 59, 60); 
INSERT INTO LOPHP VALUES ('LHP_HK2_2', 'IT003', 'HK2', 20, 60);
INSERT INTO LOPHP VALUES ('LHP_HK2_3', 'IT004', 'HK2',  8, 50);
INSERT INTO LOPHP VALUES ('LHP_HK2_4', 'IT005', 'HK2', 15, 60);
INSERT INTO LOPHP VALUES ('LHP_HK2_5', 'IT001', 'HK2', 10, 60);

INSERT INTO CHITIETLHP VALUES ('CT_LHP_HK1_1', 'LHP_HK1_1', '2025-09-15', '2025-12-30', N'Thứ 2', N'Ca 1', N'A101');
INSERT INTO CHITIETLHP VALUES ('CT_LHP_HK2_1', 'LHP_HK2_1', '2026-02-15', '2026-06-15', N'Thứ 3', N'Ca 2', N'B201');
INSERT INTO CHITIETLHP VALUES ('CT_LHP_HK2_2', 'LHP_HK2_2', '2026-02-15', '2026-06-15', N'Thứ 4', N'Ca 1', N'B202');
INSERT INTO CHITIETLHP VALUES ('CT_LHP_HK2_3', 'LHP_HK2_3', '2026-02-15', '2026-06-15', N'Thứ 5', N'Ca 3', N'C301');
INSERT INTO CHITIETLHP VALUES ('CT_LHP_HK2_4', 'LHP_HK2_4', '2026-02-15', '2026-06-15', N'Thứ 6', N'Ca 2', N'C302');
INSERT INTO CHITIETLHP VALUES ('CT_LHP_HK2_5', 'LHP_HK2_5', '2026-02-15', '2026-06-15', N'Thứ 2', N'Ca 3', N'A102');

-- ==============================================================================
-- 5. GIẢ LẬP DỮ LIỆU ĐĂNG KÝ
-- ==============================================================================
-- A) Đăng ký kỳ 1: Tất cả 61 sinh viên đều hoàn thành môn Tiên quyết IT001
DECLARE @k INT = 1;
WHILE @k <= 61
BEGIN
    INSERT INTO DANGKYHOCPHAN (MaDK, MaSV, MaLHP, TrangThai, LoaiDangKy, NgayDk)
    VALUES (
        'DK_SV' + RIGHT('000' + CAST(@k AS VARCHAR(3)), 3) + '_HK1_1',
        'SV' + RIGHT('000' + CAST(@k AS VARCHAR(3)), 3),
        'LHP_HK1_1',
        N'DaHoanThanh',
        N'Mới',
        DATEADD(MINUTE, @k, '2025-09-05 09:00:00')
    );
    SET @k = @k + 1;
END
GO


DECLARE @m INT = 3;
WHILE @m <= 61
BEGIN
    INSERT INTO DANGKYHOCPHAN (MaDK, MaSV, MaLHP, TrangThai, LoaiDangKy, NgayDk)
    VALUES (
        'DK_SV' + RIGHT('000' + CAST(@m AS VARCHAR(3)), 3) + '_HK2_1',
        'SV' + RIGHT('000' + CAST(@m AS VARCHAR(3)), 3),
        'LHP_HK2_1',
        N'DaDangKy',
        N'Mới',
        DATEADD(MINUTE, @m, '2026-02-10 08:00:00')
    );
    SET @m = @m + 1;
END
GO

-- Một số sinh viên khác đăng ký rải rác các lớp khác để phong phú dữ liệu
INSERT INTO DANGKYHOCPHAN VALUES ('DK_SV003_HK2_2', 'SV003', 'LHP_HK2_2', N'DaDangKy', N'Mới', '2026-02-12 09:00:00');
INSERT INTO DANGKYHOCPHAN VALUES ('DK_SV004_HK2_2', 'SV004', 'LHP_HK2_2', N'DaDangKy', N'Mới', '2026-02-12 09:10:00');


