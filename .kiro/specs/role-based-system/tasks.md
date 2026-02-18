# Implementation Plan: Role-Based System

## Overview

This implementation plan breaks down the role-based access control system into discrete, manageable tasks. The plan follows a phased approach, building from foundation to complete feature set. Each task builds on previous work and includes specific requirements references.

The implementation uses Flutter with Firebase backend (Firestore, Auth, Storage) and follows clean architecture principles with clear separation between presentation, business logic, and data layers.

## Tasks

### Phase 1: Foundation and Data Models

- [ ] 1. Create enhanced data models with role and status support
  - Create `lib/core/models/user_model.dart` with role, status, userType fields
  - Create `lib/core/models/material_model.dart` for learning materials
  - Create `lib/core/models/schedule_model.dart` for class schedules
  - Add JSON serialization methods (fromJson, toJson) for all models
  - Add computed properties (isPending, isApproved, canLogin, etc.)
  - _Requirements: US-1, US-2, US-3, US-4, US-7_

- [ ]\* 1.1 Write unit tests for data models
  - Test JSON serialization/deserialization
  - Test computed properties
  - Test edge cases (null values, invalid data)
  - _Requirements: US-1, US-2, US-3, US-4_

### Phase 2: Enhanced Authentication Service

- [ ] 2. Enhance AuthService with status checking and role-based features
  - [ ] 2.1 Add getUserStatus method to check user approval status
    - Query Firestore for user document
    - Return UserStatus enum (pending, approved, rejected, suspended)
    - _Requirements: US-1.5, US-1.6, US-7.6_
  - [ ] 2.2 Add canUserLogin method to validate login eligibility
    - Check if user status is 'approved' and not 'suspended'
    - Return boolean indicating login permission
    - _Requirements: US-1.5, US-1.6, US-7.6_
  - [ ] 2.3 Add registerWithProfile method for self-registration
    - Accept email, password, displayName, phoneNumber, address, userType
    - Create Firebase Auth user
    - Create Firestore user document with status='pending', role='user'
    - _Requirements: US-7.1, US-7.2, US-7.3_
  - [ ]\* 2.4 Write property test for status-based login access
    - **Property 1: Status-based login access**
    - **Validates: Requirements US-1.5, US-1.6, US-7.6**

### Phase 3: User Management Service

- [ ] 3. Create UserManagementService for user CRUD and approval workflow
  - [ ] 3.1 Implement user CRUD operations
    - Create createUser method (admin can manually add users)
    - Create updateUser method (update user fields)
    - Create deleteUser method (remove user from system)
    - _Requirements: US-2.1, US-2.2, US-2.4_
  - [ ] 3.2 Implement approval workflow methods
    - Create approveUser method (set status='approved', store approvedBy and approvedAt)
    - Create rejectUser method (set status='rejected', store rejection reason)
    - Create getPendingUsers method (query users with status='pending')
    - _Requirements: US-1.1, US-1.3_
  - [ ] 3.3 Implement status management methods
    - Create suspendUser method (set status='suspended', store reason)
    - Create activateUser method (set status='approved')
    - _Requirements: US-2.3_
  - [ ] 3.4 Implement role management
    - Create changeUserRole method (update user role)
    - Validate role changes (only admin can change roles)
    - _Requirements: US-2.5_
  - [ ] 3.5 Implement user query methods
    - Create getAllUsers stream (real-time user list)
    - Create getUsersByStatus stream (filter by status)
    - Create getUsersByRole stream (filter by role)
    - Create getUserById method (get single user)
    - Create getUserStatistics method (count by status and role)
    - _Requirements: US-1.1, US-1.2, US-5.1_
  - [ ]\* 3.6 Write property tests for user management
    - **Property 2: Pending user query completeness**
    - **Property 3: Approval state transition**
    - **Property 4: Rejection state transition**
    - **Property 5: User CRUD operations persistence**
    - **Validates: Requirements US-1.1, US-1.3, US-2.1, US-2.2, US-2.3, US-2.4**
  - [ ]\* 3.7 Write unit tests for edge cases
    - Test invalid user data
    - Test duplicate email handling
    - Test permission checks
    - _Requirements: US-1, US-2_

- [ ] 4. Checkpoint - Ensure user management tests pass
  - Ensure all tests pass, ask the user if questions arise.

### Phase 4: Material Management Service

