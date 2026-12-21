# Hotel OOP Management System

![Version](https://img.shields.io/badge/version-1.0.0-b91c1c)
![C++](https://img.shields.io/badge/C%2B%2B-17-1f2937)
![Qt](https://img.shields.io/badge/Qt-6.11.1%20Quick%2FQuick3D-41cd52)

Academic OOP + Qt showcase project: a hotel management system implemented with clean C++ object-oriented design, plus a Qt 6 QML/Quick3D desktop interface.

**Student:** MESSOUAKA ABDELHAY  
**Supervisor:** OKAMI SIFOU  
**Academic Year:** 2026-2027

## Preview

| Cover / Brand | Lobby Scene |
|---|---|
| ![Hotel OOP Logo](3d_modula/OOPHOTEL_LOGO.webp) | ![Hotel Lobby Preview](3d_modula/hotel-lobby.webp) |

## Architecture

This repository contains two related deliverables:

- **Standalone OOP console deliverable** (`hotel_oop.cpp`) — single-file C++17 menu-driven hotel system (if present in the source package).
- **Qt 6 desktop showcase** (`CMakeLists.txt`, `main.cpp`, `src/`, `qml/`) — CMake + QML/Quick3D application with a C++ bridge.

### OOP model (C++ core)

- `Guest` — validated guest data (first/last name, phone).
- `MembershipCard` — tier/discount card (composition; not inherited from `Guest`).
- `Room` (base) + `SingleRoom`, `DoubleRoom`, `SuiteRoom` (inheritance/polymorphism).
- `Reservation` — guest + room + stay details.
- `HotelSystem` — owns rooms/reservations, validation, search, CRUD, swap, floor/stats.

Design notes:
- Encapsulation + validation in setters/constructors.
- `virtual` room pricing/capacity/type behavior and virtual destructor.
- `MembershipCard` is used by composition/aggregation (no multiple inheritance).
- QML UI calls the C++ bridge; business rules stay in C++.

## Qt UI Features

- Cover screen with academic metadata and Enter Main View flow.
- 3D hotel scene (`QtQuick3D`) with GLB runtime loading (`3d_modula/`).
- Reservation CRUD popups (create/search/modify/delete/swap/stats/floor).
- Centered notification overlay for success/error/info.
- Compact sound icon (mute/unmute) separated from management controls.
- WAV background music (starts after entering main view).
- `F2` toggles hidden debug/camera diagnostics panel.

## Repository Layout

```text
.
├── CMakeLists.txt
├── main.cpp
├── src/
│   ├── hotelcore.h
│   ├── hotelbridge.h
│   └── hotelbridge.cpp
├── qml/
│   ├── Main.qml
│   ├── CoverView.qml
│   ├── HotelScene.qml
│   ├── GlbRuntimeLoader.qml
│   ├── GlbRuntimeLoaderHelpers.qml
│   └── LoadingOverlay.qml
├── 3d_modula/                  # 3D models / preview image / audio assets
├── installer/
│   └── co_hotel.iss            # Inno Setup v1.0.0 script
├── app_icon.ico
├── app_icon.rc
└── LICENSE
```

## Build (Qt 6 / MinGW)

Prerequisites: Qt 6 (Quick, QuickControls2, Quick3D, Multimedia) + MinGW + CMake.

```powershell
cmake -S . -B build -G "MinGW Makefiles" -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH=<Qt6_mingw64_path>
cmake --build build --target co_hotel
```

## Package (Windows installer)

Stage runtime with `windeployqt6`, then compile Inno Setup:

```powershell
# Stage
mkdir dist\co_hotel_v1.0.0
copy build\co_hotel.exe dist\co_hotel_v1.0.0\
<Qt6_mingw64_path>\bin\windeployqt6.exe --release --compiler-runtime --qmldir qml dist\co_hotel_v1.0.0\co_hotel.exe
xcopy /E /I /Y 3d_modula dist\co_hotel_v1.0.0\3d_modula

# Compile installer
"C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer\co_hotel.iss
```

## Download

- Installer (v1.0.0): see **GitHub Releases** (`co_hotel-Setup-1.0.0.exe`).

## License

MIT (see `LICENSE`).
