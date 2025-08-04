import '../models/contact.dart';

class MemoryStorageHelper {
  static final MemoryStorageHelper _instance = MemoryStorageHelper._internal();
  final List<Contact> _contacts = [];
  int _nextId = 1;

  MemoryStorageHelper._internal();

  factory MemoryStorageHelper() {
    return _instance;
  }

  // CRUD Operations

  // Create - Insert a new contact
  Future<int> insertContact(Contact contact) async {
    final newContact = Contact(
      id: _nextId++,
      name: contact.name,
      phone: contact.phone,
      email: contact.email,
      note: contact.note,
    );
    _contacts.add(newContact);
    return newContact.id!;
  }

  // Read - Get all contacts
  Future<List<Contact>> getAllContacts() async {
    return List.from(_contacts);
  }

  // Read - Get a specific contact by ID
  Future<Contact?> getContact(int id) async {
    try {
      return _contacts.firstWhere((contact) => contact.id == id);
    } catch (e) {
      return null;
    }
  }

  // Update - Update an existing contact
  Future<int> updateContact(Contact contact) async {
    final index = _contacts.indexWhere((c) => c.id == contact.id);
    if (index != -1) {
      _contacts[index] = contact;
      return 1;
    }
    return 0;
  }

  // Delete - Delete a contact
  Future<int> deleteContact(int id) async {
    final index = _contacts.indexWhere((c) => c.id == id);
    if (index != -1) {
      _contacts.removeAt(index);
      return 1;
    }
    return 0;
  }

  // Search contacts by name
  Future<List<Contact>> searchContacts(String query) async {
    final lowercaseQuery = query.toLowerCase();
    return _contacts.where((contact) {
      return contact.name.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Close (no-op for memory storage)
  Future<void> close() async {
    // Nothing to close for memory storage
  }

  // Add some demo data
  Future<void> addDemoData() async {
    if (_contacts.isEmpty) {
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
      
      await insertContact(Contact(
        name: 'liu',
        phone: '12222335555',
        email: 'liu@gmail.com',
        note: 'Flutter Developer',
        avatarColor: 'pink',
        isFavorite: false,
      ));
    }
  }

  // Reset and reload demo data with colors
  Future<void> resetDemoData() async {
    _contacts.clear();
    _nextId = 1;
    // Force re-add demo data even if not empty
    await _addFreshDemoData();
  }

  // Add fresh demo data with colors (always adds)
  Future<void> _addFreshDemoData() async {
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
    
    await insertContact(Contact(
      name: 'liu',
      phone: '12222335555',
      email: 'liu@gmail.com',
      note: 'Flutter Developer',
      avatarColor: 'pink',
      isFavorite: false,
    ));
  }
}