- [ ] 5. Create MaterialService for learning materials CRUD
  - [ ] 5.1 Implement material CRUD operations
    - Create createMaterial method (upload file, create Firestore document)
    - Create updateMaterial method (update material fields)
    - Create deleteMaterial method (delete document and file from Storage)
    - _Requirements: US-3.1, US-3.2, US-3.4_
  - [ ] 5.2 Implement publishing controls
    - Create publishMaterial method (set isPublished=true)
    - Create unpublishMaterial method (set isPublished=false)
    - _Requirements: US-3.3_
  - [ ] 5.3 Implement material query methods
    - Create getPublishedMaterials stream (only published materials)
    - Create getAllMaterials stream (admin sees all)
    - Create getMaterialsByCategory stream (filter by category)
    - Create getMaterialById method (get single material)
    - _Requirements: US-3.6, US-8.1, US-8.2_
  - [ ] 5.4 Implement statistics tracking
    - Create incrementViewCount method (increment on view)
    - Create incrementDownloadCount method (increment on download)
    - _Requirements: US-3.5, US-8.4_
  - [ ] 5.5 Implement file upload functionality
    - Create uploadMaterialFile method (upload to Firebase Storage)
    - Create deleteMaterialFile method (delete from Storage)
    - Support PDF, video, and document file types
    - Validate file size limits (PDF: 10MB, Video: 100MB)
    - _Requirements: US-3.1_
  - [ ]\* 5.6 Write property tests for material management
    - **Property 7: Published materials visibility**
    - **Property 8: Material CRUD round-trip**
    - **Property 9: Publish/unpublish toggle**
    - **Property 10: Category filtering**
    - **Property 11: Statistics increment**
    - **Validates: Requirements US-3.1, US-3.2, US-3.3, US-3.5, US-3.6, US-8.1, US-8.2**
  - [ ]\* 5.7 Write unit tests for file upload
    - Test file size validation
    - Test file type validation
    - Test upload progress
    - _Requirements: US-3.1_

### Phase 5: Schedule Management Service

- [ ] 6. Create ScheduleService for class schedule management
  - [ ] 6.1 Implement schedule CRUD operations
    - Create createSchedule method (create schedule with all fields)
    - Create updateSchedule method (update schedule fields)
    - Create deleteSchedule method (remove schedule)
    - _Requirements: US-4.1, US-4.2, US-4.3, US-4.5_
  - [ ] 6.2 Implement status management
    - Create cancelSchedule method (set status='cancelled', store reason)
    - Create completeSchedule method (set status='completed')
    - Validate status transitions (scheduled → ongoing → completed, or scheduled → cancelled)
    - _Requirements: US-4.6_
  - [ ] 6.3 Implement participant management
    - Create addParticipant method (add userId to participants array)
    - Create removeParticipant method (remove userId from participants)
    - Create getParticipants method (get list of participant IDs)
    - Enforce maxParticipants limit
    - _Requirements: US-4.4, US-4.7_
  - [ ] 6.4 Implement schedule query methods
    - Create getAllSchedules stream (admin sees all)
    - Create getUpcomingSchedules stream (future schedules with status='scheduled')
    - Create getUserSchedules stream (schedules where userId in participants)
    - Create getSchedulesByDate stream (filter by specific date)
    - Create getScheduleById method (get single schedule)
    - _Requirements: US-9.1, US-9.2, US-9.4_
  - [ ]\* 6.5 Write property tests for schedule management
    - **Property 13: Schedule CRUD round-trip**
    - **Property 14: Participant limit enforcement**
    - **Property 15: Schedule date filtering**
    - **Property 16: User schedule membership**
    - **Property 17: Schedule status transitions**
    - **Property 18: Online schedule meeting link requirement**
    - **Validates: Requirements US-4.1, US-4.2, US-4.3, US-4.4, US-4.5, US-4.6, US-4.7, US-9.1, US-9.3**
  - [ ]\* 6.6 Write unit tests for edge cases
    - Test participant limit enforcement
    - Test invalid status transitions
    - Test date validation
    - _Requirements: US-4.4, US-4.6_

- [ ] 7. Checkpoint - Ensure service layer tests pass
  - Ensure all tests pass, ask the user if questions arise.

### Phase 6: Route Guard and Navigation

