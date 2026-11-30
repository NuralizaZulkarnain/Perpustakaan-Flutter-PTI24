import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../models/book.dart';
import '../models/user.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _selectedIndex = 0;
  
  final List<Widget> _screens = [
    const DashboardAdmin(),
    const ManageBooksAdmin(),
    const ManageUsersAdmin(),
    const ManageBorrowingsAdmin(),
  ];
  
  final List<String> _titles = [
    'Dashboard Admin',
    'Kelola Buku',
    'Kelola Pengguna',
    'Kelola Peminjaman',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data berhasil dimuat ulang'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 1),
                ),
              );
            },
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              final provider = Provider.of<LibraryProvider>(context, listen: false);
              provider.logout();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: const Color(0xFF2E7D32),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Buku',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Pengguna',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: 'Peminjaman',
          ),
        ],
      ),
    );
  }
}

// ==================== DASHBOARD ADMIN ====================
class DashboardAdmin extends StatelessWidget {
  const DashboardAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    
    final totalBooks = provider.books.length;
    final availableBooks = provider.books.where((b) => b.isAvailable).length;
    final borrowedBooks = provider.getAllBorrowedBooks().length;
    final categories = provider.getAllCategories().length;
    final totalUsers = provider.getTotalUsers();
    final activeUsers = provider.getActiveUsers();
    final totalBorrowings = provider.getAllCompletedBorrowingsAsBooks().length + borrowedBooks;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.admin_panel_settings, color: Colors.white, size: 28),
                    SizedBox(width: 12),
                    Text(
                      'Selamat Datang, Admin!',
                      style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Email: ${provider.currentMemberEmail}',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Kelola perpustakaan dengan mudah dan cepat',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Statistik Perpustakaan',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _buildStatCard('Total Buku', totalBooks.toString(), Icons.book, Colors.blue, 'Semua buku dalam sistem'),
              _buildStatCard('Buku Tersedia', availableBooks.toString(), Icons.check_circle, Colors.green, 'Buku yang bisa dipinjam'),
              _buildStatCard('Buku Dipinjam', borrowedBooks.toString(), Icons.menu_book, Colors.orange, 'Buku sedang dipinjam'),
              _buildStatCard('Kategori', categories.toString(), Icons.category, Colors.purple, 'Jenis kategori buku'),
              _buildStatCard('Total Pengguna', totalUsers.toString(), Icons.people, Colors.teal, 'Semua anggota terdaftar'),
              _buildStatCard('Pengguna Aktif', activeUsers.toString(), Icons.person, Colors.indigo, 'Akun aktif'),
              _buildStatCard('Total Peminjaman', totalBorrowings.toString(), Icons.swap_horiz, Colors.brown, 'Riwayat peminjaman'),
              _buildStatCard('Maks Pinjam', '3', Icons.lock, Colors.red, 'Maksimal buku dipinjam'),
            ],
          ),
          const SizedBox(height: 1),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue.shade50, Colors.blue.shade100],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Informasi Sistem', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                _buildInfoRow('Versi Aplikasi', '1.0.0'),
                _buildInfoRow('Platform', 'Flutter'),
                _buildInfoRow('Database', 'Local Storage'),
                _buildInfoRow('Developer', 'Smart Library Team'),
                _buildInfoRow('Last Update', DateTime.now().toString().split(' ')[0]),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
        ],
      ),
    );
  }
  
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

// ==================== KELOLA BUKU ADMIN ====================
class ManageBooksAdmin extends StatefulWidget {
  const ManageBooksAdmin({super.key});

  @override
  State<ManageBooksAdmin> createState() => _ManageBooksAdminState();
}

