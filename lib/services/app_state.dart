import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/devotional_catalog.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../theme/app_theme.dart';
import 'bible_repository.dart';

class AppState extends ChangeNotifier {
  static const _kBookId = 'parola_book_id';
  static const _kChapter = 'parola_chapter';
  static const _kTheme = 'parola_theme';
  static const _kFontSize = 'parola_font_size';
  static const _kLineHeight = 'parola_line_height';
  static const _kLayout = 'parola_layout';
  static const _kBibleView = 'parola_bible_view';
  static const _kPrimaryLang = 'parola_primary_lang';
  static const _kHighlights = 'parola_highlights';
  static const _kBookmarks = 'parola_bookmarks';
  static const _kNotes = 'parola_notes';
  static const _kPlanCompleted = 'parola_plan_completed';
  static const _kPlanIndex = 'parola_plan_index';

  final BibleRepository repository;
  SharedPreferences? _prefs;

  int _tabIndex = 0;
  int _bookId = 43; // João / Giovanni
  int _chapter = 1;
  int? _pendingScrollVerse;

  ReadingThemeMode _themeMode = ReadingThemeMode.paper;
  double _fontSize = 18.0;
  double _lineHeight = 1.62;
  ReadingLayoutMode _layoutMode = ReadingLayoutMode.paired;
  BibleLanguageView _bibleView = BibleLanguageView.bilingual;
  PrimaryLanguage _primaryLanguage = PrimaryLanguage.pt;

  Map<String, HighlightTone> _highlights = {};
  Set<String> _bookmarks = {};
  Map<String, SavedNote> _notes = {};
  Set<String> _completedPlanChapters = {};
  int _planDayIndex = 0;

  List<BookMeta> _books = const [];

  AppState(this.repository) {
    _planDayIndex = DevotionalCatalog.defaultPlanIndexForDate(DateTime.now());
  }

  int get tabIndex => _tabIndex;
  int get bookId => _bookId;
  int get chapter => _chapter;
  int? get pendingScrollVerse => _pendingScrollVerse;
  ReadingThemeMode get themeMode => _themeMode;
  double get fontSize => _fontSize;
  double get lineHeight => _lineHeight;
  ReadingLayoutMode get layoutMode => _layoutMode;
  BibleLanguageView get bibleView => _bibleView;
  PrimaryLanguage get primaryLanguage => _primaryLanguage;
  AppStrings get strings => AppStrings.of(_primaryLanguage);
  Map<String, HighlightTone> get highlights => Map.unmodifiable(_highlights);
  Set<String> get bookmarks => Set.unmodifiable(_bookmarks);
  Map<String, SavedNote> get notes => Map.unmodifiable(_notes);
  Set<String> get completedPlanChapters =>
      Set.unmodifiable(_completedPlanChapters);
  int get planDayIndex => _planDayIndex;
  List<BookMeta> get books => _books;

  BookMeta? get currentBook => repository.findBookSync(_bookId);

