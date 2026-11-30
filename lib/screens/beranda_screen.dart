import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../widgets/category_card.dart';
import '../widgets/book_card.dart';
import 'profile_screen.dart';
import '../models/book.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LibraryProvider>(context);
    final currentCategoryBooks = provider.searchBooks('').take(6).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => Future<void>.delayed(const Duration(seconds: 1)),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(provider),
              const SizedBox(height: 24),
              _buildBorrowStatus(provider),
              const SizedBox(height: 24),
              const Text('Kategori', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildCategoryList(context, provider),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Buku ${provider.selectedCategory == 'Semua' ? 'Semua' : provider.selectedCategory}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  if (provider.selectedCategory != 'Semua')
                    TextButton(
                      onPressed: () {
                        provider.setCategory('Semua');
                      },
                      child: const Text('Lihat Semua'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              ...currentCategoryBooks.map(
                (book) => BookCard(
                  book: book, 
                  onTap: () => _showBookDetail(context, book, provider),
                ),
              ).toList(),
              if (currentCategoryBooks.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('Tidak ada buku di kategori ini')),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(LibraryProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Selamat Datang,', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 4),
          Text(provider.currentMemberName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Ayo baca buku hari ini!', style: TextStyle(color: Colors.white, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildBorrowStatus(LibraryProvider provider) {
    final borrowedCount = provider.borrowedCount;
    final remainingSlots = provider.maxBorrowLimit - borrowedCount;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Status Peminjaman', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('$borrowedCount / ${provider.maxBorrowLimit} buku dipinjam'),
              const SizedBox(height: 4),
              Text(
                'Sisa kuota: $remainingSlots buku',
                style: TextStyle(color: remainingSlots > 0 ? Colors.green : Colors.red),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: borrowedCount >= provider.maxBorrowLimit ? Colors.red : Colors.green,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$remainingSlots',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryList(BuildContext context, LibraryProvider provider) {
    final categories = provider.getAllCategories();
    final selectedCategory = provider.selectedCategory;
    
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: categories.map((category) {
          Color categoryColor;
          IconData categoryIcon;
          
          switch (category) {
            case 'Semua':
              categoryColor = const Color(0xFF2E7D32);
              categoryIcon = Icons.apps;
              break;
            case 'SD':
              categoryColor = Colors.blue;
              categoryIcon = Icons.school;
              break;
            case 'SMP':
              categoryColor = Colors.green;
              categoryIcon = Icons.school;
              break;
            case 'SMA':
              categoryColor = Colors.orange;
              categoryIcon = Icons.school;
              break;
            case 'Novel':
              categoryColor = Colors.purple;
              categoryIcon = Icons.book;
              break;
            case 'Anime':
              categoryColor = Colors.red;
              categoryIcon = Icons.animation;
              break;
            default:
              categoryColor = Colors.grey;
              categoryIcon = Icons.category;
          }
          
          return GestureDetector(
            onTap: () {
              provider.setCategory(category);
            },
            child: Container(
              width: 80,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: selectedCategory == category 
                    ? categoryColor.withOpacity(0.2) 
                    : categoryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selectedCategory == category 
                      ? categoryColor 
                      : categoryColor.withOpacity(0.3),
                  width: selectedCategory == category ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(categoryIcon, color: categoryColor, size: 32),
                  const SizedBox(height: 8),
                  Text(
                    category, 
                    style: TextStyle(
                      color: categoryColor, 
                      fontWeight: selectedCategory == category 
                          ? FontWeight.bold 
                          : FontWeight.w600,
                    ),
                  ),
                  if (selectedCategory == category)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      width: 20,
                      height: 2,
                      color: categoryColor,
                    ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _showBookDetail(BuildContext context, Book book, LibraryProvider provider) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 150,
                  width: double.infinity,
                  color: Colors.green.shade100,
                  child: book.imageUrl != null && book.imageUrl!.isNotEmpty
                      ? Image.network(
                          book.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.book,
                            size: 60,
                            color: Color(0xFF2E7D32),
                          ),
                        )
                      : const Icon(
                          Icons.book,
                          size: 60,
                          color: Color(0xFF2E7D32),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                book.title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text('Penulis: ${book.author}'),
              Text('Kategori: ${book.category}'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: book.isAvailable ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Status: ${book.isAvailable ? "✓ Tersedia" : "✗ Dipinjam"}',
                  style: TextStyle(
                    color: book.isAvailable ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (!book.isAvailable && book.borrowDate != null) ...[
                const SizedBox(height: 8),
                Text('Dipinjam: ${book.borrowDate}', style: const TextStyle(fontSize: 12)),
                Text('Kembali: ${book.returnDate}', style: const TextStyle(fontSize: 12)),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Tutup'),
                  ),
                  if (book.isAvailable)
                    ElevatedButton(
                      onPressed: () {
                        final message = provider.borrowBook(book.id);
                        Navigator.pop(dialogContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(message),
                            backgroundColor: message.contains('Berhasil') ? Colors.green : Colors.red,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                      ),
                      child: const Text('Pinjam Buku'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}