USE HeThongQuanLySinhVienDangKyHocPhanTinChi;
GO

SET NOCOUNT ON;

-- ==========================================
-- 1. TẠO 4 HỌC KỲ
-- ==========================================
INSERT INTO HOCKY (MaHK, TenHK, NamHoc) VALUES 
('HK1_2526', N'Học kỳ 1', '2025-2026'),
('HK2_2526', N'Học kỳ 2', '2025-2026'),
('HK1_2627', N'Học kỳ 1', '2026-2027'),
('HK2_2627', N'Học kỳ 2', '2026-2027');

-- ==========================================
-- 2. TẠO HỌC PHẦN (Lấy 6 môn tiêu biểu)
-- ==========================================
INSERT INTO HOCPHAN (MaHP, TenHP, SoTinChi, BatBuoc) VALUES 
('IT001', N'Nhập môn Lập trình', 3, 1),
('IT002', N'Cơ sở Dữ liệu', 3, 1),
('IT003', N'Mạng Máy tính', 3, 1),
('LOG01', N'Quản trị Chuỗi cung ứng', 3, 1),
('LOG02', N'Logistics cơ bản', 3, 1),
('ENG01', N'Tiếng Anh 1', 2, 1);

-- ==========================================
-- 3. TẠO LỚP HỌC PHẦN & CHI TIẾT 
-- (Kỳ 1 và Kỳ 2 dùng chung 3 môn IT cho dễ test)
-- ==========================================
DECLARE @i INT = 1;
DECLARE @MaLHP VARCHAR(30);

-- Tạo 21 lớp cho HK1_2526 (Đã đầy 60/60)
WHILE @i <= 21
BEGIN
    DECLARE @MaHP1 VARCHAR(10) = CHOOSE((@i % 3) + 1, 'IT001', 'IT002', 'IT003');
    SET @MaLHP = 'LHP_HK1_' + CAST(@i AS VARCHAR);
    
    INSERT INTO LOPHP (MaLHP, MaHP, MaHK, SoLuongDangKy, SiSoToiDa) 
    VALUES (@MaLHP, @MaHP1, 'HK1_2526', 60, 60); -- Set cứng 60/60 theo yêu cầu
    
    INSERT INTO CHITIETLHP (MaCTLHP, MaLHP, NgayBatDau, Thu, Cahoc, PhongHoc)
    VALUES ('CT_' + @MaLHP, @MaLHP, '2025-09-01', N'Thứ ' + CAST((@i%5)+2 AS VARCHAR), N'Ca ' + CAST((@i%4)+1 AS VARCHAR), 'Phòng ' + CAST(@i AS VARCHAR));
    
    SET @i = @i + 1;
END

-- Tạo 21 lớp cho HK2_2526 (Trong đó 4 lớp đầu tiên chỉ có 59/60)
SET @i = 1;
WHILE @i <= 21
BEGIN
    DECLARE @MaHP2 VARCHAR(10) = CHOOSE((@i % 3) + 1, 'IT001', 'IT002', 'IT003');
    DECLARE @SoLuong INT = IIF(@i <= 4, 59, 20); -- 4 lớp đầu tiên 59/60, còn lại 20/60
    SET @MaLHP = 'LHP_HK2_' + CAST(@i AS VARCHAR);
    
    INSERT INTO LOPHP (MaLHP, MaHP, MaHK, SoLuongDangKy, SiSoToiDa) 
    VALUES (@MaLHP, @MaHP2, 'HK2_2526', @SoLuong, 60);
    
    INSERT INTO CHITIETLHP (MaCTLHP, MaLHP, NgayBatDau, Thu, Cahoc, PhongHoc)
    VALUES ('CT_' + @MaLHP, @MaLHP, '2026-02-01', N'Thứ ' + CAST((@i%5)+2 AS VARCHAR), N'Ca ' + CAST((@i%4)+1 AS VARCHAR), 'Phòng ' + CAST(@i AS VARCHAR));
    
    SET @i = @i + 1;
END

-- ==========================================
-- 4. TẠO 450 SINH VIÊN
-- ==========================================
DECLARE @sv INT = 1;
WHILE @sv <= 450
BEGIN
    DECLARE @Nganh NVARCHAR(100) = CHOOSE((@sv % 2) + 1, N'Công nghệ Thông tin', N'Logistics');
    INSERT INTO SINHVIEN (MaSV, HoTen, NgaySinh, Nganh, ChuyenNganh, BacDaoTao, KhoaHoc)
    VALUES ('SV' + RIGHT('000' + CAST(@sv AS VARCHAR), 4), N'Sinh Viên ' + CAST(@sv AS VARCHAR), '2005-01-01', @Nganh, @Nganh, N'Đại học', 'K2024');
    SET @sv = @sv + 1;
END
PRINT N'Đã tạo xong dữ liệu cơ bản!';

GRANT ALL ON "dbo"."CHITIETLHP" TO "hqtcsdl"
GRANT ALL ON "dbo"."DANGKYHOCPHAN" TO "hqtcsdl"
GRANT ALL ON "dbo"."DIEUKIENHOCPHAN" TO "hqtcsdl"
GRANT ALL ON "dbo"."HOCKY" TO "hqtcsdl"
GRANT ALL ON "dbo"."HOCPHAN" TO "hqtcsdl"
GRANT ALL ON "dbo"."LOPHP" TO "hqtcsdl"
GRANT ALL ON "dbo"."SINHVIEN" TO "hqtcsdl"