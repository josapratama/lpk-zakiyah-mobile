# LPK Zakiyah - Flutter Application

Platform modern untuk kemudahan administrasi LPK Zakiyah.

## 📱 Tentang Aplikasi

Aplikasi mobile untuk manajemen administrasi Lembaga Pelatihan Kerja (LPK) Zakiyah yang mencakup:

- ✅ Sistem absensi karyawan dan siswa
- 📚 Manajemen data akademik
- 💬 Chat dan konsultasi dengan instruktur
- 📰 Berita dan pengumuman
- 📷 QR Code scanner untuk presensi
- ⚙️ Pengaturan dan notifikasi

## 🏗️ Arsitektur

Aplikasi ini menggunakan **Feature-First Architecture** untuk maintainability dan scalability yang lebih baik.

```
lib/
├── core/           # Core functionality (routes, constants, utils)
├── features/       # Feature modules (auth, dashboard, absensi, dll)
├── shared/         # Shared components (widgets, services)
└── main.dart       # App entry point
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.5.1 atau lebih baru)
- Dart SDK
- Android Studio / VS Code
- Android SDK / Xcode (untuk iOS)

### Installation

1. Clone repository

```bash
git clone https://github.com/[username]/lpk-zakiyah-mobile.git
cd lpk-zakiyah-mobile
```

2. Install dependencies

```bash
flutter pub get
```

3. Run the app

```bash
flutter run
```

### Build APK

```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release
```

## 📦 Dependencies

Utama:

- `mobile_scanner: ^5.2.3` - QR code scanning
- `camera: ^0.10.0+1` - Camera functionality
- `shared_preferences: ^2.0.15` - Local storage
- `image_picker: ^0.8.5+3` - Image picking
- `permission_handler: ^11.0.0` - Permission management
- `http: ^0.13.6` - HTTP requests
- `google_sign_in: ^6.3.0` - Google authentication
- `lottie: ^1.2.1` - Animations
- `intl: ^0.18.1` - Internationalization

UI:

- `salomon_bottom_bar: ^3.3.1` - Bottom navigation
- `phosphor_flutter: ^1.0.1` - Icons
- `font_awesome_flutter: ^10.7.0` - Font Awesome icons
- `iconsax: ^0.0.8` - Iconsax icons
- `smooth_page_indicator: ^1.1.0` - Page indicators

## 🎯 Features

### 🔐 Authentication

- Intro screen
- Login & Register
- Forgot password
- Google Sign-In

### 📊 Dashboard

- Overview statistik
- Quick access menu
- Notifikasi terbaru

### ✅ Absensi

- Absensi karyawan
- Absensi siswa
- Absen masuk/pulang/istirahat
- History absensi
- QR Code presensi

### 📚 Akademik

- Jadwal pelajaran
- Kemajuan belajar
- Cek nilai
- Mata pelajaran
- Tugas akhir
- Data akademik

### 👤 Profile

- Kelola akun
- Edit profile

### ⚙️ Settings

- Notifikasi
- Bahasa
- Tentang aplikasi
- Panduan pengguna
- Akreditasi
- Kontak
- Privacy & Security

### 💬 Chat

- Chat bot
- Messenger
- Konsultasi instruktur

### 📰 Berita

- List berita
- Detail berita

### 📷 QR Scanner

- Scan QR code
- Camera integration

## 🛠️ Development

### Code Style

- Gunakan `const` constructor kapanpun memungkinkan
- Follow Dart style guide
- Gunakan meaningful variable names
- Extract widgets untuk reusability
- Tambahkan comments untuk kode kompleks

### Testing

```bash
# Run all tests
flutter test

# Run specific test
flutter test test/widget_test.dart
```

## 📱 Troubleshooting

### Emulator Kehabisan Memory

Jika aplikasi crash karena low memory:

1. Tingkatkan RAM emulator (min 3GB)
2. Gunakan device fisik
3. Jalankan dalam profile mode: `flutter run --profile`

### Build Errors

```bash
# Clean build
flutter clean
flutter pub get
flutter run
```

## 📄 License

This project is private and proprietary to LPK Zakiyah.

## 👥 Team

Development Team LPK Zakiyah

## 📞 Support

Untuk bantuan dan pertanyaan, hubungi tim development.
