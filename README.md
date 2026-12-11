# smartnote

**smartnote** is a cross-platform note-taking app built with **Flutter**.
Create, edit, categorize, favorite, search, and delete notes locally in a SQLite database.

Interface in **French**. Runs on **Android, iOS, Windows, Linux, macOS, and Web**.

---

---

## 📱 App Screenshots

Add your app screenshots below:

| Home Screen | Editor Screen |
|-------------|---------------|
| ![Home](screenshots/home.jpg) | ![Editor](screenshots/editor.jpg) |

> Replace `screenshots/home.png` and `screenshots/editor.png` with your actual image files.

---

---

## ✨ Features

- ✍️ Create new notes with title and content
- ✏️ Edit existing notes and delete them with confirmation
- ⭐ Mark notes as favorite and view them in a dedicated **Favorites** tab (**Favoris**)
- 📂 Organize notes into categories (Personnel, Études, Travail, Idées, or None)
- ➕ Add new categories from the user interface
- 🗑️ Delete categories while keeping notes without a category
- 🔍 Live search by note title
- 🏷️ Filter notes by category using ChoiceChip filters
- 📊 View notes in list or grid view (List/Grid)
- 💾 Save view preference locally using `shared_preferences`
- 🌙 Theme support: system, light, and dark modes (with local storage)
- 💬 Fetch random quotes from an external API using `http`
- 💾 Local SQLite database (`notes.db`) using `sqflite`
- 🖥️ Cross-platform: Android, iOS, Windows, Linux, macOS, and Web
- 🎨 Material Design 3 with custom colors

---

---

## 📦 Dependencies

SDK requirements:
- **Dart SDK**: `>=3.13.5 <4.0.0`
- **Flutter SDK**: `>=3.44.0`

### Install all libraries with one command (PowerShell)

```powershell
flutter pub add sqflite sqflite_common sqflite_common_ffi sqflite_common_ffi_web path shared_preferences http
```

Main packages used:
- `sqflite` — SQLite database
- `sqflite_common`, `sqflite_common_ffi`, `sqflite_common_ffi_web` — SQLite for desktop/web
- `path` — file paths
- `shared_preferences` — save app preferences locally
- `http` — HTTP client for fetching random quotes

---

---

## 📦 Imports used in the source

```dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common/sqflite.dart' show databaseFactory;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    show databaseFactoryFfiWeb;
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'database/db.dart';
import 'database/init/db_init.dart';
import 'theme_settings.dart';
import 'editor_page.dart';
import 'note.dart';
```

---

---

## 🚀 Commands to run

```bash
# 1. Clone the project
git clone https://github.com/faroukmor/mobile_dev_notebook.git
cd mobile_dev_notebook

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run

# 4. Run on a specific platform
flutter run -d android
flutter run -d ios
flutter run -d windows
flutter run -d linux
flutter run -d macos
flutter run -d web-server --web-port=8080

# 5. Analyze, test, and format
flutter analyze
flutter test
flutter format lib/ test/
```

---

---

## 🗄️ Database

The app uses a local SQLite database (`notes.db`) with the `sqflite` package.
Initialization is split by platform:
- `lib/database/init/db_init_io.dart` — Windows, Linux, macOS
- `lib/database/init/db_init_web.dart` — Web
- `lib/database/init/db_init.dart` — exports the correct initializer per platform

`main.dart` calls `initDb()` before `runApp()`, so the database is ready before any screen is shown.

On first launch, the `categories` and `notes` tables are created and four default categories are seeded:
1. Personnel (Personal)
2. Études (Studies)
3. Travail (Work)
4. Idées (Ideas)

---

---

## ▶️ Usage

- Tap **+** to create a new note
- Tap a note to edit it; tap ⭐ to favorite or 🗑️ to delete
- Search by title in the top search bar
- Filter by category chips (Toutes, Personnel, Études, Travail, Idées)
- Switch to the **Favorites** tab in the bottom navigation to see favorite notes
- Tap the grid/list icon to change the view
- Change the theme from the theme menu in the top bar (system / light / dark)
- Add a random quote to a note using the **Citation** button on the editor screen

---

---

## 🧪 Testing & analysis

```bash
flutter analyze
flutter test
```

---

Built with ❤️ using [Flutter](https://flutter.dev/).
