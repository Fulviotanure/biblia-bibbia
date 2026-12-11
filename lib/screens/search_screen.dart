import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../models/bible_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class SearchScreen extends StatefulWidget {
  final AppState state;

  const SearchScreen({super.key, required this.state});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  String? _testamentFilter; // null = all, 'OT', 'NT'
  bool _searching = false;
  List<SearchHit> _results = const [];
  String _lastQuery = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 280), () {
      _runSearch(value);
    });
  }

  Future<void> _runSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) {
      if (!mounted) return;
      setState(() {
        _lastQuery = trimmed;
        _results = const [];
        _searching = false;
      });
      return;
    }

    setState(() {
      _searching = true;
      _lastQuery = trimmed;
    });

    final hits = await widget.state.repository.search(
      trimmed,
      testamentFilter: _testamentFilter,
      maxResults: 80,
    );

    if (!mounted || _lastQuery != trimmed) return;
    setState(() {
      _results = hits;
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    final s = widget.state.strings;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onQueryChanged,
          style: TextStyle(color: c.ink, fontSize: 15.5),
          decoration: InputDecoration(
            hintText: s.searchHint,
            hintStyle: TextStyle(color: c.mutedInk, fontSize: 15),
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: Icon(Icons.clear_rounded, color: c.mutedInk),
              onPressed: () {
                _controller.clear();
                _runSearch('');
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.divider)),
            ),
            child: Row(
              children: [
                _SearchFilterChip(
                  label: s.searchAllBible,
                  selected: _testamentFilter == null,
                  onTap: () {
                    setState(() => _testamentFilter = null);
                    _runSearch(_controller.text);
                  },
                ),
                const SizedBox(width: 8),
                _SearchFilterChip(
                  label: s.searchOld,
                  selected: _testamentFilter == 'OT',
                  onTap: () {
                    setState(() => _testamentFilter = 'OT');
                    _runSearch(_controller.text);
                  },
                ),
                const SizedBox(width: 8),
                _SearchFilterChip(
                  label: s.searchNew,
                  selected: _testamentFilter == 'NT',
                  onTap: () {
                    setState(() => _testamentFilter = 'NT');
                    _runSearch(_controller.text);
                  },
                ),
                const Spacer(),
                if (_results.isNotEmpty)
                  Text(
                    '${_results.length}${_results.length == 80 ? '+' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.mutedInk,
                    ),
                  ),
              ],
            ),
          ),
          if (_searching) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: _buildBody(c, s),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ParolaColors c, AppStrings s) {
    if (_lastQuery.length < 2) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_rounded, size: 40, color: c.mutedInk),
              const SizedBox(height: 14),
              Text(
                s.searchEmptyTitle,
                style: AppTheme.editorialTitle(c, fontSize: 20),
              ),
              const SizedBox(height: 6),
              Text(
                s.searchEmptyBody,
                textAlign: TextAlign.center,
                style:
                    TextStyle(fontSize: 13.5, color: c.secondaryInk, height: 1.5),
              ),
            ],
          ),
        ),
      );
    }

    if (!_searching && _results.isEmpty) {
      return Center(
        child: Text(
          s.searchNoResults(_lastQuery),
          style: TextStyle(color: c.secondaryInk, fontSize: 14),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _results.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final hit = _results[index];
            final book = widget.state.repository.findBookSync(hit.bookId);
            final title = book != null
                ? (s.isIt
                    ? '${book.nameIt} ${hit.chapter}:${hit.verse} · ${book.namePt}'
                    : '${book.namePt} ${hit.chapter}:${hit.verse} · ${book.nameIt}')
                : '${hit.bookId} ${hit.chapter}:${hit.verse}';

            final primaryText = s.isIt ? hit.it : hit.pt;
            final secondaryText = s.isIt ? hit.pt : hit.it;

            return InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                widget.state.openChapter(
                  hit.bookId,
                  hit.chapter,
                  highlightVerse: hit.verse,
                );
                Navigator.of(context).pop();
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.divider),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: c.accent,
                            ),
                          ),
                        ),
                        if (hit.matchedInPt && hit.matchedInIt)
                          const _LangTag(label: 'PT + IT')
                        else if (hit.matchedInIt)
                          const _LangTag(label: 'IT')
                        else
                          const _LangTag(label: 'PT'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      primaryText,
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 15,
                        height: 1.5,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      secondaryText,
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontStyle: FontStyle.italic,
                        fontSize: 13.5,
                        height: 1.45,
                        color: c.secondaryInk,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SearchFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SearchFilterChip({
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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.accent : c.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : c.secondaryInk,
          ),
        ),
      ),
    );
  }
}

class _LangTag extends StatelessWidget {
  final String label;

  const _LangTag({required this.label});

  @override
  Widget build(BuildContext context) {
    final c = context.parolaColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: c.mutedInk,
        ),
      ),
    );
  }
}
