# Digital B-Card Demo: AI Agent Instructions

## Architecture Overview

This is a Flutter app using **GetX** state management, **Firebase** (Auth, Firestore, Messaging) and **Supabase** for real-time features. The critical architectural pattern is the **incremental caching system** that separates local and remote data access.

### Core Data Flow (Must Understand)

```
Controllers (GetX) → LocalRepository (Sqflite) → SyncManager → Firestore
```

**Golden Rule:** Controllers NEVER query Firestore directly. All UI reads come from `LocalRepository` (local SQLite database). `SyncManager` handles all Firestore interactions in the background.

## Key Components

### 1. **LocalRepository** (Source of Truth)
- **File:** `lib/network/services/local_db_service.dart`
- Manages Sqflite database with tables: `directories`, `directory_members`, `connections`, `user_profiles`, `sync_metadata`
- Methods like `getAllDirectories()`, `getDirectoryMembers()`, `getProfiles()` return cached data instantly
- Controllers use this exclusively for reads

### 2. **SyncManager** (Background Sync Engine)
- **File:** `lib/network/services/sync_manager.dart`
- Three sync strategies:
  - `performFullSync()` - Fetch all records (daily)
  - `performIncrementalSync()` - Fetch only changed records since `lastSyncAt`
  - `syncSpecificRecords()` - Sync specific users/directories after updates
- Called automatically on app init (`checkAndSyncIfNeeded()`) or manually after data mutations
- Never throws errors; always allows cached data as fallback

### 3. **FirestoreService** (Remote Data Fetch)
- **File:** `lib/network/services/firestore_service.dart`
- Fetches data from Firestore, handles chunking (Firestore has 30-item limit on `whereIn`)
- Returns data to SyncManager, which writes to LocalRepository

### 4. **GetX Controllers** (UI Logic)
- Use lazy-put dependency injection in `lib/core/bindings/initial_binding.dart`
- Controllers marked with `fenix: true` persist across route changes
- Key controllers: `AuthController`, `DirectoryController`, `NetworkController`, `DashboardController`

## Project-Specific Patterns

### Authentication Flow
- Firebase Auth + Firestore user document
- `AuthController` watches user changes via stream listeners
- Logout calls `SyncManager.clearLocalData()` to wipe local cache
- **File:** `lib/auth/controllers/auth_controller.dart`

### Contact Syncing
- Imports device contacts and matches against registered users
- `ContactSyncController` handles sync logic
- Synced contacts stored in local `contacts` table
- **Files:** `lib/contact_sync/presentation/controllers/contact_sync_controller.dart`

### Profile Management
- Users can have multiple profiles (e.g., business, personal)
- `ProfileSetupController` handles creation/editing
- Profiles stored in `user_profiles` table with `isPrimary` flag
- **File:** `lib/profile/controllers/profile_setup_controller.dart`

### Notifications
- Firebase Cloud Messaging for push notifications
- `NotificationController` manages local notification state
- Background handler at app level: `_firebaseMessagingBackgroundHandler`
- **File:** `lib/notifications/controllers/notification_controller.dart`

## Development Workflows

### Building/Running
```bash
flutter pub get              # Install dependencies
flutter run -d <device-id>   # Run on device
flutter run --release        # Production build
```

### Database
- Sqflite database auto-initializes on first app run
- Schema version in `DatabaseHelper._databaseVersion` (currently 1)
- Run migration when schema changes; increment version in `onCreate()`
- Tables have indexes on `modified_at` and `is_deleted` for incremental sync queries

### Code Organization
- `/lib/auth/` - Authentication UI & logic
- `/lib/network/` - Controllers, services, models for directories/connections
- `/lib/profile/` - User profile management
- `/lib/dashboard/` - Main app dashboard views
- `/lib/core/` - App routes, bindings, services (localization, device info, local storage)
- `/lib/widgets/` - Reusable UI components

## Critical Integration Points

### After User Update
When a user modifies their profile or settings:
1. Update Firestore document
2. Call `SyncManager().syncSpecificRecords(userIds: [...], directoryIds: [...])`
3. Read updated data from `LocalRepository`

### View-Only Users
Check `isViewOnlyUser()` before triggering sync—view-only users never sync.

### Offline Handling
App always works offline (reads from local DB). Sync errors are logged but don't block UI.

### Import Statement Pattern
Controllers inject services via GetX:
```dart
final localRepo = LocalRepository.instance;
final syncManager = SyncManager();
```

## Important File References

- **Entry Point:** `lib/main.dart` - Database init, GetStorage, Firebase, Supabase setup
- **Sync Metadata:** `sync_metadata` table tracks `lastFullSyncAt`, `lastIncrementalSyncAt` timestamps
- **Documentation:** `IMPLEMENTATION_GUIDE.md`, `INCREMENTAL_CACHING_ARCHITECTURE.md`, `CACHING_SYSTEM_SUMMARY.md`

## Common Mistakes to Avoid

1. **Don't query Firestore from controllers** - Use LocalRepository instead
2. **Don't assume sync succeeded** - Always allow cached data fallback
3. **Don't forget `SyncManager.clearLocalData()` on logout** - Prevents data leakage between users
4. **Don't increment database version without migration** - Schema changes break app
5. **Don't directly modify tables** - Use LocalRepository/SyncManager methods

