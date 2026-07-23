#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
GODOT_DIR="$(cd "$SCRIPT_DIR/../godot" && pwd)"
cd "$GODOT_DIR"

get_godot_version() {
	local major minor patch status
	major="$(sed -n 's/^major = //p' version.py)"
	minor="$(sed -n 's/^minor = //p' version.py)"
	patch="$(sed -n 's/^patch = //p' version.py)"
	status="$(sed -n 's/^status = "\(.*\)"/\1/p' version.py)"
	printf '%s.%s.%s-%s' "$major" "$minor" "$patch" "$status"
}

get_versioned_build_dir() {
	local version="$1"
	local builds_root="$SCRIPT_DIR/../builds"
	local dest="$builds_root/$version"
	mkdir -p "$builds_root"
	if [[ -e "$dest" ]]; then
		dest="$builds_root/${version}-$(date +%Y%m%d-%H%M%S)"
	fi
	mkdir -p "$dest"
	printf '%s' "$dest"
}

version="$(get_godot_version)"
echo "Building Godot ${version} (linuxbsd)..."

scons platform=linuxbsd target=editor -j"$(nproc)"
scons platform=linuxbsd target=template_release -j"$(nproc)"
scons platform=linuxbsd target=template_debug -j"$(nproc)"

cp modules/godotsteam/sdk/redistributable_bin/linux64/libsteam_api.so bin/

out_dir="$(get_versioned_build_dir "$version")"
shopt -s nullglob
for path in bin/godot.linuxbsd* bin/steam_api* bin/libsteam_api*; do
	cp -a "$path" "$out_dir/"
done

echo "Build complete. Artifacts copied to: $out_dir"
