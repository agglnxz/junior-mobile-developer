import 'package:flutter/material.dart';
import 'package:pos_app/database/database_helper.dart';
import 'package:pos_app/models/transaction_model.dart';

class WaitingApprovalScreen extends StatefulWidget {
  final int? transactionId;

  const WaitingApprovalScreen({super.key, this.transactionId});

  @override
  State<WaitingApprovalScreen> createState() => _WaitingApprovalScreenState();
}

class _WaitingApprovalScreenState extends State<WaitingApprovalScreen> {
  late Future<Transaction?> _transactionFuture;

  @override
  void initState() {
    super.initState();
    if (widget.transactionId != null) {
      _transactionFuture =
          DatabaseHelper.instance.getTransactionById(widget.transactionId!);
    } else {
      // Jika tidak ada ID, mungkin tampilkan pesan error atau transaksi pending terakhir?
      // Untuk saat ini, kita set null agar builder menampilkan "tidak ditemukan"
      // Ini akan diperbaiki di HomeScreen agar tidak mengarah ke sini tanpa ID
      _transactionFuture = Future.value(null);
    }
  }

  Future<void> _refreshStatus() async {
    if (widget.transactionId != null) {
      setState(() {
        _transactionFuture =
            DatabaseHelper.instance.getTransactionById(widget.transactionId!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Status Pesanan')),
      body: FutureBuilder<Transaction?>(
        future: _transactionFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Transaksi tidak ditemukan atau belum ada.'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    child: const Text('Kembali ke Beranda'),
                  ),
                ],
              ),
            );
          }

          final transaction = snapshot.data!;
          final status = transaction.status;

          return Padding(
            padding: const EdgeInsets.all(50),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  status == 'approved'
                      ? Icons.check_circle
                      : status == 'rejected'
                          ? Icons.cancel
                          : Icons.hourglass_empty,
                  size: 80,
                  color: status == 'approved'
                      ? Colors.green
                      : status == 'rejected'
                          ? Colors.red
                          : Colors.orange,
                ),
                const SizedBox(height: 20),
                Text(
                  'Status Transaksi: ${status.toUpperCase()}',
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 16),
                Text('Total Pembayaran: Rp ${transaction.totalAmount}'),
                const SizedBox(height: 30),
                
                // Hanya tampilkan refresh jika status masih pending
                if (status == 'pending')
                SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _refreshStatus,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Perbarui Status'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Color(0xFF5B2413),
                        side: BorderSide(color: Color(0xFF5B2413), width: 1.5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                
                // **PERUBAHAN:** Tombol ini sekarang di luar kondisi 'if approved'
                const SizedBox(height: 12),
                // Tombol Kembali ke Beranda
                _buildHomeButton(isApproved: status == 'approved'),
              ],
            ),
          );
        },
      ),
    );
  }
  Widget _buildHomeButton({bool isApproved = false}) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          Navigator.popUntil(context, (route) => route.isFirst);
        },
        style: ElevatedButton.styleFrom(
          // Gunakan warna hijau jika disetujui, jika tidak, pakai warna primer
          backgroundColor: isApproved ? Colors.green[600] : Color(0xFF5B2413),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        child: const Text(
          'Kembali ke Beranda',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}