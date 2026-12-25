# Natyam AI

Natyam AI is a cross-platform application for learning and practicing Indian classical dance mudras. It combines a Flutter user interface with authentication and progress APIs, plus Python-based computer vision for mudra detection.

## Project Overview

The project includes:

- A Flutter application for mudra learning, practice, progress tracking, and live auditorium detection.
- A Node.js and Express backend for authentication, user data, progress, and live Firebase Realtime Database readings.
- A Python and FastAPI service for hand detection and mudra classification using YOLO and OpenCV.
- Firebase integration for authentication and application data.

The Flutter app can show a detected mudra and confidence level in the auditorium view. The Python service processes images and writes live detection results to Firebase Realtime Database; the Node.js API exposes those results to the app.

## Features

- Mudra catalog and detail views
- Camera/gallery-based practice workflow
- Mudra prediction and confidence feedback
- Auditorium/live mudra detection view
- User signup, login, and authentication
- Learning progress tracking
- Localized interface assets
- Firebase-backed user and live-detection data

## Repository Structure

```text
.
├── natyam_ai/          # Flutter application
├── natyam_backend/     # Python/FastAPI computer vision service
└── nodejs_backend/     # Node.js/Express API
```

## Technology Stack

### Flutter application

- Flutter and Dart
- Provider
- HTTP
- Image Picker
- Shared Preferences
- Firebase-related configuration

### Node.js backend

- Node.js
- Express
- Firebase Admin SDK
- Firestore and Realtime Database
- bcrypt
- CORS and dotenv

### Python backend

- Python
- FastAPI and Uvicorn
- Ultralytics YOLO
- OpenCV
- CVZone and MediaPipe
- Firebase Admin SDK

## Prerequisites

Install or prepare:

- Flutter SDK and Dart SDK
- Node.js and npm
- Python 3.10 or 3.11
- A Firebase project
- Android Studio or another configured Flutter target

The Python and Node.js services must be reachable from the device or emulator running the Flutter app.

## Firebase Setup

Do not commit Firebase credentials or service-account keys. The repository ignore rules are intended to exclude credential files, but verify that secrets are not staged before pushing.

Required credential/setup items may include:

- `natyam_backend/firebase-credentials.json`
- `nodejs_backend/serviceAccountKey.json`
- Flutter Firebase configuration in `natyam_ai/lib/firebase_options.dart`

Configure the Firebase project, enabled authentication methods, Firestore, and Realtime Database according to the application's needs. The Python and Node.js services currently reference Firebase project/database values in their source/configuration and may need to be updated for a different project.

## Running the Project

### 1. Python/FastAPI backend

```bash
cd natyam_backend
python -m venv venv
```

Activate the environment (`venv\Scripts\activate` on Windows), then install and run:

```bash
pip install -r requirements.txt
python app.py
```

The FastAPI service listens on port `3000` by default.

### 2. Node.js backend

```bash
cd nodejs_backend
npm install
```

Set `PORT` to the port used by the Flutter configuration, for example:

```bash
set PORT=3001
npm start
```

On macOS/Linux:

```bash
PORT=3001 npm start
```

### 3. Flutter application

Update the backend addresses in `natyam_ai/lib/config/env_config.dart`:

- Set `serverIp` to the computer's LAN address for a physical device.
- Use `10.0.2.2` for a typical Android emulator that should access host services.
- Keep Node.js and Python ports aligned with the services and configuration.

Then run:

```bash
cd natyam_ai
flutter pub get
flutter run
```

## Network Configuration

A physical phone cannot normally reach `localhost` on the development machine. Use the development machine's LAN IP and ensure the phone/emulator and computer are on a reachable network.

The Flutter configuration is currently designed around:

- Node.js API: port `3001`
- Python API: port `3000`

Node.js defaults to port `3000` in `server.js`, so set `PORT=3001` when using the Flutter application's current configuration or update `EnvConfig` consistently.

## Main API Areas

The Python service provides image prediction and live mudra endpoints. The Node.js service provides authentication, user, progress, health-check, and live-detection API routes.

Exact routes may evolve, so verify the route definitions in:

- `natyam_backend/app.py`
- `nodejs_backend/server.js`

## Security and Production Notes

- Never commit Firebase private keys or service-account JSON files.
- Replace hard-coded local/IP addresses and Firebase project values before deployment.
- Restrict CORS, Firebase security rules, API authentication, and network exposure for production.
- Use environment variables or a secure secret store for credentials and configuration.
- Confirm camera/storage permissions for the target Flutter platforms.

## License

Add a license for the project before publishing if an open-source license is intended. If no license is added, other users should assume the repository is not licensed for reuse.
