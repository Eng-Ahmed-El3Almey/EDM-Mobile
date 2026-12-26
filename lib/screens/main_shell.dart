import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/download_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_bottom_nav.dart';
import 'downloads_screen.dart';
import 'home_screen.dart';
import 'player_library_screen.dart';
import 'quick_download_screen.dart';
import 'more_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DownloadProvider>();
    final index = provider.currentTabIndex.clamp(0, 3).toInt();
    return Scaffold(
      body: Container(
        decoration: context.scaffoldGradient,
        child: IndexedStack(
          index: index,
          children: [HomeScreen(onOpenMenu: () => provider.setTab(3)), const PlayerLibraryScreen(), const DownloadsScreen(), const MoreScreen()],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: index,
        onTap: provider.setTab,
        onAdd: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QuickDownloadScreen())),
      ),
    );
  }
}
