#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/../godot"

# Editor
scons platform=macos target=editor -j"$(sysctl -n hw.ncpu)"

# Export templates
scons platform=macos target=template_release -j"$(sysctl -n hw.ncpu)"
scons platform=macos target=template_debug -j"$(sysctl -n hw.ncpu)"