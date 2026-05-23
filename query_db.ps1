$source = @"
using System;
using System.Runtime.InteropServices;
using System.Text;

public class WinSQLite {
    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_open", CallingConvention = CallingConvention.Cdecl)]
    public static extern int Open([MarshalAs(UnmanagedType.LPStr)] string filename, out IntPtr db);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_close", CallingConvention = CallingConvention.Cdecl)]
    public static extern int Close(IntPtr db);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_prepare_v2", CallingConvention = CallingConvention.Cdecl)]
    public static extern int Prepare(IntPtr db, [MarshalAs(UnmanagedType.LPStr)] string zSql, int nByte, out IntPtr ppStmt, IntPtr pzTail);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_step", CallingConvention = CallingConvention.Cdecl)]
    public static extern int Step(IntPtr pStmt);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_column_int", CallingConvention = CallingConvention.Cdecl)]
    public static extern int ColumnInt(IntPtr pStmt, int iCol);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_column_text", CallingConvention = CallingConvention.Cdecl)]
    public static extern IntPtr ColumnText(IntPtr pStmt, int iCol);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_finalize", CallingConvention = CallingConvention.Cdecl)]
    public static extern int Finalize(IntPtr pStmt);
}
"@

try {
    Add-Type -TypeDefinition $source -ErrorAction SilentlyContinue
} catch {}

$dbPath = "C:\Users\Windows 11\.gemini\antigravity\conversations\f65cacea-c4e6-4be6-ae61-1fe83297152c.db"
$db = [IntPtr]::Zero
$res = [WinSQLite]::Open($dbPath, [ref]$db)
if ($res -ne 0) {
    Write-Host "Failed to open DB: $res"
    exit
}

# Query row sizes
$sql = "SELECT idx, length(step_payload) FROM steps;"
$stmt = [IntPtr]::Zero
$res = [WinSQLite]::Prepare($db, $sql, -1, [ref]$stmt, [IntPtr]::Zero)
if ($res -eq 0) {
    while ([WinSQLite]::Step($stmt) -eq 100) { # SQLITE_ROW = 100
        $idx = [WinSQLite]::ColumnInt($stmt, 0)
        $len = [WinSQLite]::ColumnInt($stmt, 1)
        Write-Host "Row: $idx, Payload Length: $len"
    }
    [WinSQLite]::Finalize($stmt)
} else {
    Write-Host "Prepare failed: $res"
}

[WinSQLite]::Close($db)
