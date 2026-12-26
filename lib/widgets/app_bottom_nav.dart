import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onTap, required this.onAdd});
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final items = [
      (icon: Icons.language_rounded, label: 'Browse', index: 0),
      (icon: Icons.play_arrow_rounded, label: 'Player', index: 1),
      (icon: Icons.download_rounded, label: 'Downloads', index: 2),
      (icon: Icons.more_horiz_rounded, label: 'More', index: 3),
    ];
    return Container(
      decoration: BoxDecoration(color: context.navBg, border: Border(top: BorderSide(color: context.borderCol, width: 0.8))),
      child: SafeArea(
        top: false,
        child: SizedBox(height: 72, child: Row(children: [
          Expanded(child: _item(context, items[0])),
          Expanded(child: _item(context, items[1])),
          Expanded(child: InkWell(
            onTap: onAdd,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(width: 58, height: 58, decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.28), blurRadius: 16, offset: const Offset(0, 5))]), child: const Icon(Icons.add_rounded, color: Colors.white, size: 34)),
              const SizedBox(height: 2),
              Text('Add', style: TextStyle(color: AppColors.primaryBright, fontSize: 10.5, fontWeight: FontWeight.w600)),
            ]),
          )),
          Expanded(child: _item(context, items[2])),
          Expanded(child: _item(context, items[3])),
        ])),
      ),
    );
  }

  Widget _item(BuildContext context, ({IconData icon, String label, int index}) item) {
    final selected = currentIndex == item.index;
    final color = selected ? AppColors.primaryBright : context.textSecondary;
    return InkWell(
      onTap: () => onTap(item.index),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(item.icon, color: color, size: 23),
        const SizedBox(height: 4),
        Text(item.label, style: TextStyle(color: color, fontSize: 10.5, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
      ]),
    );
  }
}
