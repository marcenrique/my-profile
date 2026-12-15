import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/shelf_api.dart';
import '../models/shelf.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});

  static const _books = OpenLibraryApi();
  static const _movies = OmdbApi(omdbKey);

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('My Shelf'),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'My Picks'),
            Tab(text: 'Books'),
            Tab(text: 'Movies'),
          ],
        ),
      ),
      body: TabBarView(
        children: [
          const _MyPicks(
            source: SanityPickSource(sanityProjectId, dataset: sanityDataset),
          ),
          _SearchTab<Book>(
            hint: 'Search books',
            icon: Icons.menu_book_outlined,
            search: _books.search,
            item: (book) => _SearchItem(
              id: book.workId,
              title: book.title,
              subtitle: [
                if (book.authors.isNotEmpty) book.authors.first,
                if (book.year != null) book.year.toString(),
              ].join(' · '),
              image: openLibraryCover(book.coverId),
            ),
          ),
          if (omdbKey.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Restart the app with --dart-define=OMDB_KEY=your-key to search movies.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            _SearchTab<Movie>(
              hint: 'Search movies',
              icon: Icons.movie_outlined,
              search: _movies.search,
              item: (movie) => _SearchItem(
                id: movie.imdbId,
                title: movie.title,
                subtitle: movie.year ?? '',
                image: movie.poster,
              ),
            ),
        ],
      ),
    ),
  );
}

class _SearchItem {
  const _SearchItem({
    required this.id,
    required this.title,
    required this.subtitle,
    this.image,
  });

  final String id;
  final String title;
  final String subtitle;
  final String? image;
}

class _SearchTab<T> extends StatefulWidget {
  const _SearchTab({
    required this.hint,
    required this.icon,
    required this.search,
    required this.item,
  });

  final String hint;
  final IconData icon;
  final Future<List<T>> Function(String) search;
  final _SearchItem Function(T) item;

  @override
  State<_SearchTab<T>> createState() => _SearchTabState<T>();
}

class _SearchTabState<T> extends State<_SearchTab<T>>
    with AutomaticKeepAliveClientMixin {
  Timer? _debounce;
  Future<List<T>>? _results;

  @override
  bool get wantKeepAlive => true;

  void _onChanged(String text) {
    _debounce?.cancel();
    final query = text.trim();
    setState(() => _results = null);
    if (query.length < 3) return;
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final request = widget.search(query);
      setState(() {
        _results = request;
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _copyId(String id) async {
    await Clipboard.setData(ClipboardData(text: id));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Copied $id')));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: _onChanged,
            decoration: InputDecoration(
              labelText: widget.hint,
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<T>>(
            future: _results,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.none) {
                return const Center(
                  child: Text('Enter at least 3 characters.'),
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _errorText(snapshot.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              final results = snapshot.requireData;
              if (results.isEmpty) {
                return const Center(child: Text('Nothing found'));
              }
              return ListView.separated(
                itemCount: results.length,
                padding: const EdgeInsets.only(bottom: 16),
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = widget.item(results[index]);
                  return ListTile(
                    leading: _Artwork(url: item.image, icon: widget.icon),
                    title: Text(item.title),
                    subtitle: item.subtitle.isEmpty
                        ? null
                        : Text(item.subtitle),
                    trailing: IconButton(
                      tooltip: 'Copy ID',
                      icon: const Icon(Icons.copy_outlined),
                      onPressed: () => _copyId(item.id),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MyPicks extends StatefulWidget {
  const _MyPicks({required this.source});

  final PickSource source;

  @override
  State<_MyPicks> createState() => _MyPicksState();
}

class _MyPicksState extends State<_MyPicks> with AutomaticKeepAliveClientMixin {
  late Future<List<Pick>> _picks;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _picks = widget.source.fetchPicks();
  }

  Future<void> _refresh() async {
    final request = widget.source.fetchPicks();
    setState(() {
      _picks = request;
    });
    try {
      await request;
    } catch (_) {
      // FutureBuilder displays the error while the refresh indicator finishes.
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: FutureBuilder<List<Pick>>(
        future: _picks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _pickStatus(const CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return _pickStatus(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_errorText(snapshot.error), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _refresh,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          final picks = snapshot.requireData;
          if (picks.isEmpty) {
            return _pickStatus(const Text('No published picks yet.'));
          }
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: picks.length,
            padding: const EdgeInsets.symmetric(vertical: 8),
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final pick = picks[index];
              return ListTile(
                leading: Icon(_pickIcon(pick.kind)),
                title: Text(pick.title),
                subtitle: Text(pick.note),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => PickDetailScreen(pick: pick),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _pickStatus(Widget child) => CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    slivers: [
      SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: child),
        ),
      ),
    ],
  );
}

class PickDetailScreen extends StatefulWidget {
  const PickDetailScreen({super.key, required this.pick});

  final Pick pick;

  @override
  State<PickDetailScreen> createState() => _PickDetailScreenState();
}

class _PickDetailScreenState extends State<PickDetailScreen> {
  late Future<PickDetails> _details;

  @override
  void initState() {
    super.initState();
    _details = _loadDetails();
  }

  Future<PickDetails> _loadDetails() async => switch (widget.pick.kind) {
    PickKind.book => const OpenLibraryApi().details(widget.pick.externalId),
    PickKind.movie => const OmdbApi(omdbKey).details(widget.pick.externalId),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.pick.title)),
    body: FutureBuilder<PickDetails>(
      future: _details,
      builder: (context, snapshot) {
        final theme = Theme.of(context);
        final details = snapshot.data;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: _Artwork(
                url: details?.image,
                icon: _pickIcon(widget.pick.kind),
                width: 144,
                height: 208,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              details?.title ?? widget.pick.title,
              style: theme.textTheme.headlineSmall,
            ),
            if (details?.year case final String year) Text(year),
            const SizedBox(height: 16),
            Text('My recommendation', style: theme.textTheme.titleMedium),
            Text(widget.pick.note),
            const SizedBox(height: 16),
            Text('Summary', style: theme.textTheme.titleMedium),
            if (snapshot.connectionState == ConnectionState.waiting)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              )
            else if (snapshot.hasError) ...[
              Text(_errorText(snapshot.error)),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                  onPressed: () {
                    final request = _loadDetails();
                    setState(() {
                      _details = request;
                    });
                  },
                  child: const Text('Retry'),
                ),
              ),
            ] else
              Text(details!.summary),
          ],
        );
      },
    ),
  );
}

class _Artwork extends StatelessWidget {
  const _Artwork({
    required this.url,
    required this.icon,
    this.width = 40,
    this.height = 52,
  });

  final String? url;
  final IconData icon;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(child: Icon(icon, size: width / 2)),
    );
    final source = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: width,
        height: height,
        child: source == null
            ? placeholder
            : Image.network(
                source,
                fit: BoxFit.contain,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

IconData _pickIcon(PickKind kind) => switch (kind) {
  PickKind.book => Icons.menu_book_outlined,
  PickKind.movie => Icons.movie_outlined,
};

String _errorText(Object? error) => switch (error) {
  ApiException(:final message) => message,
  _ => 'The service returned unexpected data.',
};
