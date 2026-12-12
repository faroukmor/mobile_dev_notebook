import 'package:flutter/material.dart';
import 'package:smartnote/core/lang_scope.dart';

/// شريط التنقل السفلي: الملاحظات / المفضلة
class HomeBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const HomeBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onSelected,
      destinations: [
        NavigationDestination(icon: const Icon(Icons.notes), label: t(context, 'notes')),
        NavigationDestination(icon: const Icon(Icons.star, color: Colors.yellowAccent), label: t(context, 'favorites')),
      ],
    );
  }
}
