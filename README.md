# LPK Zakiyah - Flutter Application

Platform modern untuk kemudahan administrasi LPK Zakiyah dengan Firebase Backend dan sistem role-based access control.

## 📱 Tentang Aplikasi

Aplikasi mobile untuk manajemen administrasi Lembaga Pelatihan Kerja (LPK) Zakiyah yang mencakup:

- 🔐 **Role-Based Access Control** - Admin dan User dengan approval system
- ✅ **Sistem Absensi** - QR Code dengan Firebase real-time
- 📚 **Manajemen Materi** - Admin kelola, User akses materi pembelajaran
- 📅 **Manajemen Jadwal** - Penjadwalan kelas dan kegiatan
- 💬 **Chat Bot** - Konsultasi dengan instruktur
- 👤 **User Management** - Admin approve/reject/suspend users
- 🌐 **Multi-language** - Support Bahasa Indonesia dan English
- 🔐 **Firebase Auth** - Email/Password & Google Sign-In
- 🗄️ **Cloud Firestore** - Real-time database
- 📦 **Firebase Storage** - Upload foto profil dan materi

## 🏗️ Arsitektur

Aplikasi menggunakan **Feature-First Architecture** dengan Firebase sebagai backend.

```
lib/
├── core/
│   ├── constants/      # App colors, constants
│   ├── models/         # Data models (UserModel, etc)
│   ├── providers/      # State management (LanguageProvider)
│   ├── routes/         # Route management
│   ├── services/       # Firebase services
│   └── utils/          # Utilities
├── features/           # Feature modules
│   ├── auth/          # Authentication & Registration
│   ├── dashboard/     # Admin & User dashboards
│   ├── admin/         # Admin features (User/Material/Schedule management)
│   ├── materials/     # Material viewing (User)
│   ├── schedules/     # Schedule viewing (User)
│   ├── absensi/       # Attendance with QR
│   ├── profile/       # User profile
│   ├── settings/      # App settings
│   └── chat/          # Chat bot
├── utils/             # Utility scripts (create_admin.dart)
└── main.dart          # App entry point
```

## 🚀 Quick Start

### Prerequisites

- Flutter SDK (3.5.1+)
- Dart SDK
- Android Studio / VS Code
- Firebase Account
- Android SDK / Xcode (untuk iOS)

### Installation

1. **Clone repository**

```bash
git clone <repository-url>
cd lpk-zakiyah-mobile
```

2. **Install dependencies**

```bash
flutter pub get
```

3. **Setup Firebase** (lihat bagian Firebase Setup)

4. **Run the app**

```bash
flutter run
```

## 🔥 Firebase Setup

### 1. Buat Firebase Project

1. Buka https://console.firebase.google.com/
2. Klik "Add project" → Nama: "lpk-zakiyah"
3. Enable Google Analytics (optional)
4. Klik "Create project"

### 2. Setup Android App

1. Klik ikon Android
2. Package name: `com.example.lpkzkyh`
3. Download `google-services.json`
4. Letakkan di `android/app/google-services.json`
5. **PENTING**: File ini sudah di-gitignore, jangan commit!

### 3. Enable Firebase Services

**Authentication:**

```
Firebase Console → Authentication → Get started →
Sign-in method → Enable "Email/Password" & "Google"
```

**Firestore Database:**

```
Firebase Console → Firestore Database → Create database →
Start in production mode → Location: asia-southeast2 (Jakarta)
```

