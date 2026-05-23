import sqlite3

db_path = r"C:\Users\Windows 11\.gemini\antigravity\conversations\f65cacea-c4e6-4be6-ae61-1fe83297152c.db"
conn = sqlite3.connect(db_path)
cursor = conn.cursor()

# Get table names
cursor.execute("SELECT name FROM sqlite_master WHERE type='table';")
tables = cursor.fetchall()
print("Tables:", tables)

for table in tables:
    table_name = table[0]
    print(f"\nColumns in {table_name}:")
    cursor.execute(f"PRAGMA table_info({table_name});")
    print(cursor.fetchall())

conn.close()
