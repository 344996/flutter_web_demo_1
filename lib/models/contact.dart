class Contact {
  int? id;
  String name;
  String phone;
  String email;
  String note;
  String avatarColor; // 新增头像颜色字段
  bool isFavorite; // 新增收藏字段

  Contact({
    this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.note,
    this.avatarColor = 'blue', // 默认蓝色
    this.isFavorite = false, // 默认不收藏
  });

  // Convert Contact to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'note': note,
      'avatarColor': avatarColor,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }

  // Create Contact from Map (from database)
  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      email: map['email'],
      note: map['note'],
      avatarColor: map['avatarColor'] ?? 'blue',
      isFavorite: (map['isFavorite'] ?? 0) == 1,
    );
  }

  @override
  String toString() {
    return 'Contact{id: $id, name: $name, phone: $phone, email: $email, note: $note, avatarColor: $avatarColor, isFavorite: $isFavorite}';
  }
}
