import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/download_item.dart';
import '../models/playlist_model.dart';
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
    if (playlists.isNotEmpty && _selectedPlaylistIndex >= playlists.length) {
      _selectedPlaylistIndex = playlists.length - 1;
    }
    final playlist = playlists.isEmpty ? null : playlists[_selectedPlaylistIndex];

    return Container(decoration: context.scaffoldGradient, child: SafeArea(child: Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 12),
        child: Row(children: [
          Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.playlist_play_rounded, color: AppColors.primaryBright, size: 27)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Tracking Playlist', style: TextStyle(color: context.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
            Text('${playlists.length} tracked playlist(s)', style: TextStyle(color: context.textSecondary, fontSize: 12.5)),
          ])),
          IconButton.filled(
            tooltip: 'Track a new playlist',
            onPressed: () => _showAddPlaylistDialog(context, provider),
            style: IconButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            icon: const Icon(Icons.add_rounded),
          ),
        ]),
      ),
      if (playlist == null)
        Expanded(child: _emptyState(context, provider))
      else ...[
        if (playlists.length > 1)
          SizedBox(height: 46, child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: playlists.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final selected = index == _selectedPlaylistIndex;
              return ChoiceChip(
                label: Text(playlists[index].title, overflow: TextOverflow.ellipsis),
                selected: selected,
                selectedColor: AppColors.primary,
                backgroundColor: context.cardBg,
                side: BorderSide(color: selected ? AppColors.primary : context.borderCol),
                labelStyle: TextStyle(color: selected ? Colors.white : context.textSecondary, fontWeight: FontWeight.w600),
                onSelected: (_) => setState(() => _selectedPlaylistIndex = index),
              );
            },
          )),
        Padding(padding: const EdgeInsets.fromLTRB(16, 10, 16, 12), child: _playlistHeader(context, playlist, provider)),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
          child: Row(children: [
            Expanded(child: Text('Videos in playlist', style: TextStyle(color: context.textPrimary, fontSize: 15, fontWeight: FontWeight.w800))),
            Text('${playlist.selectedCount} selected', style: const TextStyle(color: AppColors.primaryBright, fontSize: 12.5, fontWeight: FontWeight.w700)),
            const SizedBox(width: 8),
            TextButton(onPressed: () => provider.toggleSelectAllPlaylist(playlist.id), child: Text(playlist.allSelected ? 'Deselect all' : 'Select all')),
          ]),
        ),
        Expanded(child: playlist.entries.isEmpty
          ? Center(child: Text('No videos found in this playlist.', style: TextStyle(color: context.textSecondary)))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
              itemCount: playlist.entries.length,
              separatorBuilder: (_, _) => const SizedBox(height: 9),
              itemBuilder: (_, index) => _entryCard(context, playlist, playlist.entries[index], provider),
            )),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 5, 16, 14),
          child: GradientButton(
            label: 'Download Selected (${playlist.selectedCount})',
            enabled: playlist.selectedCount > 0,
            height: 46,
            borderRadius: 14,
            onPressed: () {
              final count = provider.queueSelectedFromPlaylist(playlist.id);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added $count video(s) to the download queue.')));
            },
          ),
        ),
      ],
    ])));
  }

  Widget _playlistHeader(BuildContext context, PlaylistModel playlist, DownloadProvider provider) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF173B70), Color(0xFF102849)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.32)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 16, offset: const Offset(0, 7))],
      ),
      child: Row(children: [
        Container(width: 54, height: 54, decoration: BoxDecoration(color: AppColors.youtubeRed, borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36)),
        const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(playlist.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text('${playlist.totalVideoCount} videos  •  ${playlist.totalSizeLabel}', style: TextStyle(color: Colors.white.withValues(alpha: 0.76), fontSize: 12)),
        ])),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert_rounded, color: Colors.white.withValues(alpha: 0.9)),
          onSelected: (value) { if (value == 'remove') _confirmRemovePlaylist(context, provider, playlist); },
          itemBuilder: (_) => const [PopupMenuItem(value: 'remove', child: Row(children: [
            Icon(Icons.remove_circle_outline_rounded, color: AppColors.danger),
            SizedBox(width: 9),
            Text('Stop tracking'),
          ]))],
        ),
      ]),
    );
  }

  Widget _entryCard(BuildContext context, PlaylistModel playlist, PlaylistEntry entry, DownloadProvider provider) {
    return Material(
      color: context.cardBg,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => provider.togglePlaylistEntry(playlist.id, entry.id),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: entry.isSelected ? AppColors.primaryBright.withValues(alpha: 0.55) : context.borderCol),
          ),
          child: Row(children: [
            MediaThumbnail(mediaType: MediaType.video, thumbnailAsset: entry.thumbnailAsset, thumbnailUrl: entry.thumbnailUrl, width: 86, height: 60, borderRadius: 10),
            const SizedBox(width: 11),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(entry.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.textPrimary, fontSize: 13.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text(entry.channel, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.textMuted, fontSize: 11.5)),
              const SizedBox(height: 3),
              Text('${entry.formattedDuration}  •  ${entry.formattedSize}', style: TextStyle(color: context.textSecondary, fontSize: 11.5)),
            ])),
            Checkbox(value: entry.isSelected, activeColor: AppColors.primary, onChanged: (_) => provider.togglePlaylistEntry(playlist.id, entry.id)),
          ]),
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context, DownloadProvider provider) {
    return Center(child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(width: 76, height: 76, decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.14), shape: BoxShape.circle), child: const Icon(Icons.playlist_add_rounded, color: AppColors.primaryBright, size: 40)),
        const SizedBox(height: 16),
        Text('No tracked playlists yet', style: TextStyle(color: context.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text('Add a YouTube playlist to keep it in one place and review its videos here.', textAlign: TextAlign.center, style: TextStyle(color: context.textSecondary, fontSize: 13, height: 1.5)),
        const SizedBox(height: 20),
        GradientButton(label: 'Track a Playlist', icon: Icons.add_link_rounded, height: 44, borderRadius: 13, onPressed: () => _showAddPlaylistDialog(context, provider)),
      ]),
    ));
  }

  Future<void> _showAddPlaylistDialog(BuildContext context, DownloadProvider provider) async {
    final controller = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Track YouTube Playlist'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'https://www.youtube.com/playlist?list=...', border: OutlineInputBorder(), prefixIcon: Icon(Icons.link_rounded)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogCtx, true), child: const Text('Track Playlist')),
        ],
      ),
    );
    final url = controller.text.trim();
    if (submitted == true && url.isNotEmpty) {
      await provider.addPlaylistFromUrl(url);
      if (mounted) setState(() => _selectedPlaylistIndex = 0);
    }
    controller.dispose();
  }

  Future<void> _confirmRemovePlaylist(BuildContext context, DownloadProvider provider, PlaylistModel playlist) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Stop tracking playlist?'),
        content: Text('Remove "${playlist.title}" from tracked playlists?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx, false), child: const Text('Cancel')),
          FilledButton(style: FilledButton.styleFrom(backgroundColor: AppColors.danger), onPressed: () => Navigator.pop(dialogCtx, true), child: const Text('Stop tracking')),
        ],
      ),
    );
    if (confirmed == true) {
      provider.removePlaylist(playlist.id);
      if (mounted) setState(() => _selectedPlaylistIndex = 0);
    }
  }
}
