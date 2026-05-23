$source = @"
using System;
using System.Runtime.InteropServices;
using System.IO;

public class WinSQLite {
    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_open", CallingConvention = CallingConvention.Cdecl)]
    public static extern int Open([MarshalAs(UnmanagedType.LPStr)] string filename, out IntPtr db);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_close", CallingConvention = CallingConvention.Cdecl)]
    public static extern int Close(IntPtr db);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_prepare_v2", CallingConvention = CallingConvention.Cdecl)]
    public static extern int Prepare(IntPtr db, [MarshalAs(UnmanagedType.LPStr)] string zSql, int nByte, out IntPtr ppStmt, IntPtr pzTail);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_step", CallingConvention = CallingConvention.Cdecl)]
    public static extern int Step(IntPtr pStmt);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_column_blob", CallingConvention = CallingConvention.Cdecl)]
    public static extern IntPtr ColumnBlob(IntPtr pStmt, int iCol);

    [DllImport("winsqlite3.dll", EntryPoint = "sqlite3_column_bytes", CallingConvention = CallingConvention.Cdecl)]
    public static extern int ColumnBytes(IntPtr pStmt, int iCol);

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

# Fetch Row 0 and Row 4 blobs
foreach ($idx in @(0, 4)) {
    $sql = "SELECT step_payload FROM steps WHERE idx = $idx;"
    $stmt = [IntPtr]::Zero
    $res = [WinSQLite]::Prepare($db, $sql, -1, [ref]$stmt, [IntPtr]::Zero)
    if ($res -eq 0) {
        if ([WinSQLite]::Step($stmt) -eq 100) { # SQLITE_ROW
            $ptr = [WinSQLite]::ColumnBlob($stmt, 0)
            $len = [WinSQLite]::ColumnBytes($stmt, 0)
            if ($ptr -ne [IntPtr]::Zero -and $len -gt 0) {
                $bytes = New-Object byte[] $len
                [System.Runtime.InteropServices.Marshal]::Copy($ptr, $bytes, 0, $len)
                $outPath = "C:\Users\Windows 11\.gemini\antigravity\scratch\payload_$idx.bin"
                [System.IO.File]::WriteAllBytes($outPath, $bytes)
                Write-Host "Wrote row $idx blob to $outPath ($len bytes)"
            } else {
                Write-Host "Row $idx blob is empty or null"
            }
        } else {
            Write-Host "Row $idx not found"
        }
        [WinSQLite]::Finalize($stmt)
    } else {
        Write-Host "Prepare failed for row $($idx): $res"
    }
}

[WinSQLite]::Close($db)
