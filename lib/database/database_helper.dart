import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:pos_app/models/product_model.dart';
import 'package:pos_app/models/transaction_model.dart' as model;
import 'package:pos_app/models/user_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Jangan hapus database setiap kali dijalankan
      //await deleteDatabase(path);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // Table Users
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fullname TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        email TEXT NOT NULL,
        password TEXT NOT NULL,
        role TEXT DEFAULT 'user'
      )
    ''');

    // Tambahkan admin default
    await db.insert('users', {
      'fullname': 'Administrator',
      'username': 'admin',
      'email': 'admin@posapp.com',
      'password': 'admin123',
      'role': 'admin',
    });

    // Table Products
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        type TEXT NOT NULL
      )
    ''');

    // Table Transactions
    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        totalAmount INTEGER NOT NULL,
        transactionDate TEXT NOT NULL,
        location TEXT,
        status TEXT DEFAULT 'pending',
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');

    // Table Transaction Details
    await db.execute('''
      CREATE TABLE transaction_details(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transactionId INTEGER NOT NULL,
        productId INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        priceAtTransaction INTEGER NOT NULL,
        FOREIGN KEY (transactionId) REFERENCES transactions (id) ON DELETE CASCADE,
        FOREIGN KEY (productId) REFERENCES products (id)
      )
    ''');
  }

  // ================= USER OPERATIONS =================

  Future<User?> login(String username, String password) async {
    final db = await instance.database;
    final res = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<int> register(User user) async {
    final db = await instance.database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUserById(int id) async {
    final db = await instance.database;
    final res = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<User?> getUserByUsername(String username) async {
    final db = await instance.database;
    final res = await db.query('users', where: 'username = ?', whereArgs: [username]);
    if (res.isNotEmpty) return User.fromMap(res.first);
    return null;
  }

  Future<int> updateUser(User user) async {
    final db = await instance.database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // ================= PRODUCT OPERATIONS =================

  Future<int> createProduct(Product product) async {
    final db = await instance.database;
    return await db.insert('products', product.toMap());
  }

  Future<List<Product>> getProducts() async {
    final db = await instance.database;
    final result = await db.query('products', orderBy: 'type, name');
    return result.map((json) => Product.fromMap(json)).toList();
  }

  Future<Product> getProductById(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'products',
      columns: ['id', 'name', 'price', 'type'],
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) return Product.fromMap(maps.first);
    throw Exception('Product ID $id not found');
  }

  Future<int> updateProduct(Product product) async {
    final db = await instance.database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return await db.delete(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================= TRANSACTION OPERATIONS =================

  Future<int> createTransaction(
      Map<int, int> cart, int totalAmount, String location, int userId )async {
    final db = await instance.database;
    return await db.transaction((txn) async {
      final transactionId = await txn.insert('transactions', {
        'userId' : userId,
        'totalAmount': totalAmount,
        'transactionDate': DateTime.now().toIso8601String(),
        'location': location,
        'status': 'pending',
      });

      for (var entry in cart.entries) {
        final productId = entry.key;
        final quantity = entry.value;

        final productData = await txn.query(
          'products',
          columns: ['price'],
          where: 'id = ?',
          whereArgs: [productId],
        );

        final price = productData.first['price'] as int;

        await txn.insert('transaction_details', {
          'transactionId': transactionId,
          'productId': productId,
          'quantity': quantity,
          'priceAtTransaction': price,
        });
      }
      return transactionId;
    });
  }
  // Ini untuk Riwayat Transaksi USER
  Future<List<model.Transaction>> getTransactionsByUserId(int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'transactions',
      where: 'userId = ?', // <-- FILTER BERDASARKAN USER ID
      whereArgs: [userId],
      orderBy: 'transactionDate DESC',
    );
    return result.map((json) => model.Transaction.fromMap(json)).toList();
  }

  // Future<List<model.Transaction>> getTransactions() async {
  //   final db = await instance.database;
  //   final result = await db.query('transactions', orderBy: 'transactionDate DESC');
  //   return result.map((json) => model.Transaction.fromMap(json)).toList();
  // }

  Future<List<model.TransactionDetail>> getTransactionDetails(int transactionId) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT td.quantity, td.priceAtTransaction, p.name 
      FROM transaction_details td
      JOIN products p ON td.productId = p.id
      WHERE td.transactionId = ?
    ''', [transactionId]);
    return result.map((json) => model.TransactionDetail.fromMap(json)).toList();
  }

  Future<model.Transaction?> getTransactionById(int id) async {
    final db = await instance.database;
    final result = await db.query('transactions', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return model.Transaction.fromMap(result.first);
    return null;
  }
  // list transaksi admin
  Future<List<model.Transaction>> getAllTransactions() async {
    final db = await instance.database;
    final result = await db.query('transactions');
    return result.map((map) => model.Transaction.fromMap(map)).toList();
  }

  Future<int> updateTransactionStatus(int id, String newStatus) async {
    final db = await instance.database;
    return await db.update(
      'transactions',
      {'status': newStatus},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<model.Transaction?> getLatestTransactionByUserId(int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'transactions',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'transactionDate DESC',
      limit: 1, // Hanya ambil 1 yang paling baru
    );
    if (result.isNotEmpty) {
      return model.Transaction.fromMap(result.first);
    }
    return null; // Kembalikan null jika tidak ada transaksi
  }

  
}
