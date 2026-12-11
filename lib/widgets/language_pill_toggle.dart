import 'package:flutter/material.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

/// Compact 1-tap `PT | IT` interface language toggle.
class LanguagePillToggle extends StatelessWidget {
  final AppState state;

  const LanguagePillToggle({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final lang in PrimaryLanguage.values)
            _SegmentButton(
              label: lang.shortCode,
              selected: state.primaryLanguage == lang,
              onTap: () => state.setPrimaryLanguage(lang),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? c.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: selected ? Colors.white : c.secondaryInk,
          ),
        ),
      ),
    );
  }
}
