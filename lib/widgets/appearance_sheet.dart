import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

Future<void> showAppearanceSheet(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _AppearanceSheet(state: state),
  );
}

class _AppearanceSheet extends StatelessWidget {
  final AppState state;

  const _AppearanceSheet({required this.state});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final c = context.parolaColors;
        final s = state.strings;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: c.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.appearanceTitle,
                      style: AppTheme.editorialTitle(c, fontSize: 22),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: c.mutedInk),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                s.appLanguageSection,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: c.mutedInk,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final lang in PrimaryLanguage.values) ...[
                    Expanded(
                      child: _OptionPill(
                        title: lang.label,
                        selected: state.primaryLanguage == lang,
                        onTap: () => state.setPrimaryLanguage(lang),
                      ),
                    ),
                    if (lang != PrimaryLanguage.values.last)
                      const SizedBox(width: 10),
                  ],
                ],
              ),
              const SizedBox(height: 18),
              Text(
                s.bibleReadingLangSection,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: c.mutedInk,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _OptionPill(
                      title: s.langChoicePt,
                      selected: state.bibleView == BibleLanguageView.ptOnly,
                      onTap: () => state.setBibleView(BibleLanguageView.ptOnly),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OptionPill(
                      title: s.langChoiceBilingual,
                      selected: state.bibleView == BibleLanguageView.bilingual,
                      onTap: () =>
                          state.setBibleView(BibleLanguageView.bilingual),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OptionPill(
                      title: s.langChoiceIt,
                      selected: state.bibleView == BibleLanguageView.itOnly,
                      onTap: () => state.setBibleView(BibleLanguageView.itOnly),
                    ),
                  ),
                ],
              ),
              if (state.bibleView == BibleLanguageView.bilingual) ...[
                const SizedBox(height: 18),
                Text(
                  s.bilingualLayoutSection,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: c.mutedInk,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final mode in ReadingLayoutMode.values) ...[
                      Expanded(
                        child: _OptionPill(
                          title: s.layoutLabel(mode),
                          selected: state.layoutMode == mode,
                          onTap: () => state.setLayoutMode(mode),
                        ),
                      ),
                      if (mode != ReadingLayoutMode.values.last)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  s.layoutDescription(state.layoutMode),
                  style: TextStyle(fontSize: 12.5, color: c.secondaryInk),
                ),
              ],
              const SizedBox(height: 18),
              Text(
                s.paperThemeSection,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: c.mutedInk,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final mode in ReadingThemeMode.values) ...[
                    Expanded(
                      child: _ThemePreviewCard(
                        s: s,
                        mode: mode,
                        selected: state.themeMode == mode,
                        onTap: () => state.setThemeMode(mode),
                      ),
                    ),
                    if (mode != ReadingThemeMode.values.last)
                      const SizedBox(width: 10),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.fontSizeSection,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: c.mutedInk,
                    ),
                  ),
                  Text(
                    '${state.fontSize.round()} pt',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    'A',
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontSize: 15,
                      color: c.secondaryInk,
                    ),
                  ),
                  Expanded(
                    child: Slider(
                      value: state.fontSize,
                      min: 14.0,
                      max: 24.0,
                      divisions: 10,
                      activeColor: c.accent,
                      inactiveColor: c.divider,
                      onChanged: (v) => state.setFontSize(v),
                    ),
                  ),
                  Text(
                    'A',
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontSize: 23,
                      fontWeight: FontWeight.w600,
                      color: c.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                s.lineSpacingSection,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: c.mutedInk,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _OptionPill(
                      title: s.spacingCompact,
                      selected: (state.lineHeight - 1.45).abs() < 0.05,
                      onTap: () => state.setLineHeight(1.45),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OptionPill(
                      title: s.spacingComfortable,
                      selected: (state.lineHeight - 1.62).abs() < 0.05,
                      onTap: () => state.setLineHeight(1.62),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OptionPill(
                      title: s.spacingWide,
                      selected: (state.lineHeight - 1.80).abs() < 0.05,
                      onTap: () => state.setLineHeight(1.80),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  final AppStrings s;
  final ReadingThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  const _ThemePreviewCard({
    required this.s,
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final preview = ParolaColors.forMode(mode);
    final activeC = context.parolaColors;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: preview.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? activeC.accent : activeC.divider,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              'Aa',
              style: TextStyle(
                fontFamily: 'Lora',
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: preview.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              s.themeLabel(mode),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: preview.ink,
              ),
            ),
            Text(
              s.themeSubtitle(mode),
              style: TextStyle(
                fontSize: 11,
                color: preview.secondaryInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionPill extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _OptionPill({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? c.accent : c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? c.accent : c.divider,
          ),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : c.ink,
          ),
        ),
      ),
    );
  }
}
