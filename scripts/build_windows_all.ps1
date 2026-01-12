Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Set-Location "$PSScriptRoot\..\godot"

Set-Location "$PSScriptRoot\..\godot"

& py -3.10 -m SCons platform=windows target=editor -j $env:NUMBER_OF_PROCESSORS
& py -3.10 -m SCons platform=windows target=template_release -j $env:NUMBER_OF_PROCESSORS
& py -3.10 -m SCons platform=windows target=template_debug -j $env:NUMBER_OF_PROCESSORS