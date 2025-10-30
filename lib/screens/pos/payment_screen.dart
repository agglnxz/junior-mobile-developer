import 'package:flutter/material.dart';
import 'package:pos_app/database/database_helper.dart';
import 'package:pos_app/models/user_model.dart';
import 'package:pos_app/screens/pos/waiting_approval_screen.dart';
import 'package:geolocator/geolocator.dart';

class PaymentScreen extends StatefulWidget {
  final Map<int, int> cart;
  final int totalAmount;
  final User user;

  const PaymentScreen({
    super.key,
    required this.cart,
    required this.totalAmount,
    required this.user,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String? _locationText;
  bool _isLoading = false;

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Layanan lokasi tidak aktif')),
      );
      setState(() => _isLoading = false);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Izin lokasi ditolak')),
        );
        setState(() => _isLoading = false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izin lokasi ditolak permanen')),
      );
      setState(() => _isLoading = false);
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      _locationText =
          'Lat: ${position.latitude}, Long: ${position.longitude}';
      _isLoading = false;
    });
  }

  Future<void> _processPayment(BuildContext context) async {
    if (_locationText == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan ambil lokasi terlebih dahulu')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final newTransactionId = await DatabaseHelper.instance.createTransaction(
      widget.cart,
      widget.totalAmount,
      _locationText!, // gunakan lokasi yang sudah diambil
      widget.user.id!, 
    );

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transaksi dikirim, menunggu persetujuan admin.'),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            WaitingApprovalScreen(transactionId: newTransactionId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Konfirmasi Pembayaran'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(50),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Total yang harus dibayar:',
              style: TextStyle(fontSize: 20, color: Colors.grey,),
            ),
            const SizedBox(height: 10),
            Text(
              'Rp ${widget.totalAmount}',
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Color(0xFF121A1C),
              ),
            ),
            const SizedBox(height: 50),
         // --- Tombol 1: Ambil Lokasi (Styled) ---
            SizedBox(
              height: 50, // <-- Tetapkan tinggi yang konsisten
              child: OutlinedButton.icon(
                // Tombol dimatikan jika sedang loading
                onPressed: _isLoading ? null : _getCurrentLocation, 
                icon: const Icon(Icons.location_on_outlined),
                label: Text(
                  _isLoading && _locationText == null // Hanya tampilkan 'Mengambil' saat proses
                      ? 'Mengambil lokasi...'
                      : 'Ambil Lokasi Saat Ini'
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Color(0xFF5B2413),
                  side: BorderSide(color: Color(0xFF5B2413), width: 1.5),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold
                  )
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _locationText ?? 'Lokasi belum diambil',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : () {
                      _processPayment(context);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF5B2413),
                foregroundColor:Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'Selesaikan Pembayaran',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
