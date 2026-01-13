import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reservation.dart';

class ReservationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'reservations';

  // Tạo đặt bàn mới
  Future<void> createReservation({
    required String customerId,
    required DateTime reservationDate,
    required int numberOfGuests,
    String? specialRequests,
    List<Map<String, dynamic>> orderItems = const [],
  }) async {
    try {
      // Tính toán subtotal, serviceCharge, total
      double subtotal = 0.0;
      for (var item in orderItems) {
        subtotal += (item['price'] as double) * (item['quantity'] as int);
      }
      
      double serviceCharge = subtotal * 0.1; // 10% service charge
      double total = subtotal + serviceCharge;

      final reservation = {
        'customerId': customerId,
        'reservationDate': Timestamp.fromDate(reservationDate),
        'numberOfGuests': numberOfGuests,
        'status': 'pending', // Default status
        'specialRequests': specialRequests,
        'orderItems': orderItems,
        'subtotal': subtotal,
        'serviceCharge': serviceCharge,
        'discount': 0.0,
        'total': total,
        'paymentStatus': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection(collectionName).add(reservation);
    } catch (e) {
      throw Exception('Lỗi khi tạo đặt bàn: $e');
    }
  }

  // Thêm món vào đơn
  Future<void> addItemToReservation(String reservationId, String itemId, int quantity) async {
    try {
      // 1. Kiểm tra item isAvailable
      final itemDoc = await _firestore.collection('menu_items').doc(itemId).get();
      if (!itemDoc.exists) throw Exception('Món ăn không tồn tại');
      final itemData = itemDoc.data()!;
      if (itemData['isAvailable'] == false) throw Exception('Món ăn đã hết');

      // 2. Lấy reservation hiện tại
      final resDocRef = _firestore.collection(collectionName).doc(reservationId);
      final resSnapshot = await resDocRef.get();
      if (!resSnapshot.exists) throw Exception('Đặt bàn không tồn tại');
      
      final resData = resSnapshot.data()!;
      List<dynamic> currentItems = List.from(resData['orderItems'] ?? []);

      // 3. Thêm hoặc cập nhật item trong orderItems
      bool found = false;
      for (var item in currentItems) {
        if (item['itemId'] == itemId) {
          item['quantity'] += quantity;
          found = true;
          break;
        }
      }
      
      if (!found) {
        currentItems.add({
          'itemId': itemId,
          'itemName': itemData['name'],
          'quantity': quantity,
          'price': itemData['price'],
        });
      }

      // 4. Tính lại subtotal, serviceCharge, total
      double subtotal = 0.0;
      for (var item in currentItems) {
        subtotal += (item['price'] as double) * (item['quantity'] as int);
      }
      double serviceCharge = subtotal * 0.1;
      double discount = (resData['discount'] ?? 0.0).toDouble();
      double total = subtotal + serviceCharge - discount;

       // 5. Cập nhật Firestore
      await resDocRef.update({
        'orderItems': currentItems,
        'subtotal': subtotal,
        'serviceCharge': serviceCharge,
        'total': total,
        'updatedAt': FieldValue.serverTimestamp(),
      });

    } catch (e) {
      throw Exception('Lỗi khi thêm món: $e');
    }
  }

  // Xác nhận đặt bàn
  Future<void> confirmReservation(String reservationId, String tableNumber) async {
    try {
      await _firestore.collection(collectionName).doc(reservationId).update({
        'status': 'confirmed',
        'tableNumber': tableNumber,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Lỗi khi xác nhận đặt bàn: $e');
    }
  }

  // Chuyển trạng thái sang seated
  Future<void> seatReservation(String reservationId) async {
    await _updateStatus(reservationId, 'seated');
  }

  // Hoàn thành đặt bàn (sau khi thanh toán)
  Future<void> completeReservation(String reservationId) async {
    await _updateStatus(reservationId, 'completed');
  }

  // Hủy đặt bàn
  Future<void> cancelReservation(String reservationId) async {
    await _updateStatus(reservationId, 'cancelled');
  }

  Future<void> _updateStatus(String reservationId, String status) async {
    try {
      await _firestore.collection(collectionName).doc(reservationId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Lỗi khi cập nhật trạng thái: $e');
    }
  }

  // Lấy tất cả đặt bàn (Real-time)
  Stream<QuerySnapshot> getReservations() {
    return _firestore
        .collection(collectionName)
        .orderBy('reservationDate', descending: true)
        .snapshots();
  }

  // Lấy đặt bàn theo status
  Stream<QuerySnapshot> getReservationsByStatus(String status) {
    return _firestore
        .collection(collectionName)
        .where('status', isEqualTo: status)
        .orderBy('reservationDate', descending: true)
        .snapshots();
  }

  // Lấy đặt bàn theo Customer ID (Requirement 5)
  Future<List<Reservation>> getReservationsByCustomer(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection(collectionName)
          .where('customerId', isEqualTo: customerId)
          .orderBy('reservationDate', descending: true)
          .get();
      
      return snapshot.docs
          .map((doc) => Reservation.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy đặt bàn của khách: $e');
    }
  }

  // Lấy đặt bàn theo ngày (Requirement 5)
  // Input date string format: "yyyy-MM-dd"
  Future<List<Reservation>> getReservationsByDate(String dateStr) async {
    try {
      final date = DateTime.parse(dateStr);
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final snapshot = await _firestore
          .collection(collectionName)
          .where('reservationDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('reservationDate', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .get();

      return snapshot.docs
          .map((doc) => Reservation.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Lỗi khi lấy đặt bàn theo ngày: $e');
    }
  }

  // Xóa đặt bàn
  Future<void> deleteReservation(String reservationId) async {
    try {
      await _firestore.collection(collectionName).doc(reservationId).delete();
    } catch (e) {
      throw Exception('Lỗi khi xóa đặt bàn: $e');
    }
  }

  // Thanh toán reservation
  Future<void> payReservation(
    String reservationId,
    String paymentMethod,
    {int? loyaltyPointsToUse}
  ) async {
    try {
      final doc = await _firestore.collection(collectionName).doc(reservationId).get();
      final data = doc.data()!;
      
      double total = (data['total'] ?? 0).toDouble();
      double discount = 0.0;
      
      // Tính discount từ loyalty points (1 point = 1000đ, tối đa 50% total)
      if (loyaltyPointsToUse != null && loyaltyPointsToUse > 0) {
        discount = loyaltyPointsToUse * 1000.0;
        final maxDiscount = total * 0.5;
        if (discount > maxDiscount) {
          discount = maxDiscount;
        }
      }
      
      final finalTotal = total - discount;
      
      // Update reservation
      await _firestore.collection(collectionName).doc(reservationId).update({
        'discount': discount,
        'total': finalTotal,
        'paymentMethod': paymentMethod,
        'paymentStatus': 'paid',
        'status': 'completed',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      // Trừ loyalty points đã dùng và cộng points mới (1% of total)
      final customerId = data['customerId'];
      final pointsToAdd = (finalTotal * 0.01).round();
      final pointsToDeduct = loyaltyPointsToUse ?? 0;
      final netPoints = pointsToAdd - pointsToDeduct;
      
      await _firestore.collection('customers').doc(customerId).update({
        'loyaltyPoints': FieldValue.increment(netPoints),
      });
    } catch (e) {
      throw Exception('Lỗi khi thanh toán: $e');
    }
  }
}
