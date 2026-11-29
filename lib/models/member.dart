class Member {
  String id;
  String name;
  String email;
  String phone;
  List<String> borrowedBooks;

  Member({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.borrowedBooks = const [],
  });
}