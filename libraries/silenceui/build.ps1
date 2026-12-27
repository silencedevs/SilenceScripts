# Updates the file list in loader.luau. Run before committing changes to SilenceUI:
#   powershell -ExecutionPolicy Bypass -File libraries/silenceui/build.ps1
$root = $PSScriptRoot
$sha = [Security.Cryptography.SHA1]::Create()
$names = @('silenceui.luau', 'icons.luau') + @(Get-ChildItem "$root\assets" -Filter *.png | Sort-Object Name | ForEach-Object { "assets/$($_.Name)" })
$lines = foreach ($name in $names) {
    $bytes = [IO.File]::ReadAllBytes("$root\$($name.Replace('/', '\'))")
    if ($name.EndsWith('.luau')) {
        # Git stores text with LF, so that is what GitHub serves.
        $text = [Text.Encoding]::UTF8.GetString($bytes).Replace("`r`n", "`n")
        $bytes = (New-Object Text.UTF8Encoding $false).GetBytes($text)
    }
    $hash = -join ($sha.ComputeHash($bytes)[0..4] | ForEach-Object { $_.ToString('x2') })
    "    [`"$name`"] = {`"$hash`", $($bytes.Length)},"
}
$path = "$root\loader.luau"
$loader = [IO.File]::ReadAllText($path).Replace("`r`n", "`n")
$pattern = '(?s)(    -- files:start\n).*?(    -- files:end)'
$list = ($lines -join "`n") + "`n"
$loader = [regex]::Replace($loader, $pattern, { param($m) $m.Groups[1].Value + $list + $m.Groups[2].Value })
[IO.File]::WriteAllText($path, $loader, (New-Object Text.UTF8Encoding $false))
Write-Output "loader.luau lists $($names.Count) files."
