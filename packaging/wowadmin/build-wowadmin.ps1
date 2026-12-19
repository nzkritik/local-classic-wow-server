# Windows side of build-wowadmin.sh (placeholders filled in by it). Builds
# wowadmin.exe with PyInstaller in C:\Build\wowadmin, using a portable Python
# from the nuget.org "python" package: nothing is installed on the machine.
$ErrorActionPreference = 'Stop'
$root = 'C:\Build\wowadmin'
$pyDir = "$root\python-@WIN_PY@"
$py = "$pyDir\tools\python.exe"

if (-not (Test-Path $py)) {
    "Fetching portable Python @WIN_PY@ from nuget.org..."
    Invoke-WebRequest "https://www.nuget.org/api/v2/package/python/@WIN_PY@" -OutFile "$root\python.zip" -UseBasicParsing
    Expand-Archive "$root\python.zip" $pyDir -Force
    Remove-Item "$root\python.zip"
}
function Run([string]$exe, [string[]]$a) {
    & $exe @a
    if ($LASTEXITCODE -ne 0) { throw "$exe $($a -join ' ') failed ($LASTEXITCODE)" }
}
# a fresh venv each time, so nothing from an earlier build leaks in
Remove-Item "$root\venv", "$root\src", "$root\dist", "$root\work" -Recurse -Force -ErrorAction SilentlyContinue
Run $py @('-m', 'venv', "$root\venv")
$vpy = "$root\venv\Scripts\python.exe"
Run $vpy @('-m', 'pip', 'install', '-q', '--disable-pip-version-check', '@PYINSTALLER@', '@PSUTIL@')

New-Item -ItemType Directory "$root\src" | Out-Null
Run tar.exe @('-xf', "$root\src.tar", '-C', "$root\src")
Push-Location "$root\src"
# PyInstaller logs to stderr, which Windows PowerShell 5.1 turns into a
# terminating error under 'Stop'; the exit code decides instead.
$ErrorActionPreference = 'Continue'
& $vpy -m PyInstaller --noconfirm --clean --onedir --console --name wowadmin `
    --add-data "$root\src\static:static" --distpath "$root\dist" --workpath "$root\work" `
    --specpath "$root\work" app.py *> "$root\pyinstaller.log"
$rc = $LASTEXITCODE
$ErrorActionPreference = 'Stop'
Pop-Location
if ($rc -ne 0) { Get-Content "$root\pyinstaller.log" -Tail 30; throw "PyInstaller failed ($rc)" }

$lic = "$root\dist\wowadmin\_licenses"
New-Item -ItemType Directory $lic | Out-Null
Copy-Item "$pyDir\tools\LICENSE.txt" "$lic\Python-PSF.txt"
$site = "$root\venv\Lib\site-packages"
$psl = Get-ChildItem "$site\psutil-*.dist-info" -Recurse -Filter 'LICENSE*' | Select-Object -First 1
Copy-Item $psl.FullName "$lic\psutil-BSD-3.txt"
$pil = Get-ChildItem "$site\pyinstaller-*.dist-info" -Recurse -Filter 'COPYING*' | Select-Object -First 1
Copy-Item $pil.FullName "$lic\PyInstaller-COPYING.txt"
$vers = (& $vpy -m pip list --disable-pip-version-check 2>$null | Select-String -Pattern '^(pyinstaller|psutil) ' | ForEach-Object { ($_.Line -replace '\s+', ' ').Trim() }) -join ', '
"Python @WIN_PY@ (nuget.org), $vers" | Set-Content "$root\dist\wowadmin\_versions.txt" -Encoding ascii
'WOWADMIN BUILD OK'
