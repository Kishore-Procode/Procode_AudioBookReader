import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String audiobooksBoxName = 'audiobooks_v1';
  static const String bookmarksBoxName = 'bookmarks_v1';
  static const String settingsBoxName = 'settings_v1';
  static const String searchHistoryBoxName = 'search_history_v1';

  late Box _audiobooksBox;
  late Box _bookmarksBox;
  late Box _settingsBox;
  late Box _searchBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _audiobooksBox = await Hive.openBox(audiobooksBoxName);
    _bookmarksBox = await Hive.openBox(bookmarksBoxName);
    _settingsBox = await Hive.openBox(settingsBoxName);
    _searchBox = await Hive.openBox(searchHistoryBoxName);
  }

  // --- Audiobook CRUD Operations ---
  List<Map<String, dynamic>> getAllAudiobooks() {
    return _audiobooksBox.values.map((val) => Map<String, dynamic>.from(val)).toList();
  }

  Future<void> saveAudiobook(String id, Map<String, dynamic> data) async {
    await _audiobooksBox.put(id, data);
  }

  Future<void> saveAllAudiobooks(List<Map<String, dynamic>> books) async {
    final Map<String, dynamic> entries = {};
    for (var b in books) {
      if (b['id'] != null) {
        entries[b['id']] = b;
      }
    }
    if (entries.isNotEmpty) {
      await _audiobooksBox.putAll(entries);
    }
  }

  Future<void> deleteAudiobook(String id) async {
    await _audiobooksBox.delete(id);
  }

  // --- Bookmarks CRUD Operations ---
  List<Map<String, dynamic>> getAllBookmarks() {
    return _bookmarksBox.values.map((val) => Map<String, dynamic>.from(val)).toList();
  }

  Future<void> saveBookmark(String id, Map<String, dynamic> data) async {
    await _bookmarksBox.put(id, data);
  }

  Future<void> deleteBookmark(String id) async {
    await _bookmarksBox.delete(id);
  }

  Future<void> deleteBookmarksForBook(String audiobookId) async {
    final keysToDelete = <String>[];
    for (var key in _bookmarksBox.keys) {
      final val = _bookmarksBox.get(key);
      if (val != null && val['audiobookId'] == audiobookId) {
        keysToDelete.add(key.toString());
      }
    }
    if (keysToDelete.isNotEmpty) {
      await _bookmarksBox.deleteAll(keysToDelete);
    }
  }

  // --- User Settings Persistence ---
  dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue);
  }

  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  // --- Search History ---
  List<String> getSearchHistory() {
    return List<String>.from(_searchBox.get('queries', defaultValue: <String>[]));
  }

  Future<void> saveSearchHistory(List<String> queries) async {
    await _searchBox.put('queries', queries);
  }

  Future<void> clearAllData() async {
    await _audiobooksBox.clear();
    await _bookmarksBox.clear();
    await _settingsBox.clear();
    await _searchBox.clear();
  }
}
