import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/user.dart';

class LibraryProvider extends ChangeNotifier {
  // ==================== DATA USER ====================
  String _currentMemberName = 'Peserta';
  String _currentMemberEmail = '';
  String _currentMemberPassword = '';
  String _currentMemberRole = 'member';
  String _currentMemberPhone = '';
  String _currentMemberAddress = '';
  bool _isLoggedIn = false;
  
  final List<Map<String, String>> _registeredUsers = [];
  final List<User> _users = [];
  
  String get currentMemberName => _currentMemberName;
  String get currentMemberEmail => _currentMemberEmail;
  String get currentMemberPassword => _currentMemberPassword;
  String get currentMemberRole => _currentMemberRole;
  String get currentMemberPhone => _currentMemberPhone;
  String get currentMemberAddress => _currentMemberAddress;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _currentMemberRole == 'admin';

  // ==================== DATA BUKU ====================
  final List<Book> _books = [];
  String _selectedCategory = 'Semua';
  
  List<Book> get books => _books;
  String get selectedCategory => _selectedCategory;

  // ==================== PEMINJAMAN ====================
  final List<Book> _borrowedBooks = [];
  final List<Map<String, dynamic>> _completedBorrowings = [];
  final int _maxBorrowLimit = 3;
  
  List<Book> get borrowedBooks => _borrowedBooks;
  int get borrowedCount => _borrowedBooks.length;
  int get maxBorrowLimit => _maxBorrowLimit;
  List<Map<String, dynamic>> get completedBorrowings => _completedBorrowings;

  // ==================== KONSTRUKTOR ====================
  LibraryProvider() {
    _initializeBooks();
    _initializeSampleUsers();
    _initializeUsers();
  }

  // ==================== INISIALISASI ====================
  void _initializeSampleUsers() {
    _registeredUsers.addAll([
      {'name': 'User Test', 'email': 'user@example.com', 'password': 'password123', 'phone': '08123456789', 'address': 'Jl. Contoh No. 123'},
      {'name': 'John Doe', 'email': 'john@example.com', 'password': 'john123', 'phone': '08123456780', 'address': 'Jl. Merdeka No. 45'},
    ]);
  }

  void _initializeUsers() {
    for (var oldUser in _registeredUsers) {
      final existing = _users.any((u) => u.email == oldUser['email']);
      if (!existing) {
        _users.add(User(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: oldUser['name']!,
          email: oldUser['email']!,
          password: oldUser['password']!,
          isActive: true,
        ));
      }
    }
  }

