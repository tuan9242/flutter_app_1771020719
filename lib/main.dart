import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart'; // Import generated options
import 'models/customer.dart';
import 'services/customer_service.dart';
import 'screens/menu_items_screen.dart';
import 'screens/reservations_screen.dart';
import 'screens/sample_data_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Restaurant Management',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      initialRoute: '/login', // Set login as initial route
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
      },
      // Fallback in case of navigation errors
      home: const LoginScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const CustomerListScreen(),
    const MenuItemsScreen(),
    const ReservationsScreen(),
    const SampleDataScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Requirement: Mã Sinh Viên in AppBar
        title: const Text('Restaurant App - 1771020719'), // Replace with actual Student ID if known, using example format
        elevation: 2,
        actions: [
            IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                    Navigator.pushReplacementNamed(context, '/login');
                },
            ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Customers',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_online),
            label: 'Reservations',
          ),
          NavigationDestination(
            icon: Icon(Icons.data_object),
            label: 'Sample Data',
          ),
        ],
      ),
    );
  }
}

class CustomerListScreen extends StatelessWidget {
  const CustomerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Remove nested AppBar since HomeScreen already has one
      // If we want title per screen, we can update HomeScreen title dynamically, but req says "AppBar of Home Screen"
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('customers')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('Chưa có khách hàng nào.\nNhấn + để thêm mới.'),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(data['fullName']?[0] ?? 'C'),
                  ),
                  title: Text(data['fullName'] ?? 'N/A'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['email'] ?? 'N/A'),
                      Text('Điểm: ${data['loyaltyPoints'] ?? 0}'),
                      if (data['preferences'] != null && (data['preferences'] as List).isNotEmpty)
                        Text('Sở thích: ${(data['preferences'] as List).join(', ')}'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          _showEditDialog(context, doc.id, data);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          _deleteCustomer(context, doc.id);
                        },
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final emailController = TextEditingController();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    final List<String> selectedPreferences = [];
    final List<String> availablePreferences = ['vegetarian', 'spicy', 'seafood', 'gluten-free'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Thêm khách hàng mới'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Họ tên'),
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Số điện thoại'),
                ),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Địa chỉ'),
                ),
                const SizedBox(height: 16),
                const Text('Sở thích ăn uống:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...availablePreferences.map((pref) => CheckboxListTile(
                      title: Text(pref),
                      value: selectedPreferences.contains(pref),
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            selectedPreferences.add(pref);
                          } else {
                            selectedPreferences.remove(pref);
                          }
                        });
                      },
                    )),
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
                await FirebaseFirestore.instance.collection('customers').add({
                  'email': emailController.text,
                  'fullName': nameController.text,
                  'phoneNumber': phoneController.text,
                  'address': addressController.text,
                  'preferences': selectedPreferences,
                  'loyaltyPoints': 0,
                  'createdAt': FieldValue.serverTimestamp(),
                  'isActive': true,
                });
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Thêm'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, String docId, Map<String, dynamic> data) {
    final emailController = TextEditingController(text: data['email']);
    final nameController = TextEditingController(text: data['fullName']);
    final phoneController = TextEditingController(text: data['phoneNumber']);
    final addressController = TextEditingController(text: data['address']);
    final List<String> selectedPreferences = List<String>.from(data['preferences'] ?? []);
    final List<String> availablePreferences = ['vegetarian', 'spicy', 'seafood', 'gluten-free'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Sửa thông tin khách hàng'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Họ tên'),
                ),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Số điện thoại'),
                ),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Địa chỉ'),
                ),
                const SizedBox(height: 16),
                const Text('Sở thích ăn uống:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...availablePreferences.map((pref) => CheckboxListTile(
                      title: Text(pref),
                      value: selectedPreferences.contains(pref),
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            selectedPreferences.add(pref);
                          } else {
                            selectedPreferences.remove(pref);
                          }
                        });
                      },
                    )),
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
                await FirebaseFirestore.instance.collection('customers').doc(docId).update({
                  'email': emailController.text,
                  'fullName': nameController.text,
                  'phoneNumber': phoneController.text,
                  'address': addressController.text,
                  'preferences': selectedPreferences,
                });
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Cập nhật'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteCustomer(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa khách hàng này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance.collection('customers').doc(docId).delete();
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
