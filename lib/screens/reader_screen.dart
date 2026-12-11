import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/appearance_sheet.dart';
import '../widgets/book_picker_sheet.dart';
import '../widgets/verse_action_sheet.dart';
import 'search_screen.dart';

class ReaderScreen extends StatefulWidget {
  final AppState state;

  const ReaderScreen({super.key, required this.state});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  BilingualChapter? _loadedChapter;
  int? _loadedBookId;
  int? _loadedChapterNum;
  bool _loading = true;
  int? _highlightedJumpVerse;
  final Map<int, GlobalKey> _verseKeys = {};

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_onStateChanged);
    _loadCurrentChapter();
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (_loadedBookId != widget.state.bookId ||
        _loadedChapterNum != widget.state.chapter) {
      _loadCurrentChapter();
    } else if (widget.state.pendingScrollVerse != null) {
      final target = widget.state.pendingScrollVerse!;
      widget.state.consumePendingScrollVerse();
      _scrollToVerse(target);
    }
  }

  Future<void> _loadCurrentChapter() async {
    final targetBook = widget.state.bookId;
    final targetChapter = widget.state.chapter;
    setState(() {
      _loading = true;
      _verseKeys.clear();
    });

    final data =
        await widget.state.repository.getChapter(targetBook, targetChapter);
    if (!mounted) return;
    if (widget.state.bookId != targetBook ||
        widget.state.chapter != targetChapter) {
      return;
    }

    setState(() {
      _loadedChapter = data;
      _loadedBookId = targetBook;
      _loadedChapterNum = targetChapter;
      _loading = false;
    });

    final jumpVerse = widget.state.pendingScrollVerse;
    widget.state.consumePendingScrollVerse();
    if (jumpVerse != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToVerse(jumpVerse);
      });
    } else if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _scrollToVerse(int verseNumber) {
    setState(() {
      _highlightedJumpVerse = verseNumber;
    });
    final key = _verseKeys[verseNumber];
    final ctx = key?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        alignment: 0.2,
      );
    }
  }

  bool _useItalianTitle() {
    final view = widget.state.bibleView;
    if (view == BibleLanguageView.itOnly) return true;
    if (view == BibleLanguageView.ptOnly) return false;
    return widget.state.primaryLanguage == PrimaryLanguage.it;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final c = context.parolaColors;
        final s = widget.state.strings;
        final book = widget.state.currentBook;
        final isBilingual = widget.state.bibleView == BibleLanguageView.bilingual;
        final isSideBySide =
            isBilingual && widget.state.layoutMode == ReadingLayoutMode.sideBySide;
        final maxWidth = isSideBySide ? 960.0 : 680.0;
        final showItalianBook = _useItalianTitle();

        final bookPillLabel = book != null
            ? '${showItalianBook ? book.nameIt : book.namePt} ${widget.state.chapter}'
            : '${s.chapterWordShort} ${widget.state.chapter}';

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 12,
            title: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => showBookPickerSheet(context, widget.state),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: c.divider),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        bookPillLabel,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: c.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: c.secondaryInk,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              if (isBilingual)
                IconButton(
                  tooltip: s.toggleLayoutTooltip,
                  onPressed: () => widget.state.cycleLayoutMode(),
                  icon: Icon(
                    widget.state.layoutMode == ReadingLayoutMode.paired
                        ? Icons.view_agenda_outlined
                        : Icons.view_column_outlined,
                    color: c.secondaryInk,
                    size: 21,
                  ),
                ),
              IconButton(
                tooltip: s.searchTooltip,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SearchScreen(state: widget.state),
                    ),
                  );
                },
                icon: Icon(Icons.search_rounded, color: c.secondaryInk),
              ),
              IconButton(
                tooltip: s.appearanceTooltip,
                onPressed: () => showAppearanceSheet(context, widget.state),
                icon: Text(
                  'Aa',
                  style: TextStyle(
                    fontFamily: 'Lora',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
              ),
              const SizedBox(width: 4),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(47),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LanguageBar(state: widget.state, s: s),
                  Divider(height: 1, color: c.divider),
                ],
              ),
            ),
          ),
          body: _loading || _loadedChapter == null || book == null
              ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
              : Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: ListView(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 44),
                      children: [
                        _buildChapterHeader(c, s, book, widget.state.chapter),
                        const SizedBox(height: 22),
                        for (final verse in _loadedChapter!.verses)
                          _buildVerseItem(
                            c: c,
                            s: s,
                            book: book,
                            verse: verse,
                            key: _verseKeys.putIfAbsent(
                              verse.number,
                              () => GlobalKey(),
                            ),
                          ),
                        const SizedBox(height: 28),
                        _buildBottomControls(c, s, book),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildChapterHeader(
    ParolaColors c,
    AppStrings s,
    BookMeta book,
    int chapter,
  ) {
    final view = widget.state.bibleView;
    final showItFirst = _useItalianTitle();

    final sourceLabel = switch (view) {
      BibleLanguageView.ptOnly => s.readerHeaderSourcePt,
      BibleLanguageView.itOnly => s.readerHeaderSourceIt,
      BibleLanguageView.bilingual => s.readerHeaderSourceBoth,
    };

    final modeSubtitle = switch (view) {
      BibleLanguageView.ptOnly => s.langChoicePt,
      BibleLanguageView.itOnly => s.langChoiceIt,
      BibleLanguageView.bilingual => s.layoutLabel(widget.state.layoutMode),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sourceLabel,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.3,
            color: c.mutedInk,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          showItFirst ? '${book.nameIt} $chapter' : '${book.namePt} $chapter',
          style: AppTheme.editorialTitle(c, fontSize: 32),
        ),
        if (view == BibleLanguageView.bilingual) ...[
          const SizedBox(height: 2),
          Text(
            showItFirst
                ? '${book.namePt} $chapter'
                : '${book.nameIt} $chapter',
            style: TextStyle(
              fontFamily: 'Lora',
              fontStyle: FontStyle.italic,
              fontSize: 16,
              color: c.secondaryInk,
            ),
          ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Container(
              width: 42,
              height: 2,
              decoration: BoxDecoration(
                color: c.gold,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                modeSubtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: c.mutedInk,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVerseItem({
    required ParolaColors c,
    required AppStrings s,
    required BookMeta book,
    required BilingualVerse verse,
    required GlobalKey key,
  }) {
    final refKey = '${book.id}:${widget.state.chapter}:${verse.number}';
    final tone = widget.state.highlights[refKey];
    final isBookmarked = widget.state.bookmarks.contains(refKey);
    final hasNote = widget.state.notes.containsKey(refKey);
    final isJumpTarget = _highlightedJumpVerse == verse.number;

    Color? bgColor = tone?.colorFor(c);
    if (bgColor == null && isJumpTarget) {
      bgColor = c.gold.withValues(alpha: 0.12);
    }

    final view = widget.state.bibleView;
    final primaryLang = widget.state.primaryLanguage;

    final primaryText = switch (view) {
      BibleLanguageView.ptOnly => verse.pt,
      BibleLanguageView.itOnly => verse.it,
      BibleLanguageView.bilingual =>
        primaryLang == PrimaryLanguage.pt ? verse.pt : verse.it,
    };
    final secondaryText = switch (view) {
      BibleLanguageView.ptOnly => verse.it,
      BibleLanguageView.itOnly => verse.pt,
      BibleLanguageView.bilingual =>
        primaryLang == PrimaryLanguage.pt ? verse.it : verse.pt,
    };

    final primaryStyle = AppTheme.scripturePrimary(
      c,
      fontSize: widget.state.fontSize,
      height: widget.state.lineHeight,
    );
    final secondaryStyle = AppTheme.scriptureSecondary(
      c,
      fontSize: widget.state.fontSize,
      height: widget.state.lineHeight,
    );

    final Widget content;
    if (view != BibleLanguageView.bilingual) {
      content = _buildVerseRichText(
        c: c,
        number: verse.number,
        text: primaryText,
        style: primaryStyle,
        isBookmarked: isBookmarked,
        hasNote: hasNote,
      );
    } else if (widget.state.layoutMode == ReadingLayoutMode.paired) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildVerseRichText(
            c: c,
            number: verse.number,
            text: primaryText,
            style: primaryStyle,
            isBookmarked: isBookmarked,
            hasNote: hasNote,
          ),
          const SizedBox(height: 6),
          Container(
            margin: const EdgeInsets.only(left: 4),
            padding: const EdgeInsets.only(left: 11),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: c.accent.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
            ),
            child: Text(secondaryText, style: secondaryStyle),
          ),
        ],
      );
    } else {
      content = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _buildVerseRichText(
              c: c,
              number: verse.number,
              text: primaryText,
              style: primaryStyle,
              isBookmarked: isBookmarked,
              hasNote: hasNote,
            ),
          ),
          Container(
            width: 1,
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            color: c.divider,
          ),
          Expanded(
            child: Text(secondaryText, style: secondaryStyle),
          ),
        ],
      );
    }

    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: bgColor ?? Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => showVerseActionSheet(
            context,
            state: widget.state,
            book: book,
            chapter: widget.state.chapter,
            verse: verse,
          ),
          onLongPress: () => showVerseActionSheet(
            context,
            state: widget.state,
            book: book,
            chapter: widget.state.chapter,
            verse: verse,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: content,
          ),
        ),
      ),
    );
  }

  Widget _buildVerseRichText({
    required ParolaColors c,
    required int number,
    required String text,
    required TextStyle style,
    required bool isBookmarked,
    required bool hasNote,
  }) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$number ',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: (widget.state.fontSize * 0.66).clamp(10.0, 14.0),
              fontWeight: FontWeight.w700,
              color: c.gold,
            ),
          ),
          TextSpan(text: text, style: style),
          if (isBookmarked)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(left: 5),
                child: Icon(Icons.bookmark_rounded, size: 14, color: c.gold),
              ),
            ),
          if (hasNote)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(Icons.edit_note_rounded, size: 15, color: c.accent),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomControls(
    ParolaColors c,
    AppStrings s,
    BookMeta book,
  ) {
    final isPlanChapter = widget.state.books.isNotEmpty &&
        widget.state.activePlanPosition.book.id == book.id &&
        widget.state.activePlanPosition.chapter == widget.state.chapter;
    final planDone =
        widget.state.isPlanChapterCompleted(book.id, widget.state.chapter);

    return Column(
      children: [
        if (isPlanChapter) ...[
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: planDone ? c.accent : c.ink,
              side: BorderSide(color: planDone ? c.accent : c.divider),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            ),
            onPressed: () => widget.state
                .togglePlanChapterCompleted(book.id, widget.state.chapter),
            icon: Icon(
              planDone
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 18,
            ),
            label: Text(planDone ? s.planCompletedToday : s.planMarkToday),
          ),
          const SizedBox(height: 16),
        ],
        Divider(height: 1, color: c.divider),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.ink,
                  side: BorderSide(color: c.divider),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onPressed: widget.state.canGoPrevious
                    ? () => widget.state.previousChapter()
                    : null,
                icon: const Icon(Icons.arrow_back_rounded, size: 17),
                label: Text(s.previousChapter),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.ink,
                  side: BorderSide(color: c.divider),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onPressed: widget.state.canGoNext
                    ? () => widget.state.nextChapter()
                    : null,
                icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                label: Text(s.nextChapter),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LanguageBar extends StatelessWidget {
  final AppState state;
  final AppStrings s;

  const _LanguageBar({required this.state, required this.s});

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.divider),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _LangChoiceChip(
                    label: s.langChoicePt,
                    selected: state.bibleView == BibleLanguageView.ptOnly,
                    onTap: () => state.setBibleView(BibleLanguageView.ptOnly),
                  ),
                ),
                Expanded(
                  child: _LangChoiceChip(
                    label: s.langChoiceBilingual,
                    selected: state.bibleView == BibleLanguageView.bilingual,
                    onTap: () =>
                        state.setBibleView(BibleLanguageView.bilingual),
                  ),
                ),
                Expanded(
                  child: _LangChoiceChip(
                    label: s.langChoiceIt,
                    selected: state.bibleView == BibleLanguageView.itOnly,
                    onTap: () => state.setBibleView(BibleLanguageView.itOnly),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LangChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LangChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    return InkWell(
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? c.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : c.secondaryInk,
          ),
        ),
      ),
    );
  }
}