**Setup Firestore Rules:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null &&
                     (request.auth.uid == userId ||
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }

    // Materials collection
    match /materials/{materialId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    // Schedules collection
    match /schedules/{scheduleId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    // Attendance collection
    match /attendance/{attendanceId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null &&
                              get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    // QR Codes collection
    match /qr_codes/{qrId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null &&
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

**Storage:**

```
Firebase Console → Storage → Get started →
Start in production mode → Location: asia-southeast2 (Jakarta)
```

### 4. Setup Google Sign-In

**SHA-1 Certificate:**

```
6F:09:A0:54:C2:2A:56:BE:2C:C3:33:C3:E9:B0:AD:2C:3B:7C:62:0F
```

**Cara tambahkan:**

1. Firebase Console → Project Settings
2. Pilih Android app → Add fingerprint
3. Paste SHA-1 di atas → Save
4. Download `google-services.json` yang baru
5. Replace di `android/app/google-services.json`
6. Run `flutter clean && flutter pub get`

### 5. Setup Admin Pertama

**Metode 1: Menggunakan UI (Recommended)**

1. Run aplikasi
2. Di halaman login, klik **"🔧 Setup Admin Pertama"**
3. Pilih opsi:
   - **Buat Admin Baru**: Isi form dan buat akun admin
   - **Upgrade User Login**: Login dulu, lalu upgrade ke admin
4. Logout dan login kembali
5. **PENTING**: Setelah selesai, hapus route `/admin-setup` dari `lib/main.dart`

**Metode 2: Manual di Firebase Console**

1. Buka Firestore Database → Collection `users`
2. Buat dokumen baru dengan UID user
3. Set fields:

```json
{
  "email": "admin@example.com",
  "displayName": "Admin",
  "role": "admin",
  "status": "approved",
  "userType": "karyawan",
  "phoneNumber": "",
  "address": "",
  "photoURL": null,
  "registrationDate": <timestamp>,
  "approvedBy": "system",
  "approvedAt": <timestamp>,
  "createdAt": <timestamp>,
  "updatedAt": <timestamp>
}
```

## 🎯 Features

### 🔐 Role-Based Access Control

**User Roles:**

- **Admin**: Full access, manage users, materials, schedules
- **User**: Limited access, view materials, schedules, attendance

**User Status:**

- **Pending**: Waiting for admin approval
- **Approved**: Can access the system
- **Rejected**: Registration rejected
- **Suspended**: Account suspended

**Flow:**

1. User register → Status: Pending
2. Admin approve/reject → Status: Approved/Rejected
3. User login → Route based on role & status

### 👑 Admin Features

- **User Management**: Approve/reject/suspend users
- **Material Management**: Create, edit, delete materials
- **Schedule Management**: Create, edit, delete schedules
- **QR Code Generator**: Generate QR for attendance
- **Attendance Reports**: View all attendance records
- **Dashboard**: Statistics and quick actions

### 👤 User Features

- **Dashboard**: View materials, schedules, attendance
- **Materials**: View and download materials
- **Schedules**: View class schedules
- **Attendance**: Scan QR code for check-in
- **Profile**: Edit profile and settings
- **Chat Bot**: Consult with instructors

### ✅ Attendance System

- QR Code based check-in
- Time validation (valid from/until)
- Duplicate prevention (1x per day)
- Status: Hadir/Terlambat
- Real-time updates

### 🌐 Multi-Language Support

- Bahasa Indonesia (default)
- English
- Switch language in settings

## 📦 Dependencies

### Core

- `firebase_core: ^3.6.0`
- `firebase_auth: ^5.3.1`
- `cloud_firestore: ^5.4.4`
- `firebase_storage: ^12.3.4`

### UI & Features

- `provider: ^6.1.2` - State management
- `google_sign_in: ^6.3.0` - Google authentication
- `mobile_scanner: ^5.2.3` - QR code scanning
- `image_picker: ^0.8.5+3` - Image picking
- `shared_preferences: ^2.3.4` - Local storage
- `intl: ^0.18.1` - Internationalization

## 🛠️ Development

### Project Structure

```
lib/
├── core/
│   ├── models/
│   │   └── user_model.dart          # User data model
│   ├── providers/
│   │   └── language_provider.dart   # Language state
│   ├── services/
│   │   ├── auth_service.dart        # Authentication
│   │   ├── route_guard_service.dart # Route protection
│   │   ├── user_management_service.dart
│   │   ├── material_service.dart
│   │   ├── schedule_service.dart
│   │   └── attendance_service.dart
│   └── routes/
│       └── app_routes.dart
├── features/
│   ├── auth/
│   │   └── screens/
│   │       ├── login_page.dart
│   │       ├── register_page.dart
│   │       ├── pending_approval_page.dart
│   │       └── ...
│   ├── admin/
│   │   └── screens/
│   │       ├── user_management_page.dart
│   │       ├── material_management_page.dart
│   │       ├── schedule_management_page.dart
│   │       └── admin_setup_page.dart
│   └── ...
└── utils/
    └── create_admin.dart
```

### Key Services

**AuthService** - Authentication management

```dart
final authService = AuthService();
await authService.signInWithEmail(email: email, password: password);
await authService.signInWithGoogle();
await authService.signOut();
```

**RouteGuardService** - Route protection

```dart
final routeGuard = RouteGuardService();
final initialRoute = await routeGuard.getInitialRoute(userId);
bool canAccess = await routeGuard.canAccessRoute(route, userId);
```

**UserManagementService** - User management

```dart
final userService = UserManagementService();
await userService.approveUser(userId, adminId);
await userService.rejectUser(userId, adminId, reason);
await userService.suspendUser(userId, adminId, reason);
```

## 📱 Build APK

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Split APK by ABI (smaller size)
flutter build apk --split-per-abi
```

## 🆘 Troubleshooting

### Google Sign-In gagal

- Pastikan SHA-1 sudah ditambahkan di Firebase Console
- Download `google-services.json` yang baru
- Run `flutter clean && flutter pub get`

### Permission denied di Firestore

- Pastikan Firestore Rules sudah di-setup dengan benar
- Cek user sudah login dan punya role yang sesuai

### Admin masuk ke Pending Approval

- Pastikan field `status` = `"approved"` di Firestore
- Pastikan field `role` = `"admin"` di Firestore
- Logout dan login kembali

### Firebase not initialized

- Pastikan `google-services.json` ada di `android/app/`
- Pastikan `Firebase.initializeApp()` ada di `main.dart`

## 🔒 Security Notes

**File yang TIDAK boleh di-commit:**

- `android/app/google-services.json` ❌
- `ios/Runner/GoogleService-Info.plist` ❌
- `lib/firebase_options.dart` ❌

File-file ini sudah ditambahkan ke `.gitignore`.

**Setiap developer harus:**

1. Setup Firebase project sendiri
2. Download `google-services.json` dari Firebase Console
3. Letakkan di `android/app/google-services.json`
4. Jangan commit file tersebut!

## 📄 License

This project is private and proprietary to LPK Zakiyah.

## 👥 Contributors

Development Team LPK Zakiyah

---

**Last Updated**: 2026-02-18
**Version**: 1.0.0
**Flutter Version**: 3.5.1+
