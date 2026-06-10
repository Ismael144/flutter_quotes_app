class Quote {
  final id;
  final content;
  final author;

  Quote({required this.id, required this.content, required this.author});

  // Convert Raw JSON into from the API into a Raw Object
  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id'].toString(),
      content: json['quote'],
      author: json['author'],
    );
  }
}
