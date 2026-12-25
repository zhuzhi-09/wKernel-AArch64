# Runs the tests in the systems that tools\fetch.ps1 made; one that is not there is left out.
#   What is in C needs a clang with a static arm64 Linux libc: $env:WK_NDK, a folder of the Android NDK. Without it that is left out.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$exe = Join-Path $root 'target\release\wkernel.exe'
$log = Join-Path $env:TEMP "wkernel-test-$PID.txt"
$script:failed = 0
function Test([string]$name, [string]$rootfs, [string]$want, [string[]]$run, [int]$seconds = 90) { # want: a line that says that all is well
    $p = Start-Process $exe -ArgumentList (@('--rootfs', "`"$rootfs`"") + $run) -NoNewWindow -PassThru -RedirectStandardOutput $log -RedirectStandardError "$log.err"
    $null = $p.Handle
    if ($p.WaitForExit($seconds * 1000)) { $end = "exit $($p.ExitCode)" } else { Stop-Process -Id $p.Id -Force; $end = 'no end' }
    $l = @(Get-Content $log -Encoding UTF8) + @(Get-Content "$log.err" -Encoding UTF8)
    if ($end -ne 'no end' -and ($l -match $want) -and !($l -cmatch 'FAIL')) { Write-Host "ok      $name ($(@($l -cmatch '^\[PASS\]').Count) checks)" }
    else { $script:failed++; Write-Host "FAILED  $name ($end)"; $l | Where-Object { $_ -cnotmatch '^\[PASS\]' } | Select-Object -First 25 | ForEach-Object { "          $_" } }
}
$llvm = if ($env:WK_NDK) { Join-Path $env:WK_NDK 'toolchains\llvm\prebuilt\windows-x86_64' }
foreach ($n in 'alpine', 'ubuntu') {
    $rootfs = Join-Path $root $n
    if (!(Test-Path (Join-Path $rootfs 'etc'))) { Write-Host "left out: $n (tools\fetch.ps1 $n)"; continue }
    Copy-Item (Join-Path $PSScriptRoot 'shell-test.sh') (Join-Path $rootfs 'tmp\shell-test.sh') -Force
    Test "${n}: shell, processes, files" $rootfs 'ALL SHELL TESTS PASSED' '/bin/sh', '/tmp/shell-test.sh'
    Remove-Item (Join-Path $rootfs 'tmp\shell-test.sh')
    if ($llvm -and (Test-Path "$llvm\bin\clang.exe")) {
        $bin = Join-Path $rootfs 'tmp\test-net-mmap'
        & "$llvm\bin\clang.exe" --target=aarch64-linux-android30 "--sysroot=$llvm\sysroot" -O1 -static -o $bin (Join-Path $PSScriptRoot 'test-net-mmap.c')
        if ($LASTEXITCODE) { throw "clang failed ($LASTEXITCODE)" }
        Test "${n}: sockets and mapped files" $rootfs 'ALL GUEST TESTS PASSED' '/tmp/test-net-mmap'
        Remove-Item $bin
    }
}
if (!$llvm) { Write-Host 'left out: the test in C (WK_NDK is not set)' }
Remove-Item $log, "$log.err" -ErrorAction SilentlyContinue
if ($script:failed) { Write-Host "$($script:failed) FAILED"; exit 1 }
Write-Host 'ALL TESTS PASSED'
