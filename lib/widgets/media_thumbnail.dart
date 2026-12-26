import 'package:material_ui/material_ui.dart';
import '../models/download_item.dart';
import '../theme/app_colors.dart';

/// Rounded media thumbnail supporting asset images, network URLs,
/// and the signature blue gradient music-note tile for audio items.
class MediaThumbnail extends StatelessWidget {
  const MediaThumbnail({
    super.key,
    required this.mediaType,
    this.thumbnailAsset,
    this.thumbnailUrl,
    this.width = 58,
    this.height = 54,
    this.borderRadius = 12,
  });

  final MediaType mediaType;
  final String? thumbnailAsset;
  final String? thumbnailUrl;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (thumbnailAsset != null && thumbnailAsset!.isNotEmpty) {
      content = Image.asset(
        thumbnailAsset!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackTile(),
      );
    } else if (thumbnailUrl != null && thumbnailUrl!.isNotEmpty) {
      content = Image.network(
        thumbnailUrl!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _fallbackTile(),
      );
    } else {
      content = _fallbackTile();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: width, height: height, child: content),
    );
  }

  Widget _fallbackTile() {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: AppColors.audioThumbGradient,
      ),
      child: Icon(
        mediaType == MediaType.audio
            ? Icons.music_note_rounded
            : Icons.play_arrow_rounded,
        color: Colors.white,
        size: height * 0.56,
      ),
    );
  }
}
