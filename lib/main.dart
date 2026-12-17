
import 'package:flutter/material.dart';

void main() {
  runApp(const MohallaMart());
}

const orange = Color(0xFFFF6500);
const bg = Color(0xFFFFF8F4);

class Product {
  String name;
  String category;
  String unit;
  double price;
  String emoji;

  Product(this.name, this.category, this.unit, this.price, this.emoji);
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
        fontFamily: 'Roboto',
      ),
      home: const MartHome(),
    );
  }
}

class MartHome extends StatefulWidget {
  const MartHome({super.key});

  @override
  State<MartHome> createState() => _MartHomeState();
}

class _MartHomeState extends State<MartHome> {
  int tab = 0;
  String mode = 'Customer';
  String category = 'सभी';
  String search = '';

  final TextEditingController searchController = TextEditingController();

  final List<Product> products = [
    Product('Amul Milk', 'डेयरी', '500 ml', 30, '🥛'),
    Product('Fresh Bread', 'बेकरी', '1 Pack', 40, '🍞'),
    Product('Fresh Apple', 'फल', '1 kg', 120, '🍎'),
    Product('Tomato', 'सब्जियां', '1 kg', 35, '🍅'),
    Product('Potato', 'सब्जियां', '1 kg', 30, '🥔'),
    Product('Rice', 'राशन', '1 kg', 65, '🍚'),
    Product('Banana', 'फल', '1 Dozen', 50, '🍌'),
    Product('Eggs', 'डेयरी', '6 Pieces', 45, '🥚'),
  ];

  final Map<int, int> cart = {};

  final List<Map<String, String>> categories = [
    {'name': 'सभी', 'emoji': '🛍️'},
    {'name': 'सब्जियां', 'emoji': '🥦'},
    {'name': 'डेयरी', 'emoji': '🥛'},
    {'name': 'फल', 'emoji': '🍎'},
    {'name': 'बेकरी', 'emoji': '🍞'},
    {'name': 'राशन', 'emoji': '🍚'},
  ];

  int get cartCount => cart.values.fold(0, (a, b) => a + b);

  double get total => cart.entries.fold(
      0, (sum, item) => sum + products[item.key].price * item.value);

