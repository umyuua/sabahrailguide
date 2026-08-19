# Sabah RailGuide

A Flutter mobile application prototype for budget-based railway tourism planning in Sabah.

> **Project Status: Prototype / Proof of Concept**
>
> Sabah RailGuide was developed as a **proof of concept** to demonstrate the proposed user flow, core functionality, interface, and technical feasibility. It is **not a production-ready application**, and some planned functionality remains incomplete.

## Overview

Sabah RailGuide is designed to help Malaysian cultural explorers plan affordable railway-based trips in Sabah. Users enter their name and available budget, browse packages that fit within the budget, calculate trip costs based on the number of travellers, and save selected experiences to **My Plan**.

The application also includes an administrator side for viewing user plans, monitoring popular packages, and managing travel package information.

The project follows the concept and user flow documented in the accompanying Mobile and Ubiquitous Computing assignment report.

## Key Features

### User

- Enter a name and trip budget.
- Browse railway and cultural packages within the available budget.
- View package details and price per traveller.
- Calculate the total price based on the number of travellers.
- Save selected packages to **My Plan**.
- View saved itineraries and total costs.
- Store plans locally for access without requiring a remote backend.

### Administrator

- Administrator login.
- View recent user trip plans.
- View the **Top 3 Most Added Packages**.
- Add, update, and delete travel packages.
- Update package information such as name, details, fee, and image.
- Use confirmation before deleting a package.
- Maintain administrator session information locally.

## User Flow

```text
Homepage
   ↓
Enter Name & Budget
   ↓
Explore Packages
   ↓
Select Package
   ↓
Enter Number of Travellers
   ↓
Calculate Total Price
   ↓
Save to My Plan
   ↓
View Itinerary
```

## Admin Flow

```text
Admin Login
   ↓
Dashboard
   ├── View User Plans
   └── View Top 3 Packages
   ↓
Manage Packages
   ├── Add
   ├── Update
   └── Delete
```

## Technology Stack

- **Framework:** Flutter
- **Language:** Dart
- **Local Database:** SQLite through `sqflite`
- **Web SQLite Support:** `sqflite_common_ffi_web`
- **Local Preferences:** `shared_preferences`
- **UI & Typography:** Material 3, Google Fonts
- **Image Handling:** `image_picker`
- **Database Path Handling:** `path_provider`, `path`
- **Platforms:** Flutter project configured for Android/iOS/Web/Desktop targets

## Local Data Design

The application uses a local SQLite database named `sabahrailguide.db`.

Main tables include:

- `Package` — stores travel package information.
- `MyPlan` — stores saved user itineraries and calculated prices.
- `admins` — stores the prototype administrator account.

The local database allows the prototype to demonstrate package management, itinerary storage, budget filtering, and popular-package tracking without requiring a remote backend.

## Authentication & Security Note

This project is a **prototype**, so authentication is intentionally simplified.

The prototype administrator account is created with a **hardcoded username and password in the source code**, and the password is stored directly in the local SQLite database **without hashing**. Login validation compares the entered credentials directly against the stored values.

This implementation is **not suitable for a production application**. A production version should use proper authentication and authorization, password hashing with a strong password-hashing algorithm, secure credential storage, protected backend services and appropriate session/token management.

No real user credentials or sensitive production data should be used with this prototype.

## Limitations

As a proof-of-concept project, the application has several limitations:

- Authentication is simplified and does not implement production-grade password security.
- Data is stored locally rather than through a production backend.
- The application does not implement a complete cloud-based synchronization system.
- Some functionality described in the original concept is intended for future development.
- The project has not been developed as a production deployment for real tourism operators or travellers.

These limitations are intentional to reflect the project's purpose as a **concept validation and prototype implementation**.

## Project Structure

```text
lib/
├── database/
│   └── db_helper.dart
├── models/
│   ├── myplan.dart
│   └── package.dart
├── screens/
│   ├── admin/
│   │   ├── dashboard.dart
│   │   ├── login_admin.dart
│   │   ├── main_admin.dart
│   │   ├── manage_package.dart
│   │   ├── navigation_wrapper.dart
│   │   ├── profile_screen.dart
│   │   └── update_package.dart
│   └── user/
│       ├── explore_page.dart
│       ├── myplan_page.dart
│       ├── package_detailpage.dart
│       ├── profile.dart
│       └── wrapper.dart
├── services/
│   └── preload_packages.dart
└── main.dart

assets/
├── applogo.png
├── dmlrayoh.jpg
├── sgbenoni.jpg
├── tenom.jpeg
└── wkdride.png
```

## Getting Started

### Prerequisites

Install:

- Flutter SDK
- Dart SDK compatible with the version specified in `pubspec.yaml`
- Android Studio or another Flutter-supported development environment

### Installation

Clone the repository:

```bash
git clone <repository-url>
cd sabahrailguideapp
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

For web:

```bash
flutter run -d chrome
```

## Development Notes

The application uses local SQLite storage, so the database is created on the device/runtime when the application initializes it.

The repository includes a package-preloading service containing sample Sabah railway/cultural packages. The preload service is kept separately in:

```text
lib/services/preload_packages.dart
```

## Future Improvements

A production-oriented version could improve the prototype by introducing:

- Secure backend authentication and password hashing.
- Cloud database and API services.
- Proper role-based authorization on the backend.
- Secure session/token management.
- Real-time package availability and schedule updates.
- Online/offline synchronization.
- More comprehensive trip customization.
- Payment or booking integration.
- Automated testing and production deployment.

## Disclaimer

Sabah RailGuide is an **academic prototype / proof of concept** developed for the **ISB26603 Mobile and Ubiquitous Computing** course. It is intended to demonstrate a proposed mobile tourism concept and its core workflows, not to serve as a production tourism booking system.
