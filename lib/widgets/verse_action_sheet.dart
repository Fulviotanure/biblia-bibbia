import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

Future<void> showVerseActionSheet(
  BuildContext context, {
  required AppState state,
  required BookMeta book,
  required int chapter,
  required BilingualVerse verse,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _VerseActionSheet(
      state: state,
      book: book,
      chapter: chapter,
      verse: verse,
    ),
  );
}

class _VerseActionSheet extends StatefulWidget {
  final AppState state;
  final BookMeta book;
  final int chapter;
  final BilingualVerse verse;

  const _VerseActionSheet({
    required this.state,
    required this.book,
    required this.chapter,
    required this.verse,
  });

  @override
  State<_VerseActionSheet> createState() => _VerseActionSheetState();
}

class _VerseActionSheetState extends State<_VerseActionSheet> {
  late final TextEditingController _noteController;

  String get _refKey =>
      '${widget.book.id}:${widget.chapter}:${widget.verse.number}';

  @override
  void initState() {
    super.initState();
    final existing = widget.state.notes[_refKey]?.text ?? '';
    _noteController = TextEditingController(text: existing);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _copyText(AppStrings s, String text, String label) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.copiedSnack(label))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final c = context.parolaColors;
        final s = widget.state.strings;
        final view = widget.state.bibleView;
        final currentTone = widget.state.highlights[_refKey];
        final isBookmarked = widget.state.bookmarks.contains(_refKey);

        final showPt = view != BibleLanguageView.itOnly;
        final showIt = view != BibleLanguageView.ptOnly;
        final showItFirst = view == BibleLanguageView.itOnly ||
            (view == BibleLanguageView.bilingual && s.isIt);

        final titleRef = showItFirst
            ? '${widget.book.nameIt} ${widget.chapter}:${widget.verse.number}'
            : '${widget.book.namePt} ${widget.chapter}:${widget.verse.number}';
        final subtitleRef = view != BibleLanguageView.bilingual
            ? null
            : (showItFirst
                ? '${widget.book.namePt} ${widget.chapter}:${widget.verse.number}'
                : '${widget.book.nameIt} ${widget.chapter}:${widget.verse.number}');

        final primaryPreview = showItFirst ? widget.verse.it : widget.verse.pt;
        final secondaryPreview =
            view != BibleLanguageView.bilingual
                ? null
                : (showItFirst ? widget.verse.pt : widget.verse.it);

        return Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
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
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titleRef,
                            style: AppTheme.editorialTitle(c, fontSize: 20),
                          ),
                          if (subtitleRef != null)
                            Text(
                              subtitleRef,
                              style: TextStyle(
                                fontFamily: 'Lora',
                                fontStyle: FontStyle.italic,
                                fontSize: 13,
                                color: c.secondaryInk,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: isBookmarked
                          ? s.removeBookmarkTooltip
                          : s.addBookmarkTooltip,
                      icon: Icon(
                        isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: isBookmarked ? c.gold : c.secondaryInk,
                      ),
                      onPressed: () => widget.state.toggleBookmark(_refKey),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        primaryPreview,
                        style: TextStyle(
                          fontFamily: 'Lora',
                          fontSize: 14.5,
                          height: 1.5,
                          color: c.ink,
                        ),
                      ),
                      if (secondaryPreview != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          secondaryPreview,
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontStyle: FontStyle.italic,
                            fontSize: 13.5,
                            height: 1.48,
                            color: c.secondaryInk,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  s.highlightSection,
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
                    for (final tone in HighlightTone.values) ...[
                      GestureDetector(
                        onTap: () => widget.state.setHighlight(
                          _refKey,
                          currentTone == tone ? null : tone,
                        ),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: tone.colorFor(c),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: currentTone == tone ? c.ink : c.divider,
                              width: currentTone == tone ? 2.2 : 1,
                            ),
                          ),
                          child: currentTone == tone
                              ? Icon(Icons.check_rounded, size: 18, color: c.ink)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    const Spacer(),
                    if (currentTone != null)
                      TextButton(
                        onPressed: () =>
                            widget.state.setHighlight(_refKey, null),
                        child: Text(
                          s.removeHighlight,
                          style: TextStyle(color: c.secondaryInk, fontSize: 13),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  s.devotionalNoteSection,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: c.mutedInk,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteController,
                  minLines: 2,
                  maxLines: 4,
                  style: TextStyle(fontSize: 14, color: c.ink),
                  decoration: InputDecoration(
                    hintText: s.noteHint,
                    hintStyle: TextStyle(color: c.mutedInk, fontSize: 13.5),
                    filled: true,
                    fillColor: c.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (widget.state.notes.containsKey(_refKey))
                      TextButton(
                        onPressed: () async {
                          _noteController.clear();
                          await widget.state.saveNote(_refKey, '');
                        },
                        child: Text(
                          s.deleteNote,
                          style: TextStyle(color: c.mutedInk, fontSize: 13),
                        ),
                      ),
                    const SizedBox(width: 8),
                    FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        await widget.state.saveNote(
                          _refKey,
                          _noteController.text,
                        );
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(s.noteSavedSnack)),
                        );
                      },
                      child: Text(s.saveNote),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(height: 1, color: c.divider),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (showPt)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.ink,
                          side: BorderSide(color: c.divider),
                        ),
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: Text(s.copyPt),
                        onPressed: () => _copyText(
                          s,
                          '"${widget.verse.pt}" — ${widget.book.namePt} ${widget.chapter}:${widget.verse.number}',
                          s.versePtLabel,
                        ),
                      ),
                    if (showIt)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.ink,
                          side: BorderSide(color: c.divider),
                        ),
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: Text(s.copyIt),
                        onPressed: () => _copyText(
                          s,
                          '"${widget.verse.it}" — ${widget.book.nameIt} ${widget.chapter}:${widget.verse.number}',
                          s.verseItLabel,
                        ),
                      ),
                    if (view == BibleLanguageView.bilingual)
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.accent,
                          side: BorderSide(
                            color: c.accent.withValues(alpha: 0.45),
                          ),
                        ),
                        icon: const Icon(Icons.translate_rounded, size: 16),
                        label: Text(s.copyBilingualBtn),
                        onPressed: () => _copyText(
                          s,
                          '${widget.book.namePt} ${widget.chapter}:${widget.verse.number} · ${widget.book.nameIt}\n'
                          'PT: ${widget.verse.pt}\n'
                          'IT: ${widget.verse.it}',
                          s.bilingualTextLabel,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
