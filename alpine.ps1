# Alpine Linux 3.25 (arm64) in this console. The first time it builds the program and downloads the system.
#   .\alpine.ps1                       interactive shell
#   .\alpine.ps1 /bin/sh -c "ls /"     runs a command
$ErrorActionPreference = 'Stop'
$exe = Join-Path $PSScriptRoot 'target\release\wkernel.exe'
$rootfs = Join-Path $PSScriptRoot 'alpine'
if (-not (Test-Path -LiteralPath $exe)) { & (Join-Path $PSScriptRoot 'build.ps1') }
if (-not (Test-Path -LiteralPath (Join-Path $rootfs 'etc'))) { & (Join-Path $PSScriptRoot 'tools\fetch.ps1') alpine }
$dns = Join-Path $rootfs 'etc\resolv.conf' # names are asked for where Windows asks
if (!(Test-Path -LiteralPath $dns) -or !(Get-Item -LiteralPath $dns).Length) {
    $s = @(Get-NetRoute -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue | Sort-Object { $_.RouteMetric + $_.InterfaceMetric } | ForEach-Object { (Get-DnsClientServerAddress -InterfaceIndex $_.InterfaceIndex -AddressFamily IPv4).ServerAddresses } | Select-Object -Unique -First 3)
    [IO.File]::WriteAllText($dns, (($s | ForEach-Object { "nameserver $_" }) -join "`n") + "`n")
}
$run = if ($args.Count) { $args } else { '/bin/sh', '-l' }
& $exe --rootfs $rootfs @run
exit $LASTEXITCODE
