import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/shared/providers/db_providers.dart';

// ── Profile Model ─────────────────────────────────────────────────────────────
class UserProfile {
  final String id;
  final String name;
  final String avatarEmoji;
  final bool isDarkMode;
  final bool isOledMode;
  final String audioOutput;

  const UserProfile({
    required this.id,
    required this.name,
    required this.avatarEmoji,
    this.isDarkMode = true,
    this.isOledMode = true,
    this.audioOutput = 'Phone Speakers',
  });

  UserProfile copyWith({
    String? name,
    String? avatarEmoji,
    bool? isDarkMode,
    bool? isOledMode,
    String? audioOutput,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      avatarEmoji: avatarEmoji ?? this.avatarEmoji,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isOledMode: isOledMode ?? this.isOledMode,
      audioOutput: audioOutput ?? this.audioOutput,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatarEmoji': avatarEmoji,
        'isDarkMode': isDarkMode,
        'isOledMode': isOledMode,
        'audioOutput': audioOutput,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        avatarEmoji: json['avatarEmoji'] as String? ?? '🎧',
        isDarkMode: json['isDarkMode'] as bool? ?? true,
        isOledMode: json['isOledMode'] as bool? ?? true,
        audioOutput: json['audioOutput'] as String? ?? 'Phone Speakers',
      );
}

// ── Settings State ────────────────────────────────────────────────────────────
class SettingsState {
  final bool isDarkMode;
  final bool isOledMode;
  final double simulatedStorageUsedGB;
  final double simulatedStorageTotalGB;
  final String activeAudioOutput;

  // Profile management
  final List<UserProfile> profiles;
  final String activeProfileId;

  SettingsState({
    this.isDarkMode = true,
    this.isOledMode = true,
    this.simulatedStorageUsedGB = 118.4, // Fix #1: correct default
    this.simulatedStorageTotalGB = 128.0, // Fix #1: correct default
    this.activeAudioOutput = 'Phone Speakers',
    List<UserProfile>? profiles,
    this.activeProfileId = 'default',
  }) : profiles = profiles ??
            const [
              UserProfile(id: 'default', name: 'Dev', avatarEmoji: '🎧'),
              UserProfile(id: 'guest', name: 'Guest', avatarEmoji: '👤', isDarkMode: true, isOledMode: false),
            ];

  UserProfile get activeProfile =>
      profiles.firstWhere((p) => p.id == activeProfileId, orElse: () => profiles.first);

  SettingsState copyWith({
    bool? isDarkMode,
    bool? isOledMode,
    double? simulatedStorageUsedGB,
    double? simulatedStorageTotalGB,
    String? activeAudioOutput,
    List<UserProfile>? profiles,
    String? activeProfileId,
  }) {
    return SettingsState(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isOledMode: isOledMode ?? this.isOledMode,
      simulatedStorageUsedGB: simulatedStorageUsedGB ?? this.simulatedStorageUsedGB,
      simulatedStorageTotalGB: simulatedStorageTotalGB ?? this.simulatedStorageTotalGB,
      activeAudioOutput: activeAudioOutput ?? this.activeAudioOutput,
      profiles: profiles ?? this.profiles,
      activeProfileId: activeProfileId ?? this.activeProfileId,
    );
  }
}

// ── Settings Notifier ─────────────────────────────────────────────────────────
class SettingsNotifier extends StateNotifier<SettingsState> {
  final Ref _ref;

  SettingsNotifier(this._ref) : super(SettingsState()) {
    _loadSettingsFromDb();
  }

  // --- Load Settings on startup ---
  void _loadSettingsFromDb() {
    try {
      final hive = _ref.read(hiveServiceProvider);
      final isDark = hive.getSetting('isDarkMode', defaultValue: true) as bool;
      final isOled = hive.getSetting('isOledMode', defaultValue: true) as bool;
      final output = hive.getSetting('activeAudioOutput', defaultValue: 'Phone Speakers') as String;
      final usedGB = hive.getSetting('simulatedStorageUsedGB', defaultValue: 118.4);
      final activeProfileId = hive.getSetting('activeProfileId', defaultValue: 'default') as String;

      // Convert to double safely
      final double usedGBDouble = (usedGB is double) ? usedGB : (usedGB as num).toDouble();

      state = state.copyWith(
        isDarkMode: isDark,
        isOledMode: isOled,
        activeAudioOutput: output,
        simulatedStorageUsedGB: usedGBDouble,
        activeProfileId: activeProfileId,
      );
    } catch (_) {
      // Graceful fallback defaults
    }
  }

