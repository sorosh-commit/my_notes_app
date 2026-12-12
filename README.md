# Notes App – Offline Note Management with Photos and Location

A Flutter-based Android application designed to provide a simple and reliable way to create, organize, and manage personal notes. Developed as a university project, the application combines local data storage, image attachments, and GPS functionality in a fully offline-first environment.

**Repository:** [View Source Code](https://github.com/Alirezag10/flutter-notes-image-location)  
**Release:** [Download Android APK – v1.0.0](https://github.com/Alirezag10/flutter-notes-image-location/releases/tag/v1.0.0)

The application features a Persian right-to-left interface, Material Design 3 components, a navy and blue visual theme, and support for system-based, light, and dark appearance modes.

## Application Overview

The app is built around three main capabilities: managing written notes, attaching personal photos, and associating notes with geographical locations. All information is stored locally on the device, allowing users to access their notes without an Internet connection or an external service.

## Core Functionality

### Note Management
- Create new notes and modify existing entries.
- View saved notes and remove unwanted ones.
- Require a title while allowing the description to remain optional.
- Display a confirmation dialog before deleting a note.
- Protect users from accidentally losing unsaved changes.

### Photo Attachments
- Select images from the device gallery or capture new photos using the camera.
- Store imported images in the application's private storage instead of keeping temporary external references.
- Preview attached images within the application.
- Handle unavailable or deleted image files gracefully.
- Recover image-picker results when Android interrupts the application.
- Remove unused image copies when replacing or deleting attachments.
- Retry unsuccessful file cleanup operations during application startup.

### Location Integration
- Retrieve the device's current GPS coordinates when requested.
- Allow users to update or remove previously saved location information.
- Handle denied permissions and provide recovery options.
- Direct users to system settings when location services are disabled or permissions are permanently denied.
- Apply a 25-second timeout to location requests.
- Open saved coordinates in compatible mapping applications, with a Google Maps browser fallback.

### Search and Organization
- Search through note titles and descriptions.
- Support Persian text, English text, and Unicode characters.
- Display notes in ascending or descending ID order.
- Maintain consistent ordering even when existing notes are edited.

## Technology Stack

The project uses Flutter and Dart, with SQLite as its local database engine. Its architecture separates presentation, data management, and device-specific operations into dedicated components.

| Technology / Package | Version Constraint | Responsibility |
|---|---|---|
| Flutter | 3.50.0 | Application framework |
| Dart | 3.14.0 | Programming language |
| sqflite | ^2.4.6 | Local SQLite database |
| path | ^1.9.1 | Filesystem path management |
| path_provider | ^2.1.6 | Access to private application directories |
| image_picker | ^1.2.4 | Camera and gallery integration |
| geolocator | ^14.2.0 | GPS and location permissions |
| url_launcher | ^6.3.3 | Opening external maps and browser links |
| material_ui | ^1.1.0 | Material Design interface components |
| flutter_localizations | SDK | Localization support |
| sqflite_common_ffi | ^2.4.7 | SQLite testing outside Android |
| geolocator_platform_interface | ^4.5.0 | Location service testing |

**Development environment:**
- Android SDK: 36/37
- Java Development Kit: 25
- Gradle: 9.5.0
- Android Gradle Plugin: 9.3.1
- Kotlin: 2.4.20
- Minimum Android SDK: 24

The Android Gradle configuration follows the installed Flutter template. Plugin-local Android Gradle Plugin versions are aligned through `android/build.gradle.kts`.

The resolved dependency versions are recorded in `pubspec.lock`. The project is configured for the installed stable Flutter SDK and does not require upgrading the development environment.

## Source Code Organization

The application follows a modular structure to keep database operations, business logic, UI components, and device services independent.

```text
lib/
├── main.dart
├── models/
│   └── note.dart
├── database/
│   └── database_helper.dart
├── repositories/
│   └── note_repository.dart
├── services/
│   ├── image_service.dart
│   └── location_service.dart
├── screens/
│   ├── home_screen.dart
│   ├── add_edit_note_screen.dart
│   └── note_details_screen.dart
├── widgets/
│   ├── note_card.dart
│   ├── note_image.dart
│   └── empty_state.dart
├── theme/
│   └── app_theme.dart
└── utils/
    ├── validators.dart
    └── feedback.dart

test/
├── note_test.dart
├── repository_test.dart
├── image_service_test.dart
├── location_service_test.dart
└── app_test.dart

docs/
├── PROJECT_FA.md
├── VALIDATION.md
└── MANUAL_TESTS.md

android/
```

## Local Database Design

The application uses SQLite to maintain all note records. The database is named `notes.db` and currently uses schema version 1.

The database structure follows the exact specification provided in the university course material.

```sql
CREATE TABLE notes(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    title TEXT,
    body TEXT,
    imagePath TEXT,
    lat REAL,
    lng REAL
)
```

**Database fields:**

| Column | Data Type | Description |
|---|---|---|
| id | INTEGER | Unique automatically generated note identifier |
| title | TEXT | Note title |
| body | TEXT | Optional note content |
| imagePath | TEXT | Path to the associated image |
| lat | REAL | Latitude coordinate |
| lng | REAL | Longitude coordinate |

A few implementation details are worth noting:

- Images are stored as files rather than database BLOBs.
- Image paths and geographical coordinates are nullable.
- Latitude and longitude must either be provided together or left empty.
- Title validation is implemented at both the UI and repository levels.
- SQLite generates record IDs automatically.
- The application does not use timestamps. Note ordering is determined by record IDs, so editing an existing note does not change its position in the chronological ID order.

## Getting Started

### Prerequisites

Before running the project, make sure the following tools are installed:

1. Flutter SDK with a stable release and Dart 3.14 or newer.
2. Android Studio.
3. Android SDK and the required command-line and build tools.
4. A compatible JDK for the installed Gradle version.
5. An Android emulator or a physical Android device with USB debugging enabled.

For installation instructions, refer to the [official Flutter documentation](https://docs.flutter.dev/install).

After installing Flutter, add its `bin` directory to your system PATH.

Verify the environment:

```bash
flutter doctor -v
flutter doctor --android-licenses
```

Accept the required Android SDK licenses and make sure the Android development environment is properly configured.

### Running the Project

Clone the repository and navigate to its directory:

```bash
git clone https://github.com/Alirezag10/flutter-notes-image-location.git

cd flutter-notes-image-location
```

Install the project dependencies:

```bash
flutter pub get
```

Format and analyze the source code:

```bash
dart format .
flutter analyze
```

Execute the automated tests:

```bash
flutter test
```

Check the available Android devices:

```bash
flutter devices
```

Start the application:

```bash
flutter run -d <android-device-id>
```

### Building the Release APK

To generate an Android release package, execute:

```bash
flutter build apk --release
```

Once the build completes successfully, the generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

**Signing information:** For this university demonstration, the release-mode APK uses the Flutter template's local debug signing key. No private signing credentials are included in the repository. A dedicated release signing configuration is required before publishing the application through an app store.

Gradle wrapper scripts, the wrapper JAR, and `local.properties` are standard Flutter-generated files and are excluded from version control.

### Optional Google Maven Mirror

In environments where Google's Maven repository cannot be accessed, an alternative mirror can be specified during the build process:

```powershell
flutter build apk --release -PgoogleMavenMirror=https://maven.aliyun.com/repository/google
```

This option is only intended to retrieve public Android build dependencies. It does not send application notes, images, or location information to the mirror.

The official Google repositories remain the default configuration.

## Permissions and Data Privacy

Privacy and local data ownership are important design considerations in this application.

The Android manifest declares the following location permissions:

- `ACCESS_COARSE_LOCATION`
- `ACCESS_FINE_LOCATION`

Location permission is requested only when the user explicitly initiates a location operation. The application does not request background location access or broad storage permissions.

Photo selection and camera capture rely on Android's system picker and delegated camera intent. Consequently, a separate `CAMERA` permission is not required for this implementation.

Additional privacy characteristics:

- Notes and associated images remain in application-private storage.
- Android automatic backup is disabled.
- The release manifest does not declare Internet permission.
- No backend, Firebase, analytics, API keys, or paid external APIs are used.
- No automatic synchronization with other devices is provided.
- Uninstalling the application or clearing its data removes locally stored notes and images.

**External map access:** When the user chooses the Show on Map action, the selected coordinates are intentionally passed to a compatible mapping application or an external Google Maps browser page. External services may require Internet access and are governed by their own privacy policies.

## Application Architecture

The project uses a modular architecture consisting of presentation screens, a data repository, a database helper, and two dedicated services.

**Presentation Layer**

Responsible for rendering the application interface and managing local screen states. It includes the home screen, note editor, note details, and reusable UI components.

**Data Layer**

The `NoteRepository` handles note validation and database operations, while `DatabaseHelper` manages the SQLite connection and database initialization.

**Image Service**

Responsible for importing images, managing private file copies, and cleaning up unused attachments.

**Location Service**

Handles GPS requests, permission checks, location updates, and timeout management.

The `Note` model is immutable and provides conversion between Dart objects and SQLite records. Its `copyWith` implementation uses a sentinel value to distinguish between an omitted nullable property and an explicitly assigned `null`.

### Image Storage and Recovery

Image files are copied into private application storage before their paths are saved in SQLite.

The implementation follows a safe update process:

1. A selected image is imported into application storage.
2. The database record is updated only when the save operation succeeds.
3. Previously committed images remain available if an update fails.
4. Uncommitted image copies are removed when an editing session is discarded.
5. Unused files are identified and cleaned up during startup recovery.

Startup cleanup runs only after the database has been read successfully. It also completes before note editing becomes available, preventing newly created image drafts from being removed by concurrent cleanup operations.

## Testing and Validation

Automated tests cover the main application logic and data-handling components.

The test suite includes:

- Note model validation and conversion.
- SQLite schema verification.
- Repository CRUD operations.
- Persian and Unicode search.
- Sorting and data persistence.
- Nullable field updates.
- Image storage and cleanup behavior.
- Location permission handling and timeout scenarios.
- Application-level widget tests.

For detailed results, limitations, and the checks that were actually executed, refer to:

- [Validation Report](docs/VALIDATION.md)
- [Manual Android Test Scenarios](docs/MANUAL_TESTS.md)

Hardware-dependent features, including camera access and real GPS behavior, require additional testing on an Android emulator or physical device. Mock-based tests alone do not establish that these features work on actual hardware.

Screenshots are included only when captured from an actual running Android application; browser-generated mockups are not presented as real application screenshots.

## Persian Documentation

For a Persian-language explanation of the project, including its data model, SQLite implementation, CRUD operations, services, architecture, and demonstration workflow, see:

[راهنمای فارسی پروژه – PROJECT_FA.md](docs/PROJECT_FA.md)

---

**Project Category:** Mobile Application Development  
**Platform:** Android  
**Framework:** Flutter  
**Storage:** Local SQLite Database  
**Interface Language:** Persian (RTL)  
**Connectivity:** Offline-first