  void _initializeBooks() {
    _books.addAll([
      // SD (10 Buku)
      Book(id: '1', title: 'Matematika SD 1', author: 'Prof. Sukino', category: 'SD', isAvailable: true),
      Book(id: '2', title: 'Matematika SD 2', author: 'Prof. Sukino', category: 'SD', isAvailable: true),
      Book(id: '3', title: 'Bahasa Indonesia SD', author: 'Dr. Sri Utami', category: 'SD', isAvailable: true),
      Book(id: '4', title: 'IPA SD', author: 'Dewi Sartika', category: 'SD', isAvailable: true),
      Book(id: '5', title: 'IPS SD', author: 'Dr. Sardiman', category: 'SD', isAvailable: true),
      Book(id: '6', title: 'PKn SD', author: 'Prof. Hamid', category: 'SD', isAvailable: true),
      Book(id: '7', title: 'Bahasa Inggris SD', author: 'Prof. Joko', category: 'SD', isAvailable: true),
      Book(id: '8', title: 'Seni Budaya SD', author: 'Dr. Tri Edy', category: 'SD', isAvailable: true),
      Book(id: '9', title: 'Penjaskes SD', author: 'Dr. Agus', category: 'SD', isAvailable: true),
      Book(id: '10', title: 'PAI SD', author: 'Prof. Quraish', category: 'SD', isAvailable: true),
      // SMP (10 Buku)
      Book(id: '11', title: 'Matematika SMP', author: 'Dr. M. Cholik', category: 'SMP', isAvailable: true),
      Book(id: '12', title: 'IPA SMP', author: 'Dewi Sartika', category: 'SMP', isAvailable: true),
      Book(id: '13', title: 'Bahasa Indonesia SMP', author: 'Dr. Sri Utami', category: 'SMP', isAvailable: true),
      Book(id: '14', title: 'Bahasa Inggris SMP', author: 'Prof. Joko', category: 'SMP', isAvailable: true),
      Book(id: '15', title: 'IPS SMP', author: 'Dr. Sardiman', category: 'SMP', isAvailable: true),
      Book(id: '16', title: 'PAI SMP', author: 'Prof. Quraish', category: 'SMP', isAvailable: true),
      Book(id: '17', title: 'Penjaskes SMP', author: 'Dr. Agus', category: 'SMP', isAvailable: true),
      Book(id: '18', title: 'Seni Budaya SMP', author: 'Dr. Tri Edy', category: 'SMP', isAvailable: true),
      Book(id: '19', title: 'Prakarya SMP', author: 'Dr. Dewi', category: 'SMP', isAvailable: true),
      Book(id: '20', title: 'Informatika SMP', author: 'Dr. Budi', category: 'SMP', isAvailable: true),
      // SMA (10 Buku)
      Book(id: '21', title: 'Matematika SMA', author: 'Prof. Sukino', category: 'SMA', isAvailable: true),
      Book(id: '22', title: 'Fisika SMA', author: 'Prof. Marthen', category: 'SMA', isAvailable: true),
      Book(id: '23', title: 'Kimia SMA', author: 'Dr. Michael', category: 'SMA', isAvailable: true),
      Book(id: '24', title: 'Biologi SMA', author: 'Prof. Diah', category: 'SMA', isAvailable: true),
      Book(id: '25', title: 'Bahasa Inggris SMA', author: 'Prof. Joko', category: 'SMA', isAvailable: true),
      Book(id: '26', title: 'Sejarah SMA', author: 'Dr. Sardiman', category: 'SMA', isAvailable: true),
      Book(id: '27', title: 'Ekonomi SMA', author: 'Prof. Alam', category: 'SMA', isAvailable: true),
      Book(id: '28', title: 'Geografi SMA', author: 'Dr. Eni', category: 'SMA', isAvailable: true),
      Book(id: '29', title: 'Sosiologi SMA', author: 'Prof. Kun', category: 'SMA', isAvailable: true),
      Book(id: '30', title: 'Pendidikan Pancasila', author: 'Prof. Kaelan', category: 'SMA', isAvailable: true),
      // Novel (5 Buku)
      Book(id: '31', title: 'Laskar Pelangi', author: 'Andrea Hirata', category: 'Novel', isAvailable: true),
      Book(id: '32', title: 'Bumi Manusia', author: 'Pramoedya', category: 'Novel', isAvailable: true),
      Book(id: '33', title: 'Negeri 5 Menara', author: 'A. Fuadi', category: 'Novel', isAvailable: true),
      Book(id: '34', title: 'Dilan 1990', author: 'Pidi Baiq', category: 'Novel', isAvailable: true),
      Book(id: '35', title: 'Pulang', author: 'Tere Liye', category: 'Novel', isAvailable: true),
      // Anime (5 Buku)
      Book(id: '36', title: 'Naruto Vol.1', author: 'Masashi Kishimoto', category: 'Anime', isAvailable: true),
      Book(id: '37', title: 'One Piece Vol.1', author: 'Eiichiro Oda', category: 'Anime', isAvailable: true),
      Book(id: '38', title: 'Attack on Titan', author: 'Hajime Isayama', category: 'Anime', isAvailable: true),
      Book(id: '39', title: 'Demon Slayer', author: 'Koyoharu', category: 'Anime', isAvailable: true),
      Book(id: '40', title: 'Jujutsu Kaisen', author: 'Gege Akutami', category: 'Anime', isAvailable: true),
    ]);
  }

