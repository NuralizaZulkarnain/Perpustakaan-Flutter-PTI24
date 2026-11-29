import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../models/book.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  String _selectedTab = 'Dipinjam';
  String _filterCategory = 'Semua';
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Peminjaman'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<LibraryProvider>(
        builder: (context, provider, child) {
          final activeBorrowings = provider.getBorrowedBooks();
          final completedBorrowings = provider.getCompletedBorrowingsAsBooks();
          
          List<Book> filtered;
          if (_selectedTab == 'Dipinjam') {
            filtered = activeBorrowings;
          } else {
            filtered = completedBorrowings;
          }
          
          // Filter berdasarkan kategori
          if (_filterCategory != 'Semua') {
            filtered = filtered.where((book) => book.category == _filterCategory).toList();
          }
          
          return Column(
            children: [
              _buildTabButtons(),
              if (filtered.isNotEmpty) _buildFilterChips(provider),
              Expanded(
                child: filtered.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (_, index) => _buildHistoryCard(
                          context,
                          filtered[index],
                          provider,
                          _selectedTab == 'Dipinjam',
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
  
  Widget _buildTabButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: _buildTabButton('Dipinjam')),
          const SizedBox(width: 12),
          Expanded(child: _buildTabButton('Selesai')),
        ],
      ),
    );
  }
  
  Widget _buildTabButton(String title) {
    final isSelected = _selectedTab == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = title;
          _filterCategory = 'Semua';
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2E7D32) : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF2E7D32).withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildFilterChips(LibraryProvider provider) {
    final categories = provider.getAllCategories();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 40,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = _filterCategory == category;
            
            return FilterChip(
              label: Text(category),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _filterCategory = selected ? category : 'Semua';
                });
              },
              backgroundColor: Colors.grey.shade200,
              selectedColor: const Color(0xFF2E7D32).withOpacity(0.2),
              checkmarkColor: const Color(0xFF2E7D32),
              labelStyle: TextStyle(
                color: isSelected ? const Color(0xFF2E7D32) : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            );
          },
        ),
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            _selectedTab == 'Dipinjam'
                ? 'Tidak ada buku yang sedang dipinjam'
                : 'Belum ada riwayat peminjaman',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _selectedTab == 'Dipinjam'
                ? 'Silakan pinjam buku dari halaman beranda'
                : 'Buku yang sudah dikembalikan akan muncul di sini',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
  
  Widget _buildHistoryCard(BuildContext context, Book book, LibraryProvider provider, bool isActive) {
    final isOverdue = _isOverdue(book.returnDate ?? '') && isActive;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showBookDetail(context, book),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isOverdue
                          ? Colors.red.shade100
                          : isActive
                              ? Colors.orange.shade100
                              : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isOverdue
                          ? Icons.warning
                          : isActive
                              ? Icons.menu_book
                              : Icons.check_circle,
                      color: isOverdue
                          ? Colors.red
                          : isActive
                              ? Colors.orange
                              : Colors.green,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book.author,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Chip(
                    label: Text(isActive ? 'Dipinjam' : 'Selesai'),
                    backgroundColor: isActive
                        ? (isOverdue ? Colors.red.shade100 : Colors.orange.shade100)
                        : Colors.green.shade100,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isActive
                          ? (isOverdue ? Colors.red : Colors.orange)
                          : Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tanggal Pinjam',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book.borrowDate ?? '-',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward, size: 16, color: Colors.grey),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          isActive ? 'Batas Kembali' : 'Tanggal Kembali',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book.returnDate ?? '-',
                          style: TextStyle(
                            fontSize: 13,
                            color: isOverdue ? Colors.red : Colors.black87,
                            fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (isOverdue && isActive) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _getFineMessage(book.returnDate ?? ''),
                          style: const TextStyle(color: Colors.red, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (isActive)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: () => _showReturnDialog(context, book, provider),
                      icon: const Icon(Icons.undo, size: 18),
                      label: const Text('Kembalikan Buku'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  
  void _showBookDetail(BuildContext context, Book book) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          book.title,
          style: const TextStyle(fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Penulis', book.author),
            const SizedBox(height: 8),
            _buildDetailRow('Kategori', book.category),
            const SizedBox(height: 8),
            _buildDetailRow('Tanggal Pinjam', book.borrowDate ?? '-'),
            const SizedBox(height: 8),
            _buildDetailRow('Batas Kembali', book.returnDate ?? '-'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ),
        Expanded(
          child: Text(value),
        ),
      ],
    );
  }
  
  void _showReturnDialog(BuildContext context, Book book, LibraryProvider provider) {
    final isOverdue = _isOverdue(book.returnDate ?? '');
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Pengembalian'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Buku: ${book.title}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Tanggal Pinjam: ${book.borrowDate ?? "-"}'),
            Text('Batas Kembali: ${book.returnDate ?? "-"}'),
            if (isOverdue) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _getFineMessage(book.returnDate ?? ''),
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final message = provider.returnBook(book.id);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(message),
                  backgroundColor: message.contains('Berhasil') ? Colors.green : Colors.red,
                ),
              );
              setState(() {});
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
            ),
            child: const Text('Konfirmasi Kembali'),
          ),
        ],
      ),
    );
  }
  
  bool _isOverdue(String returnDateStr) {
    if (returnDateStr.isEmpty) return false;
    try {
      final parts = returnDateStr.split(' ');
      if (parts.length < 3) return false;
      
      const months = [
        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      final day = int.parse(parts[0]);
      final month = months.indexOf(parts[1]) + 1;
      final year = int.parse(parts[2]);
      final returnDate = DateTime(year, month, day);
      return DateTime.now().isAfter(returnDate);
    } catch (_) {
      return false;
    }
  }
  
  String _getFineMessage(String returnDateStr) {
    if (returnDateStr.isEmpty) return 'Terlambat! Denda Rp 2.000/hari';
    
    try {
      final parts = returnDateStr.split(' ');
      const months = [
        'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
        'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
      ];
      final day = int.parse(parts[0]);
      final month = months.indexOf(parts[1]) + 1;
      final year = int.parse(parts[2]);
      final returnDate = DateTime(year, month, day);
      
      final daysLate = DateTime.now().difference(returnDate).inDays;
      final fine = daysLate * 2000;
      
      return 'Terlambat $daysLate hari! Denda Rp $fine';
    } catch (_) {
      return 'Terlambat! Denda Rp 2.000/hari';
    }
  }
}