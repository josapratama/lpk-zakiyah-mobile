# Role-Based System - Requirements

## 📋 Overview

Sistem role-based untuk membedakan akses antara Admin dan User (Siswa/Karyawan) dengan fitur manajemen yang lengkap.

## 👥 User Roles

### 1. Admin

- **Akses Penuh**: Semua fitur admin dan user
- **Dashboard**: Dashboard khusus admin dengan statistik lengkap
- **Fitur Khusus**:
  - Kelola User (approve/reject pendaftaran)
  - Generate QR Code untuk absensi
  - Buat dan kelola materi pembelajaran
  - Buat dan kelola jadwal
  - Lihat semua data absensi
  - Kelola berita dan pengumuman
  - Export data (Excel/PDF)
  - Statistik dan analytics

### 2. User (Siswa/Karyawan)

- **Akses Terbatas**: Hanya fitur user
- **Dashboard**: Dashboard user dengan info personal
- **Fitur**:
  - Scan QR Code untuk absensi
  - Lihat jadwal pribadi
  - Lihat materi pembelajaran
  - Lihat nilai dan progress
  - Lihat riwayat absensi sendiri
  - Chat dengan instruktur
  - Lihat berita dan pengumuman

## 🔐 Registration Flow

### Option 1: Self-Registration (Recommended)

```
1. User daftar sendiri (email/password)
2. Status: "pending" (menunggu approval)
3. User tidak bisa login sampai di-approve
4. Admin menerima notifikasi ada pendaftaran baru
5. Admin review dan approve/reject
6. User menerima notifikasi hasil approval
7. Jika approved → User bisa login
8. Jika rejected → User tidak bisa login
```

### Option 2: Admin Registration

```
1. Admin login ke dashboard
2. Admin buka "Kelola User"
3. Admin klik "Tambah User Baru"
4. Admin isi data user (nama, email, role, dll)
5. Sistem generate password temporary
6. User menerima email dengan credentials
7. User login dan wajib ganti password
```

## 📊 Database Structure

### Users Collection

```json
{
  "userId": {
    "email": "user@example.com",
    "displayName": "John Doe",
    "role": "user" | "admin",
    "status": "pending" | "approved" | "rejected" | "suspended",
    "userType": "siswa" | "karyawan" | "admin",
    "registrationDate": timestamp,
    "approvedBy": "adminId",
    "approvedAt": timestamp,
    "photoURL": "url",
    "phoneNumber": "08123456789",
    "address": "Alamat lengkap",
    "createdAt": timestamp,
    "updatedAt": timestamp
  }
}
```

### Materials Collection (Materi)

```json
{
  "materialId": {
    "title": "Pengenalan Flutter",
    "description": "Materi dasar Flutter",
    "category": "Programming",
    "fileUrl": "url_to_pdf_or_video",
    "fileType": "pdf" | "video" | "document",
    "thumbnailUrl": "url",
    "createdBy": "adminId",
    "createdByName": "Admin Name",
    "createdAt": timestamp,
    "updatedAt": timestamp,
    "isPublished": true,
    "viewCount": 0,
    "downloadCount": 0
  }
}
```

### Schedules Collection (Jadwal)

```json
{
  "scheduleId": {
    "title": "Kelas Flutter Dasar",
    "description": "Pembelajaran Flutter untuk pemula",
    "instructor": "Nama Instruktur",
    "instructorId": "userId",
    "date": timestamp,
    "startTime": "09:00",
    "endTime": "11:00",
    "location": "Ruang A1",
    "type": "online" | "offline",
    "meetingLink": "zoom_link",
    "participants": ["userId1", "userId2"],
    "maxParticipants": 30,
    "status": "scheduled" | "ongoing" | "completed" | "cancelled",
    "createdBy": "adminId",
    "createdAt": timestamp,
    "updatedAt": timestamp
  }
}
```

## 🎯 User Stories

### As an Admin

#### US-1: Manage User Registration

**As an** admin  
**I want to** review and approve/reject user registrations  
**So that** only authorized users can access the system

**Acceptance Criteria:**

- Admin can see list of pending registrations
- Admin can view user details before approval
- Admin can approve or reject with reason
- User receives notification of approval status
- Approved users can login immediately
- Rejected users cannot login

#### US-2: Manage Users

**As an** admin  
**I want to** add, edit, suspend, or delete users  
**So that** I can manage all users in the system

**Acceptance Criteria:**

- Admin can add new user manually
- Admin can edit user information
- Admin can suspend user account
- Admin can delete user account
- Admin can change user role
- Admin can reset user password

#### US-3: Create Learning Materials

**As an** admin  
**I want to** create and manage learning materials  
**So that** students can access learning resources