- [ ] 8. Create RouteGuardService for role-based routing
  - [ ] 8.1 Implement route access control
    - Create canAccessRoute method (check if user can access specific route)
    - Create getInitialRoute method (determine landing page based on role and status)
    - Create isAdminRoute method (check if route requires admin role)
    - Create isUserRoute method (check if route requires user role)
    - _Requirements: US-1.5, US-1.6_
  - [ ] 8.2 Update main.dart routing logic
    - Add route guards to all protected routes
    - Redirect pending users to pending approval screen
    - Redirect rejected/suspended users to error screen
    - Route approved admins to admin dashboard
    - Route approved users to user dashboard
    - _Requirements: US-1.5, US-1.6, US-7.6_
  - [ ]\* 8.3 Write property tests for access control
    - **Property 24: Admin-only material write access**
    - **Property 25: Admin-only schedule write access**
    - **Property 26: Approved user read access**
    - **Property 27: User data privacy**
    - **Validates: Requirements US-1.2, US-3.1, US-4.1, US-8.1, US-9.1**

### Phase 7: Registration and Login UI

- [ ] 9. Create self-registration screen
  - [ ] 9.1 Build registration form UI
    - Create `lib/features/auth/screens/register_page.dart`
    - Add form fields: email, password, confirm password, displayName, phoneNumber, address
    - Add user type selection (Siswa/Karyawan radio buttons)
    - Add form validation (required fields, email format, password match)
    - _Requirements: US-7.1, US-7.2, US-7.3_
  - [ ] 9.2 Implement registration logic
    - Call AuthService.registerWithProfile on form submit
    - Show loading indicator during registration
    - Handle success: show success message and navigate to pending screen
    - Handle errors: display error messages
    - _Requirements: US-7.1_
  - [ ]\* 9.3 Write property test for registration
    - **Property 19: Self-registration initial status**
    - **Property 20: Registration data completeness**
    - **Validates: Requirements US-7.1, US-7.2, US-7.3, US-7.6**

- [ ] 10. Create pending approval screen
  - Create `lib/features/auth/screens/pending_approval_page.dart`
  - Show waiting icon and message
  - Display "Registration Pending" title
  - Add logout button
  - Support localization (Indonesian and English)
  - _Requirements: US-7.5, US-7.6_

- [ ] 11. Update login flow with status checking
  - Modify `lib/features/auth/screens/login_page.dart`
  - After successful login, check user status using AuthService.getUserStatus
  - Route based on status: pending → pending screen, rejected → error screen, approved → dashboard
  - Show appropriate error messages for rejected/suspended users
  - _Requirements: US-1.5, US-1.6, US-7.6_

### Phase 8: Admin Dashboard

- [ ] 12. Create admin dashboard screen
  - [ ] 12.1 Build admin dashboard UI
    - Create `lib/features/dashboard/screens/admin_dashboard_page.dart`
    - Add statistics cards: Total Users, Pending Approvals, Today's Attendance, Active Schedules
    - Add quick action buttons: Pending Registrations, Generate QR, Create Schedule, Upload Material, View Attendance, Manage Users
    - Add recent activity list
    - Use purple/blue color theme for admin
    - _Requirements: US-1, US-2, US-3, US-4, US-5, US-6_
  - [ ] 12.2 Implement statistics data fetching
    - Fetch user statistics from UserManagementService
    - Fetch today's attendance count
    - Fetch active schedules count
    - Fetch total materials count
    - Update statistics in real-time using streams
    - _Requirements: US-5.4_
  - [ ] 12.3 Add navigation drawer for admin
    - Create drawer with sections: Dashboard, User Management, Material Management, Schedule Management, Attendance Reports, QR Generator, Settings
    - Highlight current section
    - Add admin profile at top
    - _Requirements: US-1, US-2, US-3, US-4, US-5, US-6_

### Phase 9: User Management UI (Admin)

