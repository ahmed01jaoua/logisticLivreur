# Livreur App - Delivery Driver QR Code Runsheet Validation

A Flutter application for delivery drivers to manage and validate delivery runsheets using QR code scanning.

## Features

- **Runsheet Management**: View and manage multiple runsheets
- **Item Validation**: Scan QR codes to validate collection items
- **Status Tracking**: Track pending, validated, and failed deliveries
- **Progress Monitoring**: Real-time progress tracking with visual indicators
- **Data Persistence**: Local storage for runsheet data
- **Responsive UI**: Mobile-friendly interface optimized for delivery drivers in the field

## Getting Started

### Prerequisites

- Flutter 3.0.0 or higher
- Dart 3.0.0 or higher
- iOS 11.0 or higher
- Android API 21 or higher

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd livreur_app
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── runsheet.dart        # Data models for Runsheet and Coli
├── providers/
│   └── runsheet_provider.dart # State management
├── services/
│   └── runsheet_service.dart # API and data services
├── screens/
│   ├── home_screen.dart
│   ├── runsheet_list_screen.dart
│   ├── runsheet_detail_screen.dart
│   └── qr_scanner_screen.dart
└── widgets/
    └── qr_code_input_widget.dart
```

## Architecture

The app uses:
- **Provider** for state management
- **Shared Preferences** for local data persistence
- **MVC Pattern** for clean code organization

## Usage

1. **View Runsheets**: Open the app to see all available runsheets
2. **Select a Runsheet**: Tap on any runsheet to view its details
3. **Scan Items**: Press the "Scan QR" button to validate items
4. **Manual Entry**: If your device doesn't have a camera, manually enter QR codes
5. **Track Progress**: Monitor the completion percentage and item status

## Validation Status

- **Pending**: Item not yet validated
- **Validated**: Item successfully scanned and confirmed
- **Failed**: Item could not be validated

## Data Models

### Runsheet
- `id`: Unique runsheet identifier
- `driverId`: Associated driver ID
- `date`: Scheduled delivery date
- `items`: List of collection items
- `createdAt`: Creation timestamp

### Coli (Collection Item)
- `id`: Unique item identifier
- `qrCode`: QR code for validation
- `description`: Item description/address
- `status`: Current validation status
- `createdAt`: Creation timestamp

## Error Handling

The app handles:
- Invalid QR codes (not found in runsheet)
- Already validated items
- Network errors
- Device camera issues
- Data persistence errors

## Permissions

### Android
- `CAMERA`: Required for QR code scanning
- `INTERNET`: Required for data syncing

### iOS
- Camera usage (NSCameraUsageDescription)
- Photo library access (NSPhotoLibraryUsageDescription)

## Development

### Running Tests
```bash
flutter test
```

### Building Release
```bash
# Android
flutter build apk

# iOS
flutter build ios
```

## Contributing

Follow Flutter best practices and ensure all tests pass before submitting changes.

## License

This project is proprietary and confidential.
