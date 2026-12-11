import 'dart:convert';
import 'dart:io';

class BookDef {
  final int id;
  final String osis;
  final String testament;
  final String namePt;
  final String abbrPt;
  final String nameIt;
  final String abbrIt;

  const BookDef(
    this.id,
    this.osis,
    this.testament,
    this.namePt,
    this.abbrPt,
    this.nameIt,
    this.abbrIt,
  );
}

const List<BookDef> kBibleBooks = [
  BookDef(1, 'Gen', 'OT', 'Gênesis', 'Gn', 'Genesi', 'Gen'),
  BookDef(2, 'Exod', 'OT', 'Êxodo', 'Êx', 'Esodo', 'Eso'),
  BookDef(3, 'Lev', 'OT', 'Levítico', 'Lv', 'Levitico', 'Lev'),
  BookDef(4, 'Num', 'OT', 'Números', 'Nm', 'Numeri', 'Num'),
  BookDef(5, 'Deut', 'OT', 'Deuteronômio', 'Dt', 'Deuteronomio', 'Deut'),
  BookDef(6, 'Josh', 'OT', 'Josué', 'Js', 'Giosuè', 'Gios'),
  BookDef(7, 'Judg', 'OT', 'Juízes', 'Jz', 'Giudici', 'Giud'),
  BookDef(8, 'Ruth', 'OT', 'Rute', 'Rt', 'Rut', 'Rut'),
  BookDef(9, '1Sam', 'OT', '1 Samuel', '1Sm', '1 Samuele', '1Sam'),
  BookDef(10, '2Sam', 'OT', '2 Samuel', '2Sm', '2 Samuele', '2Sam'),
  BookDef(11, '1Kgs', 'OT', '1 Reis', '1Rs', '1 Re', '1Re'),
  BookDef(12, '2Kgs', 'OT', '2 Reis', '2Rs', '2 Re', '2Re'),
  BookDef(13, '1Chr', 'OT', '1 Crônicas', '1Cr', '1 Cronache', '1Cr'),
  BookDef(14, '2Chr', 'OT', '2 Crônicas', '2Cr', '2 Cronache', '2Cr'),
  BookDef(15, 'Ezra', 'OT', 'Esdras', 'Ed', 'Esdra', 'Esd'),
  BookDef(16, 'Neh', 'OT', 'Neemias', 'Ne', 'Neemia', 'Nee'),
  BookDef(17, 'Esth', 'OT', 'Ester', 'Et', 'Ester', 'Est'),
  BookDef(18, 'Job', 'OT', 'Jó', 'Jó', 'Giobbe', 'Giob'),
  BookDef(19, 'Ps', 'OT', 'Salmos', 'Sl', 'Salmi', 'Sal'),
  BookDef(20, 'Prov', 'OT', 'Provérbios', 'Pv', 'Proverbi', 'Prov'),
  BookDef(21, 'Eccl', 'OT', 'Eclesiastes', 'Ec', 'Ecclesiaste', 'Eccl'),
  BookDef(22, 'Song', 'OT', 'Cânticos', 'Ct', 'Cantico dei Cantici', 'Cant'),
  BookDef(23, 'Isa', 'OT', 'Isaías', 'Is', 'Isaia', 'Isa'),
  BookDef(24, 'Jer', 'OT', 'Jeremias', 'Jr', 'Geremia', 'Ger'),
  BookDef(25, 'Lam', 'OT', 'Lamentações', 'Lm', 'Lamentazioni', 'Lam'),
  BookDef(26, 'Ezek', 'OT', 'Ezequiel', 'Ez', 'Ezechiele', 'Ez'),
  BookDef(27, 'Dan', 'OT', 'Daniel', 'Dn', 'Daniele', 'Dan'),
  BookDef(28, 'Hos', 'OT', 'Oséias', 'Os', 'Osea', 'Os'),
  BookDef(29, 'Joel', 'OT', 'Joel', 'Jl', 'Gioele', 'Gioe'),
  BookDef(30, 'Amos', 'OT', 'Amós', 'Am', 'Amos', 'Am'),
  BookDef(31, 'Obad', 'OT', 'Obadias', 'Ob', 'Abdia', 'Abd'),
  BookDef(32, 'Jonah', 'OT', 'Jonas', 'Jn', 'Giona', 'Gion'),
  BookDef(33, 'Mic', 'OT', 'Miquéias', 'Mq', 'Michea', 'Mic'),
  BookDef(34, 'Nah', 'OT', 'Naum', 'Na', 'Naum', 'Naum'),
  BookDef(35, 'Hab', 'OT', 'Habacuque', 'Hc', 'Abacuc', 'Abac'),
  BookDef(36, 'Zeph', 'OT', 'Sofonias', 'Sf', 'Sofonia', 'Sof'),
  BookDef(37, 'Hag', 'OT', 'Ageu', 'Ag', 'Aggeo', 'Agg'),
  BookDef(38, 'Zech', 'OT', 'Zacarias', 'Zc', 'Zaccaria', 'Zac'),
  BookDef(39, 'Mal', 'OT', 'Malaquias', 'Ml', 'Malachia', 'Mal'),
  BookDef(40, 'Matt', 'NT', 'Mateus', 'Mt', 'Matteo', 'Mt'),
  BookDef(41, 'Mark', 'NT', 'Marcos', 'Mc', 'Marco', 'Mc'),
  BookDef(42, 'Luke', 'NT', 'Lucas', 'Lc', 'Luca', 'Lc'),
  BookDef(43, 'John', 'NT', 'João', 'Jo', 'Giovanni', 'Gv'),
  BookDef(44, 'Acts', 'NT', 'Atos', 'At', 'Atti', 'Atti'),
  BookDef(45, 'Rom', 'NT', 'Romanos', 'Rm', 'Romani', 'Rom'),
  BookDef(46, '1Cor', 'NT', '1 Coríntios', '1Co', '1 Corinzi', '1Cor'),
  BookDef(47, '2Cor', 'NT', '2 Coríntios', '2Co', '2 Corinzi', '2Cor'),
  BookDef(48, 'Gal', 'NT', 'Gálatas', 'Gl', 'Galati', 'Gal'),
  BookDef(49, 'Eph', 'NT', 'Efésios', 'Ef', 'Efesini', 'Ef'),
  BookDef(50, 'Phil', 'NT', 'Filipenses', 'Fp', 'Filippesi', 'Fil'),
  BookDef(51, 'Col', 'NT', 'Colossenses', 'Cl', 'Colossesi', 'Col'),
  BookDef(52, '1Thess', 'NT', '1 Tessalonicenses', '1Ts', '1 Tessalonicesi', '1Ts'),
  BookDef(53, '2Thess', 'NT', '2 Tessalonicenses', '2Ts', '2 Tessalonicesi', '2Ts'),
  BookDef(54, '1Tim', 'NT', '1 Timóteo', '1Tm', '1 Timoteo', '1Tm'),
  BookDef(55, '2Tim', 'NT', '2 Timóteo', '2Tm', '2 Timoteo', '2Tm'),
  BookDef(56, 'Titus', 'NT', 'Tito', 'Tt', 'Tito', 'Tit'),
  BookDef(57, 'Phlm', 'NT', 'Filemom', 'Fm', 'Filemone', 'Flm'),
  BookDef(58, 'Heb', 'NT', 'Hebreus', 'Hb', 'Ebrei', 'Eb'),
  BookDef(59, 'Jas', 'NT', 'Tiago', 'Tg', 'Giacomo', 'Gc'),
  BookDef(60, '1Pet', 'NT', '1 Pedro', '1Pe', '1 Pietro', '1Pt'),
  BookDef(61, '2Pet', 'NT', '2 Pedro', '2Pe', '2 Pietro', '2Pt'),
  BookDef(62, '1John', 'NT', '1 João', '1Jo', '1 Giovanni', '1Gv'),
  BookDef(63, '2John', 'NT', '2 João', '2Jo', '2 Giovanni', '2Gv'),
  BookDef(64, '3John', 'NT', '3 João', '3Jo', '3 Giovanni', '3Gv'),
  BookDef(65, 'Jude', 'NT', 'Judas', 'Jd', 'Giuda', 'Gd'),
  BookDef(66, 'Rev', 'NT', 'Apocalipse', 'Ap', 'Apocalisse', 'Ap'),
];

