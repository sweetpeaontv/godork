#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/../godot"

# Editor
scons platform=linuxbsd target=editor -j"$(nproc)"

# Export templates
scons platform=linuxbsd target=template_release -j"$(nproc)"
scons platform=linuxbsd target=template_debug -j"$(nproc)"