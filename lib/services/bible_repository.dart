import 'dart:collection';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/bible_models.dart';

class BibleRepository {
  static const int _maxCachedBooks = 4;

  List<BookMeta>? _booksMeta;
  final Map<int, BookMeta> _booksById = {};
  final LinkedHashMap<int, Map<int, List<BilingualVerse>>> _bookCache =
      LinkedHashMap();

  Future<List<BookMeta>> getBooks() async {
    if (_booksMeta != null) return _booksMeta!;
    final raw = await rootBundle.loadString('assets/bible/books_meta.json');
    final decoded = jsonDecode(raw) as List<dynamic>;
    final list = decoded
        .cast<Map<String, dynamic>>()
        .map(BookMeta.fromJson)
        .toList(growable: false);
    _booksMeta = list;
    for (final b in list) {
      _booksById[b.id] = b;
    }
    return list;
  }

  BookMeta? findBookSync(int bookId) => _booksById[bookId];

  Future<BookMeta> getBookMeta(int bookId) async {
    await getBooks();
    final meta = _booksById[bookId];
    if (meta == null) {
      throw ArgumentError('Unknown bookId: $bookId');
    }
    return meta;
  }

  Future<Map<int, List<BilingualVerse>>> _loadBookChapters(int bookId) async {
    final existing = _bookCache.remove(bookId);
    if (existing != null) {
      _bookCache[bookId] = existing;
      return existing;
    }

    final fileCode = bookId.toString().padLeft(2, '0');
    final raw = await rootBundle.loadString('assets/bible/$fileCode.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final chaptersJson = decoded['c'] as Map<String, dynamic>;

    final parsed = <int, List<BilingualVerse>>{};
    for (final entry in chaptersJson.entries) {
      final chapterNum = int.parse(entry.key);
      final verseRows = entry.value as List<dynamic>;
      parsed[chapterNum] = [
        for (final row in verseRows)
          BilingualVerse(
            number: ((row as List<dynamic>)[0] as num).toInt(),
            pt: row[1] as String,
            it: row[2] as String,
          ),
      ];
    }

    if (_bookCache.length >= _maxCachedBooks) {
      _bookCache.remove(_bookCache.keys.first);
    }
    _bookCache[bookId] = parsed;
    return parsed;
  }

  Future<BilingualChapter> getChapter(int bookId, int chapter) async {
    final chapters = await _loadBookChapters(bookId);
    final verses = chapters[chapter] ?? const <BilingualVerse>[];
    return BilingualChapter(
      bookId: bookId,
      chapter: chapter,
      verses: verses,
    );
  }

  Future<BilingualVerse?> getVerse(int bookId, int chapter, int verse) async {
    final ch = await getChapter(bookId, chapter);
    for (final v in ch.verses) {
      if (v.number == verse) return v;
    }
    return null;
  }

  Future<List<SearchHit>> search(
    String query, {
    String? testamentFilter,
    int maxResults = 80,
  }) async {
    final normalizedQuery = foldAccents(query.trim());
    if (normalizedQuery.length < 2) return const [];

    final books = await getBooks();
    final hits = <SearchHit>[];

    for (final book in books) {
      if (testamentFilter != null && book.testament != testamentFilter) {
        continue;
      }
      final fileCode = book.id.toString().padLeft(2, '0');
      final raw = await rootBundle.loadString('assets/bible/$fileCode.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final chaptersJson = decoded['c'] as Map<String, dynamic>;

      for (final chEntry in chaptersJson.entries) {
        final chapterNum = int.parse(chEntry.key);
        final rows = chEntry.value as List<dynamic>;
        for (final row in rows) {
          final arr = row as List<dynamic>;
          final pt = arr[1] as String;
          final it = arr[2] as String;
          final matchPt = foldAccents(pt).contains(normalizedQuery);
          final matchIt = foldAccents(it).contains(normalizedQuery);
          if (matchPt || matchIt) {
            hits.add(
              SearchHit(
                bookId: book.id,
                chapter: chapterNum,
                verse: (arr[0] as num).toInt(),
                pt: pt,
                it: it,
                matchedInPt: matchPt,
                matchedInIt: matchIt,
              ),
            );
            if (hits.length >= maxResults) {
              return hits;
            }
          }
        }
      }
      // Yield to the event loop between books so UI animations stay fluid.
      await Future<void>.delayed(Duration.zero);
    }
    return hits;
  }

  static String foldAccents(String input) {
    final lower = input.toLowerCase();
    final sb = StringBuffer();
    for (final rune in lower.runes) {
      switch (rune) {
        case 0x00E0: // à
        case 0x00E1: // á
        case 0x00E2: // â
        case 0x00E3: // ã
        case 0x00E4: // ä
          sb.write('a');
        case 0x00E8: // è
        case 0x00E9: // é
        case 0x00EA: // ê
        case 0x00EB: // ë
          sb.write('e');
        case 0x00EC: // ì
        case 0x00ED: // í
        case 0x00EE: // î
        case 0x00EF: // ï
          sb.write('i');
        case 0x00F2: // ò
        case 0x00F3: // ó
        case 0x00F4: // ô
        case 0x00F5: // õ
        case 0x00F6: // ö
          sb.write('o');
        case 0x00F9: // ù
        case 0x00FA: // ú
        case 0x00FB: // û
        case 0x00FC: // ü
          sb.write('u');
        case 0x00E7: // ç
          sb.write('c');
        default:
          sb.writeCharCode(rune);
      }
    }
    return sb.toString();
  }
}
