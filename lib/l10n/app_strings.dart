import '../models/bible_models.dart';
import '../theme/app_theme.dart';

class AppStrings {
  final PrimaryLanguage lang;

  const AppStrings._(this.lang);

  static AppStrings of(PrimaryLanguage lang) => AppStrings._(lang);

  bool get isIt => lang == PrimaryLanguage.it;

  // Navigation
  String get navToday => isIt ? 'Oggi' : 'Hoje';
  String get navBible => isIt ? 'Bibbia' : 'Bíblia';
  String get navNotebook => isIt ? 'Quaderno' : 'Caderno';

  // Greetings & Dates
  String greeting(DateTime now) {
    final h = now.hour;
    if (isIt) {
      if (h < 12) return 'Buongiorno';
      if (h < 18) return 'Buon pomeriggio';
      return 'Buonasera';
    }
    if (h < 12) return 'Bom dia';
    if (h < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  String formattedDate(DateTime now) {
    const weekdaysPt = [
      'Segunda-feira',
      'Terça-feira',
      'Quarta-feira',
      'Quinta-feira',
      'Sexta-feira',
      'Sábado',
      'Domingo',
    ];
    const weekdaysIt = [
      'Lunedì',
      'Martedì',
      'Mercoledì',
      'Giovedì',
      'Venerdì',
      'Sabato',
      'Domenica',
    ];
    const monthsPt = [
      'jan',
      'fev',
      'mar',
      'abr',
      'mai',
      'jun',
      'jul',
      'ago',
      'set',
      'out',
      'nov',
      'dez',
    ];
    const monthsIt = [
      'gen',
      'feb',
      'mar',
      'apr',
      'mag',
      'giu',
      'lug',
      'ago',
      'set',
      'ott',
      'nov',
      'dic',
    ];
    final wd = (isIt ? weekdaysIt : weekdaysPt)[now.weekday - 1];
    final m = (isIt ? monthsIt : monthsPt)[now.month - 1];
    return isIt ? '$wd, ${now.day} $m' : '$wd, ${now.day} de $m';
  }

  // Devotional Home
  String get searchBibleTooltip => isIt ? 'Cerca nella Bibbia' : 'Buscar na Bíblia';
  String get dailyVerseLabel => isIt ? 'VERSETTO DEL GIORNO' : 'VERSÍCULO DO DIA';
  String get copyBilingualTooltip => isIt ? 'Copia bilingue' : 'Copiar bilíngue';
  String get bilingualCopiedSnack => isIt ? 'Versetto bilingue copiato' : 'Versículo bilíngue copiado';
  String get readChapter => isIt ? 'Leggi capitolo' : 'Ler capítulo';
  String get continueReading => isIt ? 'CONTINUA A LEGGERE' : 'CONTINUAR LEITURA';
  String planHeader(int day) => isIt
      ? 'RISVEGLIATI DALLA SUA PAROLA · GIORNO $day'
      : 'REAVIVADOS POR SUA PALAVRA · DIA $day';
  String planProgress(int done) =>
      isIt ? '$done di 1.189 capitoli' : '$done de 1.189 capítulos';
  String get nextDay => isIt ? 'Giorno successivo' : 'Próximo dia';
  String get readNow => isIt ? 'Leggi ora' : 'Ler agora';
  String get devotionalReadings => isIt ? 'LETTURE DEVOZIONALI' : 'LEITURAS DEVOCIONAIS';
  String get markReadTooltip => isIt ? 'Segna come letto' : 'Marcar como lido';
  String get markedReadTooltip => isIt ? 'Letto' : 'Lido';

  // Reader
  String get langChoicePt => 'Português';
  String get langChoiceBilingual => 'PT · IT';
  String get langChoiceIt => 'Italiano';
  String get chapterWordShort => isIt ? 'Cap.' : 'Cap.';
  String get toggleLayoutTooltip => isIt ? 'Cambia layout bilingue' : 'Alternar colunas';
  String get searchTooltip => isIt ? 'Cerca' : 'Pesquisar';
  String get appearanceTooltip => isIt ? 'Aspetto e Carattere' : 'Aparência e Fonte';
  String get readerHeaderSourcePt => 'BÍBLIA LIVRE';
  String get readerHeaderSourceIt => 'RIVEDUTA 1927';
  String get readerHeaderSourceBoth => 'BÍBLIA LIVRE · RIVEDUTA 1927';
  String get planMarkToday =>
      isIt ? 'Segna capitolo come letto oggi' : 'Marcar capítulo como lido hoje';
  String get planCompletedToday =>
      isIt ? 'Capitolo completato nel piano' : 'Capítulo concluído no plano diário';
  String get previousChapter => isIt ? 'Precedente' : 'Anterior';
  String get nextChapter => isIt ? 'Successivo' : 'Próximo';

  // Book / Chapter / Verse Picker
  String get chooseBookTitle => isIt ? 'Scegliere il Libro' : 'Escolher Livro';
  String get chooseBookSubtitle =>
      isIt ? 'Escolher livro · 66 libri' : 'Scegliere il libro · 66 livros';
  String chaptersCountLabel(int count) =>
      isIt ? '$count capitoli' : '$count capítulos';
  String chaptersShortLabel(int count) => isIt ? '$count cap.' : '$count cap.';
  String chooseVerseSubtitle(int count) =>
      isIt ? '$count versetti' : '$count versículos';
  String get stepBook => isIt ? 'Libro' : 'Livro';
  String get stepChapter => isIt ? 'Capitolo' : 'Capítulo';
  String get stepVerse => isIt ? 'Versetto' : 'Versículo';
  String get readWholeChapter =>
      isIt ? 'Leggi tutto il capitolo' : 'Ler capítulo inteiro';
  String get searchBookHint => isIt
      ? 'Cerca libro in italiano o portoghese...'
      : 'Buscar livro em português ou italiano...';
  String get filterAllBooks => isIt ? 'Tutti (66)' : 'Todos (66)';
  String get filterOldTestament => isIt ? 'Antico (39)' : 'Antigo (39)';
  String get filterNewTestament => isIt ? 'Nuovo (27)' : 'Novo (27)';
  String get noBookFound =>
      isIt ? 'Nessun libro trovato.' : 'Nenhum livro encontrado.';
  String get backToBooksTooltip => isIt ? 'Torna ai libri' : 'Voltar aos livros';

  // Appearance Sheet
  String get appearanceTitle => isIt ? 'Aspetto e Lettura' : 'Aparência & Leitura';
  String get appLanguageSection =>
      isIt ? 'LINGUA DELL\'APP' : 'IDIOMA DO APLICATIVO';
  String get bibleReadingLangSection =>
      isIt ? 'LETTURA BIBLICA' : 'IDIOMA DA LEITURA';
  String get bilingualLayoutSection =>
      isIt ? 'LAYOUT BILINGUE' : 'LAYOUT BILÍNGUE';
  String get primaryBilingualOrderSection =>
      isIt ? 'ORDINE NEL TESTO BILINGUE' : 'ORDEM NO MODO BILÍNGUE';
  String get paperThemeSection => isIt ? 'CARTA E AMBIENTE' : 'PAPEL E AMBIENTE';
  String get fontSizeSection => isIt ? 'DIMENSIONE CARATTERE' : 'TAMANHO DA FONTE';
  String get lineSpacingSection => isIt ? 'INTERLINEA' : 'ESPAÇAMENTO DE LINHAS';
  String get spacingCompact => isIt ? 'Compatto' : 'Compacto';
  String get spacingComfortable => isIt ? 'Comodo' : 'Confortável';
  String get spacingWide => isIt ? 'Ampio' : 'Amplo';
  String themeLabel(ReadingThemeMode mode) => switch (mode) {
        ReadingThemeMode.paper => isIt ? 'Avorio' : 'Papel',
        ReadingThemeMode.sepia => isIt ? 'Seppia' : 'Sépia',
        ReadingThemeMode.night => isIt ? 'Notte' : 'Noturno',
      };
  String themeSubtitle(ReadingThemeMode mode) => switch (mode) {
        ReadingThemeMode.paper => isIt ? 'Papel' : 'Avorio',
        ReadingThemeMode.sepia => isIt ? 'Sépia' : 'Seppia',
        ReadingThemeMode.night => isIt ? 'Noturno' : 'Notte',
      };
  String layoutLabel(ReadingLayoutMode mode) => switch (mode) {
        ReadingLayoutMode.paired => isIt ? 'Sovrapposto' : 'Pareado',
        ReadingLayoutMode.sideBySide => isIt ? 'Colonne' : 'Colunas',
      };
  String layoutDescription(ReadingLayoutMode mode) => switch (mode) {
        ReadingLayoutMode.paired => isIt
            ? 'Portoghese e italiano impilati per ogni versetto'
            : 'PT e IT empilhados por versículo',
        ReadingLayoutMode.sideBySide => isIt
            ? 'Due colonne parallele sincronizzate'
            : 'Duas colunas paralelas sincronizadas',
      };

  // Verse Action Sheet
  String get highlightSection => isIt ? 'EVIDENZIATORE' : 'MARCA-TEXTO';
  String get removeHighlight => isIt ? 'Rimuovi' : 'Remover';
  String get devotionalNoteSection => isIt ? 'NOTA DEVOZIONALE' : 'NOTA DEVOCIONAL';
  String get noteHint => isIt
      ? 'Scrivi una riflessione o un pensiero...'
      : 'Escreva uma reflexão ou observação...';
  String get deleteNote => isIt ? 'Elimina nota' : 'Apagar nota';
  String get saveNote => isIt ? 'Salva nota' : 'Salvar nota';
  String get noteSavedSnack =>
      isIt ? 'Nota salvata nel Quaderno' : 'Nota salva no Caderno';
  String get addBookmarkTooltip => isIt ? 'Salva nei preferiti' : 'Favoritar';
  String get removeBookmarkTooltip =>
      isIt ? 'Rimuovi dai preferiti' : 'Remover favorito';
  String get copyPt => isIt ? 'Copia PT' : 'Copiar PT';
  String get copyIt => isIt ? 'Copia IT' : 'Copiar IT';
  String get copyBilingualBtn => isIt ? 'Copia Bilingue' : 'Copiar Bilíngue';
  String copiedSnack(String what) =>
      isIt ? '$what copiato' : '$what copiado';
  String get versePtLabel =>
      isIt ? 'Versetto in portoghese' : 'Versículo em português';
  String get verseItLabel =>
      isIt ? 'Versetto in italiano' : 'Versículo em italiano';
  String get bilingualTextLabel =>
      isIt ? 'Testo bilingue' : 'Texto bilíngue';

  // Search Screen
  String get searchHint => isIt
      ? 'Cerca in italiano o portoghese...'
      : 'Buscar em português ou italiano...';
  String get searchAllBible => isIt ? 'Tutta la Bibbia' : 'Toda a Bíblia';
  String get searchOld => isIt ? 'Antico' : 'Antigo';
  String get searchNew => isIt ? 'Nuovo' : 'Novo';
  String get searchEmptyTitle =>
      isIt ? 'Ricerca bilingue offline' : 'Pesquisa bilíngue offline';
  String get searchEmptyBody => isIt
      ? 'Digita una parola in italiano o portoghese (es.: "pace", "speranza", "sabato") per cercare nei 66 libri.'
      : 'Digite uma palavra em português ou italiano (ex.: "esperança", "pace", "sábado") para buscar nos 66 livros.';
  String searchNoResults(String q) => isIt
      ? 'Nessun versetto trovato per "$q".'
      : 'Nenhum versículo encontrado para "$q".';

  // Notebook & About
  String get notebookTitle => isIt ? 'Quaderno' : 'Caderno';
  String get notebookSubtitle => isIt
      ? 'Caderno · Evidenziazioni, preferiti e note'
      : 'Quaderno · Destaques, favoritos e notas';
  String highlightsTab(int n) => isIt ? 'Evidenziati ($n)' : 'Destaques ($n)';
  String bookmarksTab(int n) => isIt ? 'Preferiti ($n)' : 'Favoritos ($n)';
  String notesTab(int n) => isIt ? 'Note ($n)' : 'Notas ($n)';
  String get emptyHighlightsTitle =>
      isIt ? 'Nessuna evidenziazione' : 'Nenhum destaque salvo';
  String get emptyHighlightsBody => isIt
      ? 'Tocca un versetto durante la lettura per evidenziarlo con colori tenui.'
      : 'Toque em qualquer versículo durante a leitura para marcar com cores suaves.';
  String get emptyBookmarksTitle =>
      isIt ? 'Nessun preferito' : 'Nenhum favorito ainda';
  String get emptyBookmarksBody => isIt
      ? 'Salva i versetti speciali per rileggerli rapidamente qui.'
      : 'Salve versículos especiais para relê-los rapidamente aqui.';
  String get emptyNotesTitle =>
      isIt ? 'Nessuna nota devozionale' : 'Nenhuma nota devocional';
  String get emptyNotesBody => isIt
      ? 'Scrivi riflessioni in italiano o portoghese accanto ai versetti.'
      : 'Escreva reflexões e aprendizados em português ou italiano junto aos versículos.';
  String get aboutTooltip => isIt ? 'Info e Licenze' : 'Sobre & Licenças';
  String get aboutTitle => 'Bíblia · Bibbia';
  String get aboutBody => isIt
      ? 'Bibbia devozionale bilingue Portoghese e Italiano, 100% offline, secondo il canone protestante di 66 libri usato dalla Chiesa Avventista del Settimo Giorno.'
      : 'Bíblia devocional bilíngue Português e Italiano, 100% offline, seguindo o cânon protestante de 66 livros utilizado pela Igreja Adventista do Sétimo Dia.';
  String get aboutPtHeading =>
      isIt ? 'TESTO IN PORTOGHESE' : 'TEXTO EM PORTUGUÊS';
  String get aboutItHeading =>
      isIt ? 'TESTO IN ITALIANO' : 'TEXTO EM ITALIANO';
  String get aboutItBody => isIt
      ? 'Bibbia Riveduta 1927 (Giovanni Luzzi).\nPubblico dominio.'
      : 'Bibbia Riveduta 1927 (Giovanni Luzzi).\nDomínio público.';
}
