# REBS HRMS – Employee Workspace

A Flutter-based Employee HRMS application developed to manage employee information, attendance tracking, leave requests, and employee workspace operations.

The application supports online and offline attendance, GPS-based office location verification, local data persistence, and automatic attendance synchronization.

---

## 1. Project Overview

REBS HRMS is an employee workspace application built using Flutter and Dart.

The application provides:

- Employee dashboard.
- Attendance check-in and check-out.
- GPS-based attendance validation.
- Offline attendance management.
- Automatic attendance synchronization.
- Leave balance and leave request management.
- Attendance and leave history.
- Configurable application settings.

The application is designed around a preconfigured employee profile. Login functionality is outside the scope of this assignment.

---

## 2. Core Features

### 2.1 Employee Dashboard

The dashboard displays:

- Employee name.
- Employee ID.
- Department.
- Today's attendance status.
- Check-in time.
- Check-out time.
- Total working duration.
- Casual leave balance.
- Sick leave balance.
- Latest five attendance records.

The dashboard also handles loading, empty, error, and offline states.

### 2.2 Attendance Management

- Employee check-in and check-out.
- One check-in per working day.
- Check-out allowed only after check-in.
- Duplicate attendance prevention.
- Attendance timestamps.
- GPS coordinates captured during attendance.
- Office location verification.
- Attendance history.

### 2.3 GPS Location Validation

The application captures the employee's current GPS coordinates during check-in and check-out.

The backend verifies the employee's location against the configured office location.

- Default allowed radius: 200 meters.
- Attendance is accepted only within the configured radius.
- Invalid GPS coordinates are rejected.
- Out-of-range attendance requests return meaningful error messages.
- Updated office coordinates are used for subsequent attendance validation.

### 2.4 Offline Attendance and Synchronization

The application supports attendance operations without an active internet connection.

Features include:

- Offline check-in and check-out.
- Local attendance event storage using Hive.
- Pending attendance events survive application restarts.
- Manual Sync Now option.
- Automatic synchronization when network connectivity returns.
- Sequential synchronization of pending events.
- Pending Sync, Synced, and Rejected statuses.
- Duplicate event prevention using unique event IDs.

Attendance events are synchronized in their original order.

### 2.5 Leave Management

The application supports two leave categories:

- Casual Leave.
- Sick Leave.

Features include:

- Display available leave balance.
- Select leave type.
- Select start and end dates.
- Enter leave reason.
- Validate leave duration.
- Validate available leave balance.
- Prevent overlapping Pending and Approved leave requests.
- Submit leave requests through the backend.
- View previously submitted leave requests.
- Access cached leave requests when offline.

Leave requests require an internet connection for submission.

---

## 3. Additional Implemented Features (Beyond Assignment Requirements)

The following features were implemented in addition to the requirements specified in the assignment PDF.

### 3.1 Dynamic API Base URL Configuration

An API Configuration option is available in the application Settings screen.

Features:

- View the current backend Base URL.
- Edit the backend Base URL directly from the mobile application.
- Save the updated URL locally using Hive.
- Retain the configured URL after application restart.
- Switch backend server URLs without modifying the application source code.

**Navigation:** Settings → API Configuration

Note: The configured backend server and network connection must be available for API requests to succeed.

### 3.2 Office Location Management

An Office Location option is available in the Settings screen.

Features:

- View the existing office latitude.
- View the existing office longitude.
- Edit office latitude and longitude.
- Configure the allowed attendance radius in meters.
- Save updated office configuration to the backend.
- Persist configuration in `officeConfig.json`.
- Automatically use the latest saved coordinates during attendance GPS validation.

The initial office configuration is loaded from the backend environment variables when the configuration file is first created.

Subsequent changes are stored in `officeConfig.json`, so backend restarts do not overwrite the updated office location with the original environment values.

**Navigation:** Settings → Office Location

### 3.3 Application Data Reset

A Data Reset option is available in the Settings screen.

Features:

- Clear backend attendance records.
- Clear backend leave request records.
- Clear local attendance pending events.
- Clear local attendance cache.
- Clear local leave request cache.
- Preserve leave balance allocation during reset.

**Navigation:** Settings → Data Reset

These operations are intended for testing and data management.

---

## 4. Technology Stack

### Frontend

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile development |
| Dart | Application programming language |
| Riverpod | State management |
| Dio | HTTP client and API communication |
| Hive | Local persistent storage |
| Geolocator | GPS location services |
| Connectivity Plus | Network connectivity monitoring |
| UUID | Unique attendance event IDs |
| Intl | Date and time formatting |

### Backend

| Technology | Purpose |
|---|---|
| Node.js | Backend runtime |
| Express.js | REST API development |
| JSON files | Mock backend data persistence |

---

## 5. Project Architecture

The Flutter application follows a feature-based architecture with separation of UI, state management, models, services, network communication, and local persistence.

### Project Structure

```text
flutter_app/
│
├── lib/
│   │
│   ├── core/
│   │   └── network/
│   │       ├── api_contants.dart
│   │       └── dio_client.dart
│   │
│   ├── data/
│   │   ├── model/
│   │   └── services/
│   │
│   ├── features/
│   │   ├── dashboard/
│   │   ├── attendance/
│   │   ├── leave/
│   │   └── settings/
│   │
│   └── main.dart
│
├── android/
├── ios/
├── assets/
├── test/
├── pubspec.yaml
└── README.md
```

