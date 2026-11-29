import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../models/book.dart';

class PinjamScreen extends StatefulWidget {
  const PinjamScreen({super.key});

  @override
  State<PinjamScreen> createState() => _PinjamScreenState();
}

class _PinjamScreenState extends State<PinjamScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peminjaman Buku'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Consumer<LibraryProvider>(
        builder: (context, provider, child) {
          List<Book> books;
          
          if (_searchQuery.isNotEmpty) {
            books = provider.searchBooks(_searchQuery);
          } else {
            books = provider.getCurrentCategoryBooks();
          }
          
          final availableBooks = books.where((b) => b.isAvailable).toList();
          
          return Column(
            children: [
              _buildSearchBar(),
              _buildCategoryFilter(provider),
              Expanded(
                child: availableBooks.isEmpty
                    ? const Center(child: Text('Tidak ada buku yang tersedia'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(8), // DIPERKECIL LAGI
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8, // DIPERKECIL LAGI
                          mainAxisSpacing: 8, // DIPERKECIL LAGI
                          childAspectRatio: 0.50, // DIPERKECIL LAGI (lebih pendek)
                        ),
                        itemCount: availableBooks.length,
                        itemBuilder: (_, index) => _buildBookCard(context, availableBooks[index], provider),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(12), // DIPERKECIL
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Cari buku...',
          hintStyle: const TextStyle(fontSize: 12), // DIPERKECIL
          prefixIcon: const Icon(Icons.search, size: 18), // DIPERKECIL
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.grey.shade50,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // DIPERKECIL
        ),
      ),
    );
  }

  Widget _buildCategoryFilter(LibraryProvider provider) {
    final categories = provider.getAllCategories();
    final selectedCategory = provider.selectedCategory;
    
    return SizedBox(
      height: 35, // DIPERKECIL
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;
          
          return FilterChip(
            label: Text(category, style: const TextStyle(fontSize: 11)), // DIPERKECIL
            selected: isSelected,
            onSelected: (selected) {
              provider.setCategory(selected ? category : 'Semua');
            },
            backgroundColor: Colors.grey.shade200,
            selectedColor: const Color(0xFF2E7D32).withOpacity(0.2),
            checkmarkColor: const Color(0xFF2E7D32),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0), // DIPERKECIL
          );
        },
      ),
    );
  }

  Widget _buildBookCard(BuildContext context, Book book, LibraryProvider provider) {
    final canBorrow = provider.canBorrow();
    
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 1,
      child: InkWell(
        onTap: () => _showBorrowDialog(context, book, provider),
        borderRadius: BorderRadius.circular(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Buku - LEBIH KECIL
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                  child: Container(
                    height: 90, // DIPERKECIL LAGI (dari 110 jadi 90)
                    width: double.infinity,
                    color: _getCategoryColor(book.category).withOpacity(0.2),
                    child: book.imageUrl != null && book.imageUrl!.isNotEmpty
                        ? Image.network(
                            book.imageUrl!,
                            width: double.infinity,
                            height: 90,
                            fit: BoxFit.contain,
                            alignment: Alignment.center,
                            errorBuilder: (_, __, ___) => Center(
                              child: Icon(
                                Icons.book,
                                size: 30, // DIPERKECIL
                                color: _getCategoryColor(book.category),
                              ),
                            ),
                          )
                        : Center(
                            child: Icon(
                              Icons.book,
                              size: 30, // DIPERKECIL
                              color: _getCategoryColor(book.category),
                            ),
                          ),
                  ),
                ),
                if (!canBorrow && book.isAvailable)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'HABIS',
                        style: TextStyle(color: Colors.white, fontSize: 6, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            
            // Informasi Buku - LEBIH KECIL
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6), // DIPERKECIL
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 10, // DIPERKECIL
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.person_outline, size: 8, color: Colors.grey),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            book.author,
                            style: const TextStyle(fontSize: 8, color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(book.category).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getCategoryIcon(book.category),
                            size: 7,
                            color: _getCategoryColor(book.category),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            book.category,
                            style: TextStyle(
                              fontSize: 7,
                              color: _getCategoryColor(book.category),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: book.isAvailable ? Colors.green.withOpacity(0.15) : Colors.red.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            book.isAvailable ? Icons.check_circle : Icons.cancel,
                            size: 7,
                            color: book.isAvailable ? Colors.green : Colors.red,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            book.isAvailable ? 'Ada' : 'Pinjam',
                            style: TextStyle(
                              fontSize: 7,
                              color: book.isAvailable ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'SD': return Colors.blue;
      case 'SMP': return Colors.green;
      case 'SMA': return Colors.orange;
      case 'Novel': return Colors.purple;
      case 'Anime': return Colors.red;
      default: return Colors.grey;
    }
  }
  
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'SD': return Icons.school;
      case 'SMP': return Icons.school;
      case 'SMA': return Icons.school;
      case 'Novel': return Icons.book;
      case 'Anime': return Icons.animation;
      default: return Icons.category;
    }
  }

  void _showBorrowDialog(BuildContext context, Book book, LibraryProvider provider) {
    if (!provider.canBorrow()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kuota penuh! Maksimal 3 buku'), backgroundColor: Colors.red),
      );
      return;
    }
    
    final now = DateTime.now();
    final returnDate = now.add(const Duration(days: 7));
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Peminjaman', style: TextStyle(fontSize: 16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      width: 40,
                      height: 50,
                      color: _getCategoryColor(book.category).withOpacity(0.2),
                      child: book.imageUrl != null && book.imageUrl!.isNotEmpty
                          ? Image.network(
                              book.imageUrl!,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.book,
                                size: 20,
                                color: _getCategoryColor(book.category),
                              ),
                            )
                          : Icon(
                              Icons.book,
                              size: 20,
                              color: _getCategoryColor(book.category),
                            ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(book.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        Text(book.author, style: const TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 6),
              const Text('Detail Peminjaman:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
              const SizedBox(height: 6),
              Text('📅 Pinjam: ${_formatDate(now)}', style: const TextStyle(fontSize: 10)),
              Text('📅 Kembali: ${_formatDate(returnDate)}', style: const TextStyle(fontSize: 10)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning, size: 12, color: Colors.orange),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '⚠️ Denda Rp 2.000/hari',
                        style: TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal', style: TextStyle(fontSize: 12)),
          ),
          ElevatedButton(
            onPressed: () {
              final message = provider.borrowBook(book.id);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(message), backgroundColor: Colors.green),
              );
              setState(() {});
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 251, 252, 251)),
            child: const Text('Pinjam', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}