$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $ProjectRoot

uv sync --group build
uv run --group build pyinstaller --noconfirm --clean video_down.spec
if ($LASTEXITCODE -ne 0) {
    throw "PyInstaller 构建失败，退出代码：$LASTEXITCODE"
}

$Iscc = (Get-Command ISCC.exe -ErrorAction SilentlyContinue).Source
if (-not $Iscc) {
    $Candidates = @(
        "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe",
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 6\ISCC.exe"
    )
    $Iscc = $Candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $Iscc) {
    throw "未找到 Inno Setup 6。请先安装：https://jrsoftware.org/isdl.php"
}

& $Iscc "installer\video_down.iss"
if ($LASTEXITCODE -ne 0) {
    throw "Inno Setup 构建失败，退出代码：$LASTEXITCODE"
}
Write-Host "安装包已生成：dist\installer\video_down-Setup.exe"
