Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Set-Location "$PSScriptRoot\..\godot"

# Editor
python -m SCons platform=windows target=editor -j $env:NUMBER_OF_PROCESSORS

# Export templates
python -m SCons platform=windows target=template_release -j $env:NUMBER_OF_PROCESSORS
python -m SCons platform=windows target=template_debug -j $env:NUMBER_OF_PROCESSORS