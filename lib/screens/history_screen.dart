import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/download_item.dart';
import '../providers/download_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';
import '../widgets/media_thumbnail.dart';
import 'now_playing_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _showCompleted = true;
  bool _searching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DownloadProvider>();
    final source =
        _showCompleted ? provider.completedItems : provider.failedItems;
    final query = _searchController.text.trim().toLowerCase();
    final items = source
        .where(
          (i) =>
              query.isEmpty ||
              i.title.toLowerCase().contains(query) ||
              i.channel.toLowerCase().contains(query),
        )
        .toList();

    return Container(
      decoration: context.scaffoldGradient,
      child: SafeArea(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon:
                      Icon(Icons.arrow_back_rounded, color: context.textPrimary),
                ),
                if (_searching)
                  Expanded(
                    child: Container(
                      height: 40,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: context.inputBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: context.borderCol),
                      ),
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(color: context.textPrimary),
                        decoration: InputDecoration(
                          hintText: 'Search history...',
                          hintStyle: TextStyle(color: context.textMuted),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: Text(
                      'History',
                      style: TextStyle(
                        color: context.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _searching = !_searching;
                      if (!_searching) _searchController.clear();
                    });
                  },
                  icon: Icon(
                    _searching ? Icons.close_rounded : Icons.search_rounded,
                    color: context.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => _confirmClear(context, provider),
                  icon: Icon(Icons.more_vert_rounded, color: context.textPrimary),
                ),
              ],
            ),
          ),

          // Completed / Failed Segmented Pills
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.inputBg,
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: context.borderCol),
              ),
              child: Row(
                children: [
                  _tabPill('Completed', _showCompleted, () {
                    setState(() => _showCompleted = true);
                  }),
                  _tabPill('Failed', !_showCompleted, () {
                    setState(() => _showCompleted = false);
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Items list
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      _showCompleted
                          ? 'No completed history yet.'
                          : 'No failed downloads!',
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final item = items[index];
                      return _historyCard(context, provider, item, items, index);
                    },
                  ),
          ),

          // Clear History Button
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
            child: GradientButton(
              label: 'Clear History',
              icon: Icons.delete_outline_rounded,
              height: 44,
              borderRadius: 14,
              enabled: items.isNotEmpty,
              onPressed: () => _confirmClear(context, provider),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _tabPill(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : context.textSecondary,
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _historyCard(
    BuildContext context,
    DownloadProvider provider,
    DownloadItem item,
    List<DownloadItem> list,
    int index,
  ) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.borderCol),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => NowPlayingScreen(
                item: item,
                queue: list,
                initialIndex: index,
              ),
            ),
          );
        },
        child: Row(
          children: [
            MediaThumbnail(
              mediaType: item.mediaType,
              thumbnailAsset: item.thumbnailAsset,
              thumbnailUrl: item.thumbnailUrl,
              width: 68,
              height: 52,
              borderRadius: 10,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: context.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.formattedSize} • ${item.formattedDate}',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 12.2,
                    ),
                  ),
                ],
              ),
            ),
            if (_showCompleted) ...[
              IconButton(
                tooltip: 'Show File Location',
                onPressed: () {
                  final loc = item.localPath ??
                      '${provider.settings.downloadFolder}/${item.title}.${item.format.toLowerCase()}';
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Saved at: $loc')),
                  );
                },
                icon: Icon(Icons.folder_rounded,
                    color: context.textSecondary, size: 22),
              ),
              IconButton(
                tooltip: 'Copy Share Link',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: item.url));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Media link copied to clipboard.')),
                  );
                },
                icon: Icon(Icons.share_rounded,
                    color: context.textSecondary, size: 21),
              ),
            ] else
              IconButton(
                tooltip: 'Retry Download',
                onPressed: () {
                  provider.togglePauseResume(item.id);
                  provider.openDownloadsWithFilter(DownloadFilter.active);
                },
                icon: const Icon(Icons.refresh_rounded,
                    color: AppColors.primaryBright, size: 24),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClear(
    BuildContext context,
    DownloadProvider provider,
  ) async {
    final tabName = _showCompleted ? 'completed' : 'failed';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Clear History?'),
        content: Text('Remove all $tabName items from history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      provider.clearHistory(completedTab: _showCompleted);
    }
  }
}
