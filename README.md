# AgroMind AI - Flutter Frontend

This is the mobile application frontend for the AgroMind AI platform, built with Flutter.

## Features
- **Intelligent Decision Support**: Input farm data to get recommendations.
- **Crop Monitoring & Diagnosis**: Upload an image for disease/pest detection.
- **Predictive Insights**: Forecast yield and resource needs.
- **Ask AI**: Context-aware interface for general agricultural questions.

## Setup and Run

### Prerequisites
1.  **Flutter SDK**: Ensure you have the Flutter SDK installed and configured.
2.  **FastAPI Backend**: The Python FastAPI backend must be running.

### 1. Configure the Backend URL

The API client is configured to connect to the host machine's `localhost` from an Android emulator, which uses the special IP `10.0.2.2`.

If you are running on a physical device or a different emulator/simulator, you may need to update the `baseUrl` in `lib/main.dart`:

```dart
// lib/main.dart
Provider<AgroMindApi>(
  create: (_) => AgroMindApi(baseUrl: 'http://10.0.2.2:8000'), // <-- Change this if needed
),
```

### 2. Install Dependencies

Navigate to the `agromindai/frontend` directory and run:

```bash
flutter pub get
```

### 3. Run the Application

Ensure your FastAPI backend is running on port 8000, then run the Flutter app on your preferred device or emulator:

```bash
flutter run
```

## Dependencies
- `http`: For making API calls to the FastAPI backend.
- `image_picker`: For selecting images for the crop diagnosis feature.
- `provider`: For simple state management and dependency injection of the API client.
- `cupertino_icons`: Standard Flutter icons.
