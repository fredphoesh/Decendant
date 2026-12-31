# Building Decendant from source

These are the official Decenza instructions, which apply here unchanged. The program keeps the name
`Decenza` in the code.

## Requirements

### Qt Installation

1. Download and install Qt from [qt.io](https://www.qt.io/download-qt-installer)
2. Run the Qt Online Installer
3. Select the Qt version in [`qt-version.txt`](../qt-version.txt) — the native and Wasm builds both require it. Follow the [toolchain setup guide](../tools/webclient/README.md#one-time-toolchain-setup) for its modules and Emscripten version.

### Required Qt Modules

Select the following components during installation:

**Core Modules:**
- Qt 6.x.x (select your target platforms)
  - Desktop (MSVC/GCC/Clang depending on your OS)
  - WebAssembly (single-threaded, for the bundled browser interface)
  - Android (if targeting Android)
  - iOS (if targeting iOS)

**Additional Libraries:**
- Qt Connectivity (Bluetooth)
- Qt Graphs
- Qt Multimedia
- Qt Positioning
- Qt Speech
- Qt WebSockets
- Qt Remote Objects
- Qt WebView
- Qt Image Formats
- Qt Canvas Painter
- Qt Quick 3D
- Qt Shader Tools
- Qt Task Tree
- Qt Serial Port (desktop only)

[`.github/qt-modules.txt`](../.github/qt-modules.txt) is the list CI installs from; if it and this list disagree, that file is right.

**Developer Tools:**
- Qt Creator (recommended IDE)
- CMake (usually bundled)
- Ninja (usually bundled)

### Platform-Specific Setup

#### Windows
- Install Visual Studio 2022 with C++ workload, or
- Install MSVC Build Tools from Qt Maintenance Tool

#### macOS
- Install Xcode from the App Store
- Run `xcode-select --install` to install command line tools

#### Linux
```bash
# Ubuntu/Debian - install Bluetooth development libraries
sudo apt install libgl1-mesa-dev libbluetooth-dev
```

## Android Setup

### 1. Install Android Development Tools

In Qt Maintenance Tool, install:
- Android SDK (API 28+)
- Android NDK (r25+)
- OpenJDK 17

Or configure manually in Qt Creator: **Edit > Preferences > Devices > Android**

### 2. Configure Android SDK

Qt Creator should auto-detect the SDK. If not, set paths manually:
- **JDK Location**: Path to OpenJDK 17
- **Android SDK**: Usually `~/Android/Sdk` or `C:\Users\<name>\AppData\Local\Android\Sdk`
- **Android NDK**: Inside SDK folder, e.g., `ndk/26.1.10909125`

### 3. Create Android Kit

1. Go to **Edit > Preferences > Kits**
2. Qt should auto-create Android kits for arm64-v8a and armeabi-v7a
3. Ensure the kit shows green checkmarks (no errors)

### 4. Build for Android

1. Select the Android kit in the bottom-left kit selector
2. Click Build (Ctrl+B / Cmd+B)
3. Deploy to connected device or emulator

**Note:** A physical device is required for Bluetooth testing (emulators don't support BLE).

## Building

Default builds also build and package the matching WebAssembly interface. Complete
the [one-time Qt and emsdk setup](../tools/webclient/README.md#one-time-toolchain-setup)
before configuring the native project. Existing local checkouts can share the
activated SDK at `~/Development/GitHub/emsdk`; each checkout keeps its own build
directory. The linked guide contains both the shared local setup and installation
instructions for new developers.

### From Qt Creator (Recommended)

1. Open `CMakeLists.txt` in Qt Creator
2. Select your kit (Desktop or Android)
3. Click Configure Project
4. Build and Run (Ctrl+R / Cmd+R)

### From Command Line

```bash
# Create build directory
mkdir build && cd build

# Configure with CMake
cmake -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x.x/gcc_64 ..

# Build
cmake --build . --parallel

# Run
./Decenza
```

## Project Structure

```
Decenza/
├── src/
│   ├── ai/            # AI dialing advisor, shot analysis
│   ├── ble/           # Bluetooth LE: DE1 protocol, scale drivers (ble/scales/)
│   ├── controllers/   # Business logic
│   ├── core/          # Settings, utilities
│   ├── history/       # Shot history database
│   ├── machine/       # Machine state management
│   ├── mcp/           # MCP server and tools
│   ├── models/        # Data models
│   ├── network/       # Visualizer, Bean Base, uploads, web server
│   ├── profile/       # Profile parsing and management
│   ├── remote/        # Services shared with the browser interface
│   ├── usb/           # USB and serial scales
│   ├── webclient/     # WebAssembly browser interface
│   └── widget/        # Home Screen widget data
├── qml/
│   ├── components/    # Reusable QML components
│   └── pages/         # Application pages
├── resources/         # Icons, images, fonts, built-in profiles
├── tests/             # Qt Test suite
├── docs/              # Developer documentation
├── openspec/          # Change proposals and specs
├── android/           # Android-specific files
└── ios/               # iOS-specific files
```

## Troubleshooting

### Android build fails with "SDK not found"
- Open Qt Creator Preferences > Devices > Android
- Click "Set Up SDK" to auto-download components
- Ensure all status indicators show green checkmarks

### Qt Creator shows "No executable specified"

The executable target is `Decenza` (renamed from `Decenza_DE1`). Re-run CMake, then select the `Decenza` Run configuration under **Projects > Run**.
