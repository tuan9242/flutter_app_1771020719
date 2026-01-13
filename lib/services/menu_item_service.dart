import 'package:cloud_firestore/cloud_firestore.dart';

class MenuItemService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'menu_items';

  // Thêm món ăn mới
  Future<String> addMenuItem({
    required String name,
    required String description,
    required String category,
    required double price,
    String? imageUrl,
    List<String> ingredients = const [],
    bool isVegetarian = false,
    bool isSpicy = false,
    required int preparationTime,
    bool isAvailable = true,
    double rating = 0.0,
  }) async {
    try {
      final docRef = await _firestore.collection(collectionName).add({
        'name': name,
        'description': description,
        'category': category,
        'price': price,
        'imageUrl': imageUrl,
        'ingredients': ingredients,
        'isVegetarian': isVegetarian,
        'isSpicy': isSpicy,
        'preparationTime': preparationTime,
        'isAvailable': isAvailable,
        'rating': rating,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Lỗi khi thêm món ăn: $e');
    }
  }

  // Lấy danh sách tất cả món ăn
  Stream<QuerySnapshot> getMenuItems() {
    return _firestore
        .collection(collectionName)
        .orderBy('category')
        .snapshots();
  }

  // Lấy món ăn theo danh mục
  Stream<QuerySnapshot> getMenuItemsByCategory(String category) {
    return _firestore
        .collection(collectionName)
        .where('category', isEqualTo: category)
        .snapshots();
  }

  // Lấy món ăn có sẵn
  Stream<QuerySnapshot> getAvailableMenuItems() {
    return _firestore
        .collection(collectionName)
        .where('isAvailable', isEqualTo: true)
        .snapshots();
  }

  // Lấy món chay
  Stream<QuerySnapshot> getVegetarianItems() {
    return _firestore
        .collection(collectionName)
        .where('isVegetarian', isEqualTo: true)
        .snapshots();
  }

  // Lấy món không cay (cho customer preferences)
  Stream<QuerySnapshot> getNonSpicyItems() {
    return _firestore
        .collection(collectionName)
        .where('isSpicy', isEqualTo: false)
        .snapshots();
  }

  // Cập nhật thông tin món ăn
  Future<void> updateMenuItem(String itemId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(collectionName).doc(itemId).update(data);
    } catch (e) {
      throw Exception('Lỗi khi cập nhật món ăn: $e');
    }
  }

  // Xóa món ăn
  Future<void> deleteMenuItem(String itemId) async {
    try {
      await _firestore.collection(collectionName).doc(itemId).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa món ăn: $e');
    }
  }

  // Cập nhật trạng thái có sẵn
  Future<void> toggleAvailability(String itemId, bool isAvailable) async {
    try {
      await _firestore.collection(collectionName).doc(itemId).update({
        'isAvailable': isAvailable,
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật trạng thái: $e');
    }
  }

  // Cập nhật đánh giá
  Future<void> updateRating(String itemId, double rating) async {
    try {
      await _firestore.collection(collectionName).doc(itemId).update({
        'rating': rating,
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật đánh giá: $e');
    }
  }

  // Tìm kiếm món ăn theo tên
  Future<QuerySnapshot> searchByName(String name) async {
    return await _firestore
        .collection(collectionName)
        .where('name', isGreaterThanOrEqualTo: name)
        .where('name', isLessThanOrEqualTo: '$name\uf8ff')
        .get();
  }

  // Tìm kiếm trong name, description, ingredients
  Future<List<Map<String, dynamic>>> searchMenuItems(String query) async {
    try {
      final snapshot = await _firestore.collection(collectionName).get();
      final lowerQuery = query.toLowerCase();
      
      return snapshot.docs.where((doc) {
        final data = doc.data();
        final name = (data['name'] ?? '').toString().toLowerCase();
        final description = (data['description'] ?? '').toString().toLowerCase();
        final ingredients = (data['ingredients'] as List? ?? []).join(' ').toLowerCase();
        
        return name.contains(lowerQuery) || 
               description.contains(lowerQuery) || 
               ingredients.contains(lowerQuery);
      }).map((doc) => {'id': doc.id, ...doc.data()}).toList();
    } catch (e) {
      throw Exception('Lỗi khi tìm kiếm: $e');
    }
  }

  // Lọc menu items theo nhiều tiêu chí
  Stream<QuerySnapshot> filterMenuItems({
    String? category,
    bool? isVegetarian,
    bool? isSpicy,
    bool? isAvailable,
  }) {
    Query query = _firestore.collection(collectionName);

    if (category != null) {
      query = query.where('category', isEqualTo: category);
    }
    if (isVegetarian != null) {
      query = query.where('isVegetarian', isEqualTo: isVegetarian);
    }
    if (isSpicy != null) {
      query = query.where('isSpicy', isEqualTo: isSpicy);
    }
    if (isAvailable != null) {
      query = query.where('isAvailable', isEqualTo: isAvailable);
    }

    return query.snapshots();
  }
}
