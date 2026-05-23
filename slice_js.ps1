$bytes = [System.IO.File]::ReadAllBytes("C:\Users\Windows 11\.gemini\antigravity\scratch\payload_0.bin")
$jsBytes = New-Object byte[] 3426345
[System.Array]::Copy($bytes, 1115, $jsBytes, 0, 3426345)
$jsOutPath = "C:\Users\Windows 11\.gemini\antigravity\scratch\powdercoating-3d\spray-gun-viewer.js"
[System.IO.File]::WriteAllBytes($jsOutPath, $jsBytes)
Write-Host "Successfully sliced and saved single copy of spray-gun-viewer.js to $jsOutPath!"
