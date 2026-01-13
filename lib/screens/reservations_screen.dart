import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reservation.dart';
import '../models/customer.dart';
import '../models/menu_item.dart';
import '../services/reservation_service.dart';
import '../services/customer_service.dart';
import '../services/menu_item_service.dart';

class ReservationsScreen extends StatefulWidget {
  const ReservationsScreen({super.key});

  @override
  State<ReservationsScreen> createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  final ReservationService _reservationService = ReservationService();
  final CustomerService _customerService = CustomerService();
  final MenuItemService _menuService = MenuItemService();
  
  String _selectedStatus = 'All';
  final List<String> _statuses = [
    'All',
    'pending',
    'confirmed',
    'seated',
    'completed',
    'cancelled'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservations'),
        elevation: 2,
      ),
      body: Column(
        children: [
          // Status filter
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              itemCount: _statuses.length,
              itemBuilder: (context, index) {
                final status = _statuses[index];
                final isSelected = _selectedStatus == status;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(status),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedStatus = status;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          // Reservations list
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _selectedStatus == 'All'
                  ? _reservationService.getReservations()
                  : _reservationService.getReservationsByStatus(_selectedStatus),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text('Chưa có đặt bàn nào.\nNhấn + để thêm mới.'),
                  );
                }

                return ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final reservation = Reservation.fromFirestore(data, doc.id);

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: ExpansionTile(
                        leading: _getStatusIcon(reservation.status),
                        title: FutureBuilder<DocumentSnapshot>(
                          future: FirebaseFirestore.instance
                              .collection('customers')
                              .doc(reservation.customerId)
                              .get(),
                          builder: (context, customerSnapshot) {
                            if (customerSnapshot.hasData &&
                                customerSnapshot.data!.exists) {
                              final customerData = customerSnapshot.data!.data()
                                  as Map<String, dynamic>;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(customerData['fullName'] ?? 'N/A'),
                                  Text(
                                    'Points: ${customerData['loyaltyPoints'] ?? 0}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              );
                            }
                            return const Text('Loading...');
                          },
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${reservation.reservationDate.day}/${reservation.reservationDate.month}/${reservation.reservationDate.year} ${reservation.reservationDate.hour}:${reservation.reservationDate.minute.toString().padLeft(2, '0')}',
                            ),
                            Text('${reservation.numberOfGuests} khách'),
                            if (reservation.tableNumber != null)
                              Text('Bàn: ${reservation.tableNumber}'),
                            Text(
                              'Tổng: \$${reservation.total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (reservation.specialRequests != null) ...[
                                  const Text('Yêu cầu đặc biệt:',
                                      style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(reservation.specialRequests!),
                                  const SizedBox(height: 8),
                                ],
                                if (reservation.orderItems.isNotEmpty) ...[
                                  const Text('Món đã đặt:',
                                      style: TextStyle(fontWeight: FontWeight.bold)),
                                  ...reservation.orderItems.map((item) => Padding(
                                        padding: const EdgeInsets.only(left: 16),
                                        child: Text(
                                            '${item.itemName} x${item.quantity} - \$${(item.price * item.quantity).toStringAsFixed(2)}'),
                                      )),
                                  const Divider(),
                                  Text('Subtotal: \$${reservation.subtotal.toStringAsFixed(2)}'),
                                  Text('Service (10%): \$${reservation.serviceCharge.toStringAsFixed(2)}'),
                                  if (reservation.discount > 0)
                                    Text('Discount: -\$${reservation.discount.toStringAsFixed(2)}'),
                                  Text(
                                    'Total: \$${reservation.total.toStringAsFixed(2)}',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                // Action buttons based on status
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    if (reservation.status == 'pending')
                                      ElevatedButton.icon(
                                        onPressed: () => _confirmReservation(reservation.id!),
                                        icon: const Icon(Icons.check),
                                        label: const Text('Xác nhận'),
                                      ),
                                    if (reservation.status == 'confirmed')
                                      ElevatedButton.icon(
                                        onPressed: () => _seatReservation(reservation.id!),
                                        icon: const Icon(Icons.event_seat),
                                        label: const Text('Đã ngồi'),
                                      ),
                                    if (reservation.status == 'seated')
                                      ElevatedButton.icon(
                                        onPressed: () => _showPaymentDialog(context, reservation),
                                        icon: const Icon(Icons.payment),
                                        label: const Text('Thanh toán'),
                                      ),
                                    if (reservation.status != 'completed' &&
                                        reservation.status != 'cancelled')
                                      ElevatedButton.icon(
                                        onPressed: () => _cancelReservation(reservation.id!),
                                        icon: const Icon(Icons.cancel),
                                        label: const Text('Hủy'),
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red),
                                      ),
                                    IconButton(
                                      icon: const Icon(Icons.add_shopping_cart),
                                      onPressed: () => _showAddItemsToReservation(context, reservation.id!),
                                      tooltip: 'Thêm món',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () => _deleteReservation(context, reservation.id!),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return const CircleAvatar(
          backgroundColor: Colors.orange,
          child: Icon(Icons.pending, color: Colors.white),
        );
      case 'confirmed':
        return const CircleAvatar(
          backgroundColor: Colors.blue,
          child: Icon(Icons.check_circle, color: Colors.white),
        );
      case 'seated':
        return const CircleAvatar(
          backgroundColor: Colors.purple,
          child: Icon(Icons.event_seat, color: Colors.white),
        );
      case 'completed':
        return const CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(Icons.done_all, color: Colors.white),
        );
      case 'cancelled':
        return const CircleAvatar(
          backgroundColor: Colors.red,
          child: Icon(Icons.cancel, color: Colors.white),
        );
      default:
        return const CircleAvatar(child: Icon(Icons.help));
    }
  }

  Future<void> _confirmReservation(String reservationId) async {
    final tableController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận đặt bàn'),
        content: TextField(
          controller: tableController,
          decoration: const InputDecoration(labelText: 'Số bàn'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );

    if (confirmed == true && tableController.text.isNotEmpty) {
      await _reservationService.confirmReservation(
          reservationId, tableController.text);
    }
  }

  Future<void> _seatReservation(String reservationId) async {
    await _reservationService.seatReservation(reservationId);
  }

  Future<void> _showPaymentDialog(BuildContext context, Reservation reservation) async {
    String paymentMethod = 'cash';
    int loyaltyPointsToUse = 0;
    
    // Get current customer points
    final customerDoc = await FirebaseFirestore.instance.collection('customers').doc(reservation.customerId).get();
    final customerPoints = (customerDoc.data()?['loyaltyPoints'] ?? 0) as int;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          double discount = loyaltyPointsToUse * 1000.0;
          if (discount > reservation.total * 0.5) discount = reservation.total * 0.5;
          final finalTotal = reservation.total - discount;

          return AlertDialog(
            title: const Text('Thanh toán'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Tổng tiền: \$${reservation.total.toStringAsFixed(2)}'),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: paymentMethod,
                  decoration: const InputDecoration(labelText: 'Phương thức thanh toán'),
                  items: const [
                    DropdownMenuItem(value: 'cash', child: Text('Tiền mặt')),
                    DropdownMenuItem(value: 'card', child: Text('Thẻ')),
                    DropdownMenuItem(value: 'transfer', child: Text('Chuyển khoản')),
                  ],
                  onChanged: (val) => setState(() => paymentMethod = val!),
                ),
                const SizedBox(height: 16),
                Text('Điểm tích lũy hiện có: $customerPoints'),
                if (customerPoints > 0) ...[
                  CheckboxListTile(
                    title: const Text('Dùng điểm tích lũy'),
                    subtitle: const Text('1 điểm = 1000đ'),
                    value: loyaltyPointsToUse > 0,
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          // Default max useful points
                          int maxPoints = (reservation.total * 0.5 / 1000).floor();
                          loyaltyPointsToUse = customerPoints < maxPoints ? customerPoints : maxPoints;
                        } else {
                          loyaltyPointsToUse = 0;
                        }
                      });
                    },
                  ),
                  if (loyaltyPointsToUse > 0)
                    Text('Giảm giá: -\$${discount.toStringAsFixed(2)} (Dùng $loyaltyPointsToUse điểm)'),
                ],
                const Divider(),
                Text(
                  'Thanh toán: \$${finalTotal.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
              ElevatedButton(
                onPressed: () async {
                  await _reservationService.payReservation(
                    reservation.id!, 
                    paymentMethod,
                    loyaltyPointsToUse: loyaltyPointsToUse
                  );
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Xác nhận thanh toán'),
              ),
            ],
          );
        }
      ),
    );
  }

  Future<void> _cancelReservation(String reservationId) async {
    await _reservationService.cancelReservation(reservationId);
  }

  void _deleteReservation(BuildContext context, String reservationId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa đặt bàn này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _reservationService.deleteReservation(reservationId);
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    String? selectedCustomerId;
    DateTime selectedDate = DateTime.now();
    final guestsController = TextEditingController();
    final requestsController = TextEditingController();
    final List<Map<String, dynamic>> selectedItems = [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Tạo đặt bàn mới'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Select customer
                StreamBuilder<QuerySnapshot>(
                  stream: _customerService.getCustomers(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const CircularProgressIndicator();
                    }
                    return DropdownButtonFormField<String>(
                      value: selectedCustomerId,
                      decoration: const InputDecoration(labelText: 'Khách hàng'),
                      items: snapshot.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return DropdownMenuItem(
                          value: doc.id,
                          child: Text(data['fullName'] ?? 'N/A'),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCustomerId = value;
                        });
                      },
                    );
                  },
                ),
                ListTile(
                  title: const Text('Ngày giờ đặt bàn'),
                  subtitle: Text(
                      '${selectedDate.day}/${selectedDate.month}/${selectedDate.year} ${selectedDate.hour}:${selectedDate.minute.toString().padLeft(2, '0')}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay.fromDateTime(selectedDate),
                      );
                      if (time != null) {
                        setState(() {
                          selectedDate = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            time.hour,
                            time.minute,
                          );
                        });
                      }
                    }
                  },
                ),
                TextField(
                  controller: guestsController,
                  decoration: const InputDecoration(labelText: 'Số lượng khách'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: requestsController,
                  decoration: const InputDecoration(labelText: 'Yêu cầu đặc biệt'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    // Show menu items to select
                    final items = await _showMenuItemsDialog(context);
                    if (items != null) {
                      setState(() {
                        selectedItems.addAll(items);
                      });
                    }
                  },
                  child: const Text('Thêm món'),
                ),
                if (selectedItems.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Text('Món đã chọn:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ...selectedItems.map((item) => ListTile(
                        title: Text(item['itemName']),
                        subtitle: Text('x${item['quantity']}'),
                        trailing: Text('\$${item['price']}'),
                      )),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedCustomerId != null) {
                  await _reservationService.createReservation(
                    customerId: selectedCustomerId!,
                    reservationDate: selectedDate,
                    numberOfGuests: int.tryParse(guestsController.text) ?? 0,
                    specialRequests: requestsController.text.isEmpty
                        ? null
                        : requestsController.text,
                    orderItems: selectedItems,
                  );
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text('Tạo'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddItemsToReservation(BuildContext context, String reservationId) async {
    final items = await _showMenuItemsDialog(context);
    if (items != null) {
      for (var item in items) {
        await _reservationService.addItemToReservation(reservationId, item['itemId'], item['quantity']);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm món vào đơn')));
      }
    }
  }

  Future<List<Map<String, dynamic>>?> _showMenuItemsDialog(
      BuildContext context) async {
    final List<Map<String, dynamic>> selectedItems = [];

    return showDialog<List<Map<String, dynamic>>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chọn món'),
        content: SizedBox(
          width: double.maxFinite,
          child: StreamBuilder<QuerySnapshot>(
            stream: _menuService.getAvailableMenuItems(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const CircularProgressIndicator();
              }
              return ListView.builder(
                shrinkWrap: true,
                itemCount: snapshot.data!.docs.length,
                itemBuilder: (context, index) {
                  final doc = snapshot.data!.docs[index];
                  final data = doc.data() as Map<String, dynamic>;
                  final menuItem = MenuItem.fromFirestore(data, doc.id);

                  return ListTile(
                    title: Text(menuItem.name),
                    subtitle: Text('\$${menuItem.price.toStringAsFixed(2)}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () async {
                        final quantity = await _showQuantityDialog(context);
                        if (quantity != null && quantity > 0) {
                          selectedItems.add({
                            'itemId': doc.id,
                            'itemName': menuItem.name,
                            'quantity': quantity,
                            'price': menuItem.price,
                          });
                        }
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, selectedItems),
            child: const Text('Xong'),
          ),
        ],
      ),
    );
  }

  Future<int?> _showQuantityDialog(BuildContext context) async {
    final controller = TextEditingController(text: '1');
    return showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Số lượng'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(controller.text)),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
