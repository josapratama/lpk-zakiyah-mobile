# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-02-18

### Added

- Role-based access control system (Admin & User roles)
- User status management (Pending, Approved, Rejected, Suspended)
- Admin dashboard with statistics and quick actions
- User management page for admin (approve/reject/suspend users)
- Material management system (Admin create, User view)
- Schedule management system (Admin create, User view)
- QR code based attendance system
- Google Sign-In authentication
- Multi-language support (Indonesian & English)
- Admin setup utility for creating first admin
- Pending approval page for new registrations
- Registration rejected and account suspended pages
- Route guard service for access control
- User model with role and status fields
- Language provider for internationalization

### Changed

- Updated authentication flow to support role-based routing
- Improved dashboard UI with better statistics display
- Enhanced login page with admin setup link
- Refactored services to support role-based features

### Fixed

- Google Sign-In now creates Firestore document for new users
- Fixed overflow issues in admin dashboard statistics cards
- Fixed LanguageProvider errors in pending approval page
- Fixed admin dashboard statistics loading

### Security

- Added Firebase sensitive files to .gitignore
- Implemented Firestore security rules for role-based access
- Protected admin routes from unauthorized access

## [0.1.0] - Initial Release

### Added

- Basic authentication (Email/Password)
- Firebase integration
- Basic dashboard
- Profile management
- Chat bot feature
- News/Berita feature with like and comment
- QR code scanner for attendance
- Settings page