**Acceptance Criteria:**

- Admin can upload PDF, video, or documents
- Admin can add title, description, category
- Admin can publish/unpublish materials
- Admin can edit or delete materials
- Admin can see view and download statistics
- Materials are organized by category

#### US-4: Create and Manage Schedules

**As an** admin  
**I want to** create and manage class schedules  
**So that** students know when classes are held

**Acceptance Criteria:**

- Admin can create new schedule
- Admin can set date, time, location
- Admin can assign instructor
- Admin can set max participants
- Admin can add meeting link for online classes
- Admin can cancel or reschedule
- Admin can see participant list

#### US-5: View All Attendance Data

**As an** admin  
**I want to** view all attendance records  
**So that** I can monitor student attendance

**Acceptance Criteria:**

- Admin can see all attendance records
- Admin can filter by date, user, status
- Admin can export to Excel/PDF
- Admin can see attendance statistics
- Admin can see attendance trends

#### US-6: Generate QR Code

**As an** admin  
**I want to** generate QR codes for attendance  
**So that** students can check in easily

**Acceptance Criteria:**

- Admin can generate QR code with validity period
- Admin can set title for QR code
- Admin can deactivate QR code
- Admin can see list of active QR codes
- QR code expires automatically

### As a User (Siswa/Karyawan)

#### US-7: Self Registration

**As a** new user  
**I want to** register myself  
**So that** I can access the system after approval

**Acceptance Criteria:**

- User can register with email and password
- User provides full name, phone, address
- User selects type (siswa/karyawan)
- User receives confirmation email
- User sees "pending approval" message
- User cannot login until approved

#### US-8: View Learning Materials

**As a** user  
**I want to** view and download learning materials  
**So that** I can study

**Acceptance Criteria:**

- User can see list of published materials
- User can filter by category
- User can view material details
- User can download materials
- User can see recently added materials

#### US-9: View Personal Schedule

**As a** user  
**I want to** view my class schedule  
**So that** I know when to attend classes

**Acceptance Criteria:**

- User can see upcoming schedules
- User can see schedule details
- User can see meeting link for online classes
- User can see past schedules
- User receives reminder notification

#### US-10: Check Attendance

**As a** user  
**I want to** scan QR code to check in  
**So that** my attendance is recorded

**Acceptance Criteria:**

- User can scan QR code
- User sees success message
- User can only check in once per day
- User can see attendance history
- User can see attendance statistics

## 🔄 System Flow

### Registration & Approval Flow

```
┌─────────────────────────────────────────────────────────┐
│                    NEW USER REGISTRATION                 │
└─────────────────────────────────────────────────────────┘
                          ↓
        ┌─────────────────┴─────────────────┐
        ↓                                   ↓
┌───────────────────┐              ┌───────────────────┐
│  Self Register    │              │  Admin Register   │
└───────────────────┘              └───────────────────┘
        ↓                                   ↓
┌───────────────────┐              ┌───────────────────┐
│ Status: Pending   │              │ Status: Approved  │
└───────────────────┘              └───────────────────┘
        ↓                                   ↓
┌───────────────────┐              ┌───────────────────┐
│ Cannot Login Yet  │              │ Can Login         │
└───────────────────┘              └───────────────────┘
        ↓
┌─────────────────────────────────────────────────────────┐
│              ADMIN REVIEWS REGISTRATION                  │
└─────────────────────────────────────────────────────────┘
        ↓
        ├─→ Approve → Status: Approved → User can login
        └─→ Reject  → Status: Rejected → User cannot login
```

### Login Flow

```
┌─────────────────────────────────────────────────────────┐
│                      USER LOGIN                          │
└─────────────────────────────────────────────────────────┘
                          ↓
                  Check User Status
                          ↓
        ┌─────────────────┴─────────────────┐
        ↓                                   ↓
┌───────────────────┐              ┌───────────────────┐
│  Status: Pending  │              │ Status: Approved  │
│  Show Message:    │              │ Check Role        │
│  "Waiting for     │              └───────────────────┘
│   approval"       │                       ↓
└───────────────────┘              ┌────────┴────────┐
                                   ↓                 ↓
                          ┌────────────────┐  ┌────────────────┐
                          │  Role: Admin   │  │  Role: User    │
                          └────────────────┘  └────────────────┘
                                   ↓                 ↓
                          ┌────────────────┐  ┌────────────────┐
                          │ Admin Dashboard│  │ User Dashboard │
                          │ - All Features │  │ - Limited      │
                          └────────────────┘  └────────────────┘
```

### Admin Dashboard Flow

