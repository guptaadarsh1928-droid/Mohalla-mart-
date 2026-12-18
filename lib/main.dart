
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const MohallaMart());

const orange = Color(0xFFFF7900);
const bg = Color(0xFFFFF9F2);
const dark = Color(0xFF242424);

class Product {
  String name, category, imageUrl;
  double price;
  File? image;
  int quantity;

  Product({
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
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
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: orange),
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
  int tab = 0;
  String category = 'All';
  String search = '';

  final categories = [
    'All', 'Fruits', 'Vegetables', 'Dairy',
    'Grocery', 'Snacks', 'Beverages'
  ];

  final products = <Product>[
    Product(name: 'Fresh Milk', category: 'Dairy', price: 30,
      imageUrl: 'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=500'),
    Product(name: 'Fresh Banana', category: 'Fruits', price: 40,
      imageUrl: 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=500'),
    Product(name: 'Red Apple', category: 'Fruits', price: 120,
      imageUrl: 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=500'),
    Product(name: 'Fresh Tomato', category: 'Vegetables', price: 30,
      imageUrl: 'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=500'),
    Product(name: 'Potato', category: 'Vegetables', price: 25,
      imageUrl: 'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=500'),
    Product(name: 'Rice 1 KG', category: 'Grocery', price: 65,
      imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=500'),
    Product(name: 'Bread', category: 'Grocery', price: 35,
      imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500'),
    Product(name: 'Biscuits', category: 'Snacks', price: 20,
      imageUrl: 'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=500'),
  ];

  int get cartCount =>
      products.fold(0, (sum, p) => sum + p.quantity);

  double get total =>
      products.fold(0, (sum, p) => sum + p.price * p.quantity);

  List<Product> get visibleProducts => products.where((p) {
    return (category == 'All' || p.category == category) &&
        p.name.toLowerCase().contains(search.toLowerCase());
  }).toList();

  Widget productImage(Product p) {
    if (p.image != null) {
      return Image.file(p.image!, fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.shopping_basket));
    }
    return Image.network(
      p.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const Icon(
        Icons.shopping_basket, size: 55, color: orange),
    );
  }

  Future<void> addProduct() async {
    final name = TextEditingController();
    final price = TextEditingController();
    File? photo;
    String selected = 'Grocery';

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Add New Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    final picked = await picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 80,
                    );
                    if (picked != null) {
                      refresh(() => photo = File(picked.path));
                    }
                  },
                  child: Container(
                    height: 100, width: 100,
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: orange),
                    ),
                    child: photo == null
                        ? const Icon(Icons.add_a_photo, color: orange, size: 35)
                        : Image.file(photo!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(controller: name,
                  decoration: const InputDecoration(labelText: 'Product name')),
                TextField(controller: price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price ₹')),
                DropdownButtonFormField<String>(
                  value: selected,
                  items: categories.where((c) => c != 'All').map((c) =>
                    DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => refresh(() => selected = v ?? 'Grocery'),
                  decoration: const InputDecoration(labelText: 'Category'),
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
              style: FilledButton.styleFrom(backgroundColor: orange),
              onPressed: () {
                final amount = double.tryParse(price.text.trim());
                if (name.text.trim().isEmpty || amount == null || amount <= 0) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(content: Text('Enter valid product details')),
                  );
                  return;
                }
                setState(() {
                  products.insert(0, Product(
                    name: name.text.trim(),
                    category: selected,
                    price: amount,
                    imageUrl: '',
                    image: photo,
                  ));
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('Save Product'),
            ),
          ],
        ),
      ),
    );

    name.dispose();
    price.dispose();
  }

  Widget header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      color: orange,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.white),
              const SizedBox(width: 5),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DELIVERING TO',
                      style: TextStyle(color: Colors.white70, fontSize: 10)),
                    Text('Khushi Vihar Colony',
                      style: TextStyle(color: Colors.white,
                        fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
              ),
              IconButton(
                onPressed: addProduct,
                icon: const Icon(Icons.add_circle_outline,
                  color: Colors.white, size: 30),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Mohalla Mart',
            style: TextStyle(color: Colors.white,
              fontSize: 27, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => search = v),
            decoration: InputDecoration(
              hintText: 'Search for milk, fruits, groceries...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget offerBanner() {
    return Container(
      height: 155,
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(15, 17, 15, 8),
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF8A00), Color(0xFFE95100)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('FRESH DEALS',
                  style: TextStyle(color: Colors.white70,
                    fontWeight: FontWeight.bold, letterSpacing: 2)),
                SizedBox(height: 7),
                Text('GROCERY SHOPPING\nMADE EASY!',
                  style: TextStyle(color: Colors.white,
                    fontSize: 20, fontWeight: FontWeight.w900)),
                SizedBox(height: 7),
                Text('Your neighbourhood, your mart.',
                  style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
          const Icon(Icons.shopping_basket,
            size: 76, color: Colors.white),
        ],
      ),
    );
  }

  Widget categoryList() {
    final icons = [
      Icons.apps, Icons.apple, Icons.eco, Icons.water_drop,
      Icons.rice_bowl, Icons.cookie, Icons.local_drink
    ];
    return SizedBox(
      height: 96,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final selected = category == categories[i];
          return GestureDetector(
            onTap: () => setState(() => category = categories[i]),
            child: Container(
              width: 76,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                children: [
                  Container(
                    height: 55, width: 55,
                    decoration: BoxDecoration(
                      color: selected ? orange : Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: selected ? orange : Colors.black12),
                    ),
                    child: Icon(icons[i],
                      color: selected ? Colors.white : orange, size: 27),
                  ),
                  const SizedBox(height: 5),
                  Text(categories[i],
                    maxLines: 1,
                    style: TextStyle(fontSize: 11,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget productCard(Product p) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06),
            blurRadius: 9, offset: const Offset(0, 3)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                SizedBox(width: double.infinity, height: double.infinity,
                  child: productImage(p)),
                Positioned(
                  top: 8, left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(7)),
                    child: const Text('FRESH',
                      style: TextStyle(color: Colors.green,
                        fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold,
                    fontSize: 14, color: dark)),
                Text(p.category,
                  style: const TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('₹${p.price.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.w900,
                        fontSize: 17)),
                    if (p.quantity == 0)
                      SizedBox(
                        height: 35,
                        child: OutlinedButton(
                          onPressed: () => setState(() => p.quantity++),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: orange,
                            side: const BorderSide(color: orange),
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                          ),
                          child: const Text('ADD',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      )
                    else
                      Row(
                        children: [
                          InkWell(
                            onTap: () => setState(() => p.quantity--),
                            child: const Icon(Icons.remove_circle,
                              color: orange, size: 24)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 7),
                            child: Text('${p.quantity}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          InkWell(
                            onTap: () => setState(() => p.quantity++),
                            child: const Icon(Icons.add_circle,
                              color: orange, size: 24)),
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
  }

  Widget homeBody() {
    return Column(
      children: [
        header(),
        Expanded(
          child: ListView(
            children: [
              offerBanner(),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Text('Shop by Category',
                  style: TextStyle(fontSize: 19,
                    fontWeight: FontWeight.w900, color: dark)),
              ),
              categoryList(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Popular Products',
                      style: TextStyle(fontSize: 19,
                        fontWeight: FontWeight.w900, color: dark)),
                    Text('${visibleProducts.length} items',
                      style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              if (visibleProducts.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(35),
                  child: Center(child: Text('No products found')),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(13, 0, 13, 20),
                  itemCount: visibleProducts.length,
                  gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.69,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 13,
                  ),
                  itemBuilder: (_, i) => productCard(visibleProducts[i]),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget cartBody() {
    final items = products.where((p) => p.quantity > 0).toList();
    return Column(
      children: [
        Container(
          color: orange,
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          child: const Text('My Shopping Cart',
            style: TextStyle(color: Colors.white,
              fontWeight: FontWeight.bold, fontSize: 23)),
        ),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('Your cart is empty',
                  style: TextStyle(fontSize: 18)))
              : ListView(
                  padding: const EdgeInsets.all(15),
                  children: items.map((p) => Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: SizedBox(width: 55, height: 55,
                        child: productImage(p)),
                      title: Text(p.name),
                      subtitle: Text('₹${p.price} × ${p.quantity}'),
                      trailing: Text(
                        '₹${(p.price * p.quantity).toStringAsFixed(0)}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )).toList(),
                ),
        ),
        if (items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: orange,
                  padding: const EdgeInsets.all(16)),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text(
                      'Checkout and order system will be added next.')),
                  );
                },
                child: Text('Total ₹${total.toStringAsFixed(0)}  •  Continue'),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: tab == 0 ? homeBody()
          : tab == 1
            ? ListView(children: [
                header(),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('All Categories',
                    style: TextStyle(fontSize: 20,
                      fontWeight: FontWeight.bold)),
                ),
                categoryList(),
                ...categories.where((c) => c != 'All').map((c) =>
                  ListTile(
                    leading: const Icon(Icons.shopping_bag, color: orange),
                    title: Text(c),
                    onTap: () => setState(() {
                      category = c;
                      tab = 0;
                    }),
                  )),
              ])
            : tab == 2 ? cartBody()
            : const Center(child: Text(
                'Welcome to Mohalla Mart',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        indicatorColor: orange.withOpacity(0.15),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: orange),
            label: 'Home'),
          const NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category, color: orange),
            label: 'Categories'),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined)),
            selectedIcon: const Icon(Icons.shopping_cart, color: orange),
            label: 'Cart'),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: orange),
            label: 'Profile'),
        ],
      ),
    );
  }
}
