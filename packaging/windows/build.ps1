# Runs on the Windows build machine (copied to C:\Build\build.ps1 by
# build-windows.sh). Updates both repos from the bundles in C:\Build\bundles,
# then configures (first run only), builds and installs the Windows server into
# C:\Build\install.
param([switch]$Reconfigure)
$ErrorActionPreference = 'Stop'

$vs    = 'C:\Program Files\Microsoft Visual Studio\18\Community'
$git   = "$vs\Common7\IDE\CommonExtensions\Microsoft\TeamFoundation\Team Explorer\Git\cmd\git.exe"
$cmake = "$vs\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
$src   = 'C:\Build\mangos-classic'
$bots  = "$src\src\modules\PlayerBots"
$build = 'C:\Build\build'
$inst  = 'C:\Build\install'
$env:BOOST_ROOT = 'C:\local\boost_1_92_0'
# CMake fetches zlib and others with git, and stamps the revision from it
$env:PATH = "$(Split-Path $git);$env:PATH"

function Invoke-Checked([string]$exe, [string[]]$argList) {
    & $exe @argList
    if ($LASTEXITCODE -ne 0) { throw "$(Split-Path $exe -Leaf) $($argList -join ' ') failed with exit code $LASTEXITCODE" }
}

# the copies here only mirror the Linux checkout, so a rewritten branch just resets them
foreach ($pair in @(@($src, 'core'), @($bots, 'bots'))) {
    $bundle = "C:\Build\bundles\$($pair[1]).bundle"
    if (-not (Test-Path "$($pair[0])\.git")) { Invoke-Checked $git @('init', '-q', $pair[0]) }
    if (Test-Path $bundle) {
        Invoke-Checked $git @('-C', $pair[0], 'fetch', '-q', $bundle, 'HEAD')
        Invoke-Checked $git @('-C', $pair[0], 'reset', '-q', '--hard', 'FETCH_HEAD')
        Remove-Item $bundle      # consumed: a stale bundle must never rewind the next build
    }
    & $git -C $pair[0] log --oneline -1
}

if ($Reconfigure -or -not (Test-Path "$build\CMakeCache.txt")) {
    # same options as the Linux build dir; PlayerBots from the local clone, never re-fetched
    Invoke-Checked $cmake @('-S', $src, '-B', $build, '-A', 'x64',
        "-DCMAKE_INSTALL_PREFIX=$inst",
        '-DBUILD_GAME_SERVER=ON', '-DBUILD_LOGIN_SERVER=ON', '-DBUILD_EXTRACTORS=ON',
        '-DBUILD_SCRIPTDEV=ON', '-DBUILD_PLAYERBOTS=ON', '-DBUILD_AHBOT=ON',
        '-DBUILD_METRICS=ON', '-DPCH=ON',
        "-DFETCHCONTENT_SOURCE_DIR_PLAYERBOTS=$bots",
        "-DBoost_DIR=$env:BOOST_ROOT\stage\x64\lib\cmake\Boost-1.92.0")
}

Invoke-Checked $cmake @('--build', $build, '--config', 'Release', '--parallel')
Invoke-Checked $cmake @('--install', $build, '--config', 'Release')

# The Visual C++ runtime, app-local: every runtime DLL that an installed .exe or
# .dll imports is copied next to it (tools\ too), so the package runs without
# the VC++ Redistributable. Microsoft allows this for the files in the
# redistributable folder (see redist.txt in the VS install). The newest
# redistributable is used: the runtime is backward compatible with older
# toolsets, never forward.
$crt = Get-ChildItem "$vs\VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT" -Directory |
    Sort-Object { [version]($_.FullName -replace '.*\\MSVC\\([\d.]+)\\.*', '$1') } | Select-Object -Last 1
if (-not $crt) { throw "no VC++ redistributable folder under $vs\VC\Redist\MSVC" }
$dumpbin = Get-ChildItem "$vs\VC\Tools\MSVC\*\bin\Hostx64\x64\dumpbin.exe" | Select-Object -Last 1
$available = @{}
Get-ChildItem $crt.FullName -Filter *.dll | ForEach-Object { $available[$_.Name.ToLower()] = $_.FullName }
foreach ($dir in @($inst, "$inst\tools")) {
    $needed = @{}
    Get-ChildItem $dir -File | Where-Object { $_.Extension -in '.exe', '.dll' } | ForEach-Object {
        & $dumpbin.FullName /nologo /dependents $_.FullName |
            ForEach-Object { $_.Trim().ToLower() } |
            Where-Object { $available.ContainsKey($_) } |
            ForEach-Object { $needed[$_] = $true }
    }
    foreach ($dll in $needed.Keys) { Copy-Item $available[$dll] $dir -Force }
    "VC++ runtime into ${dir}: $(($needed.Keys | Sort-Object) -join ', ') (from $($crt.FullName))"
}
'BUILD OK'
