param(
    [switch]$DebugBuild
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$localTools = if ($env:LAQEITAHA_TOOLCHAIN_HOME) { $env:LAQEITAHA_TOOLCHAIN_HOME } else { Join-Path (Split-Path $projectRoot -Parent) '.tooling' }
$localFlutter = Join-Path $localTools 'flutter/bin/flutter.bat'
$flutterCommand = Get-Command flutter -ErrorAction SilentlyContinue
if ($flutterCommand) { $flutterExecutable = $flutterCommand.Source }
elseif (Test-Path -LiteralPath $localFlutter) { $flutterExecutable = $localFlutter }
else { throw 'Install Flutter 3.50.1+ or add it to PATH.' }

$localEnvironment = Join-Path $localTools 'android-build-env.json'
if (Test-Path -LiteralPath $localEnvironment) {
    $buildEnvironment = Get-Content -LiteralPath $localEnvironment | ConvertFrom-Json
    $env:JAVA_HOME = $buildEnvironment.java
    $env:ANDROID_HOME = $buildEnvironment.sdk
    $env:ANDROID_SDK_ROOT = $buildEnvironment.sdk
    $env:PATH = "$($buildEnvironment.java)\bin;$env:PATH"
}

$buildArguments = @('build', 'apk', '--target-platform', 'android-arm64', '--split-per-abi')
if ($DebugBuild) { $buildArguments += '--debug'; $variant = 'debug' }
else { $buildArguments += '--release'; $variant = 'release' }
Push-Location $projectRoot
function Invoke-FlutterChecked {
    param([string[]]$NativeArguments)
    $previousPreference = $ErrorActionPreference
    try {
        # Windows PowerShell treats native stderr warnings as error records.
        # Judge Flutter by its exit code while retaining every diagnostic line.
        $ErrorActionPreference = 'Continue'
        & $flutterExecutable @NativeArguments 2>&1 | ForEach-Object { Write-Output ($_.ToString()) }
        $nativeExitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $previousPreference
    }
    if ($nativeExitCode -ne 0) { throw "Flutter failed with exit code $nativeExitCode." }
}
try {
    Invoke-FlutterChecked -NativeArguments @('pub', 'get')
    Invoke-FlutterChecked -NativeArguments $buildArguments
    $outputDirectory = Join-Path $projectRoot 'artifacts'
    New-Item -ItemType Directory -Force -Path $outputDirectory | Out-Null
    $source = Join-Path $projectRoot "build/app/outputs/flutter-apk/app-arm64-v8a-$variant.apk"
    $destination = Join-Path $outputDirectory "laqeitaha-arm64-$variant.apk"
    Copy-Item -LiteralPath $source -Destination $destination
    $digest = (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash.ToLowerInvariant()
    "$digest  $(Split-Path $destination -Leaf)" | Set-Content -LiteralPath (Join-Path $outputDirectory 'SHA256SUMS.txt') -Encoding ascii
    Write-Output "APK: $destination"
} finally {
    Pop-Location
}
