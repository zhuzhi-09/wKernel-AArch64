# Builds target\release\wkernel.exe. Needs in PATH: git and cargo (Rust for x86_64-pc-windows-msvc); and the C++ build tools
# of Visual Studio 2022 with a Windows SDK and its CMake (which comes with Ninja).
#   build.ps1                     finds the build tools with vswhere, or takes the environment of a developer prompt
#   build.ps1 test                runs the unit tests
#   $env:WK_MSVC, $env:WK_WINSDK  where they are if that does not find them: ...\VC\Tools\MSVC\<version>, ...\Windows Kits\10
#   $env:CARGO_BUILD_JOBS         fewer compilers at once, for a machine with little memory
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$deps = Join-Path $here 'deps'
New-Item -ItemType Directory -Force $deps | Out-Null

function Run($exe) {
    & $exe @args
    if ($LASTEXITCODE -ne 0) { throw "$exe failed ($LASTEXITCODE)" }
}

# ---- The compiler ----
if ($env:WK_MSVC) {
    $kits = if ($env:WK_WINSDK) { $env:WK_WINSDK } else { "${env:ProgramFiles(x86)}\Windows Kits\10" }
    $v = Get-ChildItem "$kits\Include" -Directory | Where-Object { Test-Path "$($_.FullName)\um\Windows.h" } | Sort-Object { [version]$_.Name } | Select-Object -Last 1 -ExpandProperty Name
    if (!$v) { throw "no Windows SDK in $kits; set WK_WINSDK" }
    $env:INCLUDE = "$env:WK_MSVC\include;$kits\Include\$v\ucrt;$kits\Include\$v\shared;$kits\Include\$v\um"
    $env:LIB = "$env:WK_MSVC\lib\x64;$kits\Lib\$v\ucrt\x64;$kits\Lib\$v\um\x64"
    $env:PATH = "$env:WK_MSVC\..\..\..\..\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin;$env:WK_MSVC\..\..\..\..\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja;$env:WK_MSVC\bin\HostX64\x64;$kits\bin\$v\x64;$env:PATH"
} elseif (!($env:VSCMD_ARG_TGT_ARCH -eq 'x64' -and (Get-Command cl.exe -ErrorAction SilentlyContinue))) {
    $where = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    $vs = if (Test-Path $where) { & $where -products * -latest -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath }
    if (!$vs) { throw 'No C++ build tools found. Install "Desktop development with C++" of the Visual Studio 2022 Build Tools, or set WK_MSVC and WK_WINSDK.' }
    cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && set" | ForEach-Object { $n, $x = $_ -split '=', 2; if ($n -in 'INCLUDE', 'LIB', 'LIBPATH', 'PATH') { Set-Item "env:$n" $x } }
}

foreach ($p in 'cargo', 'cmake', 'ninja') { if (!(Get-Command $p -CommandType Application -ErrorAction SilentlyContinue)) { throw "$p is not in PATH. Rust: https://rustup.rs; CMake and Ninja: a component of the Visual Studio build tools." } }

function Get-Net { # git over the network, which fails now and then
    for ($i = 1; $i -le 4; $i++) { & git @args; if ($LASTEXITCODE -eq 0) { return }; Start-Sleep ($i * 3) }
    throw "git $args failed; run this again when the network is there"
}

# ---- The sources of others, at fixed commits ----
function Fetch([string]$name, [string]$url, [string]$commit) { # true: it is new
    $to = Join-Path $deps $name
    if (Test-Path "$to\.fetched") { return $false }
    Run git init -q $to
    Get-Net -C $to fetch -q --depth 1 $url $commit
    Run git -C $to -c core.autocrlf=false checkout -q -f FETCH_HEAD
    $true
}
# dynarmic translates arm64 code to x86_64. The other submodules it has are for its tests and for arm64 and RISC-V hosts.
if (Fetch 'dynarmic' 'https://github.com/azahar-emu/dynarmic.git' 'a46601580d5512d324104f985b5f0209dc980ddc') {
    Get-Net -C "$deps\dynarmic" -c core.autocrlf=false submodule update -q --init --depth 1 externals/fmt externals/mcl externals/robin-map externals/xbyak externals/zycore externals/zydis
    foreach ($p in Get-ChildItem "$here\dynarmic\patches" -Filter *.patch | Sort-Object Name) { Run git -C "$deps\dynarmic" apply --ignore-whitespace $p.FullName }
    Set-Content "$deps\dynarmic\.fetched" 'with the patches'
}
if (Fetch 'boost' 'https://github.com/azahar-emu/ext-boost.git' '6a85c3100499e886e11c87a5c2109eedacea0a61') { Set-Content "$deps\boost\.fetched" 'yes' }
$env:WK_DYNARMIC = "$deps\dynarmic"
$env:WK_BOOST = "$deps\boost"

Push-Location $here
$ErrorActionPreference = 'Continue' # cargo says how far it is on stderr, which is no error
try {
    if ($args.Count -and $args[0] -eq 'test') { cargo test --release --locked @($args | Select-Object -Skip 1) } else { cargo build --release --locked @args }
    if ($LASTEXITCODE -ne 0) { throw "cargo failed ($LASTEXITCODE)" }
} finally { Pop-Location }
Write-Host "built: $here\target\release\wkernel.exe"
