# NearHelp - Local Services Finder App

A complete Flutter application for finding and booking local services, with role-based access for **Customers**, **Service Providers**, and **Admins**.

## Architecture

```
MVVM (Model-View-ViewModel) with Provider
```

```
lib/
├── main.dart                     # App entry point, Firebase init, providers
├── app.dart                      # MaterialApp configuration
├── firebase_options.dart         # Firebase config (replace with your keys)
│
├── models/                       # Data models (Firestore serialization)
│   ├── user_model.dart
│   ├── service_model.dart
│   ├── booking_model.dart
│   ├── review_model.dart
│   └── chat_message_model.dart
│
├── services/                     # Firebase/backend service layer
│   ├── auth_service.dart         # Firebase Auth (email + Google)
│   ├── firestore_service.dart    # Firestore CRUD operations
│   ├── chat_service.dart         # Real-time chat operations
│   └── seed_service.dart         # Sample data seeding
│
├── viewmodels/                   # Business logic & state management
│   ├── auth_viewmodel.dart
│   ├── service_viewmodel.dart
│   ├── booking_viewmodel.dart
│   ├── review_viewmodel.dart
│   ├── chat_viewmodel.dart
│   └── admin_viewmodel.dart
│
├── views/                        # Full screens
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── customer/
│   │   └── customer_home_screen.dart
│   ├── provider/
│   │   ├── provider_home_screen.dart
│   │   └── add_service_screen.dart
│   ├── admin/
│   │   └── admin_dashboard_screen.dart
│   └── chat/
│       ├── chat_list_screen.dart
│       └── chat_screen.dart
│
├── widgets/                      # Reusable modular widgets
│   ├── role_based_nav_widget.dart
│   ├── map_widget.dart
│   ├── provider_profile_widget.dart
│   ├── booking_form_widget.dart
│   ├── booking_list_widget.dart
│   ├── chat_list_widget.dart
│   ├── chat_screen_widget.dart
│   ├── review_list_widget.dart
│   ├── review_form_widget.dart
│   ├── search_filter_widget.dart
│   ├── admin_dashboard_widget.dart
│   └── loading_widget.dart
│
├── theme/
│   └── app_theme.dart
│
└── utils/
    ├── constants.dart
    └── helpers.dart
```

## Features

### Customer
- Browse & search services by category, name, or keyword
- View services on an interactive Google Map
- View provider profiles with ratings and reviews
- Book services with date/time selection
- Real-time chat with providers (text)
- Leave reviews and ratings

### Service Provider
- Add, edit, and delete services
- Toggle availability for each service
- View and manage bookings (confirm/complete/decline)
- Real-time chat with customers
- Pending approval screen for new accounts

### Admin
- Analytics dashboard (users, services, bookings, reviews counts)
- Approve or reject service provider registrations
- Moderate and delete reviews
- View all bookings
- Seed sample data for testing

## Prerequisites

- Flutter SDK >= 3.1.0
- Dart SDK >= 3.1.0
- Firebase project: `nearhelp-52d59`
- Maps use OpenStreetMap via flutter_map (free, no API key needed)

## Setup Instructions

### 1. Flutter Project Setup

```bash
cd NearHelp
flutter pub get
```

### 2. Firebase Configuration

#### Option A: FlutterFire CLI (Recommended)
```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=nearhelp-52d59
```
This will auto-generate `lib/firebase_options.dart` with your real keys.

