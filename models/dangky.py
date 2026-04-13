import pyodbc
from database import get_connection # Giả định bạn có file kết nối DB

class DangKyModel:
    @staticmethod
    def register_course(student_id, class_id):
        """
        Xử lý đăng ký học phần: Gọi sp_DangKyHocPhan.
        Xử lý các case: Trùng mã, Lớp full thông qua Transaction trong SQL.
        """
        conn = get_connection()
        cursor = conn.cursor()
        
        # Tạo mã đăng ký tự động (ví dụ: SV01_LHP01)
        registration_id = f"{student_id}_{class_id}"
        
        try:
            # Giả định Procedure trả về thông báo hoặc lỗi
            # Trong SQL đã có logic check SiSo (Lớp full)
            cursor.execute("{CALL sp_DangKyHocPhan (?, ?, ?, ?, ?)}", 
                           (registration_id, student_id, class_id, 'MA_HP_SAMPLE', N'Đăng ký mới'))
            conn.commit()
            return {"status": "success", "message": "Đăng ký thành công!"}
            
        except pyodbc.IntegrityError:
            # Case ❌: Đăng ký trùng (Vi phạm Primary Key MaDK)
            return {"status": "error", "message": "Lỗi: Bạn đã đăng ký lớp học này rồi!"}
            
        except Exception as e:
            # Case ❌: Hết chỗ (Thông báo lỗi từ Raise Error trong SQL nếu có) hoặc lỗi khác
            return {"status": "error", "message": str(e)}
        finally:
            conn.close()

    @staticmethod
    def cancel_registration(registration_id):
        """
        Xử lý hủy đăng ký: Gọi sp_HuyDangKy.
        Case ✅: Hủy -> Tự động giảm số lượng (do COUNT(*) trong SQL check lại)
        """
        conn = get_connection()
        cursor = conn.cursor()
        
        try:
            cursor.execute("{CALL sp_HuyDangKy (?)}", (registration_id,))
            conn.commit()
            return {"status": "success", "message": "Hủy đăng ký thành công!"}
        except Exception as e:
            return {"status": "error", "message": str(e)}
        finally:
            conn.close()

    @staticmethod
    def get_registered_courses(student_id):
        """
        Lấy danh sách các môn đã đăng ký của sinh viên.
        """
        conn = get_connection()
        cursor = conn.cursor()
        
        query = """
            SELECT dk.MaDK, hp.TenHP, lhp.MaLHP, dk.TrangThai
            FROM DANGKYHOCPHAN dk
            JOIN LOPHP lhp ON dk.MaLHP = lhp.MaLHP
            JOIN HOCPHAN hp ON lhp.MaHP = hp.MaHP
            WHERE dk.MaSV = ?
        """
        cursor.execute(query, (student_id,))
        rows = cursor.fetchall()
        
        result = []
        for row in rows:
            result.append({
                "registration_id": row[0],
                "course_name": row[1],
                "class_id": row[2],
                "status": row[3]
            })
        
        conn.close()
        return result