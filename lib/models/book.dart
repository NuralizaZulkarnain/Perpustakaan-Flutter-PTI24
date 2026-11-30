class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final bool isAvailable;
  final String? imageUrl;
  final String? borrowDate;
  final String? returnDate;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.isAvailable,
    this.imageUrl,
    this.borrowDate,
    this.returnDate,
  });
}