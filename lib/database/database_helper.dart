import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user_profile.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();



  // SAVE ORDER
  Future<void> saveOrder(Order order) async {
    final db = await database;

    await db.transaction((txn) async {

      // Insert main order
      final orderId = await txn.insert(
        'orders',
        order.toMap(),
      );

      // Insert products belonging to this order
      for (var item in order.items) {
        await txn.insert(
          'order_items',
          {
            'orderId': orderId,
            'productId': item['productId'],
            'title': item['title'],
            'price': item['price'],
            'image': item['image'],
            'quantity': item['quantity'],
          },
        );
      }
    });
  }

  // GET ALL ORDERS
  Future<List<Order>> getOrders() async {
    final db = await database;

    final orderData = await db.query(
      'orders',
      orderBy: 'id DESC',
    );

    List<Order> orders = [];

    for (var order in orderData) {

      final items = await db.query(
        'order_items',
        where: 'orderId = ?',
        whereArgs: [order['id']],
      );

      orders.add(
        Order.fromMap(
          order,
          items,
        ),
      );
    }

    return orders;
  }

  Future<void> _createOrderTables(Database db) async {

    await db.execute('''
    CREATE TABLE orders(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      orderDate TEXT,
      totalAmount REAL,
      totalQuantity INTEGER,
      paymentMethod TEXT,
      phone TEXT
    )
  ''');

    await db.execute('''
    CREATE TABLE order_items(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      orderId INTEGER,
      productId INTEGER,
      title TEXT,
      price REAL,
      image TEXT,
      quantity INTEGER,
      FOREIGN KEY(orderId) REFERENCES orders(id)
    )
  ''');
  }

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('green_shop.db');

    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();

    final pathName = join(dbPath, fileName);

    return await openDatabase(
      pathName,
      version: 1,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createOrderTables(db);
        }
      },
    );

  }

  Future<void> _createDB(
      Database db, int version) async {
    await _createOrderTables(db);

    // Products table
    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY,
        title TEXT,
        price REAL,
        description TEXT,
        category TEXT,
        image TEXT,
        rating REAL,
        ratingCount INTEGER
      )
    ''');

    // Cart table
    await db.execute('''
      CREATE TABLE cart(
        id INTEGER PRIMARY KEY,
        productId INTEGER UNIQUE,
        title TEXT,
        price REAL,
        image TEXT,
        quantity INTEGER
      )
    ''');

    // Profile table
    await db.execute('''
      CREATE TABLE profile(
        id INTEGER PRIMARY KEY,
        name TEXT,
        email TEXT,
        phone TEXT,
        address TEXT,
        imagePath TEXT
      )
    ''');

  }

  // ---------------- PRODUCTS ----------------

  Future<void> insertProducts(List<Product> products) async {
    final db = await database;

    final batch = db.batch();

    for (var product in products) {
      batch.insert(
        'products',
        product.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Product>> getProducts() async {
    final db = await database;

    final result = await db.query('products');

    return result.map((e) => Product.fromMap(e)).toList();
  }

  // ---------------- CART ----------------

  Future<void> addToCart(Product product) async {
    final db = await database;

    final existing = await db.query(
      'cart',
      where: 'productId = ?',
      whereArgs: [product.id],
    );

    if (existing.isNotEmpty) {
      await db.rawUpdate(
        '''
        UPDATE cart
        SET quantity = quantity + 1
        WHERE productId = ?
        ''',
        [product.id],
      );
    } else {
      await db.insert('cart', {
        'productId': product.id,
        'title': product.title,
        'price': product.price,
        'image': product.image,
        'quantity': 1,
      });
    }
  }

  Future<List<Map<String, dynamic>>> getCart() async {
    final db = await database;

    return await db.query('cart');
  }

  Future<void> updateQuantity(
      int productId, int quantity) async {
    final db = await database;

    await db.update(
      'cart',
      {'quantity': quantity},
      where: 'productId = ?',
      whereArgs: [productId],
    );
  }

  Future<void> deleteCartItem(int productId) async {
    final db = await database;

    await db.delete(
      'cart',
      where: 'productId = ?',
      whereArgs: [productId],
    );
  }

  Future<void> clearCart() async {
    final db = await database;

    await db.delete('cart');
  }

  // ---------------- PROFILE ----------------

  Future<void> saveProfile(UserProfile profile) async {
    final db = await database;

    await db.insert(
      'profile',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserProfile?> getProfile() async {
    final db = await database;

    final result = await db.query('profile', limit: 1);

    if (result.isEmpty) return null;

    return UserProfile.fromMap(result.first);
  }
}
