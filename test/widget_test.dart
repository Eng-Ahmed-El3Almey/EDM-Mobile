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
    expect(find.text('Quick Download'), findsOneWidget);
    expect(find.text('Shortcuts'), findsOneWidget);
  });

  testWidgets('Main navigation switches across Downloads, History, Settings',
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
    await tester.tap(find.text('El3Almey'));
    await tester.pumpAndSettle();

    // Navigate to Downloads tab
    await tester.tap(find.text('Downloads').last);
    await tester.pumpAndSettle();
    expect(find.text('Amazing Nature 4K'), findsOneWidget);
    expect(find.text('GTA 6 Trailer'), findsOneWidget);

    // Navigate to History tab
    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();
    expect(find.text('Clear History'), findsOneWidget);

    // Navigate to Settings tab and verify theme toggle works
    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    expect(find.text('Download Settings'), findsOneWidget);
    expect(find.text('Dark Theme'), findsOneWidget);

    final ctx = tester.element(find.text('Download Settings'));
    final provider = ctx.read<DownloadProvider>();
    expect(provider.settings.darkTheme, isTrue);

    await tester.ensureVisible(find.text('Dark Theme'));
    await tester.tap(find.byType(Switch).at(1));
    await tester.pumpAndSettle();
    expect(provider.settings.darkTheme, isFalse);
  });

  testWidgets('Quick Download and Playlists screens open cleanly',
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
    await tester.tap(find.text('El3Almey'));
    await tester.pumpAndSettle();

    // Open Quick Download
    await tester.ensureVisible(find.text('Quick Download'));
    await tester.tap(find.text('Quick Download'));
    await tester.pumpAndSettle();
    expect(find.text('Paste video URL here...'), findsOneWidget);
    expect(find.text('Start Download'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    // Open Playlists via shortcut
    await tester.ensureVisible(find.text('Playlists'));
    await tester.tap(find.text('Playlists'));
    await tester.pumpAndSettle();
    expect(find.text('YouTube Playlist'), findsOneWidget);
    expect(find.text('Download Selected (4)'), findsOneWidget);
  });
}
