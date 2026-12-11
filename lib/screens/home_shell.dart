import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import 'devotional_screen.dart';
import 'notebook_screen.dart';
import 'reader_screen.dart';

class HomeShell extends StatelessWidget {
  final AppState state;

  const HomeShell({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final c = context.parolaColors;
        final s = state.strings;
        return Scaffold(
          body: IndexedStack(
            index: state.tabIndex,
            children: [
              DevotionalScreen(state: state),
              ReaderScreen(state: state),
              NotebookScreen(state: state),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: c.card,
              border: Border(top: BorderSide(color: c.divider, width: 1)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      icon: Icons.wb_twilight_rounded,
                      label: s.navToday,
                      selected: state.tabIndex == 0,
                      onTap: () => state.setTabIndex(0),
                    ),
                    _NavItem(
                      icon: Icons.menu_book_rounded,
                      label: s.navBible,
                      selected: state.tabIndex == 1,
                      onTap: () => state.setTabIndex(1),
                    ),
                    _NavItem(
                      icon: Icons.bookmarks_outlined,
                      label: s.navNotebook,
                      selected: state.tabIndex == 2,
                      onTap: () => state.setTabIndex(2),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    final color = selected ? c.accent : c.mutedInk;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
