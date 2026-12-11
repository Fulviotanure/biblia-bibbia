import '../models/bible_models.dart';

class DevotionalVerseEntry {
  final int bookId;
  final int chapter;
  final int verse;
  final String themePt;
  final String themeIt;

  const DevotionalVerseEntry({
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.themePt,
    required this.themeIt,
  });
}

class DevotionalCollection {
  final String titlePt;
  final String titleIt;
  final String subtitlePt;
  final String subtitleIt;
  final int bookId;
  final int chapter;
  final int? highlightVerse;

  const DevotionalCollection({
    required this.titlePt,
    required this.titleIt,
    required this.subtitlePt,
    required this.subtitleIt,
    required this.bookId,
    required this.chapter,
    this.highlightVerse,
  });
}

class PlanChapterPosition {
  final int dayNumber;
  final BookMeta book;
  final int chapter;

  const PlanChapterPosition({
    required this.dayNumber,
    required this.book,
    required this.chapter,
  });

  String get key => '${book.id}:$chapter';
}

class DevotionalCatalog {
  static const List<DevotionalVerseEntry> dailyVerses = [
    DevotionalVerseEntry(bookId: 19, chapter: 23, verse: 1, themePt: 'Cuidado', themeIt: 'Cura'),
    DevotionalVerseEntry(bookId: 19, chapter: 91, verse: 1, themePt: 'Refúgio', themeIt: 'Rifugio'),
    DevotionalVerseEntry(bookId: 19, chapter: 119, verse: 105, themePt: 'Palavra', themeIt: 'Parola'),
    DevotionalVerseEntry(bookId: 19, chapter: 121, verse: 1, themePt: 'Socorro', themeIt: 'Aiuto'),
    DevotionalVerseEntry(bookId: 19, chapter: 46, verse: 1, themePt: 'Fortaleza', themeIt: 'Forza'),
    DevotionalVerseEntry(bookId: 23, chapter: 40, verse: 31, themePt: 'Renovo', themeIt: 'Rinnovamento'),
    DevotionalVerseEntry(bookId: 23, chapter: 41, verse: 10, themePt: 'Coragem', themeIt: 'Coraggio'),
    DevotionalVerseEntry(bookId: 23, chapter: 58, verse: 13, themePt: 'Sábado', themeIt: 'Sabato'),
    DevotionalVerseEntry(bookId: 24, chapter: 29, verse: 11, themePt: 'Esperança', themeIt: 'Speranza'),
    DevotionalVerseEntry(bookId: 25, chapter: 3, verse: 22, themePt: 'Misericórdia', themeIt: 'Misericordia'),
    DevotionalVerseEntry(bookId: 33, chapter: 6, verse: 8, themePt: 'Caminho', themeIt: 'Cammino'),
    DevotionalVerseEntry(bookId: 40, chapter: 5, verse: 14, themePt: 'Luz', themeIt: 'Luce'),
    DevotionalVerseEntry(bookId: 40, chapter: 6, verse: 33, themePt: 'Reino', themeIt: 'Regno'),
    DevotionalVerseEntry(bookId: 40, chapter: 11, verse: 28, themePt: 'Descanso', themeIt: 'Riposo'),
    DevotionalVerseEntry(bookId: 43, chapter: 1, verse: 1, themePt: 'O Verbo', themeIt: 'La Parola'),
    DevotionalVerseEntry(bookId: 43, chapter: 3, verse: 16, themePt: 'Graça', themeIt: 'Grazia'),
    DevotionalVerseEntry(bookId: 43, chapter: 14, verse: 1, themePt: 'Confiança', themeIt: 'Fiducia'),
    DevotionalVerseEntry(bookId: 43, chapter: 14, verse: 27, themePt: 'Paz', themeIt: 'Pace'),
    DevotionalVerseEntry(bookId: 43, chapter: 15, verse: 5, themePt: 'Permanecer', themeIt: 'Dimorare'),
    DevotionalVerseEntry(bookId: 45, chapter: 8, verse: 28, themePt: 'Propósito', themeIt: 'Proposito'),
    DevotionalVerseEntry(bookId: 45, chapter: 8, verse: 38, themePt: 'Amor Eterno', themeIt: 'Amore Eterno'),
    DevotionalVerseEntry(bookId: 46, chapter: 13, verse: 4, themePt: 'Amor', themeIt: 'Carità'),
    DevotionalVerseEntry(bookId: 47, chapter: 5, verse: 17, themePt: 'Nova Vida', themeIt: 'Nuova Creatura'),
    DevotionalVerseEntry(bookId: 48, chapter: 5, verse: 22, themePt: 'Fruto do Espírito', themeIt: 'Frutto dello Spirito'),
    DevotionalVerseEntry(bookId: 49, chapter: 2, verse: 8, themePt: 'Salvação', themeIt: 'Salvezza'),
    DevotionalVerseEntry(bookId: 50, chapter: 4, verse: 6, themePt: 'Oração', themeIt: 'Preghiera'),
    DevotionalVerseEntry(bookId: 50, chapter: 4, verse: 13, themePt: 'Força', themeIt: 'Forza'),
    DevotionalVerseEntry(bookId: 51, chapter: 3, verse: 23, themePt: 'Serviço', themeIt: 'Servizio'),
    DevotionalVerseEntry(bookId: 55, chapter: 1, verse: 7, themePt: 'Espírito', themeIt: 'Spirito'),
    DevotionalVerseEntry(bookId: 58, chapter: 11, verse: 1, themePt: 'Fé', themeIt: 'Fede'),
    DevotionalVerseEntry(bookId: 66, chapter: 21, verse: 4, themePt: 'Eternidade', themeIt: 'Eternità'),
  ];

