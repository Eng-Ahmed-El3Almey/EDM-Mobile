import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/download_item.dart';
import '../providers/download_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';
import '../widgets/gradient_button.dart';
import '../widgets/speed_sparkline.dart';
import '../widgets/status_stat_card.dart';
import 'playlists_screen.dart';
import 'quick_download_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.onOpenMenu});

  final VoidCallback? onOpenMenu;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DownloadProvider>();
    final settings = provider.settings;
    final storageRatio =
        (settings.usedStorageGb / settings.totalStorageGb).clamp(0.0, 1.0);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top bar: Menu & Notification Bell
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: onOpenMenu,
                  icon: Icon(Icons.menu_rounded, color: context.textPrimary, size: 28),
                  tooltip: 'Menu',
                ),
                Stack(
                  children: [
                    IconButton(
                      onPressed: () => _showNotificationsSheet(context, provider),
                      icon: Icon(
                        Icons.notifications_rounded,
                        color: context.textPrimary,
                        size: 26,
                      ),
                      tooltip: 'Notifications',
                    ),
                    if (provider.activeCount > 0)
                      Positioned(
                        right: 11,
                        top: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryBright,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 2),

            // Brand header row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const BrandLogo(size: 62, showGlow: true),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'El3Almey',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        height: 1.08,
                      ),
                    ),
                    Text(
                      'Download Manager',
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 22),

            // 2x2 Status Grid Cards
            Row(
              children: [
                Expanded(
                  child: StatusStatCard(
                    gradient: AppColors.totalCardGradient,
                    icon: Icons.arrow_downward_rounded,
                    iconColor: const Color(0xFF0E63D4),
                    count: provider.totalCount,
                    label: 'Total',
                    onTap: () => provider.openDownloadsWithFilter(DownloadFilter.all),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatusStatCard(
                    gradient: AppColors.activeCardGradient,
                    icon: Icons.play_arrow_rounded,
                    iconColor: const Color(0xFF0C8253),
                    count: provider.activeCount,
                    label: 'Active',
                    onTap: () =>
                        provider.openDownloadsWithFilter(DownloadFilter.active),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatusStatCard(
                    gradient: AppColors.completedCardGradient,
                    icon: Icons.check_rounded,
                    iconColor: const Color(0xFF4C3FB5),
                    count: provider.completedCount,
                    label: 'Completed',
                    onTap: () => provider
                        .openDownloadsWithFilter(DownloadFilter.completed),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatusStatCard(
                    gradient: AppColors.failedCardGradient,
                    icon: Icons.priority_high_rounded,
                    iconColor: const Color(0xFF96253A),
                    count: provider.failedCount,
                    label: 'Failed',
                    onTap: () =>
                        provider.openDownloadsWithFilter(DownloadFilter.failed),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Download Speed Card with live sparkline
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.borderCol, width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.accentGold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.bolt_rounded,
                      color: AppColors.accentGold,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Download Speed',
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          provider.formattedTotalSpeed,
                          style: TextStyle(
                            color: context.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SpeedSparkline(
                    values: provider.speedHistory,
                    width: 112,
                    height: 44,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Available Storage Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: context.borderCol, width: 1),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBright.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.storage_rounded,
                          color: AppColors.primaryBright,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Available Storage',
                              style: TextStyle(
                                color: context.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                        '${settings.usedStorageGb.toStringAsFixed(1)} GB ',
                                    style: TextStyle(
                                      color: context.textPrimary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        '/ ${settings.totalStorageGb.toStringAsFixed(0)} GB',
                                    style: TextStyle(
                                      color: context.textSecondary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: storageRatio,
                      minHeight: 8,
                      backgroundColor: context.isDark
                          ? const Color(0xFF1A3359)
                          : const Color(0xFFD6E3F4),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primaryBright,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Quick Download Primary CTA
            GradientButton(
              label: 'Quick Download',
              icon: Icons.bolt_rounded,
              height: 52,
              borderRadius: 26,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const QuickDownloadScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 22),

            // Shortcuts Row
            Text(
              'Shortcuts',
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _shortcutItem(
                  context,
                  icon: Icons.download_rounded,
                  label: 'Downloads',
                  onTap: () => provider.setTab(1),
                ),
                _shortcutItem(
                  context,
                  icon: Icons.playlist_play_rounded,
                  label: 'Playlists',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const PlaylistsScreen(),
                      ),
                    );
                  },
                ),
                _shortcutItem(
                  context,
                  icon: Icons.history_rounded,
                  label: 'History',
                  onTap: () => provider.setTab(2),
                ),
                _shortcutItem(
                  context,
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  onTap: () => provider.setTab(3),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _shortcutItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF17458E), Color(0xFF0E2A5C)],
                  ),
                  border: Border.all(
                    color: AppColors.primaryBright.withValues(alpha: 0.35),
                    width: 1,
                  ),
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationsSheet(
    BuildContext context,
    DownloadProvider provider,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.cardBgElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Download Alerts',
              style: TextStyle(
                color: context.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Icon(Icons.downloading_rounded, color: Colors.white),
              ),
              title: Text(
                '${provider.activeCount} active task(s) in queue',
                style: TextStyle(color: context.textPrimary),
              ),
              subtitle: Text(
                'Current speed: ${provider.formattedTotalSpeed}',
                style: TextStyle(color: context.textSecondary),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.success,
                child: Icon(Icons.check_rounded, color: Colors.white),
              ),
              title: Text(
                '${provider.completedCount} downloads completed',
                style: TextStyle(color: context.textPrimary),
              ),
              subtitle: Text(
                'Saved to ${provider.settings.downloadFolder}',
                style: TextStyle(color: context.textSecondary),
              ),
            ),
            if (provider.failedCount > 0)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.danger,
                  child: Icon(Icons.error_outline_rounded, color: Colors.white),
                ),
                title: Text(
                  '${provider.failedCount} download(s) failed',
                  style: TextStyle(color: context.textPrimary),
                ),
                subtitle: Text(
                  'Tap Failed on Downloads to retry',
                  style: TextStyle(color: context.textSecondary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
