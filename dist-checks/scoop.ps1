$ErrorActionPreference='Stop'
$env:SCOOP = "$env:RUNNER_TEMP\scoop"
$env:XDG_CONFIG_HOME = "$env:RUNNER_TEMP\scoop-config"
New-Item -ItemType Directory -Force -Path "$env:SCOOP\shims", "$env:SCOOP\buckets", $env:XDG_CONFIG_HOME | Out-Null
$env:Path = "$env:SCOOP\shims;$env:Path"
$localBucket = "$env:RUNNER_TEMP\local-bucket"
$scoop = "$env:SCOOP\apps\scoop\current\bin\scoop.ps1"
$arch = [Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLowerInvariant()
function Require-CLI($app, $version) {
    $exe = if ($version -eq '1.9.1') { "$app\pebrel.exe" } else { "$app\pebrel.com" }
    $cli = & $exe --version | Out-String
    if (-not $cli.Contains($version)) { throw "console shim: $cli" }
    if ((Get-Content "$app\pebrel-distribution" -Raw) -cne "scoop`n") { throw 'missing Scoop marker' }
    $shortcut = Join-Path ([Environment]::GetFolderPath('Programs')) 'Scoop Apps\Pebrel.lnk'
    if (!(Test-Path $shortcut)) { throw "No shortcut at $shortcut" }
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcut)
    if ($link.Arguments -ne '--gpui' -or !(Test-Path $link.TargetPath)) { throw 'Broken shortcut' }
    $reported = & pebrel --version | Out-String
    if ($version -ne '1.9.1' -and !$reported.Contains($version)) { throw "Scoop shim: $reported" }
    Write-Host "$arch $cli"
}
git clone -q --filter=blob:none https://github.com/ScoopInstaller/Scoop.git "$env:SCOOP\apps\scoop\current"
git -C "$env:SCOOP\apps\scoop\current" checkout -q fdd8f6a77e42e9650a53b0a6f033b92f263e6dc5
if ($LASTEXITCODE) {throw 'Could not pin Scoop'}
& $scoop config last_update (Get-Date -Format o)
& $scoop config aria2-enabled false
& $scoop config no_junction false
& $scoop config use_external_7zip true
git clone -q https://github.com/Kuddev/scoop-bucket $localBucket
git -C $localBucket switch -c acceptance 62b5631c0779cf2219dfe44edb17b6e3e4227052
git clone -q --no-local $localBucket "$env:SCOOP\buckets\acceptance"
if ($LASTEXITCODE) {throw 'Staging the isolated bucket failed'}
& $scoop install acceptance/pebrel
$app = "$env:SCOOP\apps\pebrel\current"
Require-CLI $app '1.9.1'
$settings=Join-Path $env:APPDATA 'Pebrel\scoop-test.local'
New-Item -Force -Path $settings -ItemType File -Value 'keep me' | Out-Null
Copy-Item "$PSScriptRoot\pebrel.json" "$localBucket\bucket\pebrel.json" -Force
git -C $localBucket -c user.name=QA -c user.email=qa@example.invalid commit -am 'Use current release'
git -C "$env:SCOOP\buckets\acceptance" pull --ff-only
if ($LASTEXITCODE) {throw 'Could not update test bucket'}
$running = Start-Process "$app\pebrel.exe" -ArgumentList '--gpui' -PassThru
try {
    Start-Sleep -Seconds 4
    if ($running.HasExited) {throw 'The test app exited early'}
    & $scoop update pebrel
    if ($running.HasExited) {throw 'The running app was terminated'}
    Require-CLI $app '1.9.1'
} finally {
    if (!$running.HasExited) {Stop-Process -Id $running.Id -Force; $running.WaitForExit()}
}
& $scoop update pebrel
Require-CLI $app '2.7.2'
foreach ($file in 'pebrel.exe','pebrel.com','runtime\OpenConsole.exe','runtime\conpty.dll','runtime\pebrel-hook.exe') {
    $bytes=[IO.File]::ReadAllBytes("$app\$file")
    $machine=[BitConverter]::ToUInt16($bytes,4+[BitConverter]::ToInt32($bytes,60))
    $expected=if ($arch -eq 'arm64') {0xaa64} else {0x8664}
    if ($machine -ne $expected) {throw "$file architecture differs"}
}
& $scoop uninstall pebrel
if ((Test-Path $app) -or (Get-Content $settings -Raw) -ne 'keep me') {throw 'Upgrade uninstall'}
& $scoop install acceptance/pebrel
Require-CLI $app '2.7.2'
& $scoop uninstall pebrel
if ((Test-Path $app) -or (Get-Content $settings -Raw) -ne 'keep me') {throw 'Clean uninstall'}
