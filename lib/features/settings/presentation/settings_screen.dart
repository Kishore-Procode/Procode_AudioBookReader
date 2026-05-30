import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/core/constants/app_constants.dart';
import 'package:procode_offline_audiobook_player/features/settings/presentation/providers/settings_provider.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/glass_container.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    final double diskFraction = settingsState.simulatedStorageTotalGB > 0
        ? (settingsState.simulatedStorageUsedGB / settingsState.simulatedStorageTotalGB).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.containerMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Page Header ────────────────────────────────────────────────
              Text(
                'Settings',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppConstants.stackLg),

              // ── 1. User & Profile Section ──────────────────────────────────
              _sectionLabel(context, 'User & Profile'),
              const SizedBox(height: AppConstants.stackMd),
              _buildProfileSection(context, settingsState, settingsNotifier),

              const SizedBox(height: AppConstants.stackLg),

              // ── 2. Local Storage ───────────────────────────────────────────
              _sectionLabel(context, 'Local Device Storage'),
              const SizedBox(height: AppConstants.stackMd),
              _buildStorageCard(context, settingsState, diskFraction, settingsNotifier),

              const SizedBox(height: AppConstants.stackLg),

              // ── 3. Personalization (theme) ─────────────────────────────────
              _sectionLabel(context, 'Personalization'),
              const SizedBox(height: AppConstants.stackMd),
              GlassContainer(
                borderRadius: 20.0,
                child: Column(
                  children: [
                    _buildSwitchTile(
                      context,
                      Icons.dark_mode_rounded,
                      'Dark Mode first',
                      'Sophisticated Charcoal UI first aesthetic',
                      settingsState.isDarkMode,
                      (_) => settingsNotifier.toggleDarkMode(),
                    ),
                    const Divider(color: Colors.white10, height: 1.0),
                    _buildSwitchTile(
                      context,
                      Icons.contrast_rounded,
                      'Pure OLED Black',
                      'Obsidian palette to maximize battery health',
                      settingsState.isOledMode,
                      (_) => settingsNotifier.toggleOledMode(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.stackLg),

              // ── 4. Audio Preferences ───────────────────────────────────────
              _sectionLabel(context, 'Audio Preferences'),
              const SizedBox(height: AppConstants.stackMd),
              GlassContainer(
                borderRadius: 20.0,
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Active Output label row — fix overflow with Flexible
                    Row(
                      children: [
                        const Icon(Icons.output_rounded, color: AppTheme.primary),
                        const SizedBox(width: 12.0),
                        const Text(
                          'Active Audio Output',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const Spacer(),
                        Flexible(
                          child: Text(
                            settingsState.activeAudioOutput,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildOutputChip(
                          context,
                          'Speaker',
                          settingsState.activeAudioOutput == 'Phone Speakers',
                          () => settingsNotifier.changeAudioOutput('Phone Speakers'),
                        ),
                        _buildOutputChip(
                          context,
                          'Bluetooth',
                          settingsState.activeAudioOutput == 'Bluetooth Headphones',
                          () => settingsNotifier.changeAudioOutput('Bluetooth Headphones'),
                        ),
                        _buildOutputChip(
                          context,
                          'Wired',
                          settingsState.activeAudioOutput == 'Wired Headphones',
                          () => settingsNotifier.changeAudioOutput('Wired Headphones'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.stackLg),

              // ── 5. About Sanctuary ─────────────────────────────────────────
              _sectionLabel(context, 'About Sanctuary'),
              const SizedBox(height: AppConstants.stackMd),
              GlassContainer(
                borderRadius: 20.0,
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAboutRow(context, 'App Version', '1.0.0 (Build 2026.05)'),
                    const SizedBox(height: 12.0),
                    _buildAboutRow(context, 'Architecture', 'Feature-First + Riverpod'),
                    const SizedBox(height: 12.0),
                    _buildAboutRow(context, 'Design System', 'Sonic Noir · M3'),
                    const SizedBox(height: 16.0),
                    const Divider(color: Colors.white10, height: 1.0),
                    const SizedBox(height: 16.0),
                    Center(
                      child: Text(
                        'Designed & Built with ProCode Idealistic Mobile Principles',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontSize: 10,
                              fontStyle: FontStyle.italic,
                              color: AppTheme.outline,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48.0),
            ],
          ),
        ),
      ),
    );
  }

  // ── Section Label ───────────────────────────────────────────────────────────
  Widget _sectionLabel(BuildContext context, String label) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppTheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
    );
  }

  // ── Profile Section ─────────────────────────────────────────────────────────
  Widget _buildProfileSection(
    BuildContext context,
    SettingsState state,
    SettingsNotifier notifier,
  ) {
    return GlassContainer(
      borderRadius: 20.0,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Active profile header
          Row(
            children: [
              // Avatar
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primary.withOpacity(0.35), width: 1.5),
                ),
                child: Center(
                  child: Text(
                    state.activeProfile.avatarEmoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
              const SizedBox(width: 14.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.activeProfile.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      'Active Profile',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppTheme.primary,
                          ),
                    ),
                  ],
                ),
              ),
              // Edit button
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppTheme.outline, size: 20),
                onPressed: () => _showEditProfileDialog(context, notifier, state.activeProfile),
                tooltip: 'Edit profile',
              ),
            ],
          ),

          const SizedBox(height: 16.0),
          const Divider(color: Colors.white10, height: 1.0),
          const SizedBox(height: 12.0),

          // Profile switcher chips
          Text(
            'Switch Profile',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.outline,
                  letterSpacing: 0.8,
                ),
          ),
          const SizedBox(height: 10.0),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: [
              ...state.profiles.map((profile) {
                final isActive = profile.id == state.activeProfileId;
                return GestureDetector(
                  onTap: () => notifier.switchProfile(profile.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppTheme.primary.withOpacity(0.18)
                          : AppTheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(
                        color: isActive ? AppTheme.primary : Colors.white10,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(profile.avatarEmoji, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 6.0),
                        Text(
                          profile.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                            color: isActive ? AppTheme.primary : AppTheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              // Add profile chip
              GestureDetector(
                onTap: () => _showAddProfileDialog(context, notifier),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: Colors.white10, width: 1),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 16, color: AppTheme.outline),
                      SizedBox(width: 4.0),
                      Text(
                        'Add',
                        style: TextStyle(fontSize: 13, color: AppTheme.outline),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12.0),
          const Divider(color: Colors.white10, height: 1.0),
          const SizedBox(height: 12.0),

          // Profile-specific preferences summary
          Text(
            'Profile Preferences',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.outline,
                  letterSpacing: 0.8,
                ),
          ),
          const SizedBox(height: 10.0),
          Row(
            children: [
              _buildPrefChip(
                context,
                icon: Icons.dark_mode_rounded,
                label: state.isDarkMode ? 'Dark' : 'Light',
                isActive: state.isDarkMode,
              ),
              const SizedBox(width: 8.0),
              _buildPrefChip(
                context,
                icon: Icons.contrast_rounded,
                label: state.isOledMode ? 'OLED' : 'Standard',
                isActive: state.isOledMode,
              ),
              const SizedBox(width: 8.0),
              _buildPrefChip(
                context,
                icon: Icons.output_rounded,
                label: state.activeAudioOutput == 'Phone Speakers' ? 'Speaker' : 'BT',
                isActive: false,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPrefChip(BuildContext context,
      {required IconData icon, required String label, required bool isActive}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primary.withOpacity(0.12) : AppTheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: isActive ? AppTheme.primary.withOpacity(0.4) : Colors.white10,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: isActive ? AppTheme.primary : AppTheme.outline),
          const SizedBox(width: 5.0),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isActive ? AppTheme.primary : AppTheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ── Storage Card ────────────────────────────────────────────────────────────
  Widget _buildStorageCard(
    BuildContext context,
    SettingsState state,
    double fraction,
    SettingsNotifier notifier,
  ) {
    return GlassContainer(
      borderRadius: 24.0,
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${state.simulatedStorageUsedGB.toStringAsFixed(1)} GB Used',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    'of ${state.simulatedStorageTotalGB.toStringAsFixed(0)} GB Total Storage',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
              const Icon(Icons.storage_rounded, color: AppTheme.primary, size: 28.0),
            ],
          ),
          const SizedBox(height: 16.0),
          // Storage bar — colour changes when nearly full
          ClipRRect(
            borderRadius: BorderRadius.circular(4.0),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 10.0,
              backgroundColor: AppTheme.surfaceContainerHighest,
              color: fraction > 0.9 ? AppTheme.error : AppTheme.primary,
            ),
          ),
          const SizedBox(height: 16.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${((1 - fraction) * state.simulatedStorageTotalGB).toStringAsFixed(1)} GB free',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
              ),
              GestureDetector(
                onTap: () {
                  notifier.clearSimulatedStorage();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Simulated cached offline files cleared.')),
                  );
                },
                child: const Text(
                  'Clear cache',
                  style: TextStyle(
                    color: AppTheme.error,
                    fontWeight: FontWeight.bold,
                    fontSize: 12.0,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Switch Tile ─────────────────────────────────────────────────────────────
  Widget _buildSwitchTile(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      title: Row(
        children: [
          Icon(icon, color: AppTheme.primary),
          const SizedBox(width: 12.0),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0, color: AppTheme.onSurface),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(left: 36.0, top: 2.0),
        child: Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11.5),
        ),
      ),
      activeColor: AppTheme.primary,
      activeTrackColor: AppTheme.primary.withOpacity(0.3),
      inactiveThumbColor: AppTheme.outline,
      inactiveTrackColor: AppTheme.surfaceContainerHigh,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
    );
  }

  // ── Output Chip ─────────────────────────────────────────────────────────────
  Widget _buildOutputChip(BuildContext context, String label, bool isActive, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: isActive,
      onSelected: (_) => onTap(),
      selectedColor: AppTheme.primary.withOpacity(0.2),
      backgroundColor: AppTheme.surfaceContainerHigh,
      labelStyle: TextStyle(
        color: isActive ? AppTheme.primary : AppTheme.onSurfaceVariant,
        fontSize: 12.0,
        fontWeight: FontWeight.bold,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
        side: BorderSide(
          color: isActive ? AppTheme.primary : Colors.white10,
          width: 1,
        ),
      ),
      showCheckmark: false,
    );
  }

  // ── About Row ───────────────────────────────────────────────────────────────
  Widget _buildAboutRow(BuildContext context, String title, String value) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0),
        ),
        const SizedBox(width: 8.0),
        Expanded(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: const TextStyle(color: AppTheme.outline, fontSize: 13.0),
          ),
        ),
      ],
    );
  }

  // ── Edit Profile Dialog ──────────────────────────────────────────────────────
  void _showEditProfileDialog(
    BuildContext context,
    SettingsNotifier notifier,
    UserProfile profile,
  ) {
    final nameController = TextEditingController(text: profile.name);
    final emojiController = TextEditingController(text: profile.avatarEmoji);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emojiController,
              decoration: InputDecoration(
                labelText: 'Avatar Emoji',
                hintText: '🎧',
                filled: true,
                fillColor: AppTheme.surfaceContainerLow,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
              ),
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 12.0),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Display Name',
                filled: true,
                fillColor: AppTheme.surfaceContainerLow,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.outline)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.onPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
            ),
            onPressed: () {
              final name = nameController.text.trim();
              final emoji = emojiController.text.trim();
              if (name.isNotEmpty) notifier.renameProfile(profile.id, name);
              if (emoji.isNotEmpty) notifier.changeProfileAvatar(profile.id, emoji);
              Navigator.pop(ctx);
            },
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ── Add Profile Dialog ───────────────────────────────────────────────────────
  void _showAddProfileDialog(BuildContext context, SettingsNotifier notifier) {
    final nameController = TextEditingController();
    String selectedEmoji = '🎵';

    final emojiOptions = ['🎵', '🎧', '📚', '🌙', '⭐', '🔥', '👤', '🎤'];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surfaceContainer,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          title: const Text('New Profile', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Choose avatar:', style: TextStyle(fontSize: 12, color: AppTheme.outline)),
              const SizedBox(height: 8.0),
              Wrap(
                spacing: 8.0,
                children: emojiOptions.map((e) {
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedEmoji = e),
                    child: Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: selectedEmoji == e
                            ? AppTheme.primary.withOpacity(0.2)
                            : AppTheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(
                          color: selectedEmoji == e ? AppTheme.primary : Colors.white10,
                        ),
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 22)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16.0),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Profile Name',
                  filled: true,
                  fillColor: AppTheme.surfaceContainerLow,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.outline)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.onPrimary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
              ),
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isNotEmpty) {
                  notifier.addProfile(name, selectedEmoji);
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Create', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
