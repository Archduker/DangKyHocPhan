import sys
import os
import time

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))
from database.connection import execute_query, execute_procedure


class HocKyModel:

    @staticmethod
    def get_all() -> list[dict]:
        """Lấy toàn bộ danh sách học kỳ, sắp theo NamHoc mới nhất."""
        rows = execute_query(
            "SELECT MaHK, TenHK, NamHoc, NgayMoDangKy, NgayDongDangKy FROM HOCKY ORDER BY NamHoc DESC, MaHK DESC"
        )
        return [
            {
                "MaHK": r.MaHK, 
                "TenHK": r.TenHK, 
                "NamHoc": r.NamHoc,
                "NgayMoDangKy": str(r.NgayMoDangKy) if r.NgayMoDangKy else "",
                "NgayDongDangKy": str(r.NgayDongDangKy) if r.NgayDongDangKy else ""
            }
            for r in rows
        ]

    @staticmethod
    def get_by_id(ma_hk: str) -> dict | None:
        """Lấy thông tin 1 học kỳ theo mã."""
        rows = execute_query(
            "SELECT MaHK, TenHK, NamHoc, NgayMoDangKy, NgayDongDangKy FROM HOCKY WHERE MaHK = ?", (ma_hk,)
        )
        if rows:
            r = rows[0]
            return {
                "MaHK": r.MaHK, 
                "TenHK": r.TenHK, 
                "NamHoc": r.NamHoc,
                "NgayMoDangKy": str(r.NgayMoDangKy) if r.NgayMoDangKy else "",
                "NgayDongDangKy": str(r.NgayDongDangKy) if r.NgayDongDangKy else ""
            }
        return None

    @staticmethod
    def create(ma_hk: str, ten_hk: str, nam_hoc: str) -> tuple[bool, str]:
        """Thêm học kỳ mới. Trả về (success, message)."""
        if HocKyModel.get_by_id(ma_hk):
            return False, f"Mã học kỳ '{ma_hk}' đã tồn tại."
        execute_query(
            "INSERT INTO HOCKY (MaHK, TenHK, NamHoc) VALUES (?, ?, ?)",
            (ma_hk, ten_hk, nam_hoc),
            fetch=False,
        )
        return True, "Thêm học kỳ thành công."

    @staticmethod
    def update(ma_hk: str, ten_hk: str = None, nam_hoc: str = None) -> tuple[bool, str]:
        """Cập nhật thông tin học kỳ. Trả về (success, message)."""
        if not HocKyModel.get_by_id(ma_hk):
            return False, f"Không tìm thấy học kỳ '{ma_hk}'."
        sets, params = [], []
        if ten_hk is not None:
            sets.append("TenHK = ?"); params.append(ten_hk)
        if nam_hoc is not None:
            sets.append("NamHoc = ?"); params.append(nam_hoc)
        if not sets:
            return False, "Không có thông tin để cập nhật."
        params.append(ma_hk)
        execute_query(f"UPDATE HOCKY SET {', '.join(sets)} WHERE MaHK = ?", tuple(params), fetch=False)
        return True, "Cập nhật học kỳ thành công."

    @staticmethod
    def delete(ma_hk: str) -> tuple[bool, str]:
        """Xóa học kỳ. Thất bại nếu HK đang có lớp HP liên kết."""
        if not HocKyModel.get_by_id(ma_hk):
            return False, f"Không tìm thấy học kỳ '{ma_hk}'."
        refs = execute_query("SELECT COUNT(*) AS cnt FROM LOPHP WHERE MaHK = ?", (ma_hk,))
        if refs and refs[0].cnt > 0:
            return False, f"Không thể xóa: học kỳ '{ma_hk}' đang có {refs[0].cnt} lớp HP."
        execute_query("DELETE FROM HOCKY WHERE MaHK = ?", (ma_hk,), fetch=False)
        return True, "Xóa học kỳ thành công."



