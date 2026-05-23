$payload0 = [System.IO.File]::ReadAllBytes("C:\Users\Windows 11\.gemini\antigravity\scratch\payload_0.bin")
$payload4 = [System.IO.File]::ReadAllBytes("C:\Users\Windows 11\.gemini\antigravity\scratch\payload_4.bin")

function Find-Pattern ($bytes, $patternString) {
    $pattern = [System.Text.Encoding]::UTF8.GetBytes($patternString)
    $patternLen = $pattern.Length
    for ($i = 0; $i -le ($bytes.Length - $patternLen); $i++) {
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

# Search for "const _B64 ="
foreach ($file in @(@("payload_0", $payload0), @("payload_4", $payload4))) {
    $name = $file[0]
    $bytes = $file[1]
    
    $idx = Find-Pattern $bytes "const _B64 ="
    if ($idx -ne -1) {
        Write-Host "Found 'const _B64 =' in $name at index $idx"
        
        # Let's extract the text surrounding it (e.g. 500 characters before, and 500 characters after)
        # We need to make sure we don't go out of bounds.
        $start = [Math]::Max(0, $idx - 200)
        $len = [Math]::Min(1000, $bytes.Length - $start)
        
        # Convert to UTF8 string
        $text = [System.Text.Encoding]::UTF8.GetString($bytes, $start, $len)
        Write-Host "Surrounding text:"
        Write-Host "============================="
        Write-Host $text
        Write-Host "============================="
    } else {
        Write-Host "Not found in $name"
    }
}
