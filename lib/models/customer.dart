class Customer {
  final String? id;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String address;
  final List<String> preferences;
  final int loyaltyPoints;
  final DateTime? createdAt;
  final bool isActive;

  Customer({
    this.id,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    this.preferences = const [],
    this.loyaltyPoints = 0,
    this.createdAt,
    this.isActive = true,
  });

  // Chuyển từ Firestore document sang Customer object
  factory Customer.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Customer(
      id: documentId,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      address: data['address'] ?? '',
      preferences: List<String>.from(data['preferences'] ?? []),
      loyaltyPoints: data['loyaltyPoints'] ?? 0,
      createdAt: data['createdAt']?.toDate(),
      isActive: data['isActive'] ?? true,
    );
  }

  // Chuyển từ Customer object sang Map để lưu vào Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'address': address,
      'preferences': preferences,
      'loyaltyPoints': loyaltyPoints,
      'isActive': isActive,
    };
  }

  // Copy with method để tạo bản sao với một số field thay đổi
  Customer copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? address,
    List<String>? preferences,
    int? loyaltyPoints,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Customer(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      preferences: preferences ?? this.preferences,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }
}
