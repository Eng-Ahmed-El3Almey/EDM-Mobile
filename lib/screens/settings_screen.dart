import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/download_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DownloadProvider>();
    final s = provider.settings;

    return Container(
      decoration: context.scaffoldGradient,
      child: SafeArea(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon:
                      Icon(Icons.arrow_back_rounded, color: context.textPrimary),
                ),
                Expanded(
                  child: Text(
                    'Settings',
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 10),
                  child: Text(
                    'Download Settings',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),

                Material(
                  color: context.cardBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: context.borderCol),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      _settingsTile(
                        context,
                        icon: Icons.folder_outlined,
                        title: 'Default Download Folder',
                        subtitle: s.downloadFolder,
                        onTap: () => _editFolderDialog(context, provider),
                      ),
                      _divider(context),
                      _settingsTile(
                        context,
                        icon: Icons.layers_outlined,
                        title: 'Max Concurrent Downloads',
                        subtitle: '${s.maxConcurrentDownloads}',
                        onTap: () => _pickOption(
                          context,
                          title: 'Max Concurrent Downloads',
                          options: const ['1', '2', '3', '4', '5'],
                          current: '${s.maxConcurrentDownloads}',
                          onSelect: (v) => provider.updateSettings(
                            s.copyWith(maxConcurrentDownloads: int.parse(v)),
                          ),
                        ),
                      ),
                      _divider(context),
                      _settingsTile(
                        context,
                        icon: Icons.hd_outlined,
                        title: 'Default Video Quality',
                        subtitle: s.defaultVideoQuality,
                        onTap: () => _pickOption(
                          context,
                          title: 'Default Video Quality',
                          options: const [
                            '2160p',
                            '1080p',
                            '720p',
                            '480p',
                            '360p',
                          ],
                          current: s.defaultVideoQuality,
                          onSelect: (v) => provider.updateSettings(
                            s.copyWith(defaultVideoQuality: v),
                          ),
                        ),
                      ),
                      _divider(context),
                      _settingsTile(
                        context,
                        icon: Icons.video_file_outlined,
                        title: 'Default Video Format',
                        subtitle: s.defaultVideoFormat,
                        onTap: () => _pickOption(
                          context,
                          title: 'Default Video Format',
                          options: const ['MP4', 'MKV', 'WEBM'],
                          current: s.defaultVideoFormat,
                          onSelect: (v) => provider.updateSettings(
                            s.copyWith(defaultVideoFormat: v),
                          ),
                        ),
                      ),
                      _divider(context),
                      _settingsTile(
                        context,
                        icon: Icons.audio_file_outlined,
                        title: 'Default Audio Format',
                        subtitle: s.defaultAudioFormat,
                        onTap: () => _pickOption(
                          context,
                          title: 'Default Audio Format',
                          options: const ['MP3', 'M4A', 'AAC', 'FLAC'],
                          current: s.defaultAudioFormat,
                          onSelect: (v) => provider.updateSettings(
                            s.copyWith(defaultAudioFormat: v),
                          ),
                        ),
                      ),
                      _divider(context),
                      _switchTile(
                        context,
                        icon: Icons.notifications_none_rounded,
                        title: 'Show Notifications',
                        value: s.showNotifications,
                        onChanged: (v) => provider.updateSettings(
                          s.copyWith(showNotifications: v),
                        ),
                      ),
                      _divider(context),
                      _switchTile(
                        context,
                        icon: Icons.dark_mode_outlined,
                        title: 'Dark Theme',
                        value: s.darkTheme,
                        onChanged: (v) =>
                            provider.updateSettings(s.copyWith(darkTheme: v)),
                      ),
                      _divider(context),
                      _settingsTile(
                        context,
                        icon: Icons.cloud_upload_outlined,
                        title: 'Backup & Restore',
                        onTap: () => _showBackupSheet(context, provider),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),
                Material(
                  color: context.cardBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: context.borderCol),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      _switchTile(
                        context,
                        icon: Icons.wifi_rounded,
                        title: 'Wi-Fi Only Downloads',
                        value: s.wifiOnly,
                        onChanged: (v) =>
                            provider.updateSettings(s.copyWith(wifiOnly: v)),
                      ),
                      _divider(context),
                      _switchTile(
                        context,
                        icon: Icons.autorenew_rounded,
                        title: 'Auto-Retry Failed Tasks',
                        value: s.autoRetry,
                        onChanged: (v) =>
                            provider.updateSettings(s.copyWith(autoRetry: v)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _divider(BuildContext context) => Divider(
        color: context.borderCol,
        height: 1,
        indent: 52,
      );

  Widget _settingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: context.textSecondary, size: 23),
      title: Text(
        title,
        style: TextStyle(
          color: context.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(color: context.textMuted, fontSize: 12.8),
            )
          : null,
      trailing: Icon(Icons.chevron_right_rounded, color: context.textSecondary),
    );
  }

  Widget _switchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: context.textSecondary, size: 23),
      title: Text(
        title,
        style: TextStyle(
          color: context.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      trailing: Switch(value: value, onChanged: onChanged),
    );
  }

  Future<void> _editFolderDialog(
    BuildContext context,
    DownloadProvider provider,
  ) async {
    final controller =
        TextEditingController(text: provider.settings.downloadFolder);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Default Download Folder'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: '/Download/El3Almey',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true && controller.text.trim().isNotEmpty) {
      provider.updateSettings(
        provider.settings.copyWith(downloadFolder: controller.text.trim()),
      );
    }
    controller.dispose();
  }

  void _pickOption(
    BuildContext context, {
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelect,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.cardBgElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            ...options.map(
              (opt) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(opt, style: TextStyle(color: context.textPrimary)),
                trailing: opt == current
                    ? const Icon(Icons.check_rounded,
                        color: AppColors.primaryBright)
                    : null,
                onTap: () {
                  onSelect(opt);
                  Navigator.pop(sheetCtx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBackupSheet(BuildContext context, DownloadProvider provider) {
    final backupJson = provider.exportBackupJson();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.cardBgElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Backup & Restore',
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Export your settings, queue, and playlist selections as JSON.',
              style: TextStyle(color: context.textSecondary, fontSize: 13.5),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Backup JSON'),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: backupJson));
                  Navigator.pop(sheetCtx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Backup JSON copied!')),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
