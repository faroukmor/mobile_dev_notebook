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
| ![Home](screenshots/home.png) | ![Editor](screenshots/editor.png) |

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

Built with ❤️ using [Flutter](https://flutter.dev/).