```
┌─────────────────────────────────────────────────────────┐
│                    ADMIN DASHBOARD                       │
├─────────────────────────────────────────────────────────┤
│  Statistics:                                             │
│  - Total Users (Approved/Pending/Rejected)              │
│  - Today's Attendance                                    │
│  - Active Schedules                                      │
│  - Total Materials                                       │
├─────────────────────────────────────────────────────────┤
│  Quick Actions:                                          │
│  - Pending Registrations (with badge count)             │
│  - Generate QR Code                                      │
│  - Create Schedule                                       │
│  - Upload Material                                       │
│  - View All Attendance                                   │
├─────────────────────────────────────────────────────────┤
│  Menu:                                                   │
│  - Kelola User                                           │
│  - Kelola Materi                                         │
│  - Kelola Jadwal                                         │
│  - Kelola Absensi                                        │
│  - Generate QR Code                                      │
│  - Laporan & Statistik                                   │
└─────────────────────────────────────────────────────────┘
```

### User Dashboard Flow

```
┌─────────────────────────────────────────────────────────┐
│                     USER DASHBOARD                       │
├─────────────────────────────────────────────────────────┤
│  Personal Stats:                                         │
│  - Attendance Rate                                       │
│  - Average Grade                                         │
│  - Completed Tasks                                       │
│  - Learning Progress                                     │
├─────────────────────────────────────────────────────────┤
│  Attendance Reminder:                                    │
│  - "Belum absen hari ini" (if not checked in)           │
├─────────────────────────────────────────────────────────┤
│  Quick Actions:                                          │
│  - Scan QR (Absensi)                                     │
│  - Lihat Jadwal                                          │
│  - Lihat Materi                                          │
│  - Lihat Nilai                                           │
├─────────────────────────────────────────────────────────┤
│  Upcoming Schedule (Today & Tomorrow)                    │
│  Recent Materials                                        │
│  Recent News                                             │
└─────────────────────────────────────────────────────────┘
```

## 🎨 UI/UX Considerations

### Admin UI

- **Color Theme**: Purple/Blue (professional)
- **Dashboard**: Statistics-heavy with charts
- **Navigation**: Sidebar with all admin features
- **Notifications**: Badge count for pending items

### User UI

- **Color Theme**: Green (current theme)
- **Dashboard**: Personal stats and quick actions
- **Navigation**: Bottom nav + drawer
- **Notifications**: Attendance reminders

## 🔒 Security & Permissions

### Firebase Rules

```javascript
// Users can only read their own data
// Admins can read all data
match /users/{userId} {
  allow read: if request.auth.uid == userId || isAdmin();
  allow write: if request.auth.uid == userId || isAdmin();
}

// Only approved users can access materials
match /materials/{materialId} {
  allow read: if isApprovedUser();
  allow write: if isAdmin();
}

// Only approved users can access schedules
match /schedules/{scheduleId} {
  allow read: if isApprovedUser();
  allow write: if isAdmin();
}
```

## 📱 Features Priority

### Phase 1 (MVP)

1. ✅ Role-based authentication
2. ✅ Self-registration with approval
3. ✅ Admin dashboard
4. ✅ User management (approve/reject)
5. ✅ Different dashboards for admin/user

### Phase 2

1. ✅ Material management (CRUD)
2. ✅ Schedule management (CRUD)
3. ✅ Material viewing for users
4. ✅ Schedule viewing for users

### Phase 3

1. ⏳ Export data (Excel/PDF)
2. ⏳ Advanced statistics
3. ⏳ Push notifications
4. ⏳ Email notifications

## 🧪 Testing Scenarios

### Test Case 1: Self Registration

1. User registers with email/password
2. Status should be "pending"
3. User cannot login
4. Admin sees pending registration
5. Admin approves
6. User can now login

### Test Case 2: Admin Registration

1. Admin creates new user
2. User receives email with credentials
3. User can login immediately
4. User must change password on first login

### Test Case 3: Role-Based Access

1. Admin logs in → sees admin dashboard
2. User logs in → sees user dashboard
3. User cannot access admin features
4. Admin can access all features

## 📝 Notes

- **Default Admin**: First user registered becomes admin (or set manually in Firestore)
- **Password Reset**: Use Firebase Auth password reset
- **Email Verification**: Optional but recommended
- **Profile Photos**: Upload to Firebase Storage
- **Notifications**: Use Firebase Cloud Messaging (FCM)

## 🎯 Success Criteria

- ✅ Admin and User have different dashboards
- ✅ Self-registration works with approval flow
- ✅ Admin can manage all users
- ✅ Admin can create materials and schedules
- ✅ Users can view materials and schedules
- ✅ Role-based access control works correctly
- ✅ UI is intuitive for both roles
