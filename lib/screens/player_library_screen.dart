import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/download_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/media_thumbnail.dart';
import 'now_playing_screen.dart';

class PlayerLibraryScreen extends StatelessWidget {
  const PlayerLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<DownloadProvider>().downloads.where((item) => item.localPath != null).toList();
    return SafeArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 14), child: Text('Media player', style: TextStyle(color: context.textPrimary, fontSize: 23, fontWeight: FontWeight.w800))),
        Expanded(child: items.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.play_circle_outline_rounded, size: 64, color: context.textMuted),
              const SizedBox(height: 14),
              Text('Your media library is empty', style: TextStyle(color: context.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 7),
              Text('Completed downloads will appear here for playback.', textAlign: TextAlign.center, style: TextStyle(color: context.textSecondary, height: 1.4)),
            ])))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                return Material(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(17),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: MediaThumbnail(mediaType: item.mediaType, thumbnailAsset: item.thumbnailAsset, thumbnailUrl: item.thumbnailUrl, width: 76, height: 62, borderRadius: 12),
                    title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w700)),
                    subtitle: Text(item.formattedDuration, style: TextStyle(color: context.textSecondary)),
                    trailing: Icon(Icons.play_circle_fill_rounded, color: context.textPrimary, size: 34),
                    onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => NowPlayingScreen(item: item, queue: items, initialIndex: index))),
                  ),
                );
              },
            )),
      ]),
    );
  }
}
