$dbPath = "C:\Users\Windows 11\.gemini\antigravity\conversations\f65cacea-c4e6-4be6-ae61-1fe83297152c.db"
if (-not (Test-Path $dbPath)) {
    Write-Error "Database not found at $dbPath"
    exit 1
}

$fileStream = New-Object System.IO.FileStream($dbPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
$binaryReader = New-Object System.IO.BinaryReader($fileStream)
$bytes = $binaryReader.ReadBytes($fileStream.Length)
$binaryReader.Close()
$fileStream.Close()

Write-Host "File size: $($bytes.Length) bytes"

$pattern = [System.Text.Encoding]::ASCII.GetBytes("Z2xURgIAAAB")
$patternLen = $pattern.Length

$indices = New-Object System.Collections.Generic.List[int]
for ($i = 0; $i -le ($bytes.Length - $patternLen); $i++) {
    $match = $true
    for ($j = 0; $j -lt $patternLen; $j++) {
        if ($bytes[$i + $j] -ne $pattern[$j]) {
            $match = $false
            break
        }
    }
    if ($match) {
        $indices.Add($i)
    }
}

Write-Host "Found $($indices.Count) occurrences of the pattern."

$validBase64Bytes = New-Object System.Collections.Generic.HashSet[byte]
for ($b = 65; $b -le 90; $b++) { [void]$validBase64Bytes.Add($b) } # A-Z
for ($b = 97; $b -le 122; $b++) { [void]$validBase64Bytes.Add($b) } # a-z
for ($b = 48; $b -le 57; $b++) { [void]$validBase64Bytes.Add($b) } # 0-9
[void]$validBase64Bytes.Add(43) # +
[void]$validBase64Bytes.Add(47) # /
[void]$validBase64Bytes.Add(61) # =
[void]$validBase64Bytes.Add(10) # \n
[void]$validBase64Bytes.Add(13) # \r
[void]$validBase64Bytes.Add(32) # space

for ($idx = 0; $idx -lt $indices.Count; $idx++) {
    $foundIdx = $indices[$idx]
    $currIdx = $foundIdx
    $len = 0
    while ($currIdx -lt $bytes.Length) {
        $b = $bytes[$currIdx]
        if ($validBase64Bytes.Contains($b)) {
            $len++
            $currIdx++
        } else {
            break
        }
    }
    Write-Host "Occurrence $idx at $($foundIdx): length $len"
}