- [ ] 13. Create user management screen
  - [ ] 13.1 Build pending registrations tab
    - Create `lib/features/admin/screens/user_management_page.dart`
    - Show list of pending users with cards
    - Display user info: name, email, user type, registration date
    - Add View, Approve, and Reject buttons for each user
    - Show badge count on tab
    - _Requirements: US-1.1, US-1.2_
  - [ ] 13.2 Implement approval/rejection dialogs
    - Create approval confirmation dialog
    - Create rejection dialog with reason input field
    - Call UserManagementService.approveUser or rejectUser
    - Show success/error messages
    - Refresh list after action
    - _Requirements: US-1.3_
  - [ ] 13.3 Build all users tab
    - Show list of all users with filters (All, Admin, User, Pending, Approved)
    - Add search functionality
    - Display user cards with Edit, Change Role, Suspend, Delete buttons
    - _Requirements: US-2.1, US-2.2, US-2.3, US-2.4, US-2.5_
  - [ ] 13.4 Implement user edit dialog
    - Create dialog with form fields for user data
    - Allow editing: displayName, phoneNumber, address, userType
    - Call UserManagementService.updateUser
    - _Requirements: US-2.2_
  - [ ] 13.5 Implement add user dialog
    - Create dialog with form for manual user creation
    - Fields: email, displayName, role, userType, phoneNumber, address
    - Generate temporary password
    - Call UserManagementService.createUser
    - _Requirements: US-2.1_

### Phase 10: Material Management UI (Admin)

- [ ] 14. Create material management screen
  - [ ] 14.1 Build material list screen
    - Create `lib/features/admin/screens/material_management_page.dart`
    - Show list of materials with cards
    - Display: title, category, file type, file size, published status, view/download counts
    - Add category filter chips (All, Programming, Database, Design, etc.)
    - Add search functionality
    - Add floating action button for "Add Material"
    - _Requirements: US-3.6, US-8.1_
  - [ ] 14.2 Build add/edit material dialog
    - Create `lib/features/admin/screens/material_form_page.dart`
    - Add form fields: title, description, category dropdown, file type selection
    - Add file picker for material file
    - Add optional thumbnail picker
    - Add "Publish immediately" checkbox
    - Show upload progress indicator
    - Call MaterialService.createMaterial or updateMaterial
    - _Requirements: US-3.1, US-3.2_
  - [ ] 14.3 Implement material actions
    - Add Edit button (opens edit dialog)
    - Add Publish/Unpublish button (calls MaterialService methods)
    - Add Delete button with confirmation dialog
    - Show success/error messages
    - _Requirements: US-3.3, US-3.4_
  - [ ]\* 14.4 Write UI tests for material management
    - Test material list rendering
    - Test add material form validation
    - Test file upload flow
    - _Requirements: US-3.1, US-3.2, US-3.3, US-3.4_

### Phase 11: Schedule Management UI (Admin)

- [ ] 15. Create schedule management screen
  - [ ] 15.1 Build schedule list screen
    - Create `lib/features/admin/screens/schedule_management_page.dart`
    - Show list of schedules with cards
    - Display: title, date, time, location/type, instructor, participant count, status
    - Add filter chips (Upcoming, Today, This Week, All)
    - Add toggle for Calendar/List view
    - Add floating action button for "Add Schedule"
    - _Requirements: US-4.1_
  - [ ] 15.2 Build add/edit schedule dialog
    - Create `lib/features/admin/screens/schedule_form_page.dart`
    - Add form fields: title, description, instructor dropdown, date picker, start/end time pickers
    - Add type selection (Online/Offline)
    - Add location field (for offline) or meeting link field (for online)
    - Add max participants number input
    - Call ScheduleService.createSchedule or updateSchedule
    - _Requirements: US-4.1, US-4.2, US-4.3, US-4.5_
  - [ ] 15.3 Implement schedule actions
    - Add View Participants button (shows participant list dialog)
    - Add Edit button (opens edit dialog)
    - Add Cancel button with reason input dialog
    - Show success/error messages
    - _Requirements: US-4.6, US-4.7_
  - [ ] 15.4 Build participant list dialog
    - Show list of participants with names and user types
    - Add Remove button for each participant
    - Show current count vs max participants
    - _Requirements: US-4.7_

- [ ] 16. Checkpoint - Ensure admin UI is functional
  - Ensure all tests pass, ask the user if questions arise.

### Phase 12: User Dashboard

- [ ] 17. Create user dashboard screen
  - [ ] 17.1 Build user dashboard UI
    - Create `lib/features/dashboard/screens/user_dashboard_page.dart`
    - Add welcome header with user name
    - Add personal stats cards: Attendance Rate, Completed Tasks
    - Add attendance reminder card (if not checked in today)
    - Add upcoming schedules section (today and tomorrow)
    - Add recent materials section
    - Add recent news section
    - Use green color theme (existing)
    - _Requirements: US-8, US-9, US-10_
  - [ ] 17.2 Implement dashboard data fetching
    - Fetch user's attendance statistics
    - Fetch upcoming schedules for user
    - Fetch recently added published materials
    - Fetch recent news
    - Check if user has checked in today
    - _Requirements: US-8.5, US-9.1, US-10.4, US-10.5_
  - [ ] 17.3 Add quick action buttons
    - Add "Scan QR Code" button (navigates to QR scanner)
    - Add "View Schedule" button (navigates to schedule list)
    - Add "View Materials" button (navigates to material list)
    - _Requirements: US-8, US-9, US-10_