  Future<void> init() async {
    _books = await repository.getBooks();
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;

    _bookId = (p.getInt(_kBookId) ?? 43).clamp(1, 66);
    final maxCh = repository.findBookSync(_bookId)?.chapters ?? 1;
    _chapter = (p.getInt(_kChapter) ?? 1).clamp(1, maxCh);

    final themeName = p.getString(_kTheme);
    _themeMode = ReadingThemeMode.values.firstWhere(
      (e) => e.name == themeName,
      orElse: () => ReadingThemeMode.paper,
    );

    _fontSize = (p.getDouble(_kFontSize) ?? 18.0).clamp(14.0, 24.0);
    _lineHeight = (p.getDouble(_kLineHeight) ?? 1.62).clamp(1.4, 1.85);

    final langName = p.getString(_kPrimaryLang);
    _primaryLanguage = PrimaryLanguage.values.firstWhere(
      (e) => e.name == langName,
      orElse: () => PrimaryLanguage.pt,
    );

    final layoutName = p.getString(_kLayout);
    final bibleViewName = p.getString(_kBibleView);
    if (bibleViewName != null) {
      _bibleView = BibleLanguageView.values.firstWhere(
        (e) => e.name == bibleViewName,
        orElse: () => BibleLanguageView.bilingual,
      );
    } else if (layoutName == 'focus') {
      _bibleView = _primaryLanguage == PrimaryLanguage.it
          ? BibleLanguageView.itOnly
          : BibleLanguageView.ptOnly;
    }

    _layoutMode = ReadingLayoutMode.values.firstWhere(
      (e) => e.name == layoutName,
      orElse: () => ReadingLayoutMode.paired,
    );

    final highlightsRaw = p.getString(_kHighlights);
    if (highlightsRaw != null && highlightsRaw.isNotEmpty) {
      final decoded = jsonDecode(highlightsRaw) as Map<String, dynamic>;
      _highlights = {
        for (final entry in decoded.entries)
          entry.key: HighlightTone.values.firstWhere(
            (t) => t.name == entry.value,
            orElse: () => HighlightTone.amber,
          ),
      };
    }

    final bookmarksRaw = p.getStringList(_kBookmarks);
    if (bookmarksRaw != null) {
      _bookmarks = bookmarksRaw.toSet();
    }

    final notesRaw = p.getString(_kNotes);
    if (notesRaw != null && notesRaw.isNotEmpty) {
      final decoded = jsonDecode(notesRaw) as Map<String, dynamic>;
      _notes = {
        for (final entry in decoded.entries)
          entry.key: SavedNote.fromJson(entry.value as Map<String, dynamic>),
      };
    }

    final planCompletedRaw = p.getStringList(_kPlanCompleted);
    if (planCompletedRaw != null) {
      _completedPlanChapters = planCompletedRaw.toSet();
    }

    _planDayIndex = (p.getInt(_kPlanIndex) ??
            DevotionalCatalog.defaultPlanIndexForDate(DateTime.now()))
        .clamp(0, 1188);

    notifyListeners();
  }

  void setTabIndex(int index) {
    if (_tabIndex == index) return;
    _tabIndex = index;
    notifyListeners();
  }

  void consumePendingScrollVerse() {
    _pendingScrollVerse = null;
  }

  Future<void> openChapter(
    int bookId,
    int chapter, {
    int? highlightVerse,
    bool switchToReader = true,
  }) async {
    final targetBook = repository.findBookSync(bookId);
    final maxCh = targetBook?.chapters ?? 1;
    _bookId = bookId.clamp(1, 66);
    _chapter = chapter.clamp(1, maxCh);
    _pendingScrollVerse = highlightVerse;
    if (switchToReader) {
      _tabIndex = 1;
    }
    notifyListeners();
    await _prefs?.setInt(_kBookId, _bookId);
    await _prefs?.setInt(_kChapter, _chapter);
  }

  Future<void> nextChapter() async {
    final current = currentBook;
    if (current == null) return;
    if (_chapter < current.chapters) {
      await openChapter(_bookId, _chapter + 1, switchToReader: false);
    } else if (_bookId < 66) {
      await openChapter(_bookId + 1, 1, switchToReader: false);
    }
  }

  Future<void> previousChapter() async {
    if (_chapter > 1) {
      await openChapter(_bookId, _chapter - 1, switchToReader: false);
    } else if (_bookId > 1) {
      final prevBook = repository.findBookSync(_bookId - 1);
      await openChapter(
        _bookId - 1,
        prevBook?.chapters ?? 1,
        switchToReader: false,
      );
    }
  }

  bool get canGoPrevious => _bookId > 1 || _chapter > 1;
  bool get canGoNext {
    final current = currentBook;
    if (current == null) return false;
    return _bookId < 66 || _chapter < current.chapters;
  }

