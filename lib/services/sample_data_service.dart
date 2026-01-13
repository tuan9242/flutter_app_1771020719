import 'package:cloud_firestore/cloud_firestore.dart';

class SampleDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Tự động tạo dữ liệu mẫu cho tất cả collections
  Future<void> populateAllSampleData() async {
    try {
      print('🚀 Bắt đầu tạo dữ liệu mẫu...');
      
      // 1. Tạo customers trước
      final customerIds = await _createSampleCustomers();
      print('✅ Đã tạo ${customerIds.length} customers');
      
      // 2. Tạo menu items
      final menuItemIds = await _createSampleMenuItems();
      print('✅ Đã tạo ${menuItemIds.length} menu items');
      
      // 3. Tạo reservations với references đến customers và menu items
      await _createSampleReservations(customerIds, menuItemIds);
      print('✅ Đã tạo reservations');
      
      print('🎉 Hoàn thành! Tất cả collections đã được tạo tự động.');
    } catch (e) {
      print('❌ Lỗi khi tạo dữ liệu mẫu: $e');
      rethrow;
    }
  }

  // Tạo customers mẫu
  Future<List<String>> _createSampleCustomers() async {
    final List<String> customerIds = [];
    
    final customers = [
      {
        'email': 'john.doe@example.com',
        'fullName': 'John Doe',
        'phoneNumber': '0901234567',
        'address': '123 Main St, Ho Chi Minh City',
        'preferences': ['vegetarian', 'gluten-free'],
        'loyaltyPoints': 150,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      },
      {
        'email': 'jane.smith@example.com',
        'fullName': 'Jane Smith',
        'phoneNumber': '0912345678',
        'address': '456 Oak Ave, Hanoi',
        'preferences': ['spicy', 'seafood'],
        'loyaltyPoints': 200,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      },
      {
        'email': 'nguyen.van.a@example.com',
        'fullName': 'Nguyễn Văn A',
        'phoneNumber': '0923456789',
        'address': '789 Lê Lợi, TP.HCM',
        'preferences': ['spicy'],
        'loyaltyPoints': 50,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      },
      {
        'email': 'tran.thi.b@example.com',
        'fullName': 'Trần Thị B',
        'phoneNumber': '0934567890',
        'address': '321 Nguyễn Huệ, Đà Nẵng',
        'preferences': ['vegetarian'],
        'loyaltyPoints': 75,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      },
    ];

    for (var customer in customers) {
      final docRef = await _firestore.collection('customers').add(customer);
      customerIds.add(docRef.id);
    }

    return customerIds;
  }

  // Tạo menu items mẫu
  Future<List<String>> _createSampleMenuItems() async {
    final List<String> menuItemIds = [];
    
    final menuItems = [
      // Appetizers
      {
        'name': 'Spring Rolls',
        'description': 'Fresh Vietnamese spring rolls with shrimp and vegetables',
        'category': 'Appetizer',
        'price': 8.99,
        'imageUrl': 'https://images.unsplash.com/photo-1594756202469-9ff9799b2e4e?w=400',
        'ingredients': ['rice paper', 'shrimp', 'lettuce', 'mint', 'vermicelli'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 15,
        'isAvailable': true,
        'rating': 4.5,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Vegetable Samosas',
        'description': 'Crispy pastry filled with spiced vegetables',
        'category': 'Appetizer',
        'price': 6.99,
        'imageUrl': 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=400',
        'ingredients': ['potato', 'peas', 'spices', 'pastry'],
        'isVegetarian': true,
        'isSpicy': true,
        'preparationTime': 20,
        'isAvailable': true,
        'rating': 4.3,
        'createdAt': FieldValue.serverTimestamp(),
      },
      // Main Courses
      {
        'name': 'Grilled Salmon',
        'description': 'Fresh Atlantic salmon with lemon butter sauce',
        'category': 'Main Course',
        'price': 24.99,
        'imageUrl': 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?w=400',
        'ingredients': ['salmon', 'lemon', 'butter', 'herbs'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 25,
        'isAvailable': true,
        'rating': 4.8,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Vegetable Curry',
        'description': 'Spicy mixed vegetable curry with coconut milk',
        'category': 'Main Course',
        'price': 16.99,
        'imageUrl': 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=400',
        'ingredients': ['vegetables', 'coconut milk', 'curry spices', 'rice'],
        'isVegetarian': true,
        'isSpicy': true,
        'preparationTime': 30,
        'isAvailable': true,
        'rating': 4.6,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Beef Pho',
        'description': 'Traditional Vietnamese beef noodle soup',
        'category': 'Main Course',
        'price': 12.99,
        'imageUrl': 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=400',
        'ingredients': ['beef', 'rice noodles', 'herbs', 'broth'],
        'isVegetarian': false,
        'isSpicy': false,
        'preparationTime': 35,
        'isAvailable': true,
        'rating': 4.9,
        'createdAt': FieldValue.serverTimestamp(),
      },
      // Desserts
      {
        'name': 'Tiramisu',
        'description': 'Classic Italian coffee-flavored dessert',
        'category': 'Dessert',
        'price': 7.99,
        'imageUrl': 'https://images.unsplash.com/photo-1571877227200-a0d98ea607e9?w=400',
        'ingredients': ['mascarpone', 'coffee', 'ladyfingers', 'cocoa'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 10,
        'isAvailable': true,
        'rating': 4.7,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Mango Sticky Rice',
        'description': 'Sweet Thai dessert with fresh mango',
        'category': 'Dessert',
        'price': 6.99,
        'imageUrl': 'https://images.unsplash.com/photo-1609501676725-7186f017a4b7?w=400',
        'ingredients': ['sticky rice', 'mango', 'coconut milk', 'sugar'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 15,
        'isAvailable': true,
        'rating': 4.5,
        'createdAt': FieldValue.serverTimestamp(),
      },
      // Beverages
      {
        'name': 'Vietnamese Iced Coffee',
        'description': 'Strong coffee with condensed milk over ice',
        'category': 'Beverage',
        'price': 4.99,
        'imageUrl': 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400',
        'ingredients': ['coffee', 'condensed milk', 'ice'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 5,
        'isAvailable': true,
        'rating': 4.4,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'name': 'Fresh Coconut Water',
        'description': 'Natural coconut water served in the shell',
        'category': 'Beverage',
        'price': 5.99,
        'imageUrl': 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400',
        'ingredients': ['young coconut'],
        'isVegetarian': true,
        'isSpicy': false,
        'preparationTime': 3,
        'isAvailable': true,
        'rating': 4.6,
        'createdAt': FieldValue.serverTimestamp(),
      },
      // Soups
      {
        'name': 'Tom Yum Soup',
        'description': 'Spicy Thai soup with shrimp and lemongrass',
        'category': 'Soup',
        'price': 10.99,
        'imageUrl': 'https://images.unsplash.com/photo-1547928576-94e3e6020d4d?w=400',
        'ingredients': ['shrimp', 'lemongrass', 'lime', 'chili', 'mushrooms'],
        'isVegetarian': false,
        'isSpicy': true,
        'preparationTime': 20,
        'isAvailable': true,
        'rating': 4.7,
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var item in menuItems) {
      final docRef = await _firestore.collection('menu_items').add(item);
      menuItemIds.add(docRef.id);
    }

    return menuItemIds;
  }

  // Tạo reservations mẫu
  Future<void> _createSampleReservations(
    List<String> customerIds,
    List<String> menuItemIds,
  ) async {
    // Lấy thông tin menu items để có giá
    final menuItemsSnapshot = await _firestore.collection('menu_items').get();
    final menuItemsData = menuItemsSnapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        'name': data['name'],
        'price': data['price'],
      };
    }).toList();

    final now = DateTime.now();
    
    final reservations = [
      {
        'customerId': customerIds[0],
        'reservationDate': now.add(const Duration(days: 1, hours: 12)),
        'numberOfGuests': 4,
        'tableNumber': null,
        'status': 'pending',
        'specialRequests': 'Window seat preferred',
        'orderItems': [
          {
            'itemId': menuItemsData[0]['id'],
            'itemName': menuItemsData[0]['name'],
            'quantity': 2,
            'price': menuItemsData[0]['price'],
          },
          {
            'itemId': menuItemsData[2]['id'],
            'itemName': menuItemsData[2]['name'],
            'quantity': 2,
            'price': menuItemsData[2]['price'],
          },
        ],
        'subtotal': 0.0, // Will be calculated
        'serviceCharge': 0.0,
        'discount': 0.0,
        'total': 0.0,
        'paymentMethod': null,
        'paymentStatus': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'customerId': customerIds[1],
        'reservationDate': now.add(const Duration(days: 2, hours: 18)),
        'numberOfGuests': 2,
        'tableNumber': 'T05',
        'status': 'confirmed',
        'specialRequests': 'Anniversary celebration',
        'orderItems': [
          {
            'itemId': menuItemsData[3]['id'],
            'itemName': menuItemsData[3]['name'],
            'quantity': 2,
            'price': menuItemsData[3]['price'],
          },
          {
            'itemId': menuItemsData[5]['id'],
            'itemName': menuItemsData[5]['name'],
            'quantity': 2,
            'price': menuItemsData[5]['price'],
          },
        ],
        'subtotal': 0.0,
        'serviceCharge': 0.0,
        'discount': 0.0,
        'total': 0.0,
        'paymentMethod': null,
        'paymentStatus': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      {
        'customerId': customerIds[2],
        'reservationDate': now.subtract(const Duration(days: 1)),
        'numberOfGuests': 6,
        'tableNumber': 'T10',
        'status': 'completed',
        'specialRequests': null,
        'orderItems': [
          {
            'itemId': menuItemsData[4]['id'],
            'itemName': menuItemsData[4]['name'],
            'quantity': 4,
            'price': menuItemsData[4]['price'],
          },
          {
            'itemId': menuItemsData[7]['id'],
            'itemName': menuItemsData[7]['name'],
            'quantity': 4,
            'price': menuItemsData[7]['price'],
          },
        ],
        'subtotal': 0.0,
        'serviceCharge': 0.0,
        'discount': 0.0,
        'total': 0.0,
        'paymentMethod': 'card',
        'paymentStatus': 'paid',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    ];

    for (var reservation in reservations) {
      // Tính subtotal
      double subtotal = 0.0;
      for (var item in reservation['orderItems'] as List) {
        subtotal += (item['price'] as double) * (item['quantity'] as int);
      }
      
      double serviceCharge = subtotal * 0.1;
      double total = subtotal + serviceCharge;
      
      reservation['subtotal'] = subtotal;
      reservation['serviceCharge'] = serviceCharge;
      reservation['total'] = total;

      await _firestore.collection('reservations').add(reservation);
    }
  }

  // Xóa tất cả dữ liệu (để reset)
  Future<void> clearAllData() async {
    print('🗑️ Đang xóa tất cả dữ liệu...');
    
    await _deleteCollection('customers');
    await _deleteCollection('menu_items');
    await _deleteCollection('reservations');
    
    print('✅ Đã xóa tất cả dữ liệu');
  }

  Future<void> _deleteCollection(String collectionName) async {
    final snapshot = await _firestore.collection(collectionName).get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }
}
