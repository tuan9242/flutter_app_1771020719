import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'customers';

  // Thêm khách hàng mới
  Future<String> addCustomer({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String address,
    List<String> preferences = const [],
    int loyaltyPoints = 0,
  }) async {
    try {
      final docRef = await _firestore.collection(collectionName).add({
        'email': email,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'address': address,
        'preferences': preferences,
        'loyaltyPoints': loyaltyPoints,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Lỗi khi thêm khách hàng: $e');
    }
  }

  // Lấy danh sách tất cả khách hàng
  Stream<QuerySnapshot> getCustomers() {
    return _firestore
        .collection(collectionName)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Lấy khách hàng theo ID
  Future<DocumentSnapshot> getCustomerById(String customerId) async {
    return await _firestore.collection(collectionName).doc(customerId).get();
  }

  // Cập nhật thông tin khách hàng
  Future<void> updateCustomer(String customerId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(collectionName).doc(customerId).update(data);
    } catch (e) {
      throw Exception('Lỗi khi cập nhật khách hàng: $e');
    }
  }

  // Xóa khách hàng
  Future<void> deleteCustomer(String customerId) async {
    try {
      await _firestore.collection(collectionName).doc(customerId).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa khách hàng: $e');
    }
  }

  // Tăng điểm tích lũy
  Future<void> addLoyaltyPoints(String customerId, int points) async {
    try {
      await _firestore.collection(collectionName).doc(customerId).update({
        'loyaltyPoints': FieldValue.increment(points),
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật điểm: $e');
    }
  }

  // Tìm kiếm khách hàng theo email
  Future<QuerySnapshot> searchByEmail(String email) async {
    return await _firestore
        .collection(collectionName)
        .where('email', isEqualTo: email)
        .get();
  }

  // Lấy khách hàng đang hoạt động
  Stream<QuerySnapshot> getActiveCustomers() {
    return _firestore
        .collection(collectionName)
        .where('isActive', isEqualTo: true)
        .snapshots();
  }

  // Vô hiệu hóa khách hàng
  Future<void> deactivateCustomer(String customerId) async {
    try {
      await _firestore.collection(collectionName).doc(customerId).update({
        'isActive': false,
      });
    } catch (e) {
      throw Exception('Lỗi khi vô hiệu hóa khách hàng: $e');
    }
  }
}