class HocPhanModel:

    @staticmethod
    def get_all() -> list[dict]:
        """Lấy toàn bộ danh sách học phần."""
        rows = execute_query(
            "SELECT MaHP, TenHP, SoTinChi, BatBuoc FROM HOCPHAN ORDER BY MaHP"
        )
        return [
            {
                "MaHP": r.MaHP,
                "TenHP": r.TenHP,
                "SoTinChi": r.SoTinChi,
                "BatBuoc": bool(r.BatBuoc),
            }
            for r in rows
        ]

    @staticmethod
    def get_cho_dang_ky(ma_sv: str, ma_hk: str) -> list[dict]:
        """
        Lấy danh sách Học Phần sinh viên có thể đăng ký trong HK.
        Tự kiểm tra điều kiện Tiên Quyết & Song Hành qua scalar function của DB.

        Returns: list[{
            "MaHP", "TenHP", "SoTinChi", "BatBuoc",
            "DieuKienDangKy", "TienQuyet", "SongHanh",
            "DatTienQuyet": bool, "DatSongHanh": bool
        }]
        """
        rows = execute_query(
            "SELECT MaHP, TenHP, SoTinChi, BatBuoc, "
            "DieuKienDangKy, TienQuyet, SongHanh "
            "FROM vw_HocPhanChoDangKy"
        )
        result = []
        for r in rows:
            dat_tien_quyet = True
            dat_song_hanh  = True
            try:
                tq = execute_query(
                    "SELECT dbo.fn_KiemTraTienQuyet(?, ?) AS KQ", (ma_sv, r.MaHP)
                )
                if tq and tq[0].KQ == 0:
                    dat_tien_quyet = False
            except Exception:
                pass
            try:
                sh = execute_query(
                    "SELECT dbo.fn_KiemTraSongHanh(?, ?, ?) AS KQ", (ma_sv, r.MaHP, ma_hk)
                )
                if sh and sh[0].KQ == 0:
                    dat_song_hanh = False
            except Exception:
                pass
            result.append({
                "MaHP"           : r.MaHP,
                "TenHP"          : r.TenHP,
                "SoTinChi"       : r.SoTinChi,
                "BatBuoc"        : bool(r.BatBuoc),
                "DieuKienDangKy" : r.DieuKienDangKy or "",
                "TienQuyet"      : r.TienQuyet or "",
                "SongHanh"       : r.SongHanh or "",
                "DatTienQuyet"   : dat_tien_quyet,
                "DatSongHanh"    : dat_song_hanh,
            })
        return result

    @staticmethod
    def get_dieu_kien(ma_hp: str) -> str:
        """Lấy chuỗi điều kiện đăng ký của 1 học phần."""
        rows = execute_query("SELECT dbo.fn_LayDieuKienHP(?) AS DK", (ma_hp,))
        if rows and rows[0].DK:
            return rows[0].DK
        return ""

    @staticmethod
    def create(ma_hp: str, ten_hp: str, so_tin_chi: int, bat_buoc: bool) -> tuple[bool, str]:
        """Thêm học phần mới."""
        existing = execute_query("SELECT 1 FROM HOCPHAN WHERE MaHP = ?", (ma_hp,))
        if existing:
            return False, f"Mã học phần '{ma_hp}' đã tồn tại."
        execute_query(
            "INSERT INTO HOCPHAN (MaHP, TenHP, SoTinChi, BatBuoc) VALUES (?, ?, ?, ?)",
            (ma_hp, ten_hp, so_tin_chi, 1 if bat_buoc else 0),
            fetch=False,
        )
        return True, "Thêm học phần thành công."

    @staticmethod
    def update(ma_hp: str, ten_hp: str = None, so_tin_chi: int = None, bat_buoc: bool = None) -> tuple[bool, str]:
        """Cập nhật học phần."""
        existing = execute_query("SELECT 1 FROM HOCPHAN WHERE MaHP = ?", (ma_hp,))
        if not existing:
            return False, f"Không tìm thấy học phần '{ma_hp}'."
        sets, params = [], []
        if ten_hp    is not None: sets.append("TenHP = ?");    params.append(ten_hp)
        if so_tin_chi is not None: sets.append("SoTinChi = ?"); params.append(so_tin_chi)
        if bat_buoc  is not None: sets.append("BatBuoc = ?");  params.append(1 if bat_buoc else 0)
        if not sets:
            return False, "Không có thông tin để cập nhật."
        params.append(ma_hp)
        execute_query(f"UPDATE HOCPHAN SET {', '.join(sets)} WHERE MaHP = ?", tuple(params), fetch=False)
        return True, "Cập nhật học phần thành công."

    @staticmethod
    def delete(ma_hp: str) -> tuple[bool, str]:
        """Xóa học phần. Thất bại nếu còn Lớp HP đang tham chiếu."""
        refs = execute_query("SELECT COUNT(*) AS cnt FROM LOPHP WHERE MaHP = ?", (ma_hp,))
        if refs and refs[0].cnt > 0:
            return False, f"Không thể xóa: học phần '{ma_hp}' đang có {refs[0].cnt} lớp HP."
        execute_query("DELETE FROM DIEUKIENHOCPHAN WHERE MaHP = ? OR MaHP_TienQuyet = ?", (ma_hp, ma_hp), fetch=False)
        execute_query("DELETE FROM HOCPHAN WHERE MaHP = ?", (ma_hp,), fetch=False)
        return True, "Xóa học phần thành công."


