import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum BibleLanguageView {
  ptOnly,
  bilingual,
  itOnly;
}

enum ReadingLayoutMode {
  paired,
  sideBySide;

  String get label => switch (this) {
        ReadingLayoutMode.paired => 'Pareado',
        ReadingLayoutMode.sideBySide => 'Colunas',
      };

  String get description => switch (this) {
        ReadingLayoutMode.paired => 'PT e IT empilhados por versículo',
        ReadingLayoutMode.sideBySide => 'Duas colunas paralelas sincronizadas',
      };
}

enum PrimaryLanguage {
  pt,
  it;

  String get label => switch (this) {
        PrimaryLanguage.pt => 'Português',
        PrimaryLanguage.it => 'Italiano',
      };

  String get bilingualOrderLabel => switch (this) {
        PrimaryLanguage.pt => 'Português primeiro',
        PrimaryLanguage.it => 'Italiano per primo',
      };

  String get shortCode => switch (this) {
        PrimaryLanguage.pt => 'PT',
        PrimaryLanguage.it => 'IT',
      };
}

enum HighlightTone {
  amber,
  sage,
  sky,
  rose;

  String get label => switch (this) {
        HighlightTone.amber => 'Âmbar',
        HighlightTone.sage => 'Oliva',
        HighlightTone.sky => 'Céu',
        HighlightTone.rose => 'Rosa',
      };

  Color colorFor(ParolaColors c) => switch (this) {
        HighlightTone.amber => c.highlightAmber,
        HighlightTone.sage => c.highlightSage,
        HighlightTone.sky => c.highlightSky,
        HighlightTone.rose => c.highlightRose,
      };
}

class BookMeta {
  final int id;
  final String osis;
  final String testament;
  final String namePt;
  final String abbrPt;
  final String nameIt;
  final String abbrIt;
  final int chapters;

  const BookMeta({
    required this.id,
    required this.osis,
    required this.testament,
    required this.namePt,
    required this.abbrPt,
    required this.nameIt,
    required this.abbrIt,
    required this.chapters,
  });

  factory BookMeta.fromJson(Map<String, dynamic> json) {
    return BookMeta(
      id: (json['id'] as num).toInt(),
      osis: json['osis'] as String,
      testament: json['testament'] as String,
      namePt: json['namePt'] as String,
      abbrPt: json['abbrPt'] as String,
      nameIt: json['nameIt'] as String,
      abbrIt: json['abbrIt'] as String,
      chapters: (json['chapters'] as num).toInt(),
    );
  }
}

class BilingualVerse {
  final int number;
  final String pt;
  final String it;

  const BilingualVerse({
    required this.number,
    required this.pt,
    required this.it,
  });

  String textFor(PrimaryLanguage lang) => lang == PrimaryLanguage.pt ? pt : it;
}

class BilingualChapter {
  final int bookId;
  final int chapter;
  final List<BilingualVerse> verses;

  const BilingualChapter({
    required this.bookId,
    required this.chapter,
    required this.verses,
  });
}

class VerseRef {
  final int bookId;
  final int chapter;
  final int verse;

  const VerseRef(this.bookId, this.chapter, this.verse);

  String get key => '$bookId:$chapter:$verse';

  static VerseRef? tryParse(String key) {
    final parts = key.split(':');
    if (parts.length != 3) return null;
    final b = int.tryParse(parts[0]);
    final c = int.tryParse(parts[1]);
    final v = int.tryParse(parts[2]);
    if (b == null || c == null || v == null) return null;
    return VerseRef(b, c, v);
  }

  @override
  bool operator ==(Object other) =>
      other is VerseRef &&
      other.bookId == bookId &&
      other.chapter == chapter &&
      other.verse == verse;

  @override
  int get hashCode => Object.hash(bookId, chapter, verse);
}

class SavedNote {
  final String refKey;
  final String text;
  final String updatedAtIso;

  const SavedNote({
    required this.refKey,
    required this.text,
    required this.updatedAtIso,
  });

  Map<String, dynamic> toJson() => {
        'ref': refKey,
        'text': text,
        'updatedAt': updatedAtIso,
      };

  factory SavedNote.fromJson(Map<String, dynamic> json) => SavedNote(
        refKey: json['ref'] as String,
        text: json['text'] as String,
        updatedAtIso: json['updatedAt'] as String,
      );
}

class SearchHit {
  final int bookId;
  final int chapter;
  final int verse;
  final String pt;
  final String it;
  final bool matchedInPt;
  final bool matchedInIt;

  const SearchHit({
    required this.bookId,
    required this.chapter,
    required this.verse,
    required this.pt,
    required this.it,
    required this.matchedInPt,
    required this.matchedInIt,
  });
}
