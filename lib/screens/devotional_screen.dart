import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/devotional_catalog.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/language_pill_toggle.dart';
import 'search_screen.dart';

class DevotionalScreen extends StatefulWidget {
  final AppState state;

  const DevotionalScreen({super.key, required this.state});

  @override
  State<DevotionalScreen> createState() => _DevotionalScreenState();
}

class _DevotionalScreenState extends State<DevotionalScreen> {
  late final DevotionalVerseEntry _dailyEntry;
  BilingualVerse? _dailyVerse;
  BookMeta? _dailyBook;

  @override
  void initState() {
    super.initState();
    _dailyEntry = DevotionalCatalog.verseForDate(DateTime.now());
    _loadDailyVerse();
  }

  Future<void> _loadDailyVerse() async {
    final book = await widget.state.repository.getBookMeta(_dailyEntry.bookId);
    final verse = await widget.state.repository.getVerse(
      _dailyEntry.bookId,
      _dailyEntry.chapter,
      _dailyEntry.verse,
    );
    if (!mounted) return;
    setState(() {
      _dailyBook = book;
      _dailyVerse = verse;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final c = context.parolaColors;
        final s = widget.state.strings;
        final now = DateTime.now();
        final currentBook = widget.state.currentBook;
        final hasBooks = widget.state.books.isNotEmpty;
        final planPos = hasBooks ? widget.state.activePlanPosition : null;
        final planDoneCount = widget.state.completedPlanChapters.length;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Bíblia · Bibbia',
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: c.ink,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      LanguagePillToggle(state: widget.state),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: s.searchBibleTooltip,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SearchScreen(state: widget.state),
                            ),
                          );
                        },
                        icon: Icon(Icons.search_rounded, color: c.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    s.formattedDate(now).toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: c.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    s.greeting(now),
                    style: AppTheme.editorialTitle(c, fontSize: 27),
                  ),
                  const SizedBox(height: 22),

                  // Versículo do Dia
                  _buildDailyVerseCard(c, s),
                  const SizedBox(height: 16),

                  // Continuar Leitura
                  if (currentBook != null)
                    _ContinueReadingTile(
                      s: s,
                      book: currentBook,
                      chapter: widget.state.chapter,
                      onTap: () => widget.state.setTabIndex(1),
                    ),
                  const SizedBox(height: 16),

                  // Reavivados por Sua Palavra
                  if (planPos != null)
                    _PlanCard(
                      s: s,
                      position: planPos,
                      completedCount: planDoneCount,
                      isCompleted: widget.state.isPlanChapterCompleted(
                        planPos.book.id,
                        planPos.chapter,
                      ),
                      onRead: () => widget.state.openChapter(
                        planPos.book.id,
                        planPos.chapter,
                      ),
                      onToggleDone: () =>
                          widget.state.togglePlanChapterCompleted(
                        planPos.book.id,
                        planPos.chapter,
                      ),
                      onNextDay: () => widget.state.advancePlanDay(),
                    ),
                  const SizedBox(height: 24),