  Future<void> setThemeMode(ReadingThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs?.setString(_kTheme, mode.name);
  }

  Future<void> setFontSize(double size) async {
    _fontSize = size.clamp(14.0, 24.0);
    notifyListeners();
    await _prefs?.setDouble(_kFontSize, _fontSize);
  }

  Future<void> setLineHeight(double height) async {
    _lineHeight = height.clamp(1.4, 1.85);
    notifyListeners();
    await _prefs?.setDouble(_kLineHeight, _lineHeight);
  }

  Future<void> setLayoutMode(ReadingLayoutMode mode) async {
    _layoutMode = mode;
    notifyListeners();
    await _prefs?.setString(_kLayout, mode.name);
  }

  Future<void> setBibleView(BibleLanguageView view) async {
    _bibleView = view;
    if (view == BibleLanguageView.ptOnly &&
        _primaryLanguage != PrimaryLanguage.pt) {
      _primaryLanguage = PrimaryLanguage.pt;
      await _prefs?.setString(_kPrimaryLang, _primaryLanguage.name);
    } else if (view == BibleLanguageView.itOnly &&
        _primaryLanguage != PrimaryLanguage.it) {
      _primaryLanguage = PrimaryLanguage.it;
      await _prefs?.setString(_kPrimaryLang, _primaryLanguage.name);
    }
    notifyListeners();
    await _prefs?.setString(_kBibleView, view.name);
  }

  Future<void> cycleLayoutMode() async {
    const modes = ReadingLayoutMode.values;
    final next = modes[(modes.indexOf(_layoutMode) + 1) % modes.length];
    await setLayoutMode(next);
  }

  Future<void> setPrimaryLanguage(PrimaryLanguage lang) async {
    _primaryLanguage = lang;
    notifyListeners();
    await _prefs?.setString(_kPrimaryLang, lang.name);
  }

  Future<void> setHighlight(String refKey, HighlightTone? tone) async {
    if (tone == null) {
      _highlights.remove(refKey);
    } else {
      _highlights[refKey] = tone;
    }
    notifyListeners();
    final encoded = jsonEncode({
      for (final e in _highlights.entries) e.key: e.value.name,
    });
    await _prefs?.setString(_kHighlights, encoded);
  }

  Future<void> toggleBookmark(String refKey) async {
    if (_bookmarks.contains(refKey)) {
      _bookmarks.remove(refKey);
    } else {
      _bookmarks.add(refKey);
    }
    notifyListeners();
    await _prefs?.setStringList(_kBookmarks, _bookmarks.toList());
  }

  Future<void> saveNote(String refKey, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      _notes.remove(refKey);
    } else {
      _notes[refKey] = SavedNote(
        refKey: refKey,
        text: trimmed,
        updatedAtIso: DateTime.now().toIso8601String(),
      );
    }
    notifyListeners();
    final encoded = jsonEncode({
      for (final e in _notes.entries) e.key: e.value.toJson(),
    });
    await _prefs?.setString(_kNotes, encoded);
  }

  PlanChapterPosition get activePlanPosition =>
      DevotionalCatalog.resolvePlanPosition(_books, _planDayIndex);

  bool isPlanChapterCompleted(int bookId, int chapter) =>
      _completedPlanChapters.contains('$bookId:$chapter');

  Future<void> togglePlanChapterCompleted(int bookId, int chapter) async {
    final key = '$bookId:$chapter';
    if (_completedPlanChapters.contains(key)) {
      _completedPlanChapters.remove(key);
    } else {
      _completedPlanChapters.add(key);
    }
    notifyListeners();
    await _prefs?.setStringList(
      _kPlanCompleted,
      _completedPlanChapters.toList(),
    );
  }

  Future<void> advancePlanDay() async {
    _planDayIndex = (_planDayIndex + 1) % 1189;
    notifyListeners();
    await _prefs?.setInt(_kPlanIndex, _planDayIndex);
  }
}
