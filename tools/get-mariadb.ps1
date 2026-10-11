# Download portable MariaDB for Windows into database\mariadb, checked against
# a pinned SHA-256. Run by "1 - Setup database.bat"; MariaDB is not shipped in
# the package itself.
param([string]$Dest = (Join-Path $PSScriptRoot 'mariadb'))
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'      # the progress bar makes downloads crawl

$ver    = '12.3.2'
$zip    = "mariadb-$ver-winx64.zip"
$sha256 = '67347c129eb9c5923d002ea34fbfa27c60eb95d36dd73b85af2651cdeceecac5'
$url    = "https://archive.mariadb.org/mariadb-$ver/winx64-packages/$zip"

if (Test-Path (Join-Path $Dest 'bin\mariadbd.exe')) { "MariaDB is already in $Dest."; exit 0 }

$tmp = Join-Path ([IO.Path]::GetTempPath()) $zip
if (-not (Test-Path $tmp)) {
    "Downloading MariaDB $ver (about 100 MB)..."
    Invoke-WebRequest -Uri $url -OutFile "$tmp.part" -UseBasicParsing
    Move-Item "$tmp.part" $tmp
}
$have = (Get-FileHash $tmp -Algorithm SHA256).Hash.ToLower()
if ($have -ne $sha256) {
    Remove-Item $tmp
    throw "SHA-256 mismatch for $zip (got $have); the download was deleted, try again."
}
"Unpacking..."
$unpack = Join-Path (Split-Path $Dest) '.unpack'
if (Test-Path $unpack) { Remove-Item -Recurse -Force $unpack }
Expand-Archive $tmp -DestinationPath $unpack
Move-Item (Join-Path $unpack "mariadb-$ver-winx64") $Dest
Remove-Item -Recurse -Force $unpack
Remove-Item $tmp
"MariaDB $ver is in $Dest."
