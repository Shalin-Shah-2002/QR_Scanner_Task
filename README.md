
## Internship Task

This project was developed as part of an internship assignment. The goal was to build a modern Flutter application that scans QR codes, detects URLs, and maintains a local scan history, using best practices in state management (GetX) and UI design. The app demonstrates skills in:
- Flutter app architecture and UI
- State management with GetX
- Camera and QR code integration
- Local data persistence
- URL handling and platform integration

# QR Scanner App

A simple, fast, and user-friendly Flutter app for scanning QR codes, detecting URLs, and keeping a local history of your scans. Built with GetX for state management and using the `mobile_scanner` package for camera access.

## Features

- **Live QR Code Scanning:** Instantly scan QR codes using your device's camera.
- **URL Detection:** Automatically detects URLs in scanned codes and provides a one-tap option to open them in your browser.
- **Scan History:** Stores the 10 most recent scans locally, including timestamps and type (URL or text).
- **Copy to Clipboard:** Easily copy any scanned result.
- **Clear History:** Remove all scan history with a single tap (with confirmation).
- **Modern UI:** Clean, responsive interface with clear link highlighting and intuitive navigation.

## Screenshots

> Add screenshots of the scanner and history screens here.

## Getting Started

### Prerequisites
- Flutter SDK (3.9.2 or later recommended)
- Dart 3.0 or later

### Installation
1. **Clone the repository:**
  ```sh
  git clone https://github.com/your-username/qr_scanner.git
  cd qr_scanner
  ```
2. **Install dependencies:**
  ```sh
  flutter pub get
  ```
3. **Run the app:**
  ```sh
  flutter run
  ```

### Platform Notes
- **Android:** Camera permission is required. Grant permission when prompted.
- **iOS:** Camera permission is required. Grant permission when prompted.

## Packages Used
- [`mobile_scanner`](https://pub.dev/packages/mobile_scanner): Camera and QR code scanning
- [`get`](https://pub.dev/packages/get): State management and navigation
- [`shared_preferences`](https://pub.dev/packages/shared_preferences): Local storage for scan history
- [`url_launcher`](https://pub.dev/packages/url_launcher): Open URLs in browser
- [`intl`](https://pub.dev/packages/intl): Date formatting

## Project Structure
- `lib/`
  - `main.dart`: App entry point
  - `models/`: Data models (e.g., scan record)
  - `controllers/`: GetX controllers for scanner and history
  - `services/`: Storage and utility services
  - `screens/`: UI screens (scanner, history)
  - `routes/`: App routing

## Contributing
Pull requests are welcome! For major changes, please open an issue first to discuss what you would like to change.

## License
This project is licensed under the MIT License.

---

**Made with Flutter & ❤️**
