import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/language_pill_toggle.dart';

class NotebookScreen extends StatefulWidget {
  final AppState state;

  const NotebookScreen({super.key, required this.state});

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> {
  int _section = 0; // 0 = Destaques, 1 = Favoritos, 2 = Notas

  void _showAboutSheet(BuildContext context, AppStrings s) {
    final c = context.parolaColors;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 32),
        child: SingleChildScrollView(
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      s.aboutTitle,
                      style: AppTheme.editorialTitle(c, fontSize: 23),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                s.aboutBody,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: c.secondaryInk,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                s.aboutPtHeading,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: c.mutedInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Bíblia Livre (BLIVRE) — Almeida 1819 rev. 2018.\n'
                'Copyright © 2018 Diego Santos, Mario Sérgio e Marco Teles, '
                'http://sites.google.com/site/biblialivre/. '
                'Licença Creative Commons Atribuição 4.0 Brasil (CC BY 4.0 BR).',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                s.aboutItHeading,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: c.mutedInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                s.aboutItBody,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: c.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_NotebookItem> _buildItems() {
    if (_section == 0) {
      return [
        for (final entry in widget.state.highlights.entries)
          if (VerseRef.tryParse(entry.key) case final ref?)
            _NotebookItem(ref: ref, tone: entry.value),
      ];
    }
    if (_section == 1) {
      return [
        for (final key in widget.state.bookmarks)
          if (VerseRef.tryParse(key) case final ref?) _NotebookItem(ref: ref),
      ];
    }
    final notes = widget.state.notes.values.toList()
      ..sort((a, b) => b.updatedAtIso.compareTo(a.updatedAtIso));
    return [
      for (final note in notes)
        if (VerseRef.tryParse(note.refKey) case final ref?)
          _NotebookItem(ref: ref, note: note),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final c = context.parolaColors;
        final s = widget.state.strings;
        final items = _buildItems();

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.notebookTitle,
                                style: AppTheme.editorialTitle(c, fontSize: 27),
                              ),
                              Text(
                                s.notebookSubtitle,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: c.secondaryInk,
                                ),
                              ),
                            ],
                          ),
                        ),
                        LanguagePillToggle(state: widget.state),
                        IconButton(
                          tooltip: s.aboutTooltip,
                          icon: Icon(
                            Icons.info_outline_rounded,
                            color: c.secondaryInk,
                          ),
                          onPressed: () => _showAboutSheet(context, s),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _SectionChip(
                            label: s
                                .highlightsTab(widget.state.highlights.length),
                            selected: _section == 0,
                            onTap: () => setState(() => _section = 0),
                          ),
                          const SizedBox(width: 8),
                          _SectionChip(
                            label:
                                s.bookmarksTab(widget.state.bookmarks.length),
                            selected: _section == 1,
                            onTap: () => setState(() => _section = 1),
                          ),
                          const SizedBox(width: 8),
                          _SectionChip(
                            label: s.notesTab(widget.state.notes.length),
                            selected: _section == 2,
                            onTap: () => setState(() => _section = 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: c.divider),
                  Expanded(
                    child: items.isEmpty
                        ? _buildEmptyState(c, s)
                        : ListView.separated(
                            padding: const EdgeInsets.all(20),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) => _SavedVerseCard(
                              state: widget.state,
                              s: s,
                              item: items[index],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(ParolaColors c, AppStrings s) {
    final (title, subtitle) = switch (_section) {
      0 => (s.emptyHighlightsTitle, s.emptyHighlightsBody),
      1 => (s.emptyBookmarksTitle, s.emptyBookmarksBody),
      _ => (s.emptyNotesTitle, s.emptyNotesBody),
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmarks_outlined, size: 38, color: c.mutedInk),
            const SizedBox(height: 14),
            Text(title, style: AppTheme.editorialTitle(c, fontSize: 20)),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: c.secondaryInk,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotebookItem {
  final VerseRef ref;
  final HighlightTone? tone;
  final SavedNote? note;

  const _NotebookItem({required this.ref, this.tone, this.note});
}

class _SavedVerseCard extends StatelessWidget {
  final AppState state;
  final AppStrings s;
  final _NotebookItem item;

  const _SavedVerseCard({
    required this.state,
    required this.s,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    final book = state.repository.findBookSync(item.ref.bookId);

    return FutureBuilder<BilingualVerse?>(
      future: state.repository.getVerse(
        item.ref.bookId,
        item.ref.chapter,
        item.ref.verse,
      ),
      builder: (context, snapshot) {
        final verse = snapshot.data;
        final title = book != null
            ? (s.isIt
                ? '${book.nameIt} ${item.ref.chapter}:${item.ref.verse} · ${book.namePt}'
                : '${book.namePt} ${item.ref.chapter}:${item.ref.verse} · ${book.nameIt}')
            : '${item.ref.bookId} ${item.ref.chapter}:${item.ref.verse}';

        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => state.openChapter(
            item.ref.bookId,
            item.ref.chapter,
            highlightVerse: item.ref.verse,
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: item.tone?.colorFor(c) ?? c.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                  ),
                ),
                const SizedBox(height: 8),
                if (verse != null) ...[
                  Text(
                    s.isIt ? verse.it : verse.pt,
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontSize: 15,
                      height: 1.5,
                      color: c.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.isIt ? verse.pt : verse.it,
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontStyle: FontStyle.italic,
                      fontSize: 13.5,
                      height: 1.45,
                      color: c.secondaryInk,
                    ),
                  ),
                ],
                if (item.note != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      item.note!.text,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: c.ink,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SectionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? c.accent : c.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : c.secondaryInk,
          ),
        ),
      ),
    );
  }
}
