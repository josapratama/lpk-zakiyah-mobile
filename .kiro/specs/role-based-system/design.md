# Role-Based System - Design Document

## Overview

This design document outlines the technical architecture for implementing a role-based access control system in a Flutter application with Firebase backend. The system differentiates between Admin and User (Siswa/Karyawan) roles, providing distinct dashboards and feature sets for each role.

The implementation follows a clean architecture pattern with clear separation between:

- Presentation layer (UI screens and widgets)
- Business logic layer (providers and controllers)
- Data layer (services and repositories)
- Domain layer (models and entities)

### Key Design Principles

1. **Role-Based Access Control (RBAC)**: All features are gated by user role and status
2. **Status-Based Authentication**: Users must be approved before accessing the system
3. **Separation of Concerns**: Clear boundaries between admin and user features
4. **Scalability**: Designed to support additional roles in the future
5. **Security First**: Firebase Security Rules enforce server-side access control

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Flutter Application                      │
├─────────────────────────────────────────────────────────────┤
│  Presentation Layer                                          │
│  ├─ Admin Dashboard & Screens                               │
│  ├─ User Dashboard & Screens                                │
│  └─ Shared Components                                        │
├─────────────────────────────────────────────────────────────┤
│  Business Logic Layer                                        │
│  ├─ Auth Provider (role & status management)                │
│  ├─ User Management Provider                                │
│  ├─ Material Provider                                        │
│  └─ Schedule Provider                                        │
├─────────────────────────────────────────────────────────────┤
│  Data Layer                                                  │
│  ├─ Auth Service (enhanced with status checks)              │
│  ├─ User Service (CRUD + approval workflow)                 │
│  ├─ Material Service (CRUD operations)                      │
│  └─ Schedule Service (CRUD operations)                      │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│                     Firebase Backend                         │
├─────────────────────────────────────────────────────────────┤
│  Firebase Auth (authentication)                              │
│  Cloud Firestore (data storage)                              │
│  Firebase Storage (file uploads)                             │
│  Cloud Functions (notifications, scheduled tasks)            │
└─────────────────────────────────────────────────────────────┘
```

### Authentication Flow

```mermaid
flowchart TD
    A[User Opens App] --> B{Logged In?}
    B -->|No| C[Show Login/Register]
    B -->|Yes| D{Check User Status}

    C --> E[Login/Register]
    E --> D

    D -->|Pending| F[Show Pending Message]
    D -->|Rejected| G[Show Rejected Message]
    D -->|Suspended| H[Show Suspended Message]
    D -->|Approved| I{Check Role}

    F --> J[Logout]
    G --> J
    H --> J

    I -->|Admin| K[Admin Dashboard]
    I -->|User| L[User Dashboard]
```

### Data Flow Architecture

```mermaid
flowchart LR
    A[UI Screen] --> B[Provider/Controller]
    B --> C[Service Layer]
    C --> D[Firebase]
    D --> C
    C --> B
    B --> A

    B --> E[Local State]
    E --> A
```

## Components and Interfaces

### 1. Enhanced Auth Service

Extends the existing `AuthService` to include status checking and role-based routing.

**New Methods:**

```dart
class AuthService {
  // Existing methods remain unchanged

  // New methods for role-based system
  Future<UserStatus> getUserStatus(String userId);
  Future<bool> canUserLogin(String userId);
  Future<void> registerWithProfile({
    required String email,
    required String password,
    required String displayName,
    required String phoneNumber,
    required String address,
    required String userType,
  });
}
```

### 2. User Management Service

Handles all user-related operations including approval workflow.

**Interface:**

```dart
class UserManagementService {
  // User CRUD operations
  Future<void> createUser({
    required String email,
    required String displayName,
    required String role,
    required String userType,
    String? phoneNumber,
    String? address,
  });

  Future<void> updateUser(String userId, Map<String, dynamic> updates);
  Future<void> deleteUser(String userId);

  // Approval workflow
  Future<void> approveUser(String userId, String approvedBy);
  Future<void> rejectUser(String userId, String rejectedBy, String reason);
  Future<List<UserModel>> getPendingUsers();

  // Status management
  Future<void> suspendUser(String userId, String reason);
  Future<void> activateUser(String userId);

  // Role management
  Future<void> changeUserRole(String userId, String newRole);

  // Queries
  Stream<List<UserModel>> getAllUsers();
  Stream<List<UserModel>> getUsersByStatus(String status);
  Stream<List<UserModel>> getUsersByRole(String role);
  Future<UserModel?> getUserById(String userId);

  // Statistics
  Future<Map<String, int>> getUserStatistics();
}
```

### 3. Material Service

Manages learning materials with CRUD operations and access control.

**Interface:**

```dart
class MaterialService {
  // CRUD operations
  Future<String> createMaterial({
    required String title,
    required String description,
    required String category,
    required String fileUrl,
    required String fileType,
    required String createdBy,
    String? thumbnailUrl,
  });

  Future<void> updateMaterial(String materialId, Map<String, dynamic> updates);
  Future<void> deleteMaterial(String materialId);

  // Publishing
  Future<void> publishMaterial(String materialId);
  Future<void> unpublishMaterial(String materialId);

  // Queries
  Stream<List<MaterialModel>> getPublishedMaterials();
  Stream<List<MaterialModel>> getAllMaterials(); // Admin only
  Stream<List<MaterialModel>> getMaterialsByCategory(String category);
  Future<MaterialModel?> getMaterialById(String materialId);

  // Statistics
  Future<void> incrementViewCount(String materialId);
  Future<void> incrementDownloadCount(String materialId);

  // File upload
  Future<String> uploadMaterialFile(String filePath, String fileName);
  Future<void> deleteMaterialFile(String fileUrl);
}
```

### 4. Schedule Service

Manages class schedules with participant tracking.

**Interface:**

```dart
class ScheduleService {
  // CRUD operations
  Future<String> createSchedule({
    required String title,
    required String description,
    required String instructor,
    required String instructorId,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String location,
    required String type,
    required int maxParticipants,
    required String createdBy,
    String? meetingLink,
  });

