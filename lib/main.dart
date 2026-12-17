
import 'package:flutter/material.dart';

void main() {
  runApp(const MohallaMart());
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
        colorSchemeSeed: Colors.deepOrange,
        scaffoldBackgroundColor: const Color(0xFFFFF8F1),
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
  final List<Map<String, dynamic>> products = [
    {'name': 'Amul Milk', 'price': 30, 'emoji': '🥛', 'category': 'Dairy'},
    {'name': 'Fresh Bread', 'price': 40, 'emoji': '🍞', 'category': 'Bakery'},
    {'name': 'Fresh Apple', 'price': 120, 'emoji': '🍎', 'category': 'Fruits'},
    {'name': 'Potato 1kg', 'price': 30, 'emoji': '🥔', 'category': 'Vegetables'},
    {'name': 'Rice 1kg', 'price': 65, 'emoji': '🍚', 'category': 'Grocery'},
    {'name': 'Banana', 'price': 50, 'emoji': '🍌', 'category': 'Fruits'},
  ];

  final Map<int, int> cart = {};

  int get totalItems => cart.values.fold(0, (a, b) => a + b);

  int get totalPrice {
    int total = 0;
    cart.forEach((index, qty) {
      total += products[index]['price'] as int * qty;
    });
    return total;
  }

  void addProduct() {
    final name = TextEditingController();
    final price = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('नया सामान जोड़ें'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'सामान का नाम'),
            ),
            TextField(
              controller: price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'कीमत ₹'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('रद्द करें'),
          ),
          ElevatedButton(
            onPressed: () {
              if (name.text.trim().isNotEmpty &&
                  int.tryParse(price.text) != null) {
                setState(() {
                  products.add({
                    'name': name.text.trim(),
                    'price': int.parse(price.text),
                    'emoji': '🛍️',
                    'category': 'Other',
                  });
                });
                Navigator.pop(context);
              }
            },
            child: const Text('जोड़ें'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: const Text('Mohalla Mart',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            onPressed: addProduct,
            icon: const Icon(Icons.add_circle_outline),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Badge(
                label: Text('$totalItems'),
                child: const Icon(Icons.shopping_cart),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: Colors.deepOrange,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('नमस्ते! 👋',
                    style: TextStyle(color: Colors.white, fontSize: 22)),
                SizedBox(height: 8),
                Text('आपका अपना मोहल्ले का स्टोर',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
                SizedBox(height: 12),
                Text('⚡ तेज डिलीवरी | ताज़ा सामान | सही दाम',
                    style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('आज की खरीदारी 🛒',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.82,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final item = products[index];
                final qty = cart[index] ?? 0;
                return Card(
                  elevation: 2,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(item['emoji'],
                            style: const TextStyle(fontSize: 42)),
                        const SizedBox(height: 8),
                        Text(item['name'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 5),
                        Text('₹${item['price']}',
                            style: const TextStyle(
                                color: Colors.deepOrange,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        const Spacer(),
                        qty == 0
                            ? ElevatedButton(
                                onPressed: () {
                                  setState(() => cart[index] = 1);
                                },
                                child: const Text('ADD +'),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        if (qty == 1) {
                                          cart.remove(index);
                                        } else {
                                          cart[index] = qty - 1;
                                        }
                                      });
                                    },
                                    icon: const Icon(Icons.remove_circle),
                                  ),
                                  Text('$qty',
                                      style: const TextStyle(fontSize: 18)),
                                  IconButton(
                                    onPressed: () {
                                      setState(() => cart[index] = qty + 1);
                                    },
                                    icon: const Icon(Icons.add_circle,
                                        color: Colors.deepOrange),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            color: Colors.white,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$totalItems सामान | ₹$totalPrice',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 17)),
                ElevatedButton(
                  onPressed: totalItems == 0
                      ? null
                      : () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('आपका कार्ट 🛒'),
                              content: Text(
                                  'कुल सामान: $totalItems\nकुल कीमत: ₹$totalPrice'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('ठीक है'),
                                ),
                              ],
                            ),
                          );
                        },
                  child: const Text('VIEW CART'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
