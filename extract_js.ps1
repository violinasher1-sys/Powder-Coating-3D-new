$bytes = [System.IO.File]::ReadAllBytes("C:\Users\Windows 11\.gemini\antigravity\scratch\payload_0.bin")

function Find-Pattern ($bytes, $patternString, $startIndex = 0) {
    $pattern = [System.Text.Encoding]::UTF8.GetBytes($patternString)
    $patternLen = $pattern.Length
    for ($i = $startIndex; $i -le ($bytes.Length - $patternLen); $i++) {
        $match = $true
        for ($j = 0; $j -lt $patternLen; $j++) {
            if ($bytes[$i + $j] -ne $pattern[$j]) {
                $match = $false
                break
            }
        }
        if ($match) {
            return $i
        }
    }
    return -1
}

$startMarker = "(function () {"
$idxStart = Find-Pattern $bytes $startMarker
if ($idxStart -eq -1) {
    Write-Host "Could not find start of JS block"
    exit
}

$b64Marker = "const _B64 = '"
$idxB64Start = Find-Pattern $bytes $b64Marker $idxStart
if ($idxB64Start -eq -1) {
    Write-Host "Could not find _B64 start"
    exit
}
$idxBase64ContentStart = $idxB64Start + $b64Marker.Length

$validBase64 = New-Object System.Collections.Generic.HashSet[byte]
for ($b = 65; $b -le 90; $b++) { [void]$validBase64.Add($b) } # A-Z
for ($b = 97; $b -le 122; $b++) { [void]$validBase64.Add($b) } # a-z
for ($b = 48; $b -le 57; $b++) { [void]$validBase64.Add($b) } # 0-9
[void]$validBase64.Add(43) # +
[void]$validBase64.Add(47) # /
[void]$validBase64.Add(61) # =
[void]$validBase64.Add(10)
[void]$validBase64.Add(13)
[void]$validBase64.Add(32)

$idxB64End = $idxBase64ContentStart
while ($idxB64End -lt $bytes.Length) {
    $b = $bytes[$idxB64End]
    if ($validBase64.Contains($b)) {
        $idxB64End++
    } else {
        if ($b -eq 39) { break }
        break
    }
}

Write-Host "Found base64 end at index $idxB64End"

# Find all occurrences of "})();" after base64 end
$idxSearch = $idxB64End
$occurrences = New-Object System.Collections.Generic.List[int]
while ($true) {
    $idxFound = Find-Pattern $bytes "})();" $idxSearch
    if ($idxFound -eq -1) {
        break
    }
    $occurrences.Add($idxFound)
    Write-Host "Found '})();' at index $idxFound"
    $idxSearch = $idxFound + 5
}

if ($occurrences.Count -eq 0) {
    Write-Host "No ending signatures found!"
    exit
}

# The outer IIFE is the last occurrence! Let's choose the last occurrence in the chain!
$idxEnd = $occurrences[$occurrences.Count - 1]
$idxEndBlock = $idxEnd + 5
Write-Host "Using last '})();' at index $idxEnd as end of block"

# Extract JS block
$jsBytes = New-Object byte[] ($idxEndBlock - $idxStart)
[System.Array]::Copy($bytes, $idxStart, $jsBytes, 0, $jsBytes.Length)

$jsOutPath = "C:\Users\Windows 11\.gemini\antigravity\scratch\powdercoating-3d\spray-gun-viewer.js"
[System.IO.File]::WriteAllBytes($jsOutPath, $jsBytes)
Write-Host "Successfully extracted and saved complete spray-gun-viewer.js to $jsOutPath!"