  // ==================== MANAJEMEN USER ====================
  int getTotalUsers() => _users.length;
  int getActiveUsers() => _users.where((u) => u.isActive).length;
  List<User> getAllUsersList() => List.from(_users);
  
  void removeUser(String userId) {
    final user = _users.firstWhere(
      (u) => u.id == userId,
      orElse: () => User(id: '', name: '', email: '', password: '', isActive: false),
    );
    _users.removeWhere((u) => u.id == userId);
    _registeredUsers.removeWhere((u) => u['email'] == user.email);
    if (_currentMemberEmail == user.email) {
      logout();
    }
    notifyListeners();
  }
  
  String getNextUserId() {
    if (_users.isEmpty) return '1';
    final maxId = _users.fold<int>(0, (max, user) {
      final idNum = int.tryParse(user.id) ?? 0;
      return idNum > max ? idNum : max;
    });
    return (maxId + 1).toString();
  }

  // ==================== UPDATE PROFILE ====================
  void updateProfile(String newName, String newEmail, {String phone = '', String address = ''}) {
    _currentMemberName = newName;
    _currentMemberEmail = newEmail;
    _currentMemberPhone = phone;
    _currentMemberAddress = address;
    notifyListeners();
  }

  // ==================== CHANGE PASSWORD ====================
  bool changePassword(String oldPassword, String newPassword) {
    if (_currentMemberPassword == oldPassword) {
      _currentMemberPassword = newPassword;
      notifyListeners();
      return true;
    }
    return false;
  }

