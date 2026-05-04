import os
import sys
from dotenv import load_dotenv

if getattr(sys, "frozen", False):
    """Tìm đường dẫn gốc cho file .exe"""
    _BASE_DIR = os.path.dirname(sys.executable)
else:
    _BASE_DIR = os.path.dirname(os.path.abspath(__file__))

load_dotenv(os.path.join(_BASE_DIR, ".env"))

# set database  
DB_CONFIG = {
    "driver":   os.getenv("driver",   "{ODBC Driver 18 for SQL Server}"),
    "server":   os.getenv("server",   r"DATER\SQLEXPRESS"),
    "database": os.getenv("database", "HeThongQuanLySinhVienDangKyHocPhanTinChi"),
    "user":     os.getenv("user",     "hqtcsdl"),
    "password": os.getenv("password", "123456"),
}
