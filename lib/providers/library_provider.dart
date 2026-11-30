import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/user.dart';

class LibraryProvider extends ChangeNotifier {
  // ==================== DATA USER ====================
  // Akun admin simulasi. Kata sandinya ikut terkirim ke browser, sehingga
  // BUKAN pengamanan nyata. Autentikasi asli memerlukan backend.
  final User _admin = User(
    id: 'admin',
    name: 'Administrator',
    email: 'admin@smartlibrary.com',
    password: 'admin123',
    role: 'admin',
  );

  // Satu-satunya sumber data akun anggota.
  final List<User> _users = [];
  int _lastUserId = 0;

  // null berarti belum login.
  User? _currentUser;

  String get currentMemberName => _currentUser?.name ?? 'Peserta';
  String get currentMemberEmail => _currentUser?.email ?? '';
  String get currentMemberRole => _currentUser?.role ?? 'member';
  String get currentMemberPhone => _currentUser?.phone ?? '';
  String get currentMemberAddress => _currentUser?.address ?? '';
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == 'admin';

  // ==================== DATA BUKU ====================
  final List<Book> _books = [];
  String _selectedCategory = 'Semua';
  
  List<Book> get books => _books;
  String get selectedCategory => _selectedCategory;

  // ==================== PEMINJAMAN ====================
  // Disimpan per ID pengguna, sehingga tidak hilang saat logout.
  final Map<String, List<Book>> _loans = {};
  final Map<String, List<Map<String, dynamic>>> _history = {};
  final int _maxBorrowLimit = 3;

  // Milik pengguna yang sedang login.
  List<Book> get borrowedBooks => List.unmodifiable(_loans[_currentUser?.id] ?? const <Book>[]);
  int get borrowedCount => borrowedBooks.length;
  int get maxBorrowLimit => _maxBorrowLimit;
  List<Map<String, dynamic>> get completedBorrowings =>
      List.unmodifiable(_history[_currentUser?.id] ?? const <Map<String, dynamic>>[]);

  // Milik semua pengguna (untuk halaman admin).
  List<Book> getAllBorrowedBooks() => _loans.values.expand((list) => list).toList();
  List<Book> getAllCompletedBorrowingsAsBooks() =>
      _toBooks(_history.values.expand((list) => list));

  // ==================== KONSTRUKTOR ====================
  LibraryProvider() {
    _initializeBooks();
    _initializeSampleUsers();
  }

  // ==================== INISIALISASI ====================
  void _initializeSampleUsers() {
    _addUser('User Test', 'user@example.com', 'password123', phone: '08123456789', address: 'Jl. Contoh No. 123');
    _addUser('John Doe', 'john@example.com', 'john123', phone: '08123456780', address: 'Jl. Merdeka No. 45');
  }

  User _addUser(String name, String email, String password, {String phone = '', String address = ''}) {
    final user = User(
      id: getNextUserId(),
      name: name,
      email: email,
      password: password,
      phone: phone,
      address: address,
    );
    _lastUserId++;
    _users.add(user);
    return user;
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
    if (!_users.any((u) => u.id == userId)) return;

    // Buku yang masih dipinjam akun ini dikembalikan ke rak.
    for (final loan in _loans.remove(userId) ?? const <Book>[]) {
      _markAvailable(loan.id);
    }
    _history.remove(userId);
    _users.removeWhere((u) => u.id == userId);
    if (_currentUser?.id == userId) _currentUser = null;
    notifyListeners();
  }

  // ID tidak pernah dipakai ulang, walaupun akun sudah dihapus.
  String getNextUserId() => '${_lastUserId + 1}';

  User? _findByEmail(String email) {
    for (final user in [_admin, ..._users]) {
      if (user.email == email) return user;
    }
    return null;
  }

  // ==================== UPDATE PROFILE ====================
  /// Mengembalikan pesan kesalahan, atau null jika berhasil.
  String? updateProfile(String newName, String newEmail, {String phone = '', String address = ''}) {
    final user = _currentUser;
    if (user == null) return 'Silakan login terlebih dahulu';
    if (newName.isEmpty) return 'Nama lengkap harus diisi!';
    if (!newEmail.contains('@')) return 'Email tidak valid!';
    final owner = _findByEmail(newEmail);
    if (owner != null && owner.id != user.id) return 'Email sudah terdaftar!';

    user.name = newName;
    user.email = newEmail;
    user.phone = phone;
    user.address = address;
    notifyListeners();
    return null;
  }

  // ==================== CHANGE PASSWORD ====================
  bool changePassword(String oldPassword, String newPassword) {
    final user = _currentUser;
    if (user == null || user.password != oldPassword) return false;
    user.password = newPassword;
    notifyListeners();
    return true;
  }

  // ==================== LOGIN REGISTER ====================
  bool loginUser(String email, String password) {
    final user = _findByEmail(email);
    if (user == null || user.password != password) return false;
    _currentUser = user;
    notifyListeners();
    return true;
  }

  /// Hanya berhasil untuk akun berperan admin.
  bool loginAsAdmin(String email, String password) {
    if (_findByEmail(email)?.role != 'admin') return false;
    return loginUser(email, password);
  }

  bool registerUser(String name, String email, String password) {
    if (_findByEmail(email) != null) return false;
    _currentUser = _addUser(name, email, password);
    notifyListeners();
    return true;
  }

  void logout() {
    // Data pinjaman tidak dihapus: tetap milik akun yang meminjam.
    _currentUser = null;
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
  bool canBorrow() => isLoggedIn && borrowedCount < _maxBorrowLimit;

  String borrowBook(String bookId) {
    final user = _currentUser;
    if (user == null) return 'Silakan login terlebih dahulu';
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
    _loans.putIfAbsent(user.id, () => []).add(borrowedBook);
    notifyListeners();
    return 'Berhasil meminjam buku';
  }

  String returnBook(String bookId) {
    final user = _currentUser;
    if (user == null) return 'Silakan login terlebih dahulu';
    final loans = _loans[user.id] ?? <Book>[];
    final borrowedIndex = loans.indexWhere((b) => b.id == bookId);
    if (borrowedIndex == -1) return 'Buku tidak ditemukan';
    if (!_books.any((b) => b.id == bookId)) return 'Buku tidak ditemukan';

    final returnedBookData = loans[borrowedIndex];
    _history.putIfAbsent(user.id, () => []).add({
      'bookId': returnedBookData.id,
      'bookTitle': returnedBookData.title,
      'author': returnedBookData.author,
      'category': returnedBookData.category,
      'borrowDate': returnedBookData.borrowDate,
      'returnDate': returnedBookData.returnDate,
      'returnedAt': _formatDate(DateTime.now()),
    });

    _markAvailable(bookId);
    loans.removeAt(borrowedIndex);
    notifyListeners();
    return 'Buku berhasil dikembalikan';
  }

  void _markAvailable(String bookId) {
    final index = _books.indexWhere((b) => b.id == bookId);
    if (index == -1) return;
    _books[index] = Book(
      id: _books[index].id,
      title: _books[index].title,
      author: _books[index].author,
      category: _books[index].category,
      isAvailable: true,
      imageUrl: _books[index].imageUrl,
    );
  }

  List<Book> getBorrowedBooks() => List.from(borrowedBooks);

  List<Book> getCompletedBorrowingsAsBooks() => _toBooks(completedBorrowings);

  List<Book> _toBooks(Iterable<Map<String, dynamic>> items) {
    return items.map((item) {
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