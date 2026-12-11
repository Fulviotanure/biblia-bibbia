import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../services/bible_repository.dart';
import '../theme/app_theme.dart';
import 'language_pill_toggle.dart';

Future<void> showBookPickerSheet(BuildContext context, AppState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _BookPickerSheet(state: state),
  );
}

class _BookPickerSheet extends StatefulWidget {
  final AppState state;

  const _BookPickerSheet({required this.state});

  @override
  State<_BookPickerSheet> createState() => _BookPickerSheetState();
}

class _BookPickerSheetState extends State<_BookPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _testament = 'ALL'; // ALL, OT, NT
  BookMeta? _selectedBook;
  int? _selectedChapter;
  List<BilingualVerse>? _chapterVerses;
  bool _loadingVerses = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BookMeta> _filteredBooks() {
    final q = BibleRepository.foldAccents(_query.trim());
    return widget.state.books.where((book) {
      if (_testament != 'ALL' && book.testament != _testament) {
        return false;
      }
      if (q.isEmpty) return true;
      return BibleRepository.foldAccents(book.namePt).contains(q) ||
          BibleRepository.foldAccents(book.nameIt).contains(q) ||
          BibleRepository.foldAccents(book.abbrPt).contains(q) ||
          BibleRepository.foldAccents(book.abbrIt).contains(q);
    }).toList(growable: false);
  }

  Future<void> _selectBook(BookMeta book) async {
    if (book.chapters == 1) {
      await _selectChapter(book, 1);
    } else {
      setState(() {
        _selectedBook = book;
        _selectedChapter = null;
        _chapterVerses = null;
      });
    }
  }

  Future<void> _selectChapter(BookMeta book, int chapter) async {
    setState(() {
      _selectedBook = book;
      _selectedChapter = chapter;
      _loadingVerses = true;
      _chapterVerses = null;
    });
    final data = await widget.state.repository.getChapter(book.id, chapter);
    if (!mounted) return;
    if (_selectedBook?.id != book.id || _selectedChapter != chapter) return;
    setState(() {
      _chapterVerses = data.verses;
      _loadingVerses = false;
    });
  }

  void _handleBack() {
    if (_selectedChapter != null && (_selectedBook?.chapters ?? 0) > 1) {
      setState(() {
        _selectedChapter = null;
        _chapterVerses = null;
      });
    } else if (_selectedBook != null) {
      setState(() {
        _selectedBook = null;
        _selectedChapter = null;
        _chapterVerses = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final c = context.parolaColors;
        final s = widget.state.strings;
        final height = MediaQuery.of(context).size.height * 0.84;

        final book = _selectedBook;
        final chapter = _selectedChapter;

        final String headerTitle;
        final String headerSubtitle;
        if (book == null) {
          headerTitle = s.chooseBookTitle;
          headerSubtitle = s.chooseBookSubtitle;
        } else if (chapter == null) {
          headerTitle = s.isIt ? book.nameIt : book.namePt;
          headerSubtitle =
              '${s.isIt ? book.namePt : book.nameIt} · ${s.chaptersCountLabel(book.chapters)}';
        } else {
          final bookName = s.isIt ? book.nameIt : book.namePt;
          final count = _chapterVerses?.length ?? 0;
          headerTitle = '$bookName $chapter';
          headerSubtitle = count > 0
              ? s.chooseVerseSubtitle(count)
              : (s.isIt ? book.namePt : book.nameIt);
        }

        return SizedBox(
          height: height,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: c.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
                child: Row(
                  children: [
                    if (book != null)
                      IconButton(
                        icon: Icon(Icons.arrow_back_rounded, color: c.ink),
                        onPressed: _handleBack,
                        tooltip: s.backToBooksTooltip,
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            headerTitle,
                            style: AppTheme.editorialTitle(c, fontSize: 22),
                          ),
                          Text(
                            headerSubtitle,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: c.secondaryInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                    LanguagePillToggle(state: widget.state),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: c.mutedInk),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              _buildBreadcrumb(c, s, book, chapter),
              Divider(height: 1, color: c.divider),
              if (book == null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    style: TextStyle(color: c.ink, fontSize: 14.5),
                    decoration: InputDecoration(
                      hintText: s.searchBookHint,
                      hintStyle: TextStyle(color: c.mutedInk, fontSize: 14),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: c.mutedInk,
                        size: 20,
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear_rounded,
                                color: c.mutedInk,
                                size: 18,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: c.surface,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
                  child: Row(
                    children: [
                      _FilterChip(
                        label: s.filterAllBooks,
                        selected: _testament == 'ALL',
                        onTap: () => setState(() => _testament = 'ALL'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: s.filterOldTestament,
                        selected: _testament == 'OT',
                        onTap: () => setState(() => _testament = 'OT'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: s.filterNewTestament,
                        selected: _testament == 'NT',
                        onTap: () => setState(() => _testament = 'NT'),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildBookList(c, s)),
              ] else if (chapter == null)
                Expanded(child: _buildChapterGrid(c, book))
              else
                Expanded(child: _buildVerseGrid(c, s, book, chapter)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBreadcrumb(
    ParolaColors c,
    AppStrings s,
    BookMeta? book,
    int? chapter,
  ) {
    final step = book == null ? 0 : (chapter == null ? 1 : 2);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
      child: Row(
        children: [
          _BreadcrumbItem(
            label: book == null
                ? s.stepBook
                : (s.isIt ? book.abbrIt : book.abbrPt),
            active: step == 0,
            enabled: step > 0,
            onTap: () => setState(() {
              _selectedBook = null;
              _selectedChapter = null;
              _chapterVerses = null;
            }),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Icon(Icons.chevron_right_rounded, size: 15, color: c.mutedInk),
          ),
          _BreadcrumbItem(
            label: chapter == null ? s.stepChapter : '${s.stepChapter} $chapter',
            active: step == 1,
            enabled: step == 2 && (book?.chapters ?? 0) > 1,
            onTap: () => setState(() {
              _selectedChapter = null;
              _chapterVerses = null;
            }),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Icon(Icons.chevron_right_rounded, size: 15, color: c.mutedInk),
          ),
          _BreadcrumbItem(
            label: s.stepVerse,
            active: step == 2,
            enabled: false,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildBookList(ParolaColors c, AppStrings s) {
    final books = _filteredBooks();
    if (books.isEmpty) {
      return Center(
        child: Text(
          s.noBookFound,
          style: TextStyle(color: c.mutedInk, fontSize: 14),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: books.length,
      separatorBuilder: (_, _) =>
          Divider(height: 1, color: c.divider.withValues(alpha: 0.6)),
      itemBuilder: (context, index) {
        final book = books[index];
        final isCurrent = book.id == widget.state.bookId;
        final primaryName = s.isIt ? book.nameIt : book.namePt;
        final secondaryName = s.isIt ? book.namePt : book.nameIt;
        final abbr = s.isIt ? book.abbrIt : book.abbrPt;

        return ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          tileColor: isCurrent ? c.accent.withValues(alpha: 0.08) : null,
          leading: Container(
            width: 46,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isCurrent ? c.accent : c.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              abbr,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isCurrent ? Colors.white : c.secondaryInk,
              ),
            ),
          ),
          title: Text(
            primaryName,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w600,
              color: isCurrent ? c.accent : c.ink,
            ),
          ),
          subtitle: Text(
            secondaryName,
            style: TextStyle(
              fontFamily: 'Lora',
              fontStyle: FontStyle.italic,
              fontSize: 13,
              color: c.secondaryInk,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                s.chaptersShortLabel(book.chapters),
                style: TextStyle(fontSize: 12, color: c.mutedInk),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 18, color: c.mutedInk),
            ],
          ),
          onTap: () => _selectBook(book),
        );
      },
    );
  }

  Widget _buildChapterGrid(ParolaColors c, BookMeta book) {
    final isCurrentBook = book.id == widget.state.bookId;
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 64,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.05,
      ),
      itemCount: book.chapters,
      itemBuilder: (context, index) {
        final chapterNum = index + 1;
        final isSelected = isCurrentBook && chapterNum == widget.state.chapter;
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _selectChapter(book, chapterNum),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? c.accent : c.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? c.accent : c.divider,
                width: 1,
              ),
            ),
            child: Text(
              '$chapterNum',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : c.ink,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildVerseGrid(
    ParolaColors c,
    AppStrings s,
    BookMeta book,
    int chapter,
  ) {
    if (_loadingVerses || _chapterVerses == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    final verses = _chapterVerses!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: c.accent,
                side: BorderSide(color: c.accent.withValues(alpha: 0.45)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                widget.state.openChapter(book.id, chapter);
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: Text(
                s.readWholeChapter,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 64,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.05,
            ),
            itemCount: verses.length,
            itemBuilder: (context, index) {
              final vNum = verses[index].number;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  widget.state.openChapter(
                    book.id,
                    chapter,
                    highlightVerse: vNum,
                  );
                  Navigator.of(context).pop();
                },
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.divider),
                  ),
                  child: Text(
                    '$vNum',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: c.ink,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BreadcrumbItem extends StatelessWidget {
  final String label;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  const _BreadcrumbItem({
    required this.label,
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: active ? FontWeight.w700 : FontWeight.w600,
            color: active
                ? c.accent
                : (enabled ? c.ink : c.mutedInk),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.accent : c.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : c.secondaryInk,
          ),
        ),
      ),
    );
  }
}