  // --- Toggle Dark Mode ---
  Future<void> toggleDarkMode() async {
    final hive = _ref.read(hiveServiceProvider);
    final val = !state.isDarkMode;
    state = state.copyWith(isDarkMode: val);
    await hive.saveSetting('isDarkMode', val);
  }

  // --- Toggle OLED obsidian mode ---
  Future<void> toggleOledMode() async {
    final hive = _ref.read(hiveServiceProvider);
    final val = !state.isOledMode;
    state = state.copyWith(isOledMode: val);
    await hive.saveSetting('isOledMode', val);
  }

  // --- Toggle audio output ---
  Future<void> changeAudioOutput(String output) async {
    final hive = _ref.read(hiveServiceProvider);
    state = state.copyWith(activeAudioOutput: output);
    await hive.saveSetting('activeAudioOutput', output);
  }

  // --- Clear/reset storage cache ---
  Future<void> clearSimulatedStorage() async {
    final hive = _ref.read(hiveServiceProvider);
    state = state.copyWith(simulatedStorageUsedGB: 0.0);
    await hive.saveSetting('simulatedStorageUsedGB', 0.0);
  }

  // --- Clear ALL indexed data ---
  Future<void> clearAllIndexedData() async {
    final hive = _ref.read(hiveServiceProvider);
    await hive.clearAllData();
    state = state.copyWith(simulatedStorageUsedGB: 0.0);
  }

  // ── Profile operations ──────────────────────────────────────────────────────

  /// Switch the active listening profile
  Future<void> switchProfile(String profileId) async {
    final hive = _ref.read(hiveServiceProvider);
    final profile = state.profiles.firstWhere(
      (p) => p.id == profileId,
      orElse: () => state.profiles.first,
    );
    state = state.copyWith(
      activeProfileId: profile.id,
      isDarkMode: profile.isDarkMode,
      isOledMode: profile.isOledMode,
      activeAudioOutput: profile.audioOutput,
    );
    await hive.saveSetting('activeProfileId', profile.id);
    await hive.saveSetting('isDarkMode', profile.isDarkMode);
    await hive.saveSetting('isOledMode', profile.isOledMode);
    await hive.saveSetting('activeAudioOutput', profile.audioOutput);
  }

  /// Rename the active profile
  Future<void> renameProfile(String profileId, String newName) async {
    final updated = state.profiles.map((p) {
      return p.id == profileId ? p.copyWith(name: newName) : p;
    }).toList();
    state = state.copyWith(profiles: updated);
  }

  /// Change avatar emoji of a profile
  Future<void> changeProfileAvatar(String profileId, String emoji) async {
    final updated = state.profiles.map((p) {
      return p.id == profileId ? p.copyWith(avatarEmoji: emoji) : p;
    }).toList();
    state = state.copyWith(profiles: updated);
  }

  /// Add a new blank profile
  void addProfile(String name, String emoji) {
    final newId = 'profile_${DateTime.now().millisecondsSinceEpoch}';
    final newProfile = UserProfile(id: newId, name: name, avatarEmoji: emoji);
    state = state.copyWith(profiles: [...state.profiles, newProfile]);
  }

  /// Remove a profile (cannot remove the only remaining profile)
  void removeProfile(String profileId) {
    if (state.profiles.length <= 1) return;
    final updated = state.profiles.where((p) => p.id != profileId).toList();
    final newActiveId = state.activeProfileId == profileId ? updated.first.id : state.activeProfileId;
    state = state.copyWith(profiles: updated, activeProfileId: newActiveId);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref);
});