#### Option B: Manual Configuration
1. Go to [Firebase Console](https://console.firebase.google.com/u/0/project/nearhelp-52d59/settings/general)
2. Add Android and/or iOS apps
3. Download config files:
   - Android: `google-services.json` → `android/app/`
   - iOS: `GoogleService-Info.plist` → `ios/Runner/`
4. Update `lib/firebase_options.dart` with your actual API keys

#### Firebase Authentication
Already enabled in your project:
- ✅ Email/Password
- ✅ Google Sign-In

For Google Sign-In on Android, add your SHA-1 fingerprint:
```bash
cd android
./gradlew signingReport
```
Add the SHA-1 to Firebase Console → Project Settings → Android app.

#### Firestore Database
1. Go to Firebase Console → Firestore Database → Create Database
2. Start in **test mode** initially
3. Deploy security rules:
```bash
firebase deploy --only firestore:rules
```
Or copy the rules from `firestore.rules` into the Firebase Console rules editor.

### 3. Maps (No Setup Needed)

The app uses **flutter_map** with **OpenStreetMap** tiles — completely free, no API key or billing account required. Maps work out of the box.

### 4. Google Sign-In Setup

Add `google_sign_in` to pubspec.yaml (already included). For Android:
- Ensure `google-services.json` has the correct `client_id`
- Add SHA-1 cert fingerprint to Firebase project

### 5. Create Asset Directories

```bash
mkdir -p assets/images assets/fonts
```

### 6. Run the App

```bash
flutter run
```

## Seeding Sample Data

### From Admin Dashboard
1. Register an account and set the role to `admin` manually in Firestore:
   - Go to Firestore → `users` collection → find your user doc → set `role` to `admin`
2. Log in as admin
3. Go to Dashboard → Scroll down → Click **"Seed Sample Data"**

### Programmatically
You can also call the seed service from a test or script:
```dart
import 'package:nearhelp/services/seed_service.dart';

final seedService = SeedService();
await seedService.seedAll();
```

## Managing Roles

### Create an Admin
Since there's no self-registration for admins:
1. Register as a regular user (customer)
2. In Firebase Console → Firestore → `users` collection
3. Find the user document and change `role` from `"customer"` to `"admin"`
4. Log out and log back in

### Provider Approval Flow
1. User registers as "Service Provider"
2. Admin sees them in Dashboard → "Pending Providers"
3. Admin clicks ✅ to approve or ❌ to reject
4. Approved providers can then manage services

## Firestore Data Schema

### `users` Collection
```json
{
  "uid": "string",
  "name": "string",
  "email": "string",
  "role": "customer | provider | admin",
  "isApproved": "boolean",
  "phone": "string?",
  "photoUrl": "string?",
  "createdAt": "timestamp"
}
```

### `services` Collection
```json
{
  "providerId": "string",
  "providerName": "string",
  "name": "string",
  "description": "string",
  "category": "string",
  "price": "number",
  "latitude": "number",
  "longitude": "number",
  "imageUrl": "string?",
  "isAvailable": "boolean",
  "averageRating": "number",
  "reviewCount": "number",
  "createdAt": "timestamp"
}
```

### `bookings` Collection
```json
{
  "serviceId": "string",
  "serviceName": "string",
  "customerId": "string",
  "customerName": "string",
  "providerId": "string",
  "providerName": "string",
  "dateTime": "timestamp",
  "status": "pending | confirmed | completed | cancelled",
  "notes": "string?",
  "createdAt": "timestamp"
}
```

### `reviews` Collection
```json
{
  "serviceId": "string",
  "customerId": "string",
  "customerName": "string",
  "rating": "number (1-5)",
  "comment": "string",
  "isApproved": "boolean",
  "createdAt": "timestamp"
}
```

### `chats` Collection
```json
{
  "participants": ["uid1", "uid2"],
  "participantNames": {"uid1": "Name1", "uid2": "Name2"},
  "lastMessage": "string",
  "lastMessageTime": "timestamp"
}
```

#### `chats/{chatId}/messages` Subcollection
```json
{
  "chatId": "string",
  "senderId": "string",
  "senderName": "string",
  "receiverId": "string",
  "text": "string",
  "imageUrl": "string?",
  "timestamp": "timestamp",
  "isRead": "boolean"
}
```

## Security Rules Summary

| Collection | Read | Create | Update | Delete |
|-----------|------|--------|--------|--------|
| users | Auth users | Self | Self / Admin | Admin |
| services | Auth users | Provider | Own / Admin | Own / Admin |
| bookings | Own / Admin | Customer | Participant / Admin | Admin |
| reviews | Auth users | Customer | Own / Admin | Admin |
| chats | Participant | Auth users | Participant | — |

## Packages Used

| Package | Purpose |
|---------|---------|
| firebase_core | Firebase initialization |
| firebase_auth | Authentication |
| cloud_firestore | Database |
| firebase_messaging | Push notifications |
| firebase_storage | File storage |
| provider | State management |
| flutter_map | Map display (OpenStreetMap) |
| geolocator | Location services |
| flutter_rating_bar | Star ratings |
| intl | Date formatting |
| image_picker | Image selection |
| uuid | Unique ID generation |
| speech_to_text | Voice input (optional) |
| cached_network_image | Image caching |
| connectivity_plus | Network status |

## License

This project is for educational and personal use.
