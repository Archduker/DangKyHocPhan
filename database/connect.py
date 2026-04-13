
import pyodbc
import os
import dotenv

dotenv.load_dotenv()


conn_str = (
    f"DRIVER={os.getenv('driver')};"
    f"SERVER={r'DATER\SQLEXPRESS'};"
    f"DATABASE={os.getenv('database')};"
    f"UID={os.getenv('user')};"
    f"PWD={os.getenv('password')};"
    "Encrypt=yes;"
    "TrustServerCertificate=yes;"
)

def get_connection():
    try:
        conn = pyodbc.connect(conn_str)
        return conn
    except pyodbc.Error as e:
        print(f"Lỗi khi kết nối: {e}")
        return None

# Test thử nhanh
if __name__ == "__main__":
    connection = get_connection()
    if connection:
        print("--- Kết nối từ file connect.py thành công! ---")
        connection.close()