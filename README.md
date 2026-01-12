# Custom Godot Engine with Physics Stepping & GodotSteam

This repository contains a custom build of Godot Engine 4.5+ with:
- **Physics Stepping PR** - Deterministic physics for better multiplayer synchronization
- **GodotSteam Module** - Full Steamworks SDK integration
- **Jolt Physics Module** - Alternative high-performance physics engine

## Download Precompiled Binaries

Go to the [Releases](../../releases) page to download precompiled engine binaries and export templates for:
- Windows (x64)
- Linux (x64)
- macOS (Universal)

## Building From Source

### Prerequisites

#### Windows
- **Visual Studio 2022** (Community Edition is free)
    - Install "Desktop development with C++" workload
    - Install "C++ MFC for latest build tools" (optional but recommended)
- **Python 3.6+**
    - Download from [python.org](https://www.python.org/downloads/)
    - Make sure to check "Add Python to PATH" during installation
- **SCons build system**
    ```powershell
    pip install scons
    ```
- **Git for Windows** (to clone with submodules)

**Optional but recommended:**
- Visual Studio Code or Visual Studio for easier development

#### Linux (Debian/Ubuntu)
```bash
# Essential build tools
sudo apt-get update
sudo apt-get install build-essential scons pkg-config git

# Required development libraries
sudo apt-get install libx11-dev libxcursor-dev libxinerama-dev \
    libgl1-mesa-dev libglu1-dev libasound2-dev libpulse-dev \
    libudev-dev libxi-dev libxrandr-dev

# Python (usually pre-installed)
sudo apt-get install python3 python3-pip
```

**For other distributions:**
- **Fedora/RHEL:** Replace `apt-get` with `dnf`, package names may vary
- **Arch:** `sudo pacman -S base-devel scons git` and equivalent lib packages

#### macOS
- **Xcode Command Line Tools**
    ```bash
    xcode-select --install
    ```
- **Python 3.6+** (usually pre-installed, or via Homebrew)
    ```bash
    brew install python@3.11
    ```
- **SCons build system**
    ```bash
    pip3 install scons
    # or via Homebrew
    brew install scons
    ```
- **Git** (included with Xcode Command Line Tools)

### Clone the Repository

**Important:** Use `--recursive` to automatically initialize and update the godot submodule:

```bash
git clone --recursive https://github.com/sweetpeaontv/godork.git
cd godork
```

If you forgot `--recursive`, initialize submodules manually:
```bash
git submodule update --init --recursive
```

### Building on Windows

#### Using the Build Script (Recommended)
```powershell
.\scripts\build_windows_all.ps1
```

This builds:
- Editor executable
- Release export template
- Debug export template

#### Manual Build
```powershell
cd godot

# Editor
python -m SCons platform=windows target=editor -j%NUMBER_OF_PROCESSORS%

# Export templates
python -m SCons platform=windows target=template_release -j%NUMBER_OF_PROCESSORS%
python -m SCons platform=windows target=template_debug -j%NUMBER_OF_PROCESSORS%
```

**Build output:** `godot/bin/godot.windows.editor.x86_64.exe` and templates

**Common issues:**
- If Python isn't found, use full path: `py -3 -m SCons ...`
- If Visual Studio isn't detected, run from "Developer Command Prompt for VS 2022"

### Building on Linux

#### Using the Build Script (Recommended)
```bash
./scripts/build_linux_all.sh
```

#### Manual Build
```bash
cd godot

# Editor
scons platform=linuxbsd target=editor -j$(nproc)

# Export templates
scons platform=linuxbsd target=template_release -j$(nproc)
scons platform=linuxbsd target=template_debug -j$(nproc)
```

**Build output:** `godot/bin/godot.linuxbsd.editor.x86_64` and templates

**Common issues:**
- Missing libraries: Check error messages and install corresponding `-dev` packages
- Permission denied: Make sure the script is executable (`chmod +x scripts/build_linux_all.sh`)

### Building on macOS

#### Using the Build Script (Recommended)
```bash
./scripts/build_macos_all.sh
```

#### Manual Build
```bash
cd godot

# Editor
scons platform=macos target=editor -j$(sysctl -n hw.ncpu)

# Export templates
scons platform=macos target=template_release -j$(sysctl -n hw.ncpu)
scons platform=macos target=template_debug -j$(sysctl -n hw.ncpu)
```

**Build output:** `godot/bin/` with `.app` bundles and universal binaries

**Common issues:**
- Xcode license not accepted: Run `sudo xcodebuild -license accept`
- Command line tools not found: Reinstall with `xcode-select --install`

**Note:** Builds are universal binaries (Intel + Apple Silicon) by default. To build for specific architecture, add `arch=arm64` or `arch=x86_64` to scons commands.

## Build Options

### Common SCons Options

```bash
# Optimization levels
scons target=editor                    # Editor build
scons target=template_release          # Optimized template
scons target=template_debug            # Template with debugging

# Enable/disable modules
scons module_godotsteam_enabled=yes    # Include GodotSteam (default)
scons module_jolt_physics_enabled=yes  # Include Jolt Physics (default)

# Link Time Optimization (faster runtime, slower compile)
scons lto=full

# Compile for debugging
scons dev_build=yes

# Specific number of compile jobs
scons -j8                              # Use 8 CPU cores
```

### Platform-Specific Options

**Windows:**
```powershell
# Use Clang instead of MSVC
scons use_llvm=yes

# Build with console enabled (for debugging)
scons windows_subsystem=console
```

**Linux:**
```bash
# Use Clang instead of GCC
scons use_llvm=yes

# Enable PulseAudio
scons pulseaudio=yes
```

**macOS:**
```bash
# Build for specific architecture
scons arch=arm64        # Apple Silicon only
scons arch=x86_64       # Intel only
# (default builds universal binary)
```

## Using the Custom Engine

### For Development
1. Run the editor executable from `godot/bin/`
2. Your projects automatically use the custom engine features
3. Access GodotSteam via the `Steam` singleton in GDScript

### For Exporting Games
1. In Godot: **Editor → Manage Export Templates**
2. Click "Install from File" and select the templates from:
    - Windows: `godot/bin/godot.windows.template_*.exe`
    - Linux: `godot/bin/godot.linuxbsd.template_*`
    - macOS: `godot/bin/godot.macos.template_*.zip` (after running `scons` with `macos` platform)
3. Export your game normally through **Project → Export**

### Using GodotSteam
```gdscript
# Example: Initialize Steam
extends Node

func _ready():
    if Steam.steamInit():
        print("Steam initialized successfully!")
        print("Steam ID: ", Steam.getSteamID())
    else:
        print("Failed to initialize Steam")
```

See `godot/modules/godotsteam/readme.md` for full GodotSteam documentation.

## What's Included

### Physics Stepping PR
Provides deterministic physics stepping for lockstep multiplayer synchronization. Essential for games requiring perfectly synchronized physics across clients.

### GodotSteam Module
Full Steamworks SDK integration providing:
- Steam authentication and user management
- Achievements and statistics
- Leaderboards
- Cloud saves (Steam Cloud)
- Workshop integration
- Multiplayer networking via Steam
- Voice chat
- In-game overlay
- And much more

Documentation: [GodotSteam Docs](https://godotsteam.com/)

### Jolt Physics Module
High-performance physics engine alternative to Godot's default physics, offering:
- Better performance for complex physics scenes
- Improved stability
- More accurate collision detection

## Updating the Engine

To pull the latest changes from this repository:

```bash
git pull
git submodule update --remote --recursive
```

Then rebuild using the build scripts or manual commands above.

## Troubleshooting

### "Command not found" errors
- **Windows:** Ensure Python and Git are in your PATH
- **Linux/macOS:** Install missing packages listed in prerequisites

### Build fails with missing includes
- **Windows:** Verify Visual Studio C++ workload is installed
- **Linux:** Install missing `-dev` packages shown in error
- **macOS:** Reinstall Xcode Command Line Tools

### Submodule issues
```bash
# Reset submodules
git submodule deinit -f .
git submodule update --init --recursive
```

### SCons cache issues
```bash
# Clear SCons cache
cd godot
scons --clean
rm -rf .scons_cache
```

## License

This project combines multiple components:

- **Godot Engine** - [MIT License](godot/LICENSE.txt)
- **GodotSteam** - [MIT License](godot/modules/godotsteam/license.md)
- **Jolt Physics** - MIT License
- **Steamworks SDK** - [Valve Corporation License](https://partner.steamgames.com/doc/sdk/uploading/distributing_source_engine)

Note: The Steamworks SDK has specific licensing terms. Ensure you comply with Valve's licensing requirements if distributing games using Steam features.

## Contributing

Contributions are welcome! If you find issues or want to improve the build:

1. Fork this repository
2. Create a feature branch (`git checkout -b feature/improvement`)
3. Commit your changes
4. Push to your fork
5. Open a Pull Request

## Support

For issues specific to:
- **Godot Engine:** [Godot GitHub Issues](https://github.com/godotengine/godot/issues)
- **GodotSteam:** [GodotSteam GitHub Issues](https://github.com/CoaguCo-Industries/GodotSteam/issues)
- **Physics Stepping PR:** Check albertok's fork
- **This build configuration:** [Open an issue](../../issues) in this repository

## Useful Links

- [Godot Documentation](https://docs.godotengine.org/)
- [GodotSteam Documentation](https://godotsteam.com/)
- [Steamworks Documentation](https://partner.steamgames.com/doc/home)
- [Godot Compiling Guide](https://docs.godotengine.org/en/stable/contributing/development/compiling/)

---

**Built for the Godot community**