  Future<void> updateSchedule(String scheduleId, Map<String, dynamic> updates);
  Future<void> deleteSchedule(String scheduleId);

  // Status management
  Future<void> cancelSchedule(String scheduleId, String reason);
  Future<void> completeSchedule(String scheduleId);

  // Participant management
  Future<void> addParticipant(String scheduleId, String userId);
  Future<void> removeParticipant(String scheduleId, String userId);
  Future<List<String>> getParticipants(String scheduleId);

  // Queries
  Stream<List<ScheduleModel>> getAllSchedules();
  Stream<List<ScheduleModel>> getUpcomingSchedules();
  Stream<List<ScheduleModel>> getUserSchedules(String userId);
  Stream<List<ScheduleModel>> getSchedulesByDate(DateTime date);
  Future<ScheduleModel?> getScheduleById(String scheduleId);
}
```

### 5. Route Guard Service

Handles role-based routing and access control.

**Interface:**

```dart
class RouteGuardService {
  Future<bool> canAccessRoute(String route, String userId);
  Future<String> getInitialRoute(String userId);
  bool isAdminRoute(String route);
  bool isUserRoute(String route);
}
```

## Data Models

### UserModel

```dart
class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String role; // 'admin' | 'user'
  final String status; // 'pending' | 'approved' | 'rejected' | 'suspended'
  final String userType; // 'siswa' | 'karyawan' | 'admin'
  final String? phoneNumber;
  final String? address;
  final String? photoURL;
  final DateTime? registrationDate;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final String? suspensionReason;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Methods
  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isSuspended => status == 'suspended';
  bool get isAdmin => role == 'admin';
  bool get canLogin => isApproved && !isSuspended;
}
```

### MaterialModel

````dart
class MaterialModel {
  final String id;
  final String title;
  final String description;
  final String categor

### MaterialModel

```dart
class MaterialModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String fileUrl;
  final String fileType; // 'pdf' | 'video' | 'document'
  final String? thumbnailUrl;
  final String createdBy;
  final String createdByName;
  final bool isPublished;
  final int viewCount;
  final int downloadCount;
  final DateTime createdAt;
  final DateTime updatedAt;
}
````

### ScheduleModel

```dart
class ScheduleModel {
  final String id;
  final String title;
  final String description;
  final String instructor;
  final String instructorId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String location;
  final String type; // 'online' | 'offline'
  final String? meetingLink;
  final List<String> participants;
  final int maxParticipants;
  final String status; // 'scheduled' | 'ongoing' | 'completed' | 'cancelled'
  final String? cancellationReason;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Methods
  bool get isFull => participants.length >= maxParticipants;
  bool get isUpcoming => date.isAfter(DateTime.now()) && status == 'scheduled';
  bool get isPast => date.isBefore(DateTime.now());
}
```

## Database Schema

### Firestore Collections

#### users Collection

```
users/{userId}
  - email: string
  - displayName: string
  - role: string ('admin' | 'user')
  - status: string ('pending' | 'approved' | 'rejected' | 'suspended')
  - userType: string ('siswa' | 'karyawan' | 'admin')
  - phoneNumber: string (optional)
  - address: string (optional)
  - photoURL: string (optional)
  - registrationDate: timestamp
  - approvedBy: string (optional)
  - approvedAt: timestamp (optional)
  - rejectionReason: string (optional)
  - suspensionReason: string (optional)
  - createdAt: timestamp
  - updatedAt: timestamp
```

**Indexes Required:**

- Composite: status (ASC) + createdAt (DESC)
- Composite: role (ASC) + status (ASC)
- Single: status

#### materials Collection

```
materials/{materialId}
  - title: string
  - description: string
  - category: string
  - fileUrl: string
  - fileType: string ('pdf' | 'video' | 'document')
  - thumbnailUrl: string (optional)
  - createdBy: string (userId)
  - createdByName: string
  - isPublished: boolean
  - viewCount: number
  - downloadCount: number
  - createdAt: timestamp
  - updatedAt: timestamp
```

**Indexes Required:**

- Composite: isPublished (ASC) + createdAt (DESC)
- Composite: category (ASC) + isPublished (ASC) + createdAt (DESC)

#### schedules Collection

```
schedules/{scheduleId}
  - title: string
  - description: string
  - instructor: string
  - instructorId: string (userId)
  - date: timestamp
  - startTime: string
  - endTime: string
  - location: string
  - type: string ('online' | 'offline')
  - meetingLink: string (optional)
  - participants: array of strings (userIds)
  - maxParticipants: number
  - status: string ('scheduled' | 'ongoing' | 'completed' | 'cancelled')
  - cancellationReason: string (optional)
  - createdBy: string (userId)
  - createdAt: timestamp
  - updatedAt: timestamp
```

**Indexes Required:**

- Composite: date (ASC) + status (ASC)
- Composite: status (ASC) + date (ASC)
- Array-contains: participants

## Firebase Security Rules

### Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }

    function getUserData() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data;
    }

    function isAdmin() {
      return isAuthenticated() && getUserData().role == 'admin';
    }

    function isApprovedUser() {
      return isAuthenticated() && getUserData().status == 'approved';
    }

    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }

    // Users collection
    match /users/{userId} {
      // Anyone can create (for registration)
      allow create: if isAuthenticated();

      // Users can read their own data, admins can read all
      allow read: if isOwner(userId) || isAdmin();

      // Users can update their own profile (except role and status)
      // Admins can update everything
      allow update: if (isOwner(userId) &&
                       !request.resource.data.diff(resource.data).affectedKeys().hasAny(['role', 'status']))
                       || isAdmin();

      // Only admins can delete
      allow delete: if isAdmin();
    }

    // Materials collection
    match /materials/{materialId} {
      // Approved users can read published materials
      // Admins can read all materials
      allow read: if (isApprovedUser() && resource.data.isPublished == true) || isAdmin();

      // Only admins can write
      allow create, update, delete: if isAdmin();
    }

    // Schedules collection
    match /schedules/{scheduleId} {
      // Approved users can read schedules they're part of
      // Admins can read all schedules
      allow read: if (isApprovedUser() && request.auth.uid in resource.data.participants) || isAdmin();

      // Only admins can write
      allow create, update, delete: if isAdmin();
    }

    // Attendance collection (existing)
    match /attendance/{attendanceId} {
      // Users can read their own attendance
      // Admins can read all
      allow read: if isOwner(resource.data.userId) || isAdmin();

      // Users can create their own attendance
      // Admins can create any
      allow create: if (isApprovedUser() && request.auth.uid == request.resource.data.userId) || isAdmin();

      // Only admins can update/delete
      allow update, delete: if isAdmin();
    }

    // News collection (existing)
    match /news/{newsId} {
      // All approved users can read
      allow read: if isApprovedUser();

      // Only admins can write
      allow create, update, delete: if isAdmin();
    }
  }
}
```

### Firebase Storage Security Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {

    function isAuthenticated() {
      return request.auth != null;
    }

    function isAdmin() {
      return isAuthenticated() &&
             firestore.get(/databases/(default)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    // Profile photos
    match /profile_photos/{userId}/{fileName} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated() && request.auth.uid == userId;
    }

    // Material files
    match /materials/{fileName} {
      allow read: if isAuthenticated();
      allow write: if isAdmin();
    }

    // Material thumbnails
    match /material_thumbnails/{fileName} {
      allow read: if isAuthenticated();
      allow write: if isAdmin();
    }
  }
}
```

## UI Components

### Admin Dashboard

**Layout:**

```
┌─────────────────────────────────────────────────────────────┐
│  Admin Dashboard                                    [Profile]│
├─────────────────────────────────────────────────────────────┤
│  Statistics Cards (4 columns)                                │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐      │
│  │ Total    │ │ Pending  │ │ Today's  │ │ Active   │      │
│  │ Users    │ │ Approval │ │ Attend.  │ │ Schedule │      │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘      │
├─────────────────────────────────────────────────────────────┤
│  Quick Actions (Grid)                                        │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐       │
│  │ Pending      │ │ Generate     │ │ Create       │       │
│  │ Registrations│ │ QR Code      │ │ Schedule     │       │
│  │ [Badge: 5]   │ │              │ │              │       │
│  └──────────────┘ └──────────────┘ └──────────────┘       │
│  ┌──────────────┐ ┌──────────────┐ ┌──────────────┐       │
│  │ Upload       │ │ View All     │ │ Manage       │       │
│  │ Material     │ │ Attendance   │ │ Users        │       │
│  └──────────────┘ └──────────────┘ └──────────────┘       │
├─────────────────────────────────────────────────────────────┤
│  Recent Activity                                             │
│  - User X registered (2 min ago)                            │
│  - Material Y uploaded (15 min ago)                         │
│  - Schedule Z created (1 hour ago)                          │
└─────────────────────────────────────────────────────────────┘
```

**Navigation:**

- Drawer menu with sections:
  - Dashboard
  - User Management
  - Material Management
  - Schedule Management
  - Attendance Reports
  - QR Code Generator
  - Settings

### User Dashboard

**Layout:**

```
┌─────────────────────────────────────────────────────────────┐
│  Welcome, [User Name]                           [Profile]   │
├─────────────────────────────────────────────────────────────┤
│  Personal Stats (2 columns)                                 │
│  ┌──────────────────────┐ ┌──────────────────────┐        │
│  │ Attendance Rate      │ │ Completed Tasks      │        │
│  │ 85%                  │ │ 12/15                │        │
│  └──────────────────────┘ └──────────────────────┘        │
├─────────────────────────────────────────────────────────────┤
│  Attendance Reminder                                         │
│  ⚠️ Belum absen hari ini                                    │
│  [Scan QR Code]                                             │
├─────────────────────────────────────────────────────────────┤
│  Upcoming Schedule (Today & Tomorrow)                        │
│  📅 Flutter Basics - Today 09:00-11:00                      │
│  📅 Database Design - Tomorrow 13:00-15:00                  │
├─────────────────────────────────────────────────────────────┤
│  Recent Materials                                            │
│  📄 Introduction to Flutter                                 │
│  📄 Dart Programming Basics                                 │
├─────────────────────────────────────────────────────────────┤
│  Recent News                                                 │
│  📰 Holiday Announcement                                     │
│  📰 New Course Available                                     │
└─────────────────────────────────────────────────────────────┘
```

**Navigation:**

- Bottom navigation bar:
  - Home (Dashboard)
  - Schedule
  - Materials
  - Attendance
  - Profile
- Drawer menu for additional features

### Registration Screen

**Self-Registration Form:**

```
┌─────────────────────────────────────────────────────────────┐
│  Register                                                    │
├─────────────────────────────────────────────────────────────┤
│  Full Name:        [________________]                       │
│  Email:            [________________]                       │
│  Password:         [________________]                       │
│  Confirm Password: [________________]                       │
│  Phone Number:     [________________]                       │
│  Address:          [________________]                       │
│                    [________________]                       │
│  User Type:        ○ Siswa  ○ Karyawan                     │
│                                                              │
│  [Register]                                                  │
│                                                              │
│  Already have an account? [Login]                           │
└─────────────────────────────────────────────────────────────┘
```

**Pending Approval Screen:**

