class Quote {
  final int id;
  final String text;
  final String author;
  final String authorRole;
  final String category;

  const Quote({
    required this.id,
    required this.text,
    required this.author,
    required this.authorRole,
    required this.category,
  });

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
        id: json['id'] as int,
        text: json['text'] as String,
        author: json['author'] as String,
        authorRole: json['author_role'] as String,
        category: json['category'] as String,
      );
}