  List<int> get filteredProducts {
    return List.generate(products.length, (i) => i).where((i) {
      final p = products[i];
      final matchesCategory =
          category == 'सभी' || p.category == category;
      final matchesSearch =
          p.name.toLowerCase().contains(search.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void addToCart(int index) {
    setState(() {
      cart[index] = (cart[index] ?? 0) + 1;
    });
  }

  void changeQuantity(int index, int amount) {
    setState(() {
      final newQty = (cart[index] ?? 0) + amount;
      if (newQty <= 0) {
        cart.remove(index);
      } else {
        cart[index] = newQty;
      }
    });
  }

  void addProduct() {
    final name = TextEditingController();
    final price = TextEditingController();
    final unit = TextEditingController(text: '1 Pack');
    final emoji = TextEditingController(text: '🛒');
    String selectedCategory = 'राशन';

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, updateDialog) => AlertDialog(
          title: const Text('नया सामान जोड़ें'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'सामान का नाम',
                    prefixIcon: Icon(Icons.shopping_bag),
                  ),
                ),
                TextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'कीमत (₹)',
                    prefixIcon: Icon(Icons.currency_rupee),
                  ),
                ),
                TextField(
                  controller: unit,
                  decoration: const InputDecoration(labelText: 'मात्रा'),
                ),
                TextField(
                  controller: emoji,
                  decoration: const InputDecoration(
                    labelText: 'इमोजी / सामान चिन्ह',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'कैटेगरी'),
                  items: categories
                      .where((c) => c['name'] != 'सभी')
                      .map((c) => DropdownMenuItem(
                            value: c['name'],
                            child: Text(c['name']!),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      updateDialog(() => selectedCategory = v);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('रद्द करें'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: orange),
              onPressed: () {
                final p = double.tryParse(price.text);
                if (name.text.trim().isEmpty || p == null || p <= 0) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(content: Text('सही नाम और कीमत भरें')),
                  );
                  return;
                }
                setState(() {
                  products.add(Product(
                    name.text.trim(),
                    selectedCategory,
                    unit.text.trim().isEmpty ? '1 Pack' : unit.text.trim(),
                    p,
                    emoji.text.trim().isEmpty ? '🛒' : emoji.text.trim(),
                  ));
                });
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(content: Text('सामान जोड़ दिया गया!')),
                );
              },
              child: const Text('जोड़ें'),
            ),
          ],
        ),
      ),
    );
  }

  void selectMode(String newMode) {
    setState(() {
      mode = newMode;
      tab = 0;
    });
    Navigator.pop(context);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: orange,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Mohalla Mart',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          if (mode == 'Shopkeeper')
            IconButton(
              onPressed: addProduct,
              icon: const Icon(Icons.add_box_outlined, size: 29),
            ),
          IconButton(
            onPressed: () => setState(() => tab = 2),
            icon: const Icon(Icons.shopping_cart, size: 28),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 15),
            child: Text('$cartCount', style: const TextStyle(fontSize: 18)),
          ),
        ],
      ),
      drawer: buildDrawer(),
      body: Column(
        children: [
          if (tab == 0 && mode == 'Customer') buildHeader(),
          Expanded(child: buildPage()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        backgroundColor: Colors.white,
        indicatorColor: orange.withOpacity(0.15),
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: orange),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
      decoration: const BoxDecoration(
        color: orange,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'आपका अपना मोहल्ला स्टोर ❤️',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(Icons.location_on, color: Colors.white),
              SizedBox(width: 5),
              Text(
                'Khushi Vihar Colony, Lucknow',
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: searchController,
            onChanged: (v) => setState(() => search = v),
            decoration: InputDecoration(
              hintText: 'सामान खोजें...',
              prefixIcon: const Icon(Icons.search, size: 28),
              suffixIcon: IconButton(
                onPressed: () {
                  searchController.clear();
                  setState(() => search = '');
                },
                icon: const Icon(Icons.close),
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPage() {
    if (mode == 'Delivery') return buildDelivery();
    if (mode == 'Shopkeeper') return buildShopkeeper();

    switch (tab) {
      case 1:
        return buildOrders();
      case 2:
        return buildCart();
      case 3:
        return buildProfile();
      default:
        return buildHome();
    }
  }

  Widget buildHome() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Shop by Category',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 105,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: categories.map((c) {
              final selected = category == c['name'];
              return GestureDetector(
                onTap: () => setState(() => category = c['name']!),
                child: Container(
                  width: 90,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: selected ? const Color(0xFFFFE5D7) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: selected ? orange : Colors.transparent,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(c['emoji']!, style: const TextStyle(fontSize: 34)),
                      const SizedBox(height: 5),
                      Text(c['name']!, style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFA000), orange],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('आज का शानदार ऑफर 🔥',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 19)),
                    SizedBox(height: 7),
                    Text('2 KM तक फ्री होम डिलीवरी',
                        style: TextStyle(color: Colors.white, fontSize: 15)),
                  ],
                ),
              ),
              Text('🛵', style: TextStyle(fontSize: 48)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('लोकप्रिय सामान',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
            Text('${filteredProducts.length} Items',
                style: const TextStyle(color: orange, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 12),
        if (filteredProducts.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: Text('कोई सामान नहीं मिला')),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredProducts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.76,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, i) {
              final index = filteredProducts[i];
              return productCard(index);
            },
          ),
      ],
    );
  }

  Widget productCard(int index) {
    final p = products[index];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Text(p.emoji, style: const TextStyle(fontSize: 65)),
            ),
          ),
          Text(p.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(p.unit, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('₹${p.price.toStringAsFixed(0)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 19)),
              if ((cart[index] ?? 0) == 0)
                ElevatedButton(
                  onPressed: () => addToCart(index),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: orange,
                    backgroundColor: const Color(0xFFFFF0E8),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: const Text('ADD'),
                )
              else
                Row(
                  children: [
                    quantityButton(Icons.remove,
                        () => changeQuantity(index, -1)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      child: Text('${cart[index]}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    quantityButton(
                        Icons.add, () => changeQuantity(index, 1)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget quantityButton(IconData icon, VoidCallback action) {
    return InkWell(
      onTap: action,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: orange,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 17),
      ),
    );
  }

  Widget buildCart() {
    if (cart.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🛒', style: TextStyle(fontSize: 75)),
            SizedBox(height: 12),
            Text('आपकी Cart खाली है',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            Text('अपना पसंदीदा सामान जोड़ें'),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: cart.keys.map((index) {
              final p = products[index];
              return Card(
                color: Colors.white,
                child: ListTile(
                  leading: Text(p.emoji, style: const TextStyle(fontSize: 34)),
                  title: Text(p.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('₹${p.price.toStringAsFixed(0)} × ${cart[index]}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      quantityButton(Icons.remove,
                          () => changeQuantity(index, -1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 9),
                        child: Text('${cart[index]}'),
                      ),
                      quantityButton(
                          Icons.add, () => changeQuantity(index, 1)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          color: Colors.white,
          child: Column(
            children: [
              billRow('कुल सामान', '₹${total.toStringAsFixed(0)}'),
              billRow('Delivery Fee', '₹0'),
              const Divider(),
              billRow('Grand Total', '₹${total.toStringAsFixed(0)}',
                  bold: true),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('ऑर्डर बटन तैयार है। पेमेंट सिस्टम अभी जोड़ना बाकी है।'),
                      ),
                    );
                  },
                  child: const Text('Proceed to Pay →',
                      style: TextStyle(fontSize: 17)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget billRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text(value,
              style: TextStyle(
                  fontSize: 18,
                  color: bold ? orange : Colors.black,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget buildOrders() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long, size: 75, color: orange),
          SizedBox(height: 12),
          Text('अभी कोई ऑर्डर नहीं है',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget buildProfile() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const CircleAvatar(
          radius: 48,
          backgroundColor: Color(0xFFFFE5D7),
          child: Icon(Icons.person, size: 55, color: orange),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text('Welcome to Mohalla Mart',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
        profileTile(Icons.receipt_long, 'My Orders', () => setState(() => tab = 1)),
        profileTile(Icons.shopping_cart, 'My Cart', () => setState(() => tab = 2)),
        profileTile(Icons.store, 'Shopkeeper Panel',
            () => selectMode('Shopkeeper')),
        profileTile(Icons.delivery_dining, 'Delivery Panel',
            () => selectMode('Delivery')),
        profileTile(Icons.location_on, 'My Address', () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Address सुविधा जल्द जोड़ी जाएगी')),
          );
        }),
      ],
    );
  }

  Widget profileTile(IconData icon, String title, VoidCallback action) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: orange),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: action,
      ),
    );
  }

  Widget buildShopkeeper() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Shopkeeper Dashboard',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: dashboardCard('कुल सामान', '${products.length}', '📦')),
            const SizedBox(width: 10),
            Expanded(child: dashboardCard('Cart Items', '$cartCount', '🛒')),
          ],
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: addProduct,
            icon: const Icon(Icons.add),
            label: const Text('नया सामान जोड़ें'),
            style: ElevatedButton.styleFrom(
                backgroundColor: orange, foregroundColor: Colors.white),
          ),
        ),
        const SizedBox(height: 20),
        const Text('आपके सामान',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        ...List.generate(products.length, (i) {
          final p = products[i];
          return Card(
            color: Colors.white,
            child: ListTile(
              leading: Text(p.emoji, style: const TextStyle(fontSize: 30)),
              title: Text(p.name),
              subtitle: Text('${p.category} • ₹${p.price}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => setState(() {
                  products.removeAt(i);
                  cart.remove(i);
                  final updated = <int, int>{};
                  cart.forEach((key, value) {
                    updated[key > i ? key - 1 : key] = value;
                  });
                  cart
                    ..clear()
                    ..addAll(updated);
                }),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget dashboardCard(String title, String value, String emoji) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 30)),
          Text(value,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
          Text(title),
        ],
      ),
    );
  }

  Widget buildDelivery() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Delivery Partner 🛵',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        dashboardCard('नए ऑर्डर', '0', '📦'),
        const SizedBox(height: 15),
        dashboardCard('पूरे किए ऑर्डर', '0', '✅'),
        const SizedBox(height: 20),
        const Text(
          'यहां डिलीवरी ऑर्डर और उनकी स्थिति दिखाई जाएगी।',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 165,
            color: orange,
            padding: const EdgeInsets.all(20),
            alignment: Alignment.bottomLeft,
            child: const Text(
              '🛍️ Mohalla Mart\nApka Apna Local Mart',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: orange),
            title: const Text('Customer Home'),
            onTap: () => selectMode('Customer'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.store, color: orange),
            title: const Text('Shopkeeper Panel'),
            onTap: () => selectMode('Shopkeeper'),
          ),
          ListTile(
            leading: const Icon(Icons.delivery_dining, color: orange),
            title: const Text('Delivery Panel'),
            onTap: () => selectMode('Delivery'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.shopping_cart, color: orange),
            title: const Text('My Cart'),
            onTap: () {
              Navigator.pop(context);
              setState(() => tab = 2);
            },
          ),
          ListTile(
            leading: const Icon(Icons.person, color: orange),
            title: const Text('My Profile'),
            onTap: () {
              Navigator.pop(context);
              setState(() => tab = 3);
            },
          ),
        ],
      ),
    );
  }
}
