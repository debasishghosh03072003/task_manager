/// Represents a motivational quote fetched from the Quotable API.
class QuoteModel {
  final String content;
  final String author;
  final String? id;

  const QuoteModel({
    required this.content,
    required this.author,
    this.id,
  });

  /// Creates a [QuoteModel] from a JSON map returned by the API.
  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    return QuoteModel(
      id: json['_id'] as String?,
      content: json['content'] as String? ?? '',
      author: json['author'] as String? ?? 'Unknown',
    );
  }

  /// Returns a default/fallback quote when the API is unavailable.
  factory QuoteModel.fallback() {
    return const QuoteModel(
      content:
          'The secret of getting ahead is getting started.',
      author: 'Mark Twain',
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'content': content,
        'author': author,
      };

  @override
  String toString() => '"$content" — $author';
}