```
┌─────────────────────────────────────────────────────────────┐
│                                                              │
│                    ⏳                                        │
│                                                              │
│  Registration Pending                                        │
│                                                              │
│  Your registration is being reviewed by an administrator.   │
│  You will receive a notification once approved.             │
│                                                              │
│  [Logout]                                                    │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

### User Management Screen (Admin)

**Pending Registrations Tab:**

```
┌─────────────────────────────────────────────────────────────┐
│  Pending Registrations                          [Refresh]   │
├─────────────────────────────────────────────────────────────┤
│  ┌────────────────────────────────────────────────────────┐│
│  │ John Doe                                    [View]     ││
│  │ john@example.com • Siswa                               ││
│  │ Registered: 2 hours ago                                ││
│  │ [Approve] [Reject]                                     ││
│  └────────────────────────────────────────────────────────┘│
│  ┌────────────────────────────────────────────────────────┐│
│  │ Jane Smith                                  [View]     ││
│  │ jane@example.com • Karyawan                            ││
│  │ Registered: 1 day ago                                  ││
│  │ [Approve] [Reject]                                     ││
│  └────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────┘
```

**All Users Tab:**

```
┌─────────────────────────────────────────────────────────────┐
│  All Users                    [Search] [Filter] [Add User]  │
├─────────────────────────────────────────────────────────────┤
│  Filters: [All] [Admin] [User] [Pending] [Approved]        │
├─────────────────────────────────────────────────────────────┤
│  ┌────────────────────────────────────────────────────────┐│
│  │ Admin User                                  [Edit]     ││
│  │ admin@example.com • Admin • Approved                   ││
│  │ [Change Role] [Suspend] [Delete]                       ││
│  └────────────────────────────────────────────────────────┘│
│  ┌────────────────────────────────────────────────────────┐│
│  │ Student One                                 [Edit]     ││
│  │ student@example.com • User • Approved                  ││
│  │ [Change Role] [Suspend] [Delete]                       ││
│  └────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────┘
```

### Material Management Screen (Admin)

**Material List:**

```
┌─────────────────────────────────────────────────────────────┐
│  Learning Materials          [Search] [Filter] [Add Material]│
├─────────────────────────────────────────────────────────────┤
│  Categories: [All] [Programming] [Database] [Design]        │
├─────────────────────────────────────────────────────────────┤
│  ┌────────────────────────────────────────────────────────┐│
│  │ 📄 Introduction to Flutter                 [Published] ││
│  │ Programming • PDF • 1.2 MB                             ││
│  │ Views: 45 • Downloads: 23                              ││
│  │ [Edit] [Unpublish] [Delete]                            ││
│  └────────────────────────────────────────────────────────┘│
│  ┌────────────────────────────────────────────────────────┐│
│  │ 🎥 Database Design Tutorial                [Draft]     ││
│  │ Database • Video • 125 MB                              ││
│  │ Views: 0 • Downloads: 0                                ││
│  │ [Edit] [Publish] [Delete]                              ││
│  └────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────┘
```

**Add/Edit Material Form:**

```
┌─────────────────────────────────────────────────────────────┐
│  Add Material                                                │
├─────────────────────────────────────────────────────────────┤
│  Title:        [________________]                           │
│  Description:  [________________]                           │
│                [________________]                           │
│  Category:     [Programming ▼]                              │
│  File Type:    ○ PDF  ○ Video  ○ Document                  │
│  File:         [Choose File] [Upload]                       │
│  Thumbnail:    [Choose Image] (optional)                    │
│  Status:       ☑ Publish immediately                        │
│                                                              │
│  [Save] [Cancel]                                             │
└─────────────────────────────────────────────────────────────┘
```

### Schedule Management Screen (Admin)

**Schedule List:**

```
┌─────────────────────────────────────────────────────────────┐
│  Class Schedules             [Calendar] [List] [Add Schedule]│
├─────────────────────────────────────────────────────────────┤
│  Filter: [Upcoming] [Today] [This Week] [All]               │
├─────────────────────────────────────────────────────────────┤
│  ┌────────────────────────────────────────────────────────┐│
│  │ Flutter Basics                                         ││
│  │ 📅 Today, 09:00-11:00 • 📍 Room A1 • 👥 15/30         ││
│  │ Instructor: John Doe • Status: Scheduled               ││
│  │ [View Participants] [Edit] [Cancel]                    ││
│  └────────────────────────────────────────────────────────┘│
│  ┌────────────────────────────────────────────────────────┐│
│  │ Database Design                                        ││
│  │ 📅 Tomorrow, 13:00-15:00 • 💻 Online • 👥 20/25       ││
│  │ Instructor: Jane Smith • Status: Scheduled             ││
│  │ [View Participants] [Edit] [Cancel]                    ││
│  └────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────┘
```

**Add/Edit Schedule Form:**

```
┌─────────────────────────────────────────────────────────────┐
│  Create Schedule                                             │
├─────────────────────────────────────────────────────────────┤
│  Title:        [________________]                           │
│  Description:  [________________]                           │
│  Instructor:   [Select Instructor ▼]                        │
│  Date:         [📅 Select Date]                             │
│  Start Time:   [09:00 ▼]                                    │
│  End Time:     [11:00 ▼]                                    │
│  Type:         ○ Online  ○ Offline                          │
│  Location:     [________________]                           │
│  Meeting Link: [________________] (for online)              │
│  Max Participants: [30]                                     │
│                                                              │
│  [Create] [Cancel]                                           │
└─────────────────────────────────────────────────────────────┘
```

## Correctness Properties

A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.

### User Management Properties

**Property 1: Status-based login access**
_For any_ user account, login should succeed if and only if the user's status is 'approved' and not 'suspended'
**Validates: Requirements US-1.5, US-1.6, US-7.6**

**Property 2: Pending user query completeness**
_For any_ set of users in the database, querying for pending users should return all and only users with status 'pending'
**Validates: Requirements US-1.1**

**Property 3: Approval state transition**
_For any_ pending user, when an admin approves them, the user's status should change to 'approved', approvedBy should be set to the admin's ID, and approvedAt should be set to the current timestamp
**Validates: Requirements US-1.3**

**Property 4: Rejection state transition**
_For any_ pending user, when an admin rejects them with a reason, the user's status should change to 'rejected' and the rejection reason should be stored
**Validates: Requirements US-1.3**

**Property 5: User CRUD operations persistence**
_For any_ user data update (create, edit, suspend, delete, role change), the operation should persist to the database and be immediately queryable
**Validates: Requirements US-2.1, US-2.2, US-2.3, US-2.4, US-2.5**

**Property 6: Role change affects permissions**
_For any_ user, when their role changes from 'user' to 'admin' or vice versa, their access permissions should immediately reflect the new role
**Validates: Requirements US-2.5**

### Material Management Properties

**Property 7: Published materials visibility**
_For any_ set of materials, querying published materials should return all and only materials where isPublished is true
**Validates: Requirements US-8.1**

**Property 8: Material CRUD round-trip**
_For any_ material, creating it with specific data, then retrieving it by ID should return an equivalent material with all fields preserved
**Validates: Requirements US-3.1, US-3.2**

**Property 9: Publish/unpublish toggle**
_For any_ material, publishing then unpublishing (or vice versa) should correctly toggle the isPublished flag
**Validates: Requirements US-3.3**

**Property 10: Category filtering**
_For any_ category and set of materials, filtering by that category should return all and only materials with that category value
**Validates: Requirements US-3.6, US-8.2**

**Property 11: Statistics increment**
_For any_ material, incrementing view count or download count should increase the respective counter by exactly 1
**Validates: Requirements US-3.5, US-8.4**

**Property 12: Material deletion cleanup**
_For any_ material with an associated file, deleting the material should also delete the file from storage
**Validates: Requirements US-3.4**

### Schedule Management Properties

**Property 13: Schedule CRUD round-trip**
_For any_ schedule, creating it with specific data, then retrieving it by ID should return an equivalent schedule with all fields preserved
**Validates: Requirements US-4.1, US-4.2, US-4.3, US-4.5**

**Property 14: Participant limit enforcement**
_For any_ schedule with maxParticipants set to N, the participants list should never exceed N entries
**Validates: Requirements US-4.4**

**Property 15: Schedule date filtering**
_For any_ date and set of schedules, filtering by that date should return all and only schedules with that date value
**Validates: Requirements US-9.1, US-9.4**

**Property 16: User schedule membership**
_For any_ user and schedule, the user should appear in the schedule query results if and only if their userId is in the schedule's participants array
**Validates: Requirements US-9.1, US-4.7**

**Property 17: Schedule status transitions**
_For any_ schedule, status transitions should follow the valid state machine: scheduled → ongoing → completed, or scheduled → cancelled
**Validates: Requirements US-4.6**

**Property 18: Online schedule meeting link requirement**
_For any_ schedule with type 'online', the meetingLink field should be non-empty
**Validates: Requirements US-4.5, US-9.3**

### Registration Properties

**Property 19: Self-registration initial status**
_For any_ new user registering through self-registration, their initial status should be 'pending' and role should be 'user'
**Validates: Requirements US-7.1, US-7.6**

**Property 20: Registration data completeness**
_For any_ user registration, all required fields (email, displayName, phoneNumber, address, userType) should be stored in the database
**Validates: Requirements US-7.2, US-7.3**

### Attendance Properties

**Property 21: QR code expiration**
_For any_ QR code with a validity period, scanning it after the expiration time should fail
**Validates: Requirements US-6.5**

**Property 22: Daily attendance uniqueness**
_For any_ user and date, there should be at most one attendance record for that user on that date
**Validates: Requirements US-10.3**

**Property 23: Attendance history completeness**
_For any_ user, querying their attendance history should return all and only attendance records where userId matches
**Validates: Requirements US-10.4**

### Access Control Properties

**Property 24: Admin-only material write access**
_For any_ material write operation (create, update, delete), it should succeed if and only if the requesting user has role 'admin'
**Validates: Requirements US-3.1, US-3.3, US-3.4**

**Property 25: Admin-only schedule write access**
_For any_ schedule write operation (create, update, delete, cancel), it should succeed if and only if the requesting user has role 'admin'
**Validates: Requirements US-4.1, US-4.6**

**Property 26: Approved user read access**
_For any_ read operation on materials or schedules, it should succeed if and only if the requesting user has status 'approved'
**Validates: Requirements US-8.1, US-9.1**

**Property 27: User data privacy**
_For any_ user, reading another user's personal data should fail unless the requesting user is an admin
**Validates: Requirements US-1.2**

## Error Handling

### Authentication Errors

| Error Code               | Description               | User Message                                | Action                  |
| ------------------------ | ------------------------- | ------------------------------------------- | ----------------------- |
| AUTH_PENDING             | User status is pending    | "Your registration is pending approval"     | Show pending screen     |
| AUTH_REJECTED            | User status is rejected   | "Your registration was rejected: {reason}"  | Show rejection message  |
| AUTH_SUSPENDED           | User account is suspended | "Your account has been suspended: {reason}" | Show suspension message |
| AUTH_INVALID_CREDENTIALS | Invalid email/password    | "Invalid email or password"                 | Allow retry             |
| AUTH_USER_NOT_FOUND      | User doesn't exist        | "No account found with this email"          | Suggest registration    |
| AUTH_WEAK_PASSWORD       | Password too weak         | "Password must be at least 8 characters"    | Show requirements       |

### Validation Errors

| Error Code                   | Description             | User Message                            |
| ---------------------------- | ----------------------- | --------------------------------------- |
| VALIDATION_REQUIRED_FIELD    | Required field missing  | "{Field} is required"                   |
| VALIDATION_INVALID_EMAIL     | Invalid email format    | "Please enter a valid email address"    |
| VALIDATION_INVALID_PHONE     | Invalid phone format    | "Please enter a valid phone number"     |
| VALIDATION_PASSWORD_MISMATCH | Passwords don't match   | "Passwords do not match"                |
| VALIDATION_FILE_TOO_LARGE    | File exceeds size limit | "File size must be less than {limit}MB" |
| VALIDATION_INVALID_FILE_TYPE | Unsupported file type   | "Only {types} files are supported"      |

### Business Logic Errors

| Error Code           | Description              | User Message                                       | Recovery                |
| -------------------- | ------------------------ | -------------------------------------------------- | ----------------------- |
| SCHEDULE_FULL        | Schedule at capacity     | "This class is full"                               | Show waitlist option    |
| SCHEDULE_PAST        | Schedule date has passed | "Cannot register for past schedules"               | Show upcoming schedules |
| ATTENDANCE_DUPLICATE | Already checked in today | "You have already checked in today"                | Show attendance history |
| QR_EXPIRED           | QR code has expired      | "This QR code has expired"                         | Contact admin           |
| QR_INVALID           | QR code is invalid       | "Invalid QR code"                                  | Try again               |
| PERMISSION_DENIED    | Insufficient permissions | "You don't have permission to perform this action" | Contact admin           |

### Network Errors

| Error Code      | Description            | User Message                                  | Recovery                       |
| --------------- | ---------------------- | --------------------------------------------- | ------------------------------ |
| NETWORK_TIMEOUT | Request timed out      | "Connection timed out. Please try again"      | Retry with exponential backoff |
| NETWORK_OFFLINE | No internet connection | "No internet connection"                      | Show offline mode              |
| NETWORK_ERROR   | General network error  | "Network error. Please check your connection" | Retry button                   |

### Error Handling Strategy

1. **User-Facing Errors**: Show clear, actionable messages in the user's language
2. **Logging**: Log all errors with context for debugging
3. **Retry Logic**: Implement exponential backoff for transient errors
4. **Offline Support**: Cache data for offline viewing where appropriate
5. **Error Boundaries**: Catch and handle errors at appropriate levels
6. **Validation**: Validate input on client-side before server submission

## Testing Strategy

### Dual Testing Approach

This feature requires both unit testing and property-based testing to ensure comprehensive coverage:

- **Unit tests**: Verify specific examples, edge cases, and error conditions
- **Property tests**: Verify universal properties across all inputs
- Both approaches are complementary and necessary for complete validation

### Unit Testing

Unit tests focus on:

- Specific user flows (registration, approval, login)
- Edge cases (empty fields, invalid formats, boundary conditions)
- Error handling (network failures, validation errors)
- Integration points between services
- UI component rendering and interactions

**Example Unit Tests:**

```dart
// Test specific registration flow
test('User registration creates pending user', () async {
  final result = await authService.registerWithProfile(
    email: 'test@example.com',
    password: 'password123',
    displayName: 'Test User',
    phoneNumber: '08123456789',
    address: 'Test Address',
    userType: 'siswa',
  );

  expect(result.status, equals('pending'));
  expect(result.role, equals('user'));
});

