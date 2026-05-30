# ProCode AudioBooks - Technical Specification & Architecture

## Overview
A production-grade, offline-first Flutter audiobook application built with Clean Architecture and Riverpod.

## Technical Stack
- **Framework:** Flutter (latest stable)
- **Architecture:** Feature-first Clean Architecture
- **State Management:** Riverpod (Generator)
- **Local Database:** Hive (NoSQL for performance)
- **Audio Engine:** `just_audio` + `audio_service` + `just_audio_background`
- **Metadata/File Handling:** `on_audio_query`, `path_provider`, `file_picker`

## Folder Structure
```text
lib/
├── core/
│   ├── theme/          # AppTheme, ColorSchemes
│   ├── constants/      # AppConstants, Strings
│   ├── error/          # Failures, Exceptions
│   └── utils/          # Extensions, Formatters
├── database/
│   ├── models/         # Hive TypeAdapters
│   └── hive_service.dart
├── services/
│   ├── audio_handler.dart # Background audio logic
│   └── storage_service.dart # File scanning
├── features/
│   ├── library/        # List, Search, Sort
│   ├── player/         # Full Player, Mini Player
│   ├── bookmarks/      # Timestamp management
│   └── settings/       # Preferences
├── widgets/            # Reusable UI components
└── main.dart           # App Entry & ProviderScope
```

## Data Models
### Audiobook
- `String id`: Unique path-based ID
- `String title`: Extracted from metadata or filename
- `String author`: Metadata or "Unknown"
- `String path`: Local file URI
- `String? coverArt`: Base64 or local path
- `Duration duration`: Total length
- `Duration lastPosition`: Resumption point
- `DateTime lastPlayed`: For "Recently Played"
- `bool isFavorite`

### Bookmark
- `String id`
- `String audiobookId`
- `Duration timestamp`
- `String? note`
- `DateTime createdAt`

## UI/UX Principles
- **Dark First:** Premium Charcoal/Slate palette.
- **Glassmorphism:** Navigation bars and mini-players.
- **Micro-interactions:** `flutter_animate` for page transitions and playback states.
- **Accessibility:** Large touch targets for playback controls.
