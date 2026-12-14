# Geonity

A Flutter mobile application for geolocated observations and project management.

## Features

- Project browsing and management
- Interactive map with geolocated observations
- User profiles and authentication
- Authenticated Home, Explore and My space (Participation/Management)
- Direct login/registration before application content; pending project links resume after authentication

## Getting Started

### Prerequisites

- Tested toolchain: Flutter 3.47.9 / Dart 3.13.7; `^3.10.4` is the Dart constraint, not a Flutter version
- Android Studio or VS Code with Flutter extension
- Android SDK or iOS development environment

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Configure the ignored `lib/config/secrets.dart` from `secrets.example.dart`, then run a non-writing diagnostic:
   ```bash
   flutter run --dart-define=GEONITY_DISABLE_SYNC=true
   ```

The normal default enables queued uploads. Do not launch it against real queues
for diagnostics. See the [developer guide](../docs/DEVELOPMENT.md) for the two safe
test modes, configuration, native build limitations and current release blockers.
Read [Flutter instructions](AGENTS.md) before making changes.

## Project Structure

```
lib/
├── main.dart           # App entry point
├── screens/            # Screen widgets
│   └── home_screen.dart
├── widgets/            # Reusable widgets
├── services/           # API and data services
└── models/             # Data models
```

## Development

### Hot Reload

Flutter supports hot reload for rapid development. Save your files to see changes instantly.

### Building for Production

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

## Dependencies

- `http` - HTTP client for API calls
- `shared_preferences` - Local storage
- `provider` - State management
- `Navigator` - Existing native navigation (no go_router migration)
- `cupertino_icons` - iOS-style icons

## License

See the [`LICENSE`](../LICENSE) at the repository root (MIT).