// Test edge case
test('Empty material title is rejected', () async {
  expect(
    () => materialService.createMaterial(
      title: '',
      description: 'Test',
      category: 'Programming',
      fileUrl: 'url',
      fileType: 'pdf',
      createdBy: 'admin123',
    ),
    throwsA(isA<ValidationException>()),
  );
});
```

### Property-Based Testing

Property tests verify universal properties across many randomly generated inputs. Each property test should:

- Run minimum 100 iterations
- Generate random valid inputs
- Verify the property holds for all inputs
- Include a comment tag referencing the design property

**Property Testing Library**: Use `test` package with custom generators or `faker` for random data generation.

**Configuration:**

```dart
// Each property test should run at least 100 iterations
const int propertyTestIterations = 100;
```

**Example Property Tests:**

```dart
// Feature: role-based-system, Property 1: Status-based login access
test('Property 1: Login succeeds iff user is approved and not suspended', () async {
  for (int i = 0; i < propertyTestIterations; i++) {
    final user = generateRandomUser();
    final canLogin = await authService.canUserLogin(user.id);

    expect(
      canLogin,
      equals(user.status == 'approved' && user.status != 'suspended'),
    );
  }
});

// Feature: role-based-system, Property 7: Published materials visibility
test('Property 7: Published materials query returns only published materials', () async {
  for (int i = 0; i < propertyTestIterations; i++) {
    // Create random set of materials with mixed published status
    final materials = await createRandomMaterials(count: 10);

    // Query published materials
    final published = await materialService.getPublishedMaterials().first;

    // Verify all returned materials are published
    expect(published.every((m) => m.isPublished), isTrue);

    // Verify all published materials are returned
    final expectedPublished = materials.where((m) => m.isPublished).length;
    expect(published.length, equals(expectedPublished));
  }
});

