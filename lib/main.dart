
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MohallaMart());
}

const orange = Color(0xFFFF7900);
const bg = Color(0xFFFFF8F0);

class Product {
  String name;
  String category;
  double price;
  File? image;
  int quantity;

  Product({
    required this.name,
    required this.category,
    required this.price,
    this.image,
    this.quantity = 0,
  });
}

class MohallaMart extends StatelessWidget {
  const MohallaMart({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mohalla Mart',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: orange),
        scaffoldBackgroundColor: bg,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final picker = ImagePicker();
  String selectedCategory = 'All';
  String search = '';

  final categories = [
    'All', 'Fruits', 'Vegetables', 'Dairy',
    'Grocery', 'Snacks', 'Beverages'
  ];

  final List<Product> products = [
    Product(name: 'Fresh Milk', category: 'Dairy', price: 30),
    Product(name: 'Banana', category: 'Fruits', price: 40),
    Product(name: 'Potato', category: 'Vegetables', price: 25),
    Product(name: 'Rice 1 KG', category: 'Grocery', price: 65),
    Product(name: 'Apple', category: 'Fruits', price: 120),
    Product(name: 'Bread', category: 'Grocery', price: 35),
    Product(name: 'Tomato', category: 'Vegetables', price: 30),
    Product(name: 'Biscuits', category: 'Snacks', price: 20),
  ];

  int get cartCount =>
      products.fold(0, (sum, item) => sum + item.quantity);

  double get cartTotal => products.fold(
      0, (sum, item) => sum + item.price * item.quantity);

  List<Product> get filteredProducts {
    return products.where((p) {
      final matchesCategory = selectedCategory == 'All' ||
          p.category == selectedCategory;
      final matchesSearch =
          p.name.toLowerCase().contains(search.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> addProduct() async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    String category = 'Grocery';
    File? image;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, refresh) {
            return AlertDialog(
              title: const Text('Add New Product'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final picked = await picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 75,
                        );
                        if (picked != null) {
                          refresh(() {
                            image = File(picked.path);
                          });
                        }
                      },
                      child: Container(
                        height: 110,
                        width: 110,
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: orange),
                        ),
                        child: image == null
                            ? const Icon(Icons.add_a_photo,
                                size: 35, color: orange)
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.file(image!,
                                    fit: BoxFit.cover),
                              ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Product Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Price (₹)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        border: OutlineInputBorder(),
                      ),
                      items: categories.where((c) => c != 'All')
                          .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c),
                          )).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          refresh(() => category = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: orange,
                  ),
                  onPressed: () {
                    final name = nameController.text.trim();
                    final price = double.tryParse(
                        priceController.text.trim());

                    if (name.isEmpty || price == null || price <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enter valid name and price'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      products.insert(
                        0,
                        Product(
                          name: name,
                          category: category,
                          price: price,
                          image: image,
                        ),
                      );
                    });

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Add Product'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    priceController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: orange,
        foregroundColor: Colors.white,
        title: const Text(
          'Mohalla Mart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: addProduct,
            icon: const Icon(Icons.add_box_outlined),
            tooltip: 'Add Product',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: orange,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Delivery in 15-30 minutes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Your neighbourhood grocery store',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 15),
                TextField(
                  onChanged: (value) {
                    setState(() => search = value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Search milk, fruits, vegetables...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 16, 15, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Shop by Category',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: addProduct,
                  child: const Text('Add Item +'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: categories.map((category) {
                final selected = selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    selectedColor: orange,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.black87,
                    ),
                    onSelected: (_) {
                      setState(() => selectedCategory = category);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 15, 16, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Popular Products',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: filteredProducts.isEmpty
                ? const Center(child: Text('No products found'))
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredProducts.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.72,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return Card(
                        color: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                color: bg,
                                child: product.image != null
                                    ? Image.file(product.image!,
                                        fit: BoxFit.cover)
                                    : const Icon(
                                        Icons.shopping_basket,
                                        size: 65,
                                        color: orange,
                                      ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    product.category,
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '₹${product.price.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 17,
                                        ),
                                      ),
                                      product.quantity == 0
                                          ? IconButton.filled(
                                              style: IconButton.styleFrom(
                                                backgroundColor: orange,
                                                foregroundColor: Colors.white,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  product.quantity++;
                                                });
                                              },
                                              icon: const Icon(Icons.add),
                                            )
                                          : Row(
                                              children: [
                                                InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      product.quantity--;
                                                    });
                                                  },
                                                  child: const Icon(
                                                    Icons.remove_circle,
                                                    color: orange,
                                                  ),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.all(5),
                                                  child: Text(
                                                    '${product.quantity}',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      product.quantity++;
                                                    });
                                                  },
                                                  child: const Icon(
                                                    Icons.add_circle,
                                                    color: orange,
                                                  ),
                                                ),
                                              ],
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
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(12),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: orange,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
          onPressed: cartCount == 0
              ? null
              : () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '$cartCount items | Total ₹${cartTotal.toStringAsFixed(0)}',
                      ),
                    ),
                  );
                },
          child: Text(
            cartCount == 0
                ? 'Your Cart is Empty'
                : 'View Cart  •  $cartCount Items  •  ₹${cartTotal.toStringAsFixed(0)}',
          ),
        ),
      ),
    );
  }
}
