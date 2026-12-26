import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/download_item.dart';
import '../providers/download_provider.dart';
import '../theme/app_theme.dart';
import 'history_screen.dart';
import 'playlists_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DownloadProvider>();
    return SafeArea(
      child: ListView(padding: const EdgeInsets.fromLTRB(18, 18, 18, 24), children: [
        Text('More', style: TextStyle(color: context.textPrimary, fontSize: 23, fontWeight: FontWeight.w800)),
        const SizedBox(height: 18),
        _tile(context, icon: Icons.history_rounded, title: 'History', subtitle: '${provider.completedCount} completed downloads', onTap: () => _open(context, const HistoryScreen())),
        _tile(context, icon: Icons.playlist_play_rounded, title: 'Tracked playlists', subtitle: '${provider.playlists.length} playlists', onTap: () => _open(context, const PlaylistsScreen())),
        _tile(context, icon: Icons.error_outline_rounded, title: 'Error list', subtitle: '${provider.failedCount} failed downloads', onTap: () => provider.openDownloadsWithFilter(DownloadFilter.failed)),
        _tile(context, icon: Icons.settings_rounded, title: 'Settings', subtitle: 'Language, folders, quality', onTap: () => _open(context, const SettingsScreen())),
        _tile(context, icon: Icons.backup_rounded, title: 'Backup & restore', subtitle: 'Move your data to another device', onTap: () => _open(context, const SettingsScreen())),
      ]),
    );
  }

  void _open(BuildContext context, Widget screen) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  Widget _tile(BuildContext context, {required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
          leading: Icon(icon, color: context.textPrimary, size: 25),
          title: Text(title, style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle, style: TextStyle(color: context.textSecondary, fontSize: 12.5)),
          trailing: Icon(Icons.chevron_right_rounded, color: context.textSecondary),
          onTap: onTap,
        ),
      ),
    );
  }
}