// Feature: role-based-system, Property 14: Participant limit enforcement
test('Property 14: Schedule participants never exceed max limit', () async {
  for (int i = 0; i < propertyTestIterations; i++) {
    final maxParticipants = Random().nextInt(50) + 1;
    final schedule = await createRandomSchedule(maxParticipants: maxParticipants);

    // Try to add more participants than allowed
    for (int j = 0; j < maxParticipants + 10; j++) {
      try {
        await scheduleService.addParticipant(schedule.id, 'user_$j');
      } catch (e) {
        // Expected to fail when full
      }
    }

    final updatedSchedule = await scheduleService.getScheduleById(schedule.id);
    expect(updatedSchedule!.participants.length, lessThanOrEqualTo(maxParticipants));
  }
});
```

### Test Coverage Goals

- **Unit Test Coverage**: Minimum 80% code coverage
- **Property Test Coverage**: All 27 correctness properties must have corresponding tests
- **Integration Test Coverage**: All critical user flows (registration → approval → login → feature access)
- **UI Test Coverage**: Key screens and user interactions

### Testing Checklist

- [ ] All services have unit tests
- [ ] All 27 correctness properties have property tests
- [ ] All error cases are tested
- [ ] All validation rules are tested
- [ ] Firebase Security Rules are tested
- [ ] UI components are tested
- [ ] Integration flows are tested
- [ ] Performance tests for large datasets
- [ ] Accessibility tests for UI components

## Implementation Phases

### Phase 1: Foundation (MVP)

**Goal**: Basic role-based authentication and routing

1. Enhance UserModel with role and status fields
2. Update AuthService with status checking
3. Create RouteGuardService for role-based routing
4. Implement login flow with status checks
5. Create separate dashboard routes for admin/user
6. Update Firebase Security Rules

**Deliverables**:

- Users can be assigned roles and statuses
- Login checks status before allowing access
- Admin and User see different dashboards
- Security rules enforce access control

### Phase 2: User Management

**Goal**: Complete user management and approval workflow

1. Create UserManagementService
2. Implement self-registration with profile fields
3. Create pending approval screen
4. Build admin user management UI
5. Implement approval/rejection workflow
6. Add user CRUD operations for admin

**Deliverables**:

- Users can self-register with full profile
- Pending users see waiting screen
- Admin can approve/reject registrations
- Admin can manage all users

### Phase 3: Material Management

**Goal**: Learning materials CRUD for admin and viewing for users

1. Create MaterialModel and MaterialService
2. Implement file upload to Firebase Storage
3. Build admin material management UI
4. Create material list and detail screens for users
5. Implement category filtering
6. Add view/download statistics

**Deliverables**:

- Admin can upload and manage materials
- Users can view and download published materials
- Materials are organized by category
- Statistics track engagement

### Phase 4: Schedule Management

**Goal**: Class schedule management and viewing

1. Create ScheduleModel and ScheduleService
2. Build admin schedule management UI
3. Implement participant management
4. Create schedule viewing screens for users
5. Add calendar view
6. Implement schedule filtering

**Deliverables**:

- Admin can create and manage schedules
- Users can view their schedules
- Participant tracking works correctly
- Calendar and list views available

### Phase 5: Polish and Optimization

**Goal**: Improve UX and performance

1. Add loading states and error handling
2. Implement offline caching
3. Add push notifications
4. Optimize queries and indexes
5. Add data export functionality
6. Improve UI/UX based on feedback

**Deliverables**:

- Smooth user experience
- Offline support for viewing
- Notifications for important events
- Fast performance with large datasets

## Performance Considerations

### Database Optimization

1. **Firestore Indexes**: Create composite indexes for common queries
   - `users`: (status, createdAt), (role, status)
   - `materials`: (isPublished, createdAt), (category, isPublished, createdAt)
   - `schedules`: (date, status), (status, date)

2. **Query Limits**: Implement pagination for large lists
   - User list: 20 items per page
   - Material list: 15 items per page
   - Schedule list: 10 items per page

3. **Caching Strategy**:
   - Cache user profile data locally
   - Cache published materials for offline viewing
   - Cache upcoming schedules
   - Invalidate cache on updates

### File Upload Optimization

1. **Image Compression**: Compress images before upload
   - Thumbnails: max 200x200px, 80% quality
   - Profile photos: max 500x500px, 85% quality

2. **File Size Limits**:
   - PDF: max 10MB
   - Video: max 100MB
   - Images: max 5MB

3. **Upload Progress**: Show progress indicator for large files

### Real-time Updates

1. **Firestore Listeners**: Use streams for real-time data
   - Pending registrations count (admin)
   - New materials (users)
   - Schedule updates (users)

2. **Listener Management**: Properly dispose listeners to prevent memory leaks

### Network Optimization

1. **Lazy Loading**: Load data only when needed
2. **Prefetching**: Prefetch likely-needed data
3. **Retry Logic**: Exponential backoff for failed requests
4. **Offline Queue**: Queue operations when offline

## Security Considerations

### Authentication Security

1. **Password Requirements**:
   - Minimum 8 characters
   - Must contain letters and numbers
   - Optional: special characters

2. **Session Management**:
   - Auto-logout after 30 days of inactivity
   - Refresh tokens properly
   - Clear sensitive data on logout

3. **Email Verification**: Optional but recommended for production

### Data Security

1. **Input Validation**: Validate all user inputs on client and server
2. **SQL Injection Prevention**: Use parameterized queries (Firestore handles this)
3. **XSS Prevention**: Sanitize user-generated content
4. **File Upload Security**: Validate file types and scan for malware

### Access Control

1. **Server-Side Enforcement**: Firebase Security Rules enforce all access control
2. **Client-Side Checks**: UI hides unauthorized features (UX only, not security)
3. **Role Verification**: Always verify role on server before sensitive operations
4. **Status Verification**: Check user status on every authenticated request

### Privacy

1. **Data Minimization**: Only collect necessary user data
2. **User Consent**: Get consent for data collection
3. **Data Retention**: Define retention policies
4. **Right to Deletion**: Allow users to request data deletion

## Localization

The app supports Indonesian (id) and English (en) languages. All new features must include translations.

### Translation Keys

**User Management:**

```json
{
  "user_management": "Kelola User / User Management",
  "pending_registrations": "Pendaftaran Menunggu / Pending Registrations",
  "approve_user": "Setujui / Approve",
  "reject_user": "Tolak / Reject",
  "suspend_user": "Tangguhkan / Suspend",
  "user_approved": "User disetujui / User approved",
  "user_rejected": "User ditolak / User rejected",
  "pending_approval": "Menunggu Persetujuan / Pending Approval",
  "registration_pending_message": "Pendaftaran Anda sedang ditinjau / Your registration is being reviewed"
}
```

**Material Management:**

```json
{
  "materials": "Materi / Materials",
  "add_material": "Tambah Materi / Add Material",
  "edit_material": "Edit Materi / Edit Material",
  "delete_material": "Hapus Materi / Delete Material",
  "publish_material": "Publikasikan / Publish",
  "unpublish_material": "Batalkan Publikasi / Unpublish",
  "material_category": "Kategori / Category",
  "material_uploaded": "Materi berhasil diunggah / Material uploaded successfully"
}
```

**Schedule Management:**

```json
{
  "schedules": "Jadwal / Schedules",
  "add_schedule": "Tambah Jadwal / Add Schedule",
  "edit_schedule": "Edit Jadwal / Edit Schedule",
  "cancel_schedule": "Batalkan Jadwal / Cancel Schedule",
  "schedule_created": "Jadwal berhasil dibuat / Schedule created successfully",
  "class_full": "Kelas penuh / Class is full",
  "upcoming_schedules": "Jadwal Mendatang / Upcoming Schedules"
}
```

## Migration Strategy

### Existing Data Migration

1. **User Collection**: Add new fields to existing users

   ```dart
   // Migration script
   Future<void> migrateUsers() async {
     final users = await FirebaseFirestore.instance.collection('users').get();

     for (var doc in users.docs) {
       await doc.reference.update({
         'role': 'user', // Default role
         'status': 'approved', // Existing users are approved
         'userType': 'siswa', // Default type
         'registrationDate': FieldValue.serverTimestamp(),
       });
     }
   }
   ```

2. **First Admin Setup**: Manually set first admin in Firestore console

   ```
   users/{firstUserId}
     role: "admin"
     status: "approved"
     userType: "admin"
   ```

3. **Backward Compatibility**: Ensure existing features continue to work
   - Attendance system remains unchanged
   - News system remains unchanged
   - Dashboard shows appropriate content based on role

### Deployment Steps

1. **Preparation**:
   - Backup Firestore database
   - Test migration script on staging
   - Prepare rollback plan

2. **Database Migration**:
   - Run user migration script
   - Create Firestore indexes
   - Update Security Rules

3. **App Deployment**:
   - Deploy new app version
   - Monitor for errors
   - Verify all features work

4. **Post-Deployment**:
   - Set first admin manually
   - Test admin features
   - Test user features
   - Monitor performance

## Dependencies

### Flutter Packages

**Existing packages** (already in use):

- `firebase_core`: Firebase initialization
- `firebase_auth`: Authentication
- `cloud_firestore`: Database
- `firebase_storage`: File storage
- `provider`: State management
- `google_sign_in`: Google authentication

**New packages needed**:

- `file_picker`: ^6.0.0 - For selecting files to upload
- `cached_network_image`: ^3.3.0 - For efficient image loading
- `intl`: ^0.18.0 - For date/time formatting
- `flutter_local_notifications`: ^16.0.0 - For local notifications (optional)
- `path_provider`: ^2.1.0 - For file system access
- `permission_handler`: ^11.0.0 - For file permissions

### Firebase Configuration

**Firestore Indexes** (create in Firebase Console):

```
Collection: users
- status (ASC) + createdAt (DESC)
- role (ASC) + status (ASC)

