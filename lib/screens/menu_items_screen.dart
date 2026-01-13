import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/menu_item.dart';
import '../services/menu_item_service.dart';
import 'menu_item_detail_screen.dart';

class MenuItemsScreen extends StatefulWidget {
  const MenuItemsScreen({super.key});

  @override
  State<MenuItemsScreen> createState() => _MenuItemsScreenState();
}

class _MenuItemsScreenState extends State<MenuItemsScreen> {
  final MenuItemService _menuService = MenuItemService();
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Appetizer',
    'Main Course',
    'Dessert',
    'Beverage',
    'Soup'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Removed AppBar here as it is handled in HomeScreen or can be optional
      // But HomeScreen has the main AppBar. Usually nested Navigators or avoiding nested Scaffolds is better.
      // For simplicity in this structure, we'll keep the body.
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Tìm kiếm món ăn...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onChanged: (value) {
                // TODO: Implement search state
                // Since this requires changing the stream purely on client side or new query
                // For simplicity, we might just filter client side or re-query if enter pressed
              },
              onSubmitted: (value) {
                 // Trigger search logic
              },
            ),
          ),
          
          // Category filter
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          // Additional filters checkboxes
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('🌱 Chay'),
                  selected: false, // Maintain state
                  onSelected: (val) {}, 
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('🌶️ Cay'),
                  selected: false,
                   onSelected: (val) {},
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Menu items list
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _selectedCategory == 'All'
                  ? _menuService.getMenuItems()
                  : _menuService.getMenuItemsByCategory(_selectedCategory),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Lỗi: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text('Chưa có món ăn nào.\nNhấn + để thêm mới.'),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                    final doc = snapshot.data!.docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final menuItem = MenuItem.fromFirestore(data, doc.id);

                    return Card(
                      elevation: 4,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MenuItemDetailScreen(menuItem: menuItem),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: menuItem.imageUrl != null
                                  ? Image.network(
                                      menuItem.imageUrl!,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      color: Colors.grey.shade200,
                                      child: const Center(
                                        child: Icon(Icons.restaurant, size: 40),
                                      ),
                                    ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    menuItem.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '\$${menuItem.price.toStringAsFixed(2)}',
                                    style: const TextStyle(color: Colors.green),
                                  ),
                                  Row(
                                    children: [
                                       const Icon(Icons.star, size: 14, color: Colors.amber),
                                       Text(menuItem.rating.toStringAsFixed(1)),
                                       const Spacer(),
                                       if (!menuItem.isAvailable)
                                         Container(
                                           padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                           decoration: BoxDecoration(
                                             color: Colors.red,
                                             borderRadius: BorderRadius.circular(4),
                                           ),
                                           child: const Text('Hết', style: TextStyle(color: Colors.white, fontSize: 10)),
                                         )
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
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

  void _showAddDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final priceController = TextEditingController();
    final prepTimeController = TextEditingController();
    final imageUrlController = TextEditingController();
    String selectedCategory = 'Main Course';
    bool isVegetarian = false;
    bool isSpicy = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Thêm món ăn mới'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Tên món'),
                ),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Mô tả'),
                  maxLines: 2,
                ),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Danh mục'),
                  items: _categories
                      .where((c) => c != 'All')
                      .map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                    });
                  },
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Giá'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: prepTimeController,
                  decoration:
                      const InputDecoration(labelText: 'Thời gian chế biến (phút)'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: imageUrlController,
                  decoration: const InputDecoration(labelText: 'URL hình ảnh'),
                ),
                CheckboxListTile(
                  title: const Text('Món chay'),
                  value: isVegetarian,
                  onChanged: (value) {
                    setState(() {
                      isVegetarian = value!;
                    });
                  },
                ),
                CheckboxListTile(
                  title: const Text('Món cay'),
                  value: isSpicy,
                  onChanged: (value) {
                    setState(() {
                      isSpicy = value!;
                    });
                  },
                ),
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
                await _menuService.addMenuItem(
                  name: nameController.text,
                  description: descController.text,
                  category: selectedCategory,
                  price: double.tryParse(priceController.text) ?? 0.0,
                  preparationTime: int.tryParse(prepTimeController.text) ?? 0,
                  imageUrl: imageUrlController.text.isEmpty
                      ? null
                      : imageUrlController.text,
                  isVegetarian: isVegetarian,
                  isSpicy: isSpicy,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Thêm'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, MenuItem menuItem) {
    final nameController = TextEditingController(text: menuItem.name);
    final descController = TextEditingController(text: menuItem.description);
    final priceController =
        TextEditingController(text: menuItem.price.toString());
    final prepTimeController =
        TextEditingController(text: menuItem.preparationTime.toString());
    final imageUrlController =
        TextEditingController(text: menuItem.imageUrl ?? '');
    String selectedCategory = menuItem.category;
    bool isVegetarian = menuItem.isVegetarian;
    bool isSpicy = menuItem.isSpicy;
    bool isAvailable = menuItem.isAvailable;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Sửa món ăn'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Tên món'),
                ),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Mô tả'),
                  maxLines: 2,
                ),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Danh mục'),
                  items: _categories
                      .where((c) => c != 'All')
                      .map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
                    });
                  },
                ),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(labelText: 'Giá'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: prepTimeController,
                  decoration:
                      const InputDecoration(labelText: 'Thời gian chế biến (phút)'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: imageUrlController,
                  decoration: const InputDecoration(labelText: 'URL hình ảnh'),
                ),
                CheckboxListTile(
                  title: const Text('Món chay'),
                  value: isVegetarian,
                  onChanged: (value) {
                    setState(() {
                      isVegetarian = value!;
                    });
                  },
                ),
                CheckboxListTile(
                  title: const Text('Món cay'),
                  value: isSpicy,
                  onChanged: (value) {
                    setState(() {
                      isSpicy = value!;
                    });
                  },
                ),
                CheckboxListTile(
                  title: const Text('Còn phục vụ'),
                  value: isAvailable,
                  onChanged: (value) {
                    setState(() {
                      isAvailable = value!;
                    });
                  },
                ),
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
                await _menuService.updateMenuItem(menuItem.id!, {
                  'name': nameController.text,
                  'description': descController.text,
                  'category': selectedCategory,
                  'price': double.tryParse(priceController.text) ?? 0.0,
                  'preparationTime': int.tryParse(prepTimeController.text) ?? 0,
                  'imageUrl': imageUrlController.text.isEmpty
                      ? null
                      : imageUrlController.text,
                  'isVegetarian': isVegetarian,
                  'isSpicy': isSpicy,
                  'isAvailable': isAvailable,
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

  void _deleteMenuItem(BuildContext context, String itemId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc muốn xóa món ăn này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _menuService.deleteMenuItem(itemId);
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
