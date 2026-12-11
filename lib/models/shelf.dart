class Book {
  const Book({
    required this.workId,
    required this.title,
    required this.authors,
    this.year,
    this.coverId,
  });

  factory Book.fromJson(Map<String, dynamic> json) => Book(
    workId: (json['key'] as String).split('/').last,
    title: json['title'] as String,
    authors: (json['author_name'] as List? ?? const [])
        .whereType<String>()
        .toList(),
    year: json['first_publish_year'] as int?,
    coverId: json['cover_i'] as int?,
  );

  final String workId;
  final String title;
  final List<String> authors;
  final int? year;
  final int? coverId;
}

class Movie {
  const Movie({
    required this.imdbId,
    required this.title,
    this.year,
    this.poster,
  });

  factory Movie.fromJson(Map<String, dynamic> json) => Movie(
    imdbId: json['imdbID'] as String,
    title: json['Title'] as String,
    year: omdbText(json['Year']),
    poster: omdbText(json['Poster']),
  );

  final String imdbId;
  final String title;
  final String? year;
  final String? poster;
}

String? omdbText(Object? value) =>
    value is String && value.isNotEmpty && value != 'N/A' ? value : null;

enum PickKind { book, movie }

class Pick {
  const Pick({
    required this.title,
    required this.kind,
    required this.externalId,
    required this.note,
  });

  factory Pick.fromJson(Map<String, dynamic> json) => Pick(
    title: json['title'] as String,
    kind: PickKind.values.byName(json['kind'] as String),
    externalId: (json['externalId'] as String).trim(),
    note: json['note'] as String,
  );

  final String title;
  final PickKind kind;
  final String externalId;
  final String note;
}

class PickDetails {
  const PickDetails({
    required this.title,
    required this.summary,
    this.image,
    this.year,
  });

  final String title;
  final String summary;
  final String? image;
  final String? year;
}
