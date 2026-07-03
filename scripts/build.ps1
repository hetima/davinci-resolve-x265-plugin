[CmdletBinding()]
param(
    [ValidateSet("Debug", "Release")]
    [string]$Configuration = "Release",

    [string]$Generator = "Visual Studio 17 2022",

    [string]$Arch = "x64",

    [switch]$SkipX265
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$X265Source = Join-Path $Root "third_party\x265\source"
$BuildRoot = Join-Path $Root "build"
$X2658Build = Join-Path $BuildRoot "x265-8bit"
$X26510Build = Join-Path $BuildRoot "x265-10bit"
$PluginBuild = Join-Path $BuildRoot "plugin"

function Invoke-CMake {
    param([string[]]$Arguments)

    & cmake @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "cmake failed: $($Arguments -join ' ')"
    }
}

function Build-X265 {
    param(
        [string]$Name,
        [string]$BuildDir,
        [bool]$HighBitDepth
    )

    $highBitDepthValue = if ($HighBitDepth) { "ON" } else { "OFF" }

    Write-Host "==> Configure x265 $Name"
    Invoke-CMake -Arguments @(
        "-S", $X265Source,
        "-B", $BuildDir,
        "-G", $Generator,
        "-A", $Arch,
        "-DENABLE_SHARED=OFF",
        "-DENABLE_CLI=OFF",
        "-DSTATIC_LINK_CRT=OFF",
        "-DHIGH_BIT_DEPTH=$highBitDepthValue",
        "-DEXPORT_C_API=ON"
    )

    Write-Host "==> Build x265 $Name"
    Invoke-CMake -Arguments @("--build", $BuildDir, "--config", $Configuration)
}

function Find-X265Lib {
    param([string]$BuildDir)

    $candidates = @(
        (Join-Path $BuildDir "$Configuration\x265.lib"),
        (Join-Path $BuildDir "$Configuration\x265-static.lib"),
        (Join-Path $BuildDir "x265.lib"),
        (Join-Path $BuildDir "x265-static.lib")
    )

    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) {
            return (Resolve-Path $candidate).Path
        }
    }

    throw "x265 static library was not found under $BuildDir"
}

if (-not (Test-Path $X265Source)) {
    throw "x265 submodule is missing. Run: git submodule update --init --recursive"
}

if (-not $SkipX265) {
    Build-X265 -Name "8-bit" -BuildDir $X2658Build -HighBitDepth $false
    Build-X265 -Name "10-bit" -BuildDir $X26510Build -HighBitDepth $true
}

$X2658Lib = Find-X265Lib $X2658Build
$X26510Lib = Find-X265Lib $X26510Build

Write-Host "==> Configure plugins"
Invoke-CMake -Arguments @(
    "-S", $Root,
    "-B", $PluginBuild,
    "-G", $Generator,
    "-A", $Arch,
    "-DX265_8BIT_BUILD_DIR=$X2658Build",
    "-DX265_10BIT_BUILD_DIR=$X26510Build",
    "-DX265_8BIT_LIB=$X2658Lib",
    "-DX265_10BIT_LIB=$X26510Lib"
)

Write-Host "==> Build plugins"
Invoke-CMake -Arguments @("--build", $PluginBuild, "--config", $Configuration)

Write-Host "==> Done"
Write-Host "Outputs: $(Join-Path $PluginBuild "bin\$Configuration")"