Future<List<int>> fetchBytes(HttpClient client, String url, {String userAgent = 'Dart/3.0'}) async {
  final uri = Uri.parse(url);
  final request = await client.getUrl(uri);
  request.headers.set(HttpHeaders.userAgentHeader, userAgent);
  final response = await request.close();
  if (response.statusCode != 200) {
    throw HttpException('HTTP ${response.statusCode} for $url', uri: uri);
  }
  final chunks = <int>[];
  await for (final chunk in response) {
    chunks.addAll(chunk);
  }
  return chunks;
}

bool isValidFontBytes(List<int> bytes) {
  if (bytes.length < 10240) return false;
  // TTF: 0x00 0x01 0x00 0x00 or 'true' (0x74 0x72 0x75 0x65)
  // OTF: 'OTTO' (0x4F 0x54 0x54 0x4F)
  final isTtf = bytes[0] == 0x00 && bytes[1] == 0x01 && bytes[2] == 0x00 && bytes[3] == 0x00;
  final isOtf = bytes[0] == 0x4F && bytes[1] == 0x54 && bytes[2] == 0x54 && bytes[3] == 0x4F;
  final isTrue = bytes[0] == 0x74 && bytes[1] == 0x72 && bytes[2] == 0x75 && bytes[3] == 0x65;
  return isTtf || isOtf || isTrue;
}