  static const List<DevotionalCollection> collections = [
    DevotionalCollection(
      titlePt: 'Salmos de Paz',
      titleIt: 'Salmi di Pace',
      subtitlePt: 'Descanso e confiança no Pastor',
      subtitleIt: 'Riposo e fiducia nel Pastore',
      bookId: 19,
      chapter: 23,
      highlightVerse: 1,
    ),
    DevotionalCollection(
      titlePt: 'Promessas',
      titleIt: 'Promesse',
      subtitlePt: 'Não temas, Eu sou contigo',
      subtitleIt: 'Non temere, Io sono con te',
      bookId: 23,
      chapter: 41,
      highlightVerse: 10,
    ),
    DevotionalCollection(
      titlePt: 'Sábado e Descanso',
      titleIt: 'Sabato e Riposo',
      subtitlePt: 'O dia santo do Senhor',
      subtitleIt: 'Il giorno santo del Signore',
      bookId: 23,
      chapter: 58,
      highlightVerse: 13,
    ),
    DevotionalCollection(
      titlePt: 'Palavras de Jesus',
      titleIt: 'Parole di Gesù',
      subtitlePt: 'Consolo, caminho e verdade',
      subtitleIt: 'Consolazione, via e verità',
      bookId: 43,
      chapter: 14,
      highlightVerse: 27,
    ),
  ];

  static DevotionalVerseEntry verseForDate(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    final index = dayOfYear % dailyVerses.length;
    return dailyVerses[index];
  }

  static int defaultPlanIndexForDate(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    return dayOfYear % 1189;
  }

  static PlanChapterPosition resolvePlanPosition(
    List<BookMeta> books,
    int linearIndex,
  ) {
    if (books.isEmpty) {
      throw StateError('Book metadata list is empty');
    }
    final normalized = ((linearIndex % 1189) + 1189) % 1189;
    int remaining = normalized;
    for (final book in books) {
      if (remaining < book.chapters) {
        return PlanChapterPosition(
          dayNumber: normalized + 1,
          book: book,
          chapter: remaining + 1,
        );
      }
      remaining -= book.chapters;
    }
    final last = books.last;
    return PlanChapterPosition(
      dayNumber: 1189,
      book: last,
      chapter: last.chapters,
    );
  }
}
