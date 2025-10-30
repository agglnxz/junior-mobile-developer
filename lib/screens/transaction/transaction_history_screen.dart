import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos_app/database/database_helper.dart';
import 'package:pos_app/models/transaction_model.dart';
import 'package:pos_app/models/user_model.dart';
import 'package:pos_app/screens/pos/receipt_screen.dart';



class TransactionHistoryScreen extends StatefulWidget {
  final User user;
  const TransactionHistoryScreen({super.key, required this.user});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  late Future<List<Transaction>> _transactionsFuture;

  @override
  void initState() {
    super.initState();
    _transactionsFuture = DatabaseHelper.instance.getTransactionsByUserId(widget.user.id!);
  }

  // helper widget untuk status
  Widget _buildStatusChip(String status) {
    Color color;
    String text = status.toUpperCase();
    switch (status) {
      case 'approved':
        color = Colors.green;
        text = 'DISETUJUI';
        break;
      case 'rejected':
        color = Colors.red;
        text = 'DITOLAK';
        break;
      default: // 'pending'
        color = Colors.orange;
        text = 'PENDING';
    }
    return Chip(
      label: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
      ),
      backgroundColor: color,
      padding: const EdgeInsets.all(0),
      labelPadding: const EdgeInsets.symmetric(horizontal: 8.0),
      visualDensity: VisualDensity.compact,
    );
  }

  void _showTransactionDetails(Transaction transaction) async {
    // jika status 'approved' langsung ke struk
    if (transaction.status == 'approved' ){
      Navigator.push(
        context,
      MaterialPageRoute(
        builder:(context) =>
        ReceiptScreen(transactionId: transaction.id!),
         ),
      ); 
      return;
    }
final details =
        await DatabaseHelper.instance.getTransactionDetails(transaction.id!);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Detail Transaksi #${transaction.id}'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column( // Ubah ke Column
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Status: ${transaction.status.toUpperCase()}', style: TextStyle(
                fontWeight: FontWeight.bold,
                color: transaction.status == 'rejected' ? Colors.red : Colors.orange
              )),
              const Divider(height: 20),
              Flexible( // Buat ListView flexible
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: details.length,
                  itemBuilder: (context, index) {
                    final detail = details[index];
                    return ListTile(
                      title: Text(detail.productName),
                      subtitle: Text(
                          '${detail.quantity} x Rp. ${detail.priceAtTransaction}'),
                      trailing: Text(
                          'Rp. ${detail.quantity * detail.priceAtTransaction}'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi Anda')),
      body: FutureBuilder<List<Transaction>>(
        future: _transactionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada riwayat transaksi.'));
          }
          final transactions = snapshot.data!;
          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final transaction = transactions[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  isThreeLine: true, 
                  title: Text('Transaksi #${transaction.id}'),
                  subtitle: Column( 
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(DateFormat('dd MMMM yyyy, HH:mm')
                          .format(transaction.transactionDate)),
                      const SizedBox(height: 4),
                      _buildStatusChip(transaction.status), 
                    ],
                  ),
                  trailing: Text('Rp. ${transaction.totalAmount}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)), // Font size diubah
                  onTap: () => _showTransactionDetails(transaction),
                  leading: transaction.status == 'approved'
                  ? const Icon(Icons.receipt_long, color: Colors.blue)
                  : const Icon(Icons.shopping_basket_outlined),
                ),
              );
            },
          );
        },
      ),
    );
  }
}