class _ManageBooksAdminState extends State<ManageBooksAdmin> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    
    List<Book> books = provider.books;
    if (_searchQuery.isNotEmpty) {
      books = books.where((b) => 
        b.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        b.author.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Cari buku...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () => _showAddEditBookDialog(context, null),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Buku'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: books.isEmpty
              ? const Center(child: Text('Tidak ada buku'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: books.length,
                  itemBuilder: (_, index) => _buildBookCard(context, books[index], provider),
                ),
        ),
      ],
    );
  }
  
  Widget _buildBookCard(BuildContext context, Book book, LibraryProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 60,
                height: 80,
                color: Colors.green.shade100,
                child: book.imageUrl != null && book.imageUrl!.isNotEmpty
                    ? Image.network(book.imageUrl!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.book, size: 40, color: Color(0xFF2E7D32)))
                    : const Icon(Icons.book, size: 40, color: Color(0xFF2E7D32)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(book.author, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Chip(label: Text(book.category), backgroundColor: Colors.orange.shade100),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: book.isAvailable ? Colors.green.shade100 : Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      book.isAvailable ? 'Tersedia' : 'Dipinjam',
                      style: TextStyle(fontSize: 10, color: book.isAvailable ? Colors.green : Colors.red),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showAddEditBookDialog(context, book)),
                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _showDeleteConfirmation(context, book, provider)),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  void _showAddEditBookDialog(BuildContext context, Book? book) {
    final isEditing = book != null;
    final titleController = TextEditingController(text: book?.title ?? '');
    final authorController = TextEditingController(text: book?.author ?? '');
    final imageUrlController = TextEditingController(text: book?.imageUrl ?? '');
    String selectedCategory = book?.category ?? 'SD';
    bool isAvailable = book?.isAvailable ?? true;
    final categories = ['SD', 'SMP', 'SMA', 'Novel', 'Anime', 'Teknologi'];
    
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(isEditing ? 'Edit Buku' : 'Tambah Buku'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Judul Buku')),
                const SizedBox(height: 12),
                TextField(controller: authorController, decoration: const InputDecoration(labelText: 'Penulis')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setDialogState(() => selectedCategory = v!),
                ),
                const SizedBox(height: 12),
                TextField(controller: imageUrlController, decoration: const InputDecoration(labelText: 'URL Gambar')),
                const SizedBox(height: 12),
                SwitchListTile(title: const Text('Tersedia'), value: isAvailable, onChanged: (v) => setDialogState(() => isAvailable = v)),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () {
                  final provider = Provider.of<LibraryProvider>(context, listen: false);
                  if (isEditing) {
                    provider.updateBook(Book(
                      id: book!.id, title: titleController.text, author: authorController.text,
                      category: selectedCategory, isAvailable: isAvailable,
                      imageUrl: imageUrlController.text.isNotEmpty ? imageUrlController.text : null,
                    ));
                  } else {
                    provider.addBook(Book(
                      id: provider.getNextBookId(), title: titleController.text, author: authorController.text,
                      category: selectedCategory, isAvailable: isAvailable,
                      imageUrl: imageUrlController.text.isNotEmpty ? imageUrlController.text : null,
                    ));
                  }
                  Navigator.pop(dialogContext);
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Buku berhasil ${isEditing ? "diupdate" : "ditambahkan"}'), backgroundColor: Colors.green));
                },
                child: Text(isEditing ? 'Update' : 'Tambah'),
              ),
            ],
          );
        },
      ),
    );
  }
  
  void _showDeleteConfirmation(BuildContext context, Book book, LibraryProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: Text('Hapus "${book.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              provider.removeBook(book.id);
              Navigator.pop(context);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Buku dihapus'), backgroundColor: Colors.green));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

// ==================== KELOLA PENGGUNA ADMIN ====================
class ManageUsersAdmin extends StatefulWidget {
  const ManageUsersAdmin({super.key});

  @override
  State<ManageUsersAdmin> createState() => _ManageUsersAdminState();
}

class _ManageUsersAdminState extends State<ManageUsersAdmin> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    List<User> users = provider.getAllUsersList();
    if (_searchQuery.isNotEmpty) {
      users = users.where((u) => u.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          u.email.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Cari pengguna...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
        ),
        Expanded(
          child: users.isEmpty
              ? const Center(child: Text('Tidak ada pengguna'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  itemBuilder: (_, index) => _buildUserCard(context, users[index], provider),
                ),
        ),
      ],
    );
  }

  Widget _buildUserCard(BuildContext context, User user, LibraryProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: Colors.green,
              child: Text(user.name[0].toUpperCase(), style: const TextStyle(fontSize: 20, color: Colors.white)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(user.email, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: user.isActive ? Colors.green.shade100 : Colors.red.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(user.isActive ? 'Aktif' : 'Nonaktif', style: TextStyle(fontSize: 10, color: user.isActive ? Colors.green : Colors.red)),
                  ),
                ],
              ),
            ),
            if (user.email != 'admin@smartlibrary.com')
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _showDeleteUserConfirmation(context, user, provider),
              ),
          ],
        ),
      ),
    );
  }

  void _showDeleteUserConfirmation(BuildContext context, User user, LibraryProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pengguna'),
        content: Text('Hapus "${user.name}"? Semua peminjaman akan dihapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              provider.removeUser(user.id);
              Navigator.pop(context);
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pengguna dihapus'), backgroundColor: Colors.green));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

// ==================== KELOLA PEMINJAMAN ADMIN ====================
class ManageBorrowingsAdmin extends StatelessWidget {
  const ManageBorrowingsAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    final activeBorrowings = provider.getAllBorrowedBooks();
    final completedBorrowings = provider.getAllCompletedBorrowingsAsBooks();
    
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const TabBar(
              indicator: BoxDecoration(
                color: Color(0xFF2E7D32),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12), bottom: Radius.circular(12)),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey,
              tabs: [
                Tab(text: 'Aktif', icon: Icon(Icons.menu_book)),
                Tab(text: 'Riwayat', icon: Icon(Icons.history)),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                activeBorrowings.isEmpty
                    ? const Center(child: Text('Tidak ada peminjaman aktif'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: activeBorrowings.length,
                        itemBuilder: (_, index) => _buildCard(activeBorrowings[index], true),
                      ),
                completedBorrowings.isEmpty
                    ? const Center(child: Text('Belum ada riwayat peminjaman'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: completedBorrowings.length,
                        itemBuilder: (_, index) => _buildCard(completedBorrowings[index], false),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildCard(Book book, bool isActive) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(isActive ? Icons.menu_book : Icons.check_circle, color: isActive ? Colors.orange : Colors.green, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(book.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(book.author, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      Chip(label: Text(book.category), backgroundColor: Colors.orange.shade100),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.orange.shade100 : Colors.green.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(isActive ? 'Dipinjam' : 'Selesai', style: TextStyle(color: isActive ? Colors.orange : Colors.green)),
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Expanded(child: Text('📅 Pinjam: ${book.borrowDate ?? "-"}', style: const TextStyle(fontSize: 12))),
                Expanded(child: Text('📅 ${isActive ? "Batas" : "Kembali"}: ${book.returnDate ?? "-"}', style: TextStyle(fontSize: 12, color: isActive ? Colors.orange : Colors.green))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}