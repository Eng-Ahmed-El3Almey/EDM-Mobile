import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/download_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/brand_logo.dart';
import 'downloads_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'playlists_screen.dart';
import 'quick_download_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DownloadProvider>();
    final index = provider.currentTabIndex;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildDrawer(context, provider),
      body: Container(
        decoration: context.scaffoldGradient,
        child: IndexedStack(
          index: index,
          children: [
            HomeScreen(onOpenMenu: () => _scaffoldKey.currentState?.openDrawer()),
            const DownloadsScreen(),
            const HistoryScreen(),
            const SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: index,
        onTap: provider.setTab,
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, DownloadProvider provider) {
    return Drawer(
      backgroundColor:
          context.isDark ? const Color(0xFF0A1B36) : AppColors.surfaceLight,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Row(
                children: [
                  const BrandLogo(size: 52, showGlow: false),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'El3Almey',
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Download Manager',
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: context.borderCol, height: 1),
            const SizedBox(height: 8),
            _drawerTile(
              context,
              icon: Icons.home_rounded,
              title: 'Home Dashboard',
              selected: provider.currentTabIndex == 0,
              onTap: () {
                Navigator.pop(context);
                provider.setTab(0);
              },
            ),
            _drawerTile(
              context,
              icon: Icons.bolt_rounded,
              title: 'Quick Download',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const QuickDownloadScreen(),
                  ),
                );
              },
            ),
            _drawerTile(
              context,
              icon: Icons.download_rounded,
              title: 'Downloads',
              selected: provider.currentTabIndex == 1,
              trailing: '${provider.activeCount}',
              onTap: () {
                Navigator.pop(context);
                provider.setTab(1);
              },
            ),
            _drawerTile(
              context,
              icon: Icons.playlist_play_rounded,
              title: 'Playlists',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const PlaylistsScreen(),
                  ),
                );
              },
            ),
            _drawerTile(
              context,
              icon: Icons.history_rounded,
              title: 'History',
              selected: provider.currentTabIndex == 2,
              onTap: () {
                Navigator.pop(context);
                provider.setTab(2);
              },
            ),
            _drawerTile(
              context,
              icon: Icons.settings_rounded,
              title: 'Settings',
              selected: provider.currentTabIndex == 3,
              onTap: () {
                Navigator.pop(context);
                provider.setTab(3);
              },
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Version 1.0.0 • Flutter Android',
                style: TextStyle(color: context.textMuted, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? trailing,
    bool selected = false,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? AppColors.primaryBright : context.textSecondary,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: selected ? AppColors.primaryBright : context.textPrimary,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      trailing: trailing != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                trailing,
                style: const TextStyle(
                  color: AppColors.primaryBright,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : null,
      onTap: onTap,
    );
  }
}