---

## 6. Backend API Integration

The Flutter application communicates with the mock backend through REST APIs.

### Core Assignment APIs

| Method | Endpoint | Description |
|---|---|---|
| GET | `/employee/me` | Fetch employee details |
| GET | `/attendance?month=YYYY-MM` | Fetch monthly attendance |
| POST | `/attendance/events` | Submit attendance event |
| POST | `/attendance/events/sync` | Synchronize offline events |
| GET | `/leave/balance` | Fetch leave balance |
| GET | `/leave/requests` | Fetch leave requests |
| POST | `/leave/requests` | Submit leave request |

### Additional APIs Implemented

| Method | Endpoint | Description |
|---|---|---|
| DELETE | `/attendance/clear` | Clear attendance records |
| DELETE | `/leave/clear` | Clear leave requests |
| GET | `/attendance/office/location` | Fetch office location |
| PUT | `/attendance/office/location` | Update office location |

---

## 7. Local Data Persistence

Hive is used for local data storage.

The application maintains the following local data:

| Storage Box | Purpose |
|---|---|
| `pending_attendance` | Pending attendance events |
| `attendance_cache` | Cached attendance data |
| `leave_requests_cache` | Cached leave requests |
| `api_settings` | Configured backend Base URL |

Local attendance data allows the employee to perform attendance operations when the network is unavailable.

---

## 8. Backend Configuration

The backend Base URL can be configured directly from the mobile application.

For local development, the backend server must be accessible from the mobile device.

The backend also uses environment variables for its initial configuration.

Example:

```env
PORT=5000
COMPANY_TIMEZONE=Asia/Kolkata
OFFICE_LATITUDE=YOUR_OFFICE_LATITUDE
OFFICE_LONGITUDE=YOUR_OFFICE_LONGITUDE
OFFICE_RADIUS=200
```

Office location changes made through the application are saved in the backend's `officeConfig.json` file.

---

## 9. Installation and Setup

### Prerequisites

- Flutter SDK.
- Dart SDK.
- Android Studio or VS Code.
- Node.js backend server.
- Android device or emulator.

### Step 1: Install Flutter Dependencies

Navigate to the Flutter project directory:

```bash
cd flutter_app
flutter pub get
```

### Step 2: Configure Backend URL

Run the backend server and configure its accessible URL.

In the application:

**Settings → API Configuration**

Enter the backend Base URL and save the changes.

### Step 3: Run the Application

```bash
flutter run
```

### Step 4: Run Tests

Execute the Flutter widget tests:

```bash
flutter test
```

### Step 5: Build Debug APK

```bash
flutter build apk --debug
```

The generated APK is available at:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

---

## 10. Testing Scenarios

The following scenarios are important for verifying the application.

### 10.1 Attendance

- Check-out without check-in should be rejected.
- Duplicate check-in should be prevented.
- Duplicate check-out should be prevented.
- Attendance outside the configured office radius should be rejected.
- Attendance within the allowed radius should be accepted.

### 10.2 Offline Synchronization

- Offline attendance should be saved locally.
- Pending attendance should survive application restart.
- Pending events should synchronize when connectivity returns.
- Events should synchronize in their original order.
- Retrying an already processed event should not create duplicate records.

### 10.3 Leave Management

- Invalid date ranges should be rejected.
- Leave reason must contain at least 10 non-whitespace characters.
- Requested leave days must not exceed available balance.
- Overlapping Pending or Approved leave requests should be rejected.
- Leave request submission requires internet connectivity.

### 10.4 Additional Settings

- API Base URL should persist after restarting the application.
- Office location changes should persist on the backend.
- Attendance validation should use updated office coordinates.
- Data Reset should clear the intended records and local caches.

### 10.5 Widget Test Results

A dashboard widget test was implemented and executed successfully.

**Test Command:**

```bash
flutter test
```

**Test Output:**

```text
00:02 +1: All tests passed!
```

**Test Coverage:**

- Dashboard title verification.
- Employee name, ID, department, and designation verification.
- Today's attendance section verification.
- Casual and Sick leave balance verification.
- Recent attendance section verification.
- Empty attendance state verification.

**Test Status:** Passed

The widget test uses mocked Riverpod providers and local Hive storage initialization. No live backend API connection is required to execute this test.

---

## 11. Limitations and Scope

- The backend is a mock API implementation.
- The application uses a preconfigured employee profile.
- Background synchronization after the application is terminated is outside the implemented scope.
- The backend JSON-based storage is intended for assignment and demonstration purposes, not concurrent production workloads.
- Production deployment would require a proper database, authentication, authorization, and server-side security.

---

## 12. AI Assistance Disclosure

AI tools, including ChatGPT, were used as references and development assistance during implementation.

AI assistance was used for understanding concepts, exploring implementation approaches, debugging errors, and reviewing selected code.

The application was developed iteratively, with code modifications, integration, testing, and verification during the development process.

---

## 13. Project Information

**Project Name:** REBS HRMS – Employee Workspace

**Frontend:** Flutter / Dart

**Backend:** Node.js / Express.js

**State Management:** Riverpod

**Local Storage:** Hive

**Networking:** Dio

**Platform:** Android / iOS

**Project Type:** HRMS Mobile Application Assignment