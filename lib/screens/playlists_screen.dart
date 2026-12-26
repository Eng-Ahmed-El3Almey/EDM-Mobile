import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/download_item.dart';
import '../providers/download_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_button.dart';
import '../widgets/media_thumbnail.dart';

class PlaylistsScreen extends StatefulWidget {
  const PlaylistsScreen({super.key});

  @override
  State<PlaylistsScreen> createState() => _PlaylistsScreenState();
}

class _PlaylistsScreenState extends State<PlaylistsScreen> {
  int _selectedPlaylistIndex = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DownloadProvider>();
    final playlists = provider.playlists;
    final playlist = playlists.isEmpty
        ? null
        : playlists[_selectedPlaylistIndex.clamp(0, playlists.length - 1)];

    return Scaffold(
      body: Container(
        decoration: context.scaffoldGradient,
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.arrow_back_rounded,
                          color: context.textPrimary),
                    ),
                    Expanded(
                      child: Text(
                        'Playlists',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showAddPlaylistDialog(context, provider),
                      icon: Icon(Icons.add_rounded,
                          color: context.textPrimary, size: 28),
                      tooltip: 'Add Playlist URL',
                    ),
                  ],
                ),
              ),

              if (playlist == null)
                Expanded(
                  child: Center(
                    child: Text(
                      'No playlists yet. Tap + to add one.',
                      style: TextStyle(color: context.textSecondary),
                    ),
                  ),
                )
              else ...[
                // Playlist selector if multiple exist
                if (playlists.length > 1)
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: playlists.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final selected = idx == _selectedPlaylistIndex;
                        return ChoiceChip(
                          label: Text(playlists[idx].title),
                          selected: selected,
                          selectedColor: AppColors.primary,
                          onSelected: (_) =>
                              setState(() => _selectedPlaylistIndex = idx),
                        );
                      },
                    ),
                  ),

                // Header Card with YouTube play icon
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.cardBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: context.borderCol),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: const BoxDecoration(
                            color: AppColors.youtubeRed,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 34,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                playlist.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: context.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${playlist.totalVideoCount} videos • ${playlist.totalSizeLabel}',
                                style: TextStyle(
                                  color: context.textSecondary,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Select All Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select All',
                        style: TextStyle(
                          color: context.textPrimary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Checkbox(
                        value: playlist.allSelected,
                        onChanged: (_) =>
                            provider.toggleSelectAllPlaylist(playlist.id),
                      ),
                    ],
                  ),
                ),
                Divider(color: context.borderCol, height: 6, indent: 16, endIndent: 16),

                // Entries List
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    itemCount: playlist.entries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final entry = playlist.entries[idx];
                      return Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => provider.togglePlaylistEntry(
                            playlist.id,
                            entry.id,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: context.cardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: entry.isSelected
                                    ? AppColors.primaryBright.withValues(alpha: 0.45)
                                    : context.borderCol,
                              ),
                            ),
                            child: Row(
                              children: [
                                MediaThumbnail(
                                  mediaType: MediaType.video,
                                  thumbnailAsset: entry.thumbnailAsset,
                                  thumbnailUrl: entry.thumbnailUrl,
                                  width: 74,
                                  height: 52,
                                  borderRadius: 10,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.title,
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
                                        '${entry.formattedDuration} • ${entry.formattedSize}',
                                        style: TextStyle(
                                          color: context.textSecondary,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Checkbox(
                                  value: entry.isSelected,
                                  onChanged: (_) => provider.togglePlaylistEntry(
                                    playlist.id,
                                    entry.id,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Download Selected Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                  child: GradientButton(
                    label: 'Download Selected (${playlist.selectedCount})',
                    enabled: playlist.selectedCount > 0,
                    height: 52,
                    borderRadius: 16,
                    onPressed: () {
                      final count =
                          provider.queueSelectedFromPlaylist(playlist.id);
                      if (!mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Added $count video(s) from playlist to Downloads.',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showAddPlaylistDialog(
    BuildContext context,
    DownloadProvider provider,
  ) async {
    final controller = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Import Playlist URL'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'https://www.youtube.com/playlist?list=...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (submitted == true && controller.text.trim().isNotEmpty) {
      await provider.addPlaylistFromUrl(controller.text.trim());
      if (mounted) {
        setState(() => _selectedPlaylistIndex = 0);
      }
    }
    controller.dispose();
  }
}