Future<Map<String, String>> parseGoogleFontsCss(
  HttpClient client,
  String cssUrl,
  String familyPrefix,
) async {
  final cssBytes = await fetchBytes(client, cssUrl, userAgent: 'Dart/3.0');
  final css = utf8.decode(cssBytes);
  final blockRegex = RegExp(r'@font-face\s*\{([^}]*)\}', multiLine: true);
  final styleRegex = RegExp(r'font-style:\s*([^;]+);');
  final weightRegex = RegExp(r'font-weight:\s*([^;]+);');
  final urlRegex = RegExp(r'src:\s*url\(([^)]+)\)');

  final result = <String, String>{};
  for (final match in blockRegex.allMatches(css)) {
    final block = match.group(1) ?? '';
    final style = styleRegex.firstMatch(block)?.group(1)?.trim() ?? 'normal';
    final weight = weightRegex.firstMatch(block)?.group(1)?.trim() ?? '400';
    final fontUrl = urlRegex.firstMatch(block)?.group(1)?.trim().replaceAll('"', '').replaceAll("'", '');
    if (fontUrl == null || !fontUrl.endsWith('.ttf')) continue;

    final key = '$familyPrefix|$style|$weight';
    result[key] = fontUrl;
  }
  return result;
}

Future<void> downloadFonts(HttpClient client) async {
  final fontsDir = Directory('assets/fonts');
  await fontsDir.create(recursive: true);

  final loraMap = await parseGoogleFontsCss(
    client,
    'https://fonts.googleapis.com/css2?family=Lora:ital,wght@0,400;0,500;0,600;0,700;1,400&display=swap',
    'Lora',
  );
  final jakartaMap = await parseGoogleFontsCss(
    client,
    'https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap',
    'PlusJakartaSans',
  );

  final desired = <String, String?>{
    'Lora-Regular.ttf': loraMap['Lora|normal|400'],
    'Lora-Medium.ttf': loraMap['Lora|normal|500'],
    'Lora-SemiBold.ttf': loraMap['Lora|normal|600'],
    'Lora-Bold.ttf': loraMap['Lora|normal|700'],
    'Lora-Italic.ttf': loraMap['Lora|italic|400'],
    'PlusJakartaSans-Regular.ttf': jakartaMap['PlusJakartaSans|normal|400'],
    'PlusJakartaSans-Medium.ttf': jakartaMap['PlusJakartaSans|normal|500'],
    'PlusJakartaSans-SemiBold.ttf': jakartaMap['PlusJakartaSans|normal|600'],
    'PlusJakartaSans-Bold.ttf': jakartaMap['PlusJakartaSans|normal|700'],
  };

  final allStaticFound = desired.values.every((u) => u != null);

  if (allStaticFound) {
    for (final entry in desired.entries) {
      final bytes = await fetchBytes(client, entry.value!);
      if (!isValidFontBytes(bytes)) {
        throw Exception('Invalid font binary for ${entry.key} from ${entry.value}');
      }
      await File('assets/fonts/${entry.key}').writeAsBytes(bytes);
      stdout.writeln('Saved font assets/fonts/${entry.key} (${bytes.length} bytes)');
    }
    await File('assets/fonts/font_mode.txt').writeAsString('static');
  } else {
    stdout.writeln('Static CSS URLs not returned; falling back to GitHub variable TTFs...');
    final fallbacks = <String, String>{
      'Lora-Variable.ttf': 'https://raw.githubusercontent.com/google/fonts/main/ofl/lora/Lora%5Bwght%5D.ttf',
      'Lora-Italic-Variable.ttf': 'https://raw.githubusercontent.com/google/fonts/main/ofl/lora/Lora-Italic%5Bwght%5D.ttf',
      'PlusJakartaSans-Variable.ttf': 'https://raw.githubusercontent.com/google/fonts/main/ofl/plusjakartasans/PlusJakartaSans%5Bwght%5D.ttf',
    };
    for (final entry in fallbacks.entries) {
      final bytes = await fetchBytes(client, entry.value);
      if (!isValidFontBytes(bytes)) {
        throw Exception('Invalid fallback font binary for ${entry.key}');
      }
      await File('assets/fonts/${entry.key}').writeAsBytes(bytes);
      stdout.writeln('Saved fallback font assets/fonts/${entry.key} (${bytes.length} bytes)');
    }
    await File('assets/fonts/font_mode.txt').writeAsString('variable');
  }
}

