Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$godotDir = Resolve-Path (Join-Path $PSScriptRoot "..\godot")
Set-Location $godotDir

function Get-GodotVersion {
	$versionPy = Join-Path $godotDir "version.py"
	$vars = @{}
	Get-Content $versionPy | ForEach-Object {
		if ($_ -match '^(major|minor|patch|status)\s*=\s*"?([^"]+)"?\s*$') {
			$vars[$Matches[1]] = $Matches[2]
		}
	}
	return "{0}.{1}.{2}-{3}" -f $vars.major, $vars.minor, $vars.patch, $vars.status
}

function Get-VersionedBuildDir {
	param([string]$Version)

	$buildsRoot = Join-Path (Split-Path $godotDir -Parent) "builds"
	$dest = Join-Path $buildsRoot $Version
	if (Test-Path $dest) {
		$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
		$dest = Join-Path $buildsRoot "$Version-$stamp"
	}
	New-Item -ItemType Directory -Path $dest -Force | Out-Null
	return $dest
}

$version = Get-GodotVersion
Write-Host "Building Godot $version (windows)..."

& py -3.10 -m SCons platform=windows target=editor -j $env:NUMBER_OF_PROCESSORS
& py -3.10 -m SCons platform=windows target=template_release -j $env:NUMBER_OF_PROCESSORS
& py -3.10 -m SCons platform=windows target=template_debug -j $env:NUMBER_OF_PROCESSORS

$binDir = Join-Path $godotDir "bin"
$outDir = Get-VersionedBuildDir -Version $version

$steamDll = Join-Path $godotDir "modules\godotsteam\sdk\redistributable_bin\win64\steam_api64.dll"
Copy-Item -Path $steamDll -Destination $binDir -Force

Get-ChildItem -Path $binDir -Force | Where-Object {
	$_.Name -like "godot.windows*" -or
	$_.Name -like "steam_api*" -or
	$_.Name -like "libsteam_api*"
} | ForEach-Object {
	Copy-Item -Path $_.FullName -Destination $outDir -Recurse -Force
}

Write-Host "Build complete. Artifacts copied to: $outDir"
