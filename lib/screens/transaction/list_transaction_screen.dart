import 'package:flutter/material.dart';
import 'package:pos_app/database/database_helper.dart';
import 'package:pos_app/models/transaction_model.dart';

class TransactionListAdminScreen extends StatefulWidget {
  const TransactionListAdminScreen({super.key});

  @override
  State<TransactionListAdminScreen> createState() =>
      _TransactionListAdminScreenState();
}

class _TransactionListAdminScreenState
    extends State<TransactionListAdminScreen> {
  late Future<List<Transaction>> _transactionsFuture;

  @override
  void initState() {
    super.initState();
    _transactionsFuture = DatabaseHelper.instance.getAllTransactions();
  }

  Future<void> _refreshTransactions() async {
    setState(() {
      _transactionsFuture = DatabaseHelper.instance.getAllTransactions();
    });
  }

  Future<void> _updateStatus(int id, String newStatus) async {
    await DatabaseHelper.instance.updateTransactionStatus(id, newStatus);
    _refreshTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Transaksi')),
      body: FutureBuilder<List<Transaction>>(
        future: _transactionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada transaksi.'));
          }

          final transactions = snapshot.data!;

          return RefreshIndicator(
            onRefresh: _refreshTransactions,
            child: ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final tx = transactions[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(
                      'Total: Rp ${tx.totalAmount}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tanggal: ${tx.transactionDate.toLocal()}'),
                        Text(
                          'Lokasi: ${tx.location}', 
                          style: const TextStyle(fontSize: 12),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                       Text(
                            'Status: ${tx.status == 'approved' ? '✔️ Diterima' : tx.status == 'pending' ? 'Pending' : '❌ Ditolak'}'),
                      ],
                    ),
                    trailing: tx.status == 'pending'
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.check_circle,
                                    color: Colors.green),
                                onPressed: () => _updateStatus(tx.id!, 'approved'),
                              ),
                              IconButton(
                                icon: const Icon(Icons.cancel,
                                    color: Colors.red),
                                onPressed: () => _updateStatus(tx.id!, 'rejected'),
                              ),
                            ],
                          )
                        : Text(
                            tx.status.toUpperCase(),
                            style: TextStyle(
                              color: tx.status == 'approved'
                                  ? Colors.green
                                  : tx.status == 'rejected'
                                      ? Colors.red
                                      : Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