class LopHocPhanModel:

    @staticmethod
    def get_by_hoc_phan(ma_hp: str, ma_hk: str) -> list[dict]:
        """
        Lấy danh sách Lớp HP của 1 môn trong 1 HK.

        Returns: list[{
            "MaLHP", "MaHP", "TenHP", "SoTinChi", "MaHK",
            "SoLuongDangKy", "SiSoToiDa", "SoChoConLai", "PhanTramDaDangKy"
        }]
        """
        rows = execute_query(
            "SELECT MaLHP, MaHP, TenHP, SoTinChi, MaHK, "
            "SoLuongDangKy, SiSoToiDa, SoChoConLai, PhanTramDaDangKy "
            "FROM vw_DanhSachLopHP WHERE MaHP = ? AND MaHK = ?",
            (ma_hp, ma_hk),
        )
        return [
            {
                "MaLHP"            : r.MaLHP,
                "MaHP"             : r.MaHP,
                "TenHP"            : r.TenHP,
                "SoTinChi"         : r.SoTinChi,
                "MaHK"             : r.MaHK,
                "SoLuongDangKy"    : r.SoLuongDangKy,
                "SiSoToiDa"        : r.SiSoToiDa,
                "SoChoConLai"      : r.SoChoConLai,
                "PhanTramDaDangKy" : float(r.PhanTramDaDangKy or 0),
            }
            for r in rows
        ]

    @staticmethod
    def get_lich(ma_lhp: str) -> list[dict]:
        """
        Lấy chi tiết lịch học (phòng, ca, thứ) của 1 lớp HP.
        Dùng để hiển thị thông tin trước khi SV nhấn Xác Nhận Đăng Ký.

        Returns: list[{
            "MaCTLHP", "MaLHP", "Thu", "Cahoc", "PhongHoc",
            "NgayBatDau", "NgayKetThuc"
        }]
        """
        rows = execute_query(
            "SELECT MaCTLHP, MaLHP, NgayBatDau, NgayKetThuc, Thu, Cahoc, PhongHoc "
            "FROM CHITIETLHP WHERE MaLHP = ?",
            (ma_lhp,),
        )
        return [
            {
                "MaCTLHP"    : r.MaCTLHP,
                "MaLHP"      : r.MaLHP,
                "Thu"        : r.Thu or "",
                "Cahoc"      : r.Cahoc or "",
                "PhongHoc"   : r.PhongHoc or "",
                "NgayBatDau" : str(r.NgayBatDau) if r.NgayBatDau else "",
                "NgayKetThuc": str(r.NgayKetThuc) if r.NgayKetThuc else "",
            }
            for r in rows
        ]

    @staticmethod
    def create(
        ma_lhp: str, ma_hp: str, ma_hk: str, si_so_toi_da: int,
        ngay_bd=None, ngay_kt=None, thu=None, ca_hoc=None, phong_hoc=None
    ) -> tuple[bool, str]:
        """Admin mở một lớp HP mới (gọi sp_ThemLopHP)."""
        ok, msg, rows = execute_procedure(
            "sp_ThemLopHP",
            (ma_lhp, ma_hp, ma_hk, si_so_toi_da, ngay_bd, ngay_kt, thu, ca_hoc, phong_hoc),
        )
        if rows:
            r = rows[0]
            return bool(r.Success), r.Message
        return ok, msg

    @staticmethod
    def update(
        ma_lhp: str, si_so_toi_da: int = None,
        ngay_bd=None, ngay_kt=None, thu=None, ca_hoc=None, phong_hoc=None
    ) -> tuple[bool, str]:
        """Admin cập nhật thông tin lớp HP (gọi sp_CapNhatLopHP)."""
        ok, msg, rows = execute_procedure(
            "sp_CapNhatLopHP",
            (ma_lhp, si_so_toi_da, ngay_bd, ngay_kt, thu, ca_hoc, phong_hoc),
        )
        if rows:
            r = rows[0]
            return bool(r.Success), r.Message
        return ok, msg


class DangKyModel:

    @staticmethod
    def dang_ky(
        ma_sv: str, ma_lhp: str, loai_dk: str = "Mới", max_retries: int = 3
    ) -> tuple[bool, str, str | None]:
        """
        Đăng ký một lớp học phần. Tự thử lại khi gặp Deadlock.
        Returns: (success, message, ma_dk)
        """
        for attempt in range(1, max_retries + 1):
            ok, msg, rows, err_code = execute_procedure(
                "sp_DangKyHocPhan", (ma_sv, ma_lhp, loai_dk)
            )
            ma_dk = None
            if rows:
                r     = rows[0]
                ok    = bool(r.Success)
                msg   = r.Message
                ma_dk = getattr(r, "MaDK", None)
            if ok:
                return True, msg, ma_dk
            if err_code == "DEADLOCK" or ("deadlock" in msg.lower() and attempt < max_retries):
                time.sleep(0.5 * attempt)
                continue
            return False, msg, None
        return False, "Không thể hoàn tất đăng ký, vui lòng thử lại.", None

    @staticmethod
    def huy_dang_ky(ma_dk: str, ma_sv: str) -> tuple[bool, str]:
        """
        Hủy đăng ký dựa trên MaDK.
        DB kiểm tra MaDK có thuộc về MaSV không.
        Returns: (success, message)
        """
        ok, msg, rows, err_code = execute_procedure("sp_HuyDangKy", (ma_dk, ma_sv))
        if rows:
            r = rows[0]
            return bool(r.Success), r.Message
        return ok, msg

    @staticmethod
    def get_ds_da_dang_ky(ma_sv: str, ma_hk: str) -> list[dict]:
        """
        Lấy danh sách lớp HP sinh viên đã đăng ký trong HK.

        Returns: list[{
            "MaDK", "MaLHP", "MaHP", "TenHP", "SoTinChi",
            "TrangThai", "LoaiDangKy", "NgayDk", "HocPhi"
        }]
        """
        rows = execute_query(
            "SELECT MaDK, MaLHP, MaHP, TenHP, SoTinChi, "
            "TrangThai, LoaiDangKy, NgayDk, HocPhi "
            "FROM vw_DangKySinhVien "
            "WHERE MaSV = ? AND MaHK = ? "
            "ORDER BY NgayDk DESC",
            (ma_sv, ma_hk),
        )
        return [
            {
                "MaDK"      : r.MaDK,
                "MaLHP"     : r.MaLHP,
                "MaHP"      : r.MaHP,
                "TenHP"     : r.TenHP,
                "SoTinChi"  : r.SoTinChi,
                "TrangThai" : r.TrangThai or "",
                "LoaiDangKy": r.LoaiDangKy or "",
                "NgayDk"    : str(r.NgayDk) if r.NgayDk else "",
                "HocPhi"    : int(r.HocPhi) if r.HocPhi else 0,
            }
            for r in rows
        ]

    @staticmethod
    def kiem_tra_trung_lich(ma_sv: str, ma_lhp: str) -> bool:
        """
        Kiểm tra lớp HP có bị trùng lịch với lớp SV đã ĐK không.
        Trả về True nếu BỊ TRÙNG.
        """
        try:
            rows = execute_query(
                "SELECT dbo.fn_KiemTraTrungLich(?, ?) AS KQ", (ma_sv, ma_lhp)
            )
            return bool(rows and rows[0].KQ == 1)
        except Exception:
            return False

    @staticmethod
    def get_thong_ke(ma_hk: str) -> list[dict]:
        """
        Lấy thống kê đăng ký theo lớp HP trong 1 HK (dành cho Admin).

        Returns: list[{
            "MaLHP", "MaHP", "TenHP", "SiSoToiDa",
            "SoLuongDangKy", "SoChoConLai", "PhanTramDaDangKy"
        }]
        """
        rows = execute_query(
            "SELECT MaLHP, MaHP, TenHP, SiSoToiDa, "
            "SoLuongDangKy, SoChoConLai, PhanTramDaDangKy "
            "FROM vw_ThongKeDangKy "
            "WHERE MaHK = ? "
            "ORDER BY MaHP, MaLHP",
            (ma_hk,),
        )
        return [
            {
                "MaLHP"            : r.MaLHP,
                "MaHP"             : r.MaHP,
                "TenHP"            : r.TenHP,
                "SiSoToiDa"        : r.SiSoToiDa,
                "SoLuongDangKy"    : r.SoLuongDangKy,
                "SoChoConLai"      : r.SoChoConLai,
                "PhanTramDaDangKy" : float(r.PhanTramDaDangKy or 0),
            }
            for r in rows
        ]

    @staticmethod
    def get_ds_sv_theo_lop(ma_lhp: str) -> list[dict]:
        """
        Lấy danh sách sinh viên đã đăng ký vào 1 lớp HP (Admin xem).

        Returns: list[{
            "MaDK", "MaSV", "TenSinhVien", "TrangThai", "LoaiDangKy", "NgayDk"
        }]
        """
        rows = execute_query(
            "SELECT MaDK, MaSV, TenSinhVien, TrangThai, LoaiDangKy, NgayDk "
            "FROM vw_DangKySinhVien "
            "WHERE MaLHP = ? AND TrangThai != N'DaHuy' "
            "ORDER BY NgayDk",
            (ma_lhp,),
        )
        return [
            {
                "MaDK"       : r.MaDK,
                "MaSV"       : r.MaSV,
                "TenSinhVien": r.TenSinhVien or "",
                "TrangThai"  : r.TrangThai or "",
                "LoaiDangKy" : r.LoaiDangKy or "",
                "NgayDk"     : str(r.NgayDk) if r.NgayDk else "",
            }
            for r in rows
        ]
