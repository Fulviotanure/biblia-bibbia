import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parola_bible/data/devotional_catalog.dart';
import 'package:parola_bible/main.dart';
import 'package:parola_bible/services/app_state.dart';
import 'package:parola_bible/services/bible_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('BibleRepository loads all 66 books and John 3:16 in PT & IT', () async {
    final repo = BibleRepository();
    final books = await repo.getBooks();
    expect(books.length, 66);
    expect(books.first.namePt, 'Gênesis');
    expect(books.first.nameIt, 'Genesi');
    expect(books.last.namePt, 'Apocalipse');
    expect(books.last.nameIt, 'Apocalisse');

    final john316 = await repo.getVerse(43, 3, 16);
    expect(john316, isNotNull);
    expect(john316!.pt, contains('Porque Deus amou'));
    expect(john316.it, contains('Poiché Iddio ha tanto amato'));
  });

  test('BibleRepository performs accent-insensitive bilingual search', () async {
    final repo = BibleRepository();
    final ptHits = await repo.search('oracao', maxResults: 10);
    expect(ptHits, isNotEmpty);

    final itHits = await repo.search('spavento', maxResults: 10);
    expect(itHits, isNotEmpty);
  });

  test('DevotionalCatalog resolves all 1189 chapters deterministically',
      () async {
    final repo = BibleRepository();
    final books = await repo.getBooks();
    final first = DevotionalCatalog.resolvePlanPosition(books, 0);
    final last = DevotionalCatalog.resolvePlanPosition(books, 1188);
    expect(first.book.id, 1);
    expect(first.chapter, 1);
    expect(last.book.id, 66);
    expect(last.chapter, 22);
  });

  testWidgets(
      'ParolaApp switches PT/IT interface and 3-step Book/Chapter/Verse picker',
      (WidgetTester tester) async {
    final repo = BibleRepository();
    final state = AppState(repo);
    await tester.runAsync(() async {
      await state.init();
      final daily = DevotionalCatalog.verseForDate(DateTime.now());
      await repo.getChapter(daily.bookId, daily.chapter);
      await repo.getChapter(state.bookId, state.chapter);
    });

    await tester.pumpWidget(ParolaApp(state: state));
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();

    // Brand and Portuguese Home UI
    expect(find.text('Bíblia · Bibbia'), findsOneWidget);
    expect(find.text('Hoje'), findsOneWidget);
    expect(find.text('Bíblia'), findsOneWidget);
    expect(find.text('Caderno'), findsOneWidget);

    // Go to Reader tab
    await tester.tap(find.text('Bíblia'));
    await tester.pumpAndSettle();

    expect(find.text('BÍBLIA LIVRE · RIVEDUTA 1927'), findsOneWidget);

    // Switch top selector to Italiano -> updates text, book pill, and UI labels
    await tester.tap(find.text('Italiano'));
    await tester.pumpAndSettle();
    expect(find.text('RIVEDUTA 1927'), findsOneWidget);
    expect(find.text('Bibbia'), findsOneWidget);
    expect(find.text('Giovanni 1'), findsWidgets);

    // Open Book/Chapter/Verse picker in Italian via the top book selector pill
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Scegliere il Libro'), findsOneWidget);
    expect(find.text('Genesi'), findsOneWidget);

    // Pick Genesi -> Chapter 1 -> Verse grid -> Read whole chapter
    await tester.tap(find.text('Genesi'));
    await tester.pumpAndSettle();
    expect(find.text('Capitolo'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(GridView),
        matching: find.text('1'),
      ),
    );
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Leggi tutto il capitolo'), findsOneWidget);

    // Pick Verse 1
    await tester.tap(
      find.descendant(
        of: find.byType(GridView),
        matching: find.text('1'),
      ),
    );
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('Genesi 1'), findsWidgets);

    // Tapping a verse in Italiano directly opens the highlight/note sheet (no Portuguese reveal)
    await tester.tap(find.textContaining('Nel principio Iddio creò'));
    await tester.pumpAndSettle();
    expect(find.text('EVIDENZIATORE'), findsOneWidget);
    expect(find.text('NOTA DEVOZIONALE'), findsOneWidget);
    expect(find.text('Salva nota'), findsOneWidget);
    expect(find.text('Copia IT'), findsOneWidget);
    expect(find.text('Copia PT'), findsNothing);

    // Close sheet via barrier tap
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Switch top selector back to Português and tap verse 1 -> opens Portuguese highlight/note sheet
    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(find.text('BÍBLIA LIVRE'), findsOneWidget);
    expect(find.text('Gênesis 1'), findsWidgets);

    await tester.tap(find.textContaining('No princípio criou Deus'));
    await tester.pumpAndSettle();
    expect(find.text('MARCA-TEXTO'), findsOneWidget);
    expect(find.text('NOTA DEVOCIONAL'), findsOneWidget);
    expect(find.text('Salvar nota'), findsOneWidget);
    expect(find.text('Copiar PT'), findsOneWidget);
    expect(find.text('Copiar IT'), findsNothing);
  });
}