### Phase 13: Material Viewing UI (User)

- [ ] 18. Create material viewing screens for users
  - [ ] 18.1 Build material list screen
    - Create `lib/features/materials/screens/material_list_page.dart`
    - Show list of published materials only
    - Display: title, category, file type, thumbnail
    - Add category filter chips
    - Add search functionality
    - Show "Recently Added" section at top
    - _Requirements: US-8.1, US-8.2, US-8.5_
  - [ ] 18.2 Build material detail screen
    - Create `lib/features/materials/screens/material_detail_page.dart`
    - Display full material information
    - Show thumbnail or file icon
    - Add View button (opens file viewer or browser)
    - Add Download button (downloads file)
    - Increment view count when screen opens
    - Increment download count when download button pressed
    - _Requirements: US-8.3, US-8.4_
  - [ ]\* 18.3 Write property test for material viewing
    - **Property 7: Published materials visibility** (verify users only see published)
    - **Property 11: Statistics increment** (verify counters increment correctly)
    - **Validates: Requirements US-8.1, US-8.4**

### Phase 14: Schedule Viewing UI (User)

- [ ] 19. Create schedule viewing screens for users
  - [ ] 19.1 Build schedule list screen
    - Create `lib/features/schedules/screens/schedule_list_page.dart`
    - Show list of user's schedules (where user is participant)
    - Display: title, date, time, location/type, instructor, status
    - Add filter chips (Upcoming, Today, This Week, Past)
    - Add calendar view option
    - Highlight today's schedules
    - _Requirements: US-9.1, US-9.4_
  - [ ] 19.2 Build schedule detail screen
    - Create `lib/features/schedules/screens/schedule_detail_page.dart`
    - Display full schedule information
    - Show meeting link for online classes (clickable)
    - Show location for offline classes
    - Show instructor information
    - Show participant count
    - Add "Add to Calendar" button (optional)
    - _Requirements: US-9.2, US-9.3_
  - [ ]\* 19.3 Write property tests for schedule viewing
    - **Property 15: Schedule date filtering**
    - **Property 16: User schedule membership**
    - **Property 18: Online schedule meeting link requirement**
    - **Validates: Requirements US-9.1, US-9.2, US-9.3, US-9.4**

### Phase 15: Firebase Security Rules

- [ ] 20. Update Firebase Security Rules
  - [ ] 20.1 Update Firestore Security Rules
    - Copy rules from design document to Firebase Console
    - Test rules with Firebase Emulator
    - Deploy rules to production
    - _Requirements: All US (security enforcement)_
  - [ ] 20.2 Update Firebase Storage Security Rules
    - Copy storage rules from design document
    - Test file upload/download with different roles
    - Deploy rules to production
    - _Requirements: US-3.1, US-8.4_
  - [ ]\* 20.3 Write security rule tests
    - Test admin can write materials
    - Test users cannot write materials
    - Test users can only read their own data
    - Test approved users can read published materials
    - _Requirements: All US (security enforcement)_

### Phase 16: Firestore Indexes

- [ ] 21. Create required Firestore indexes
  - Create composite index: users (status ASC, createdAt DESC)
  - Create composite index: users (role ASC, status ASC)
  - Create composite index: materials (isPublished ASC, createdAt DESC)
  - Create composite index: materials (category ASC, isPublished ASC, createdAt DESC)
  - Create composite index: schedules (date ASC, status ASC)
  - Create composite index: schedules (status ASC, date ASC)
  - Test queries work correctly with indexes
  - _Requirements: US-1.1, US-3.6, US-8.1, US-8.2, US-9.1_

### Phase 17: Localization

- [ ] 22. Add translations for new features
  - [ ] 22.1 Update Indonesian translations
    - Add translations to `assets/lang/id.json`
    - Include: user management, material management, schedule management, registration, approval messages
    - _Requirements: All US_
  - [ ] 22.2 Update English translations
    - Add translations to `assets/lang/en.json`
    - Ensure all keys match Indonesian translations
    - _Requirements: All US_
  - [ ] 22.3 Update all UI screens to use translations
    - Replace hardcoded strings with translation keys
    - Test language switching
    - _Requirements: All US_

