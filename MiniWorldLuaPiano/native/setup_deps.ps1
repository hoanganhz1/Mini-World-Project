$ErrorActionPreference = "Stop"
$tp = Join-Path $PSScriptRoot "third_party"
New-Item -ItemType Directory -Force $tp | Out-Null

function Get-RepoZip($url, $destName) {
    $zip = Join-Path $tp "$destName.zip"
    $dest = Join-Path $tp $destName
    if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
    Write-Host "Dang tai $destName..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
    $tmp = Join-Path $tp "_tmp_$destName"
    if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
    Expand-Archive -Path $zip -DestinationPath $tmp -Force
    $inner = Get-ChildItem $tmp -Directory | Select-Object -First 1
    Move-Item $inner.FullName $dest
    Remove-Item -Recurse -Force $tmp, $zip
    Write-Host "OK: $dest" -ForegroundColor Green
}

Get-RepoZip "https://github.com/ocornut/imgui/archive/refs/tags/v1.91.5.zip" "imgui"
Get-RepoZip "https://github.com/TsudaKageyu/minhook/archive/refs/tags/v1.3.3.zip" "minhook"