Future<void> main() async {
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 20);

  try {
    stdout.writeln('Downloading Bíblia Livre (PT)...');
    final ptBytes = await fetchBytes(
      client,
      'https://raw.githubusercontent.com/midvash/bible-data/main/versions/pt/almeida-livre/almeida-livre.json',
    );
    final ptJson = jsonDecode(utf8.decode(ptBytes)) as Map<String, dynamic>;

    stdout.writeln('Downloading Bibbia Riveduta 1927 (IT)...');
    final itBytes = await fetchBytes(
      client,
      'https://raw.githubusercontent.com/midvash/bible-data/main/versions/it/riveduta/riveduta.json',
    );
    final itJson = jsonDecode(utf8.decode(itBytes)) as Map<String, dynamic>;

    final ptBooksList = (ptJson['books'] as List<dynamic>).cast<Map<String, dynamic>>();
    final itBooksList = (itJson['books'] as List<dynamic>).cast<Map<String, dynamic>>();

    final ptById = <int, Map<String, dynamic>>{
      for (final b in ptBooksList) (b['bookId'] as num).toInt(): b,
    };
    final itById = <int, Map<String, dynamic>>{
      for (final b in itBooksList) (b['bookId'] as num).toInt(): b,
    };

    if (ptById.length != 66 || itById.length != 66) {
      throw Exception('Expected 66 books in both PT (${ptById.length}) and IT (${itById.length})');
    }

    final bibleDir = Directory('assets/bible');
    await bibleDir.create(recursive: true);

    final metaList = <Map<String, dynamic>>[];
    int totalChapters = 0;
    int totalVerses = 0;

    for (final def in kBibleBooks) {
      final ptBook = ptById[def.id]!;
      final itBook = itById[def.id]!;

      final ptChapters = (ptBook['chapters'] as List<dynamic>).cast<Map<String, dynamic>>();
      final itChapters = (itBook['chapters'] as List<dynamic>).cast<Map<String, dynamic>>();

      final ptChMap = <int, Map<int, String>>{};
      for (final ch in ptChapters) {
        final chNum = (ch['chapter'] as num).toInt();
        final verses = (ch['verses'] as List<dynamic>).cast<Map<String, dynamic>>();
        ptChMap[chNum] = {
          for (final v in verses) (v['number'] as num).toInt(): (v['text'] as String).trim(),
        };
      }

      final itChMap = <int, Map<int, String>>{};
      for (final ch in itChapters) {
        final chNum = (ch['chapter'] as num).toInt();
        final verses = (ch['verses'] as List<dynamic>).cast<Map<String, dynamic>>();
        itChMap[chNum] = {
          for (final v in verses) (v['number'] as num).toInt(): (v['text'] as String).trim(),
        };
      }

      final allChapterNums = {...ptChMap.keys, ...itChMap.keys}.toList()..sort();
      final chaptersOut = <String, List<List<dynamic>>>{};

      for (final chNum in allChapterNums) {
        final ptVerses = ptChMap[chNum] ?? <int, String>{};
        final itVerses = itChMap[chNum] ?? <int, String>{};
        final allVerseNums = {...ptVerses.keys, ...itVerses.keys}.toList()..sort();

        final list = <List<dynamic>>[];
        for (final vNum in allVerseNums) {
          list.add([
            vNum,
            ptVerses[vNum] ?? '',
            itVerses[vNum] ?? '',
          ]);
          totalVerses++;
        }
        chaptersOut[chNum.toString()] = list;
        totalChapters++;
      }

      final bookPayload = {
        'id': def.id,
        'osis': def.osis,
        'c': chaptersOut,
      };
      final fileName = def.id.toString().padLeft(2, '0');
      await File('assets/bible/$fileName.json').writeAsString(jsonEncode(bookPayload));

      metaList.add({
        'id': def.id,
        'osis': def.osis,
        'testament': def.testament,
        'namePt': def.namePt,
        'abbrPt': def.abbrPt,
        'nameIt': def.nameIt,
        'abbrIt': def.abbrIt,
        'chapters': allChapterNums.length,
      });
    }

    await File('assets/bible/books_meta.json').writeAsString(jsonEncode(metaList));
    stdout.writeln('Merged 66 books, $totalChapters chapters, $totalVerses verses.');

    await downloadFonts(client);
    stdout.writeln('All assets prepared successfully!');
  } finally {
    client.close();
  }
}
