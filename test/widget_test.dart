import 'package:el3almey_download_manager/main.dart';
import 'package:el3almey_download_manager/models/download_item.dart';
import 'package:el3almey_download_manager/providers/download_provider.dart';
import 'package:el3almey_download_manager/services/metadata_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('MetadataService classifies YouTube video, playlist, and direct URLs', () {
    final service = MetadataService();

    expect(
      service.classifyUrl('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
      UrlKind.youtubeVideo,
    );
    expect(
      service.classifyUrl('https://youtu.be/dQw4w9WgXcQ'),
      UrlKind.youtubeVideo,
    );
    expect(
      service.classifyUrl(
        'https://www.youtube.com/playlist?list=PL1234567890ABCDEF',
      ),
      UrlKind.youtubePlaylist,
    );
    expect(
      service.classifyUrl('https://example.com/files/sample_video.mp4'),
      UrlKind.directMedia,
    );
    expect(service.classifyUrl('not-a-url'), UrlKind.unknown);
  });

  test('DownloadProvider initial counts match showcase dashboard', () {
    final provider = DownloadProvider(enableLiveTicker: false);
    expect(provider.totalCount, 12);
    expect(provider.activeCount, 3);
    expect(provider.completedCount, 7);
    expect(provider.failedCount, 2);
    provider.dispose();
  });

  test('DownloadProvider toggles pause/resume and playlist batch queue', () {
    final provider = DownloadProvider(enableLiveTicker: false);
    final first = provider.downloads.first;
    expect(first.status, DownloadStatus.downloading);

    provider.togglePauseResume(first.id);
    expect(provider.downloads.first.status, DownloadStatus.paused);

    provider.togglePauseResume(first.id);
    expect(provider.downloads.first.status, DownloadStatus.downloading);

    final initialTotal = provider.totalCount;
    final added = provider.queueSelectedFromPlaylist(provider.playlists.first.id);
    expect(added, 4);
    expect(provider.totalCount, initialTotal + 4);
    provider.dispose();
  });

  testWidgets('Splash screen renders brand identity and navigates on tap',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412 * 2, 915 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const El3AlmeyApp(
        enableLiveTicker: false,
        autoNavigateSplash: false,
      ),
    );
    await tester.pump();

    expect(find.text('El3Almey'), findsOneWidget);
    expect(find.text('Download Manager'), findsOneWidget);
    expect(find.text('Initializing ...'), findsOneWidget);

    await tester.tap(find.text('El3Almey'));
    await tester.pumpAndSettle();

    // Home dashboard should now be visible with exact stat counts
    expect(find.text('12'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Add video'), findsOneWidget);
    expect(find.text('Quick Download'), findsNothing);
    expect(find.text('Shortcuts'), findsOneWidget);
  });

  testWidgets('Main navigation switches across Downloads and More', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412 * 2, 915 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const El3AlmeyApp(enableLiveTicker: false, autoNavigateSplash: false));
    await tester.tap(find.text('El3Almey'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Downloads').last);
    await tester.pumpAndSettle();
    expect(find.text('Amazing Nature 4K'), findsOneWidget);

    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    expect(find.text('Tracked playlists'), findsOneWidget);
    expect(find.text('Backup & restore'), findsOneWidget);
  });

  testWidgets('Tracked playlists opens from More hub', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412 * 2, 915 * 2);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const El3AlmeyApp(enableLiveTicker: false, autoNavigateSplash: false));
    await tester.tap(find.text('El3Almey'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tracked playlists'));
    await tester.pumpAndSettle();

    expect(find.text('Tracking Playlist'), findsOneWidget);
    expect(find.text('Videos in playlist'), findsOneWidget);
    expect(find.textContaining('Download Selected'), findsOneWidget);
  });
}
