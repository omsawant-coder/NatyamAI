# Natyam AI - Node.js Backend with Firebase Admin SDK

## Overview

This backend uses **Firebase Admin SDK** for authentication while providing a custom Node.js API. This gives you:
- Firebase authentication security
- Firestore database
- Custom backend logic
- Full control over your API

## Features

- Firebase Admin SDK authentication
- Custom token generation
- User management in Firestore
- Protected API routes
- Password reset functionality
- Token verification

## Prerequisites

- Node.js (v14 or higher)
- Firebase project
- npm or yarn

## Quick Start

### 1. Create Firebase Project

1. Go to https://console.firebase.google.com/
2. Create a new project (or use existing)
3. Enable Authentication → Email/Password
4. Enable Firestore Database

### 2. Get Firebase Admin Credentials

**Method 1: Service Account Key (Recommended for Development)**

1. Firebase Console → Project Settings (⚙️)
2. Go to "Service Accounts" tab
3. Click "Generate New Private Key"
4. Download the JSON file
5. Rename it to `serviceAccountKey.json`
6. Place in `nodejs_backend/` folder

**Method 2: Environment Variables (Recommended for Production)**

Copy values from the downloaded JSON to `.env` file.

### 3. Install Dependencies

```bash
cd nodejs_backend
npm install
```

### 4. Configure Environment

```bash
cp env.example .env
```

Edit `.env`:
```env
PORT=3000
FIREBASE_DATABASE_URL=https://your-project.firebaseio.com
NODE_ENV=development
```

### 5. Start Server

```bash
# Development mode
npm run dev

# Production mode
npm start
```

Server will start on `http://localhost:3000`

## API Endpoints

### 1. Sign Up
```http
POST /api/auth/signup
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123",
  "displayName": "John Doe"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "token": "firebase-custom-token",
    "user": {
      "uid": "user-id",
      "email": "user@example.com",
      "displayName": "John Doe",
      "createdAt": "2024-01-01T00:00:00.000Z",
      "lastLoginAt": "2024-01-01T00:00:00.000Z"
    }
  }
}
```

### 2. Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "token": "firebase-custom-token",
    "user": {
      "uid": "user-id",
      "email": "user@example.com",
      "displayName": "John Doe",
      "createdAt": "2024-01-01T00:00:00.000Z",
      "lastLoginAt": "2024-01-01T00:00:00.000Z"
    }
  }
}
```

### 3. Verify Token
```http
POST /api/auth/verify-token
Content-Type: application/json

{
  "token": "firebase-id-token"
}
```

### 4. Get User Profile
```http
GET /api/auth/user
Authorization: Bearer firebase-id-token
```

### 5. Logout
```http
POST /api/auth/logout
Authorization: Bearer firebase-id-token
```

### 6. Reset Password
```http
POST /api/auth/reset-password
Content-Type: application/json

{
  "email": "user@example.com"
}
```

### 7. Delete User
```http
DELETE /api/auth/user
Authorization: Bearer firebase-id-token
```

### 8. Health Check
```http
GET /api/health
```

## Flutter App Configuration

Update `lib/config/api_config.dart`:

**For Android Emulator:**
```dart
static const String baseUrl = 'http://10.0.2.2:3000/api';
```

**For iOS Simulator:**
```dart
static const String baseUrl = 'http://localhost:3000/api';
```

**For Real Device:**
```dart
static const String baseUrl = 'http://YOUR_COMPUTER_IP:3000/api';
```

## How It Works

### Authentication Flow

1. **Sign Up:**
   - Node.js receives signup request
   - Creates user in Firebase Auth
   - Generates custom token
   - Stores user data in Firestore
   - Returns token to Flutter app

2. **Login:**
   - Node.js receives login request
   - Verifies user exists in Firebase Auth
   - Generates custom token
   - Updates last login in Firestore
   - Returns token to Flutter app

3. **Token Usage:**
   - Flutter app uses custom token to get ID token from Firebase
   - ID token is sent with protected requests
   - Node.js verifies ID token using Admin SDK
   - Returns protected data

### Database Structure

**Firestore:**
```
users (collection)
  └── {userId} (document)
      ├── email: string
      ├── displayName: string
      ├── createdAt: string (ISO 8601)
      └── lastLoginAt: string (ISO 8601)
```

**Firebase Authentication:**
- Users are created in Firebase Auth
- Passwords are managed by Firebase
- Email/Password authentication

## Security Features

- ✅ Firebase Admin SDK authentication
- ✅ Token verification on protected routes
- ✅ Password managed by Firebase (bcrypt)
- ✅ Custom token generation
- ✅ Token revocation on logout
- ✅ CORS enabled for Flutter app

## Testing

### Test with curl

```bash
# Health check
curl http://localhost:3000/api/health

# Sign up
curl -X POST http://localhost:3000/api/auth/signup \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"test123","displayName":"Test User"}'

# Login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"test123"}'
```

## Deployment

### Environment Variables for Production

```env
PORT=3000
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_PRIVATE_KEY_ID=your-private-key-id
FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"
FIREBASE_CLIENT_EMAIL=firebase-adminsdk@your-project.iam.gserviceaccount.com
FIREBASE_CLIENT_ID=your-client-id
FIREBASE_CLIENT_CERT_URL=https://...
FIREBASE_DATABASE_URL=https://your-project.firebaseio.com
NODE_ENV=production
```

### Deploy to Railway

1. Push code to GitHub
2. Go to https://railway.app
3. New Project → Deploy from GitHub
4. Select repository
5. Add environment variables
6. Deploy

### Deploy to Heroku

```bash
heroku create natyam-ai-backend
heroku config:set FIREBASE_PROJECT_ID=your-project-id
heroku config:set FIREBASE_PRIVATE_KEY="your-private-key"
# Set other environment variables...
git push heroku main
```

### Deploy to Render

1. Go to https://render.com
2. New Web Service
3. Connect repository
4. Root directory: `nodejs_backend`
5. Build: `npm install`
6. Start: `npm start`
7. Add environment variables
8. Deploy

## Troubleshooting

### "Failed to parse private key"
- Check `FIREBASE_PRIVATE_KEY` format
- Ensure newlines are preserved: `"-----BEGIN PRIVATE KEY-----\n...\n-----END PRIVATE KEY-----\n"`
- Or use `serviceAccountKey.json` file instead

### "Firebase app already initialized"
- Restart the server
- Check you're not initializing Firebase twice

### "Invalid token"
- Token might be expired
- Verify token format: `Bearer token-here`
- Check Firebase project matches

### Port already in use
```bash
lsof -ti:3000 | xargs kill -9
```

## Benefits of This Approach

- ✅ Firebase security and scalability
- ✅ Custom backend logic
- ✅ Easy to add new endpoints
- ✅ Firestore database
- ✅ Firebase Admin SDK features
- ✅ No client-side Firebase SDK needed
- ✅ Centralized authentication

## Next Steps

1. Add email verification
2. Add custom claims for roles
3. Add rate limiting
4. Add request logging
5. Add API documentation (Swagger)
6. Add unit tests
7. Add database backups

## Support

**Firebase Console:** https://console.firebase.google.com/
**Firebase Admin SDK Docs:** https://firebase.google.com/docs/admin/setup

Check logs for errors:
```bash
npm run dev  # Shows detailed logs
```