                  Text(
                    s.devotionalReadings,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: c.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 330,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      mainAxisExtent: 116,
                    ),
                    itemCount: DevotionalCatalog.collections.length,
                    itemBuilder: (context, index) {
                      final col = DevotionalCatalog.collections[index];
                      return _CollectionCard(
                        s: s,
                        collection: col,
                        onTap: () => widget.state.openChapter(
                          col.bookId,
                          col.chapter,
                          highlightVerse: col.highlightVerse,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDailyVerseCard(ParolaColors c, AppStrings s) {
    final book = _dailyBook;
    final verse = _dailyVerse;
    final isIt = s.isIt;

    final primaryVerseText =
        verse == null ? '' : (isIt ? verse.it : verse.pt);
    final secondaryVerseText =
        verse == null ? '' : (isIt ? verse.pt : verse.it);
    final themeBadge = isIt
        ? '${_dailyEntry.themeIt} · ${_dailyEntry.themePt}'
        : '${_dailyEntry.themePt} · ${_dailyEntry.themeIt}';
    final refLine = book == null
        ? ''
        : (isIt
            ? '${book.nameIt} ${_dailyEntry.chapter}:${_dailyEntry.verse} · ${book.namePt}'
            : '${book.namePt} ${_dailyEntry.chapter}:${_dailyEntry.verse} · ${book.nameIt}');

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: c.gold.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  themeBadge,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: c.gold,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                s.dailyVerseLabel,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                  color: c.mutedInk,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (verse == null || book == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else ...[
            Text(
              '“$primaryVerseText”',
              style: TextStyle(
                fontFamily: 'Lora',
                fontSize: 19,
                height: 1.56,
                color: c.ink,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: c.accent.withValues(alpha: 0.45),
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                '“$secondaryVerseText”',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontStyle: FontStyle.italic,
                  fontSize: 16,
                  height: 1.52,
                  color: c.secondaryInk,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Divider(height: 1, color: c.divider),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    refLine,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: c.accent,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: s.copyBilingualTooltip,
                  icon: Icon(Icons.copy_rounded, size: 18, color: c.secondaryInk),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text:
                            '${book.namePt} ${_dailyEntry.chapter}:${_dailyEntry.verse} · ${book.nameIt}\n'
                            'PT: ${verse.pt}\n'
                            'IT: ${verse.it}',
                      ),
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.bilingualCopiedSnack)),
                    );
                  },
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: c.accent,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: () => widget.state.openChapter(
                    _dailyEntry.bookId,
                    _dailyEntry.chapter,
                    highlightVerse: _dailyEntry.verse,
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                  label: Text(s.readChapter),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ContinueReadingTile extends StatelessWidget {
  final AppStrings s;
  final BookMeta book;
  final int chapter;
  final VoidCallback onTap;

  const _ContinueReadingTile({
    required this.s,
    required this.book,
    required this.chapter,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    final ref = s.isIt
        ? '${book.nameIt} $chapter · ${book.namePt} $chapter'
        : '${book.namePt} $chapter · ${book.nameIt} $chapter';
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.auto_stories_rounded, color: c.accent, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.continueReading,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                      color: c.mutedInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ref,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: c.ink,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.secondaryInk),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final AppStrings s;
  final PlanChapterPosition position;
  final int completedCount;
  final bool isCompleted;
  final VoidCallback onRead;
  final VoidCallback onToggleDone;
  final VoidCallback onNextDay;

  const _PlanCard({
    required this.s,
    required this.position,
    required this.completedCount,
    required this.isCompleted,
    required this.onRead,
    required this.onToggleDone,
    required this.onNextDay,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    final progress = (completedCount / 1189).clamp(0.0, 1.0);
    final primaryBook = s.isIt ? position.book.nameIt : position.book.namePt;
    final secondaryBook = s.isIt ? position.book.namePt : position.book.nameIt;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.planHeader(position.dayNumber),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: c.mutedInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$primaryBook ${position.chapter}',
                      style: AppTheme.editorialTitle(c, fontSize: 20),
                    ),
                    Text(
                      '$secondaryBook ${position.chapter}',
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontStyle: FontStyle.italic,
                        fontSize: 13.5,
                        color: c.secondaryInk,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isCompleted ? s.markedReadTooltip : s.markReadTooltip,
                onPressed: onToggleDone,
                icon: Icon(
                  isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isCompleted ? c.accent : c.mutedInk,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: c.surface,
              valueColor: AlwaysStoppedAnimation(c.accent),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                s.planProgress(completedCount),
                style: TextStyle(fontSize: 12, color: c.mutedInk),
              ),
              const Spacer(),
              TextButton(
                onPressed: onNextDay,
                child: Text(
                  s.nextDay,
                  style: TextStyle(fontSize: 12.5, color: c.secondaryInk),
                ),
              ),
              const SizedBox(width: 4),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: c.accent,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onRead,
                child: Text(s.readNow, style: const TextStyle(fontSize: 13)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  final AppStrings s;
  final DevotionalCollection collection;
  final VoidCallback onTap;

  const _CollectionCard({
    required this.s,
    required this.collection,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    final titlePrimary = s.isIt ? collection.titleIt : collection.titlePt;
    final titleSecondary = s.isIt ? collection.titlePt : collection.titleIt;
    final subtitle = s.isIt ? collection.subtitleIt : collection.subtitlePt;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              titlePrimary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
            Text(
              titleSecondary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Lora',
                fontStyle: FontStyle.italic,
                fontSize: 12.5,
                color: c.accent,
              ),
            ),
            const Spacer(),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: c.secondaryInk,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