Collection: materials
- isPublished (ASC) + createdAt (DESC)
- category (ASC) + isPublished (ASC) + createdAt (DESC)

Collection: schedules
- date (ASC) + status (ASC)
- status (ASC) + date (ASC)
```

**Storage Buckets**:

- `/profile_photos/{userId}/` - User profile photos
- `/materials/` - Learning material files
- `/material_thumbnails/` - Material thumbnail images

## Monitoring and Analytics

### Key Metrics to Track

1. **User Metrics**:
   - Total users by role
   - Pending registrations count
   - Approval/rejection rate
   - Active users (daily/weekly/monthly)

2. **Material Metrics**:
   - Total materials by category
   - View count per material
   - Download count per material
   - Most popular materials

3. **Schedule Metrics**:
   - Total schedules by status
   - Average participants per schedule
   - Schedule completion rate
   - Most popular time slots

4. **System Metrics**:
   - Login success/failure rate
   - API response times
   - Error rates by type
   - Storage usage

### Logging Strategy

1. **Error Logging**: Log all errors with context
2. **Audit Logging**: Log admin actions (approve, reject, delete)
3. **Performance Logging**: Log slow queries and operations
4. **User Activity**: Log key user actions for analytics

## Future Enhancements

### Phase 6 and Beyond

1. **Advanced Features**:
   - Email notifications for approvals
   - Push notifications for schedules
   - In-app messaging between users and admin
   - Advanced analytics dashboard
   - Data export (Excel, PDF)
   - Bulk user import

2. **Additional Roles**:
   - Instructor role (can create materials and schedules)
   - Moderator role (can approve users but limited admin access)
   - Guest role (read-only access)

3. **Enhanced Material Features**:
   - Video streaming
   - Interactive quizzes
   - Progress tracking
   - Certificates on completion

4. **Enhanced Schedule Features**:
   - Recurring schedules
   - Waitlist management
   - Automatic reminders
   - Integration with calendar apps

5. **Mobile App Features**:
   - Offline mode
   - Biometric authentication
   - Dark mode
   - Widget for quick attendance

## Conclusion

This design document provides a comprehensive blueprint for implementing a role-based access control system in the Flutter app. The architecture is scalable, secure, and follows Flutter best practices. The phased implementation approach allows for incremental delivery of value while maintaining system stability.

Key design decisions:

- Clean separation between admin and user features
- Status-based authentication for approval workflow
- Firebase Security Rules for server-side enforcement
- Property-based testing for correctness guarantees
- Localization support for Indonesian and English
- Performance optimization through caching and indexing

The implementation should follow the phases outlined, with each phase delivering working features that can be tested and validated before moving to the next phase.
