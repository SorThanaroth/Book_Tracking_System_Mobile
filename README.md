# book_tracking_system_mobile

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

### Project Structure
        book_tracking_system_mobile/
    ├── assets/                  # Static assets (images, fonts, etc.)
    │   └── images/              # Image files
    ├── android/                 # Android specific configuration
    ├── ios/                     # iOS specific configuration
    ├── lib/                     # Main source code
    │   ├── layouts/             # Reusable UI components
    │   │   ├── custom_dropdown.dart
    │   │   └── custom_input.dart
    │   ├── screens/             # Application screens/pages
    │   │   ├── admin/
    │   │   ├── book_detail/
    │   │   ├── dashboard/
    │   │   ├── location_detail/
    │   │   ├── login/
    │   │   ├── reading/
    │   │   ├── scanner/
    │   │   ├── signup/
    │   │   └── welcome/
    │   ├── services/            # API and business logic services
    │   │   ├── api_service.dart
    │   │   └── location_service.dart
    │   ├── shared/              # Shared models or constants
    │   │   └── scan_type.dart
    │   ├── utils/               # Helper functions and utilities
    │   └── main.dart            # Application entry point
    └── pubspec.yaml             # Dependencies and asset configuration

**Install dependencies** by getting the required packages:
    ```bash
    flutter pub get
    ```
### Running the Application

1.  **Ensure a device is connected or an emulator is running**:
    *   List available devices with:
        ```bash
        flutter devices
        ```
    *   Start your preferred emulator/simulator or connect a physical device.

2.  **Run the application** from your terminal:
    ```bash
    flutter run
    ```
    Alternatively, use the "Run" button within your code editor.