  // ==================== LOGIN REGISTER ====================
  bool loginUser(String email, String password) {
    if (email == 'admin@smartlibrary.com' && password == 'admin123') {
      _currentMemberName = 'Administrator';
      _currentMemberEmail = email;
      _currentMemberPassword = password;
      _currentMemberRole = 'admin';
      _isLoggedIn = true;
      notifyListeners();
      return true;
    }
    
    try {
      final user = _users.firstWhere((u) => u.email == email && u.password == password);
      _currentMemberName = user.name;
      _currentMemberEmail = email;
      _currentMemberPassword = password;
      _currentMemberRole = 'member';
      _isLoggedIn = true;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  bool registerUser(String name, String email, String password) {
    if (_registeredUsers.any((u) => u['email'] == email)) return false;
    
    _registeredUsers.add({
      'name': name,
      'email': email,
      'password': password,
      'phone': '',
      'address': '',
    });
    
    _users.add(User(
      id: getNextUserId(),
      name: name,
      email: email,
      password: password,
      isActive: true,
    ));
    
    _currentMemberName = name;
    _currentMemberEmail = email;
    _currentMemberPassword = password;
    _currentMemberRole = 'member';
    _isLoggedIn = true;
    
    notifyListeners();
    return true;
  }
  
  void loginAsAdmin() {
    _currentMemberName = 'Administrator';
    _currentMemberEmail = 'admin@smartlibrary.com';
    _currentMemberPassword = 'admin123';
    _currentMemberRole = 'admin';
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _currentMemberName = 'Peserta';
    _currentMemberEmail = '';
    _currentMemberPassword = '';
    _currentMemberRole = 'member';
    _currentMemberPhone = '';
    _currentMemberAddress = '';
    _isLoggedIn = false;
    _borrowedBooks.clear();
    notifyListeners();
  }

  // ==================== MANAJEMEN BUKU ====================
  void addBook(Book book) {
    _books.add(book);
    notifyListeners();
  }

  void removeBook(String bookId) {
    _books.removeWhere((book) => book.id == bookId);
    notifyListeners();
  }

  void updateBook(Book updatedBook) {
    final index = _books.indexWhere((book) => book.id == updatedBook.id);
    if (index != -1) {
      _books[index] = updatedBook;
      notifyListeners();
    }
  }

  String getNextBookId() {
    if (_books.isEmpty) return '1';
    final maxId = _books.fold<int>(0, (max, book) {
      final idNum = int.tryParse(book.id) ?? 0;
      return idNum > max ? idNum : max;
    });
    return (maxId + 1).toString();
  }

  // ==================== KATEGORI ====================
  List<String> getAllCategories() {
    return ['Semua', 'SD', 'SMP', 'SMA', 'Novel', 'Anime'];
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  List<Book> getCurrentCategoryBooks() {
    if (_selectedCategory == 'Semua') return _books;
    return _books.where((book) => book.category == _selectedCategory).toList();
  }

  List<Book> searchBooks(String query) {
    if (query.isEmpty) return getCurrentCategoryBooks();
    return getCurrentCategoryBooks().where((book) => 
      book.title.toLowerCase().contains(query.toLowerCase()) || 
      book.author.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }

  // ==================== PEMINJAMAN ====================
  bool canBorrow() => _borrowedBooks.length < _maxBorrowLimit;
  
  String borrowBook(String bookId) {
    if (!canBorrow()) return 'Kuota peminjaman penuh! Maksimal $_maxBorrowLimit buku';
    final bookIndex = _books.indexWhere((b) => b.id == bookId);
    if (bookIndex == -1) return 'Buku tidak ditemukan';
    if (!_books[bookIndex].isAvailable) return 'Buku sedang dipinjam';
    
    final now = DateTime.now();
    final returnDate = now.add(const Duration(days: 7));
    
    final borrowedBook = Book(
      id: _books[bookIndex].id,
      title: _books[bookIndex].title,
      author: _books[bookIndex].author,
      category: _books[bookIndex].category,
      isAvailable: false,
      borrowDate: _formatDate(now),
      returnDate: _formatDate(returnDate),
      imageUrl: _books[bookIndex].imageUrl,
    );
    
    _books[bookIndex] = borrowedBook;
    _borrowedBooks.add(borrowedBook);
    notifyListeners();
    return 'Berhasil meminjam buku';
  }
  
  String returnBook(String bookId) {
    final borrowedIndex = _borrowedBooks.indexWhere((b) => b.id == bookId);
    if (borrowedIndex == -1) return 'Buku tidak ditemukan';
    final bookIndex = _books.indexWhere((b) => b.id == bookId);
    if (bookIndex == -1) return 'Buku tidak ditemukan';
    
    final returnedBookData = _borrowedBooks[borrowedIndex];
    _completedBorrowings.add({
      'bookId': returnedBookData.id,
      'bookTitle': returnedBookData.title,
      'author': returnedBookData.author,
      'category': returnedBookData.category,
      'borrowDate': returnedBookData.borrowDate,
      'returnDate': returnedBookData.returnDate,
      'returnedAt': _formatDate(DateTime.now()),
    });
    
    _books[bookIndex] = Book(
      id: _books[bookIndex].id,
      title: _books[bookIndex].title,
      author: _books[bookIndex].author,
      category: _books[bookIndex].category,
      isAvailable: true,
      imageUrl: _books[bookIndex].imageUrl,
    );
    _borrowedBooks.removeAt(borrowedIndex);
    notifyListeners();
    return 'Buku berhasil dikembalikan';
  }
  
  List<Book> getBorrowedBooks() => List.from(_borrowedBooks);
  
  List<Book> getCompletedBorrowingsAsBooks() {
    return _completedBorrowings.map((item) {
      return Book(
        id: item['bookId'],
        title: item['bookTitle'],
        author: item['author'],
        category: item['category'],
        isAvailable: true,
        borrowDate: item['borrowDate'],
        returnDate: item['returnDate'],
      );
    }).toList();
  }
  
  String _formatDate(DateTime date) {
    const months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}