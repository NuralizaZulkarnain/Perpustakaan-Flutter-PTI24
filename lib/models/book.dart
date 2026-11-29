class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  bool isAvailable;
  String? borrowDate;
  String? returnDate;
  String? imageUrl;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.isAvailable,
    this.borrowDate,
    this.returnDate,
    this.imageUrl,
  });
}