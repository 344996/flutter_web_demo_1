import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/contact.dart';
import 'memory_storage_helper.dart';

/// 统一的数据库助手，自动在Web和移动端之间切换
class UnifiedDatabaseHelper {
  static final UnifiedDatabaseHelper _instance = UnifiedDatabaseHelper._internal();
  static Database? _database;
  static final MemoryStorageHelper _memoryHelper = MemoryStorageHelper();

  UnifiedDatabaseHelper._internal();

  factory UnifiedDatabaseHelper() {
    return _instance;
  }

  // 检查是否为Web平台
  bool get isWeb => kIsWeb;

  Future<Database?> get database async {
    if (isWeb) {
      // Web平台使用内存存储，返回null
      return null;
    }
    
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'contacts.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE contacts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        note TEXT NOT NULL,
        avatarColor TEXT NOT NULL DEFAULT 'blue',
        isFavorite INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // Create - Insert a new contact
  Future<int> insertContact(Contact contact) async {
    if (isWeb) {
      return await _memoryHelper.insertContact(contact);
    }
    
    final db = await database;
    return await db!.insert('contacts', contact.toMap());
  }

  // Read - Get all contacts
  Future<List<Contact>> getAllContacts() async {
    if (isWeb) {
      return await _memoryHelper.getAllContacts();
    }
    
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query('contacts');

    return List.generate(maps.length, (i) {
      return Contact.fromMap(maps[i]);
    });
  }

  // Read - Get a single contact
  Future<Contact?> getContact(int id) async {
    if (isWeb) {
      return await _memoryHelper.getContact(id);
    }
    
    final db = await database;
    final List<Map<String, dynamic>> maps = await db!.query(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Contact.fromMap(maps.first);
    }
    return null;
  }

  // Update - Update an existing contact
  Future<int> updateContact(Contact contact) async {
    if (isWeb) {
      return await _memoryHelper.updateContact(contact);
    }
    
    final db = await database;
    return await db!.update(
      'contacts',
      contact.toMap(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  // Delete - Delete a contact
  Future<int> deleteContact(int id) async {
    if (isWeb) {
      return await _memoryHelper.deleteContact(id);
    }
    
    final db = await database;
    return await db!.delete(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Add demo data
  Future<void> addDemoData() async {
    if (isWeb) {
      await _memoryHelper.resetDemoData();
      return;
    }
    
    final contacts = await getAllContacts();
    if (contacts.isEmpty) {
      // Add demo contacts with colors
      await insertContact(Contact(
        name: 'Apple Store',
        phone: '+1 (800) 275-2273',
        email: 'support@apple.com',
        note: 'Apple Store customer service',
        avatarColor: 'red',
        isFavorite: true,
      ));
      
      await insertContact(Contact(
        name: 'John Appleseed',
        phone: '+1 (555) 766-4823',
        email: 'john.appleseed@icloud.com',
        note: 'Friend from Cupertino',
        avatarColor: 'blue',
        isFavorite: false,
      ));
      
      await insertContact(Contact(
        name: 'Kate Bell',
        phone: '+1 (555) 564-8583',
        email: 'kate-bell@mac.com',
        note: 'Designer at Apple',
        avatarColor: 'green',
        isFavorite: true,
      ));
      
      await insertContact(Contact(
        name: 'Craig Federighi',
        phone: '+1 (408) 996-1010',
        email: 'craig@apple.com',
        note: 'Senior VP Software Engineering',
        avatarColor: 'orange',
        isFavorite: false,
      ));
      
      await insertContact(Contact(
        name: 'Tim Cook',
        phone: '+1 (408) 996-1010',
        email: 'tcook@apple.com',
        note: 'CEO of Apple Inc.',
        avatarColor: 'purple',
        isFavorite: true,
      ));
    }
  }

  // Close - Close the database
  Future<void> close() async {
    if (isWeb) {
      await _memoryHelper.close();
      return;
    }
    
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
