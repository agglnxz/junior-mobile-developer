import 'package:flutter/material.dart';
import 'package:pos_app/models/user_model.dart';
import 'package:pos_app/screens/auth/login_screen.dart';
import 'package:pos_app/screens/pos/pos_screen.dart';
import 'package:pos_app/screens/product/product_management_screen.dart';
import 'package:pos_app/screens/transaction/transaction_history_screen.dart';
import 'package:pos_app/screens/profile/profile_screen.dart';
import 'package:pos_app/screens/transaction/list_transaction_screen.dart';
import 'package:pos_app/models/transaction_model.dart' as model; // IMPORT MODEL
import 'package:pos_app/database/database_helper.dart'; // IMPORT DB HELPER

class HomeScreen extends StatefulWidget {
  final User user;
  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late User _currentUser;

  // --- PALET WARNA BARU ANDA ---
  final Color colorBrown = const Color(0xFF5B2413);
  final Color colorBlack = const Color(0xFF121A1C);
  final Color colorGray = const Color(0xFF6C6C6C);
  final Color colorWhite = const Color(0xFFFFFFFF);
  // ------------------------------

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _dashboard(context),
      TransactionHistoryScreen(user: _currentUser),
      ProfileScreen(user: _currentUser),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          indicatorColor: colorBrown.withOpacity(0.1), // Indikator dari warna primer
          labelTextStyle: MaterialStateProperty.all(
            TextStyle(fontWeight: FontWeight.w600, color: colorBrown),
          ),
          iconTheme: MaterialStateProperty.resolveWith((states) {
            if (states.contains(MaterialState.selected)) {
              return IconThemeData(color: colorBrown); // Ikon terpilih
            }
            return IconThemeData(color: colorGray); // Ikon tidak terpilih
          }),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onItemTapped,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Transactions'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => PosScreen(user: _currentUser)));
        },
        backgroundColor: colorBrown, // Warna FAB
        foregroundColor: colorWhite,
        child: const Icon(Icons.add_shopping_cart),
      ),
    );
  }

  // --- WIDGET DASHBOARD (DESAIN ULANG TOTAL) ---

  Widget _dashboard(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Breadly Dashboard',
            style: TextStyle(color: colorWhite, fontWeight: FontWeight.bold)),
        backgroundColor: colorBrown, // Gunakan warna primer
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: colorWhite),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Kartu Selamat Datang
          _buildWelcomeCard(_currentUser.fullname),
          const SizedBox(height: 20),

          // --- Tampilan untuk USER ---
          if (_currentUser.role == 'user') ...[
            // Kartu Aksi Utama
            _buildPrimaryActionCard(
              context,
              icon: Icons.shopping_cart_outlined,
              label: 'Pesan Sekarang',
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => PosScreen(user: _currentUser)));
              },
            ),
            const SizedBox(height: 16),
            // Kartu Info "Pintar"
            _buildLatestTransactionCard(context),
            const SizedBox(height: 16),
            // Kartu Shortcut Profil
            _buildShortcutCard(
              context,
              icon: Icons.person_search_outlined,
              label: 'Profil Saya',
              onTap: () {
                _onItemTapped(2); // Pindah ke tab Profil
              },
            ),
          ],

          // --- Tampilan untuk ADMIN ---
          if (_currentUser.role == 'admin') ...[
            _buildPrimaryActionCard(
              context,
              icon: Icons.checklist_rtl,
              label: 'Approve Transaksi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TransactionListAdminScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildShortcutCard(
              context,
              icon: Icons.inventory_2_outlined,
              label: 'Manajemen Produk',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProductManagementScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildShortcutCard(
              context,
              icon: Icons.person_search_outlined,
              label: 'Profil Admin',
              onTap: () {
                _onItemTapped(2); // Pindah ke tab Profil
              },
            ),
          ],
        ],
      ),
    );
  }

  // --- WIDGET HELPER BARU DENGAN PALET WARNA ANDA ---

  /// Kartu #1: Kartu Selamat Datang
  Widget _buildWelcomeCard(String name) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: colorWhite,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Selamat Datang,',
                style: TextStyle(fontSize: 18, color: colorGray)),
            Text(
              name,
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colorBrown), // Warna Primer
            ),
            const SizedBox(height: 8),
            Text('Siap memesan roti favoritmu hari ini?',
                style: TextStyle(fontSize: 14, color: colorGray)),
          ],
        ),
      ),
    );
  }

  /// Kartu #2: Kartu Aksi Utama (Besar & Berwarna)
  Widget _buildPrimaryActionCard(BuildContext context,
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: colorBrown, // Warna Primer
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Row(
            children: [
              Icon(icon, size: 40, color: colorWhite), // Teks/Ikon Putih
              const SizedBox(width: 16),
              Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: colorWhite)), // Teks Putih
              ),
              Icon(Icons.arrow_forward_ios, color: colorWhite, size: 16), // Ikon Putih
            ],
          ),
        ),
      ),
    );
  }

  /// Kartu #3: Kartu Info Pesanan Terakhir (Menggunakan FutureBuilder)
  Widget _buildLatestTransactionCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: colorWhite,
      child: InkWell(
        onTap: () {
          _onItemTapped(1); // Pindah ke tab Riwayat Transaksi
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: FutureBuilder<model.Transaction?>(
            future: DatabaseHelper.instance
                .getLatestTransactionByUserId(_currentUser.id!),
            builder: (context, snapshot) {
              String statusText = 'Memuat status...';
              IconData statusIcon = Icons.hourglass_empty;
              Color iconColor = colorGray; // Default Abu-abu

              if (snapshot.connectionState == ConnectionState.done) {
                if (snapshot.hasData && snapshot.data != null) {
                  final tx = snapshot.data!;
                  statusText = 'ID #${tx.id}: ${tx.status.toUpperCase()}';
                  // Warna semantik (Hijau, Merah, Oranye) tetap dipertahankan
                  // karena ini bukan bagian dari tema, melainkan status
                  switch (tx.status) {
                    case 'approved':
                      statusIcon = Icons.check_circle;
                      iconColor = Colors.green;
                      break;
                    case 'rejected':
                      statusIcon = Icons.cancel;
                      iconColor = Colors.red;
                      break;
                    default: // 'pending'
                      statusIcon = Icons.hourglass_top_rounded;
                      iconColor = Colors.orange;
                  }
                } else {
                  statusText = 'Belum ada riwayat pesanan.';
                  statusIcon = Icons.receipt_long_outlined;
                  iconColor = colorGray; // Abu-abu jika kosong
                }
              }

              return Row(
                children: [
                  Icon(statusIcon, color: iconColor, size: 30),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pesanan Terakhir',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: colorBlack)), // Teks Hitam
                        Text(statusText,
                            style: TextStyle(fontSize: 12, color: colorGray)), // Teks Abu-abu
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 14, color: colorGray), // Ikon Abu-abu
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Kartu #4: Kartu Shortcut (Mirip _buildDashboardCard lama tapi lebih rapi)
  Widget _buildShortcutCard(BuildContext context,
      {required IconData icon,
      required String label,
      required VoidCallback onTap}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: colorWhite,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        leading: Icon(icon, color: colorBrown, size: 30), // Ikon Primer
        title: Text(label,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: colorBlack)), // Teks Hitam
        trailing: Icon(Icons.arrow_forward_ios, size: 14, color: colorGray), // Ikon Abu-abu
      ),
    );
  } 
}