### Phase 18: Data Migration

- [ ] 23. Migrate existing user data
  - [ ] 23.1 Create migration script
    - Create `scripts/migrate_users.dart`
    - Add role='user', status='approved', userType='siswa' to existing users
    - Set registrationDate to current timestamp
    - _Requirements: US-1, US-2_
  - [ ] 23.2 Set first admin manually
    - Document steps to set first admin in Firestore Console
    - Update ADMIN_SETUP_GUIDE.md with instructions
    - _Requirements: US-2_
  - [ ] 23.3 Test backward compatibility
    - Verify existing features still work (attendance, news, dashboard)
    - Test with migrated user data
    - _Requirements: All existing features_

### Phase 19: Integration and Testing

- [ ] 24. Integration testing
  - [ ]\* 24.1 Test complete registration flow
    - User registers → status is pending → cannot login → admin approves → user can login
    - _Requirements: US-1, US-7_
  - [ ]\* 24.2 Test admin material workflow
    - Admin creates material → publishes → user can view → user downloads → statistics update
    - _Requirements: US-3, US-8_
  - [ ]\* 24.3 Test admin schedule workflow
    - Admin creates schedule → adds participants → user sees schedule → user views details
    - _Requirements: US-4, US-9_
  - [ ]\* 24.4 Test role-based access control
    - User cannot access admin routes
    - Admin can access all routes
    - Pending user sees pending screen
    - _Requirements: US-1, US-2_
  - [ ]\* 24.5 Write property tests for attendance integration
    - **Property 21: QR code expiration**
    - **Property 22: Daily attendance uniqueness**
    - **Property 23: Attendance history completeness**
    - **Validates: Requirements US-6.5, US-10.3, US-10.4**

- [ ] 25. Final checkpoint - Ensure all tests pass
  - Run all unit tests
  - Run all property tests
  - Run all integration tests
  - Fix any failing tests
  - Ensure all tests pass, ask the user if questions arise.

### Phase 20: Polish and Documentation

- [ ] 26. Add loading states and error handling
  - Add loading indicators to all async operations
  - Add error messages for all failure cases
  - Add retry buttons for network errors
  - Add offline mode indicators
  - _Requirements: All US_

- [ ] 27. Performance optimization
  - Implement pagination for user list (20 per page)
  - Implement pagination for material list (15 per page)
  - Implement pagination for schedule list (10 per page)
  - Add image caching for thumbnails and profile photos
  - Optimize Firestore queries with proper indexes
  - _Requirements: US-1.1, US-3.6, US-8.1, US-9.1_

- [ ] 28. Update documentation
  - Update README.md with role-based system overview
  - Create ROLE_BASED_SYSTEM_GUIDE.md with user guide
  - Update ADMIN_SETUP_GUIDE.md with new admin features
  - Document Firebase Security Rules setup
  - Document Firestore index creation
  - _Requirements: All US_

- [ ] 29. Final review and cleanup
  - Remove debug print statements
  - Remove unused imports
  - Format all code files
  - Run linter and fix warnings
  - Review all error messages for clarity
  - Test on both Android and iOS (if applicable)
  - _Requirements: All US_

## Notes

- Tasks marked with `*` are optional testing tasks that can be skipped for faster MVP delivery
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation at key milestones
- Property tests validate universal correctness properties across many inputs
- Unit tests validate specific examples, edge cases, and error conditions
- The implementation follows a phased approach: foundation → services → UI → integration → polish
- All new features must support both Indonesian and English languages
- Firebase Security Rules provide server-side enforcement of all access control
- Existing features (attendance, news, dashboard) must continue to work after migration

## Success Criteria

- ✅ Admin and User have different dashboards with appropriate features
- ✅ Self-registration works with approval workflow
- ✅ Admin can manage all users (approve, reject, suspend, delete, change role)
- ✅ Admin can create and manage learning materials
- ✅ Admin can create and manage class schedules
- ✅ Users can view published materials and download them
- ✅ Users can view their schedules with meeting links
- ✅ Role-based access control works correctly (enforced by Firebase Security Rules)
- ✅ All 27 correctness properties are validated by property tests
- ✅ UI is intuitive and supports both Indonesian and English
- ✅ Existing features continue to work after migration
