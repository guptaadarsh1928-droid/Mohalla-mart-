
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
        scaffoldBackgroundColor: const Color(0xFFFFF7EF),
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
    {'name': 'Apple', 'price': 120, 'emoji': '🍎', 'category': 'Fruits'},
    {'name': 'Potato 1kg', 'price': 30, 'emoji': '🥔', 'category': 'Vegetables'},
    {'name': 'Rice 1kg', 'price': 65, 'emoji': '🍚', 'category': 'Grocery'},
    {'name': 'Banana', 'price': 50, 'emoji': '🍌', 'category': 'Fruits'},
    {'name': 'Tomato 1kg', 'price': 35, 'emoji': '🍅', 'category': 'Vegetables'},
    {'name': 'Cooking Oil', 'price': 150, 'emoji': '🫗', 'category': 'Grocery'},
  ];

  final Map<int, int> cart = {};

  int get totalItems =>
      cart.values.fold(0, (sum, qty) => sum + qty);

  int get totalPrice {
    int total = 0;
    cart.forEach((index, qty) {
      total += (products[index]['price'] as int) * qty;
    });
    return total;
  }

  void addProduct() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('नया सामान जोड़ें 🛍️'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'सामान का नाम',
              ),
            ),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'कीमत ₹',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final price = int.tryParse(priceController.text);

              if (name.isNotEmpty && price != null && price > 0) {
                setState(() {
                  products.add({
                    'name': name,
                    'price': price,
                    'emoji': '🛍️',
                    'category': 'Other',
                  });
                });
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('ADD'),
          ),
        ],
      ),
    );
  }

  void changeQuantity(int index, int change) {
    setState(() {
      final newQty = (cart[index] ?? 0) + change;
      if (newQty <= 0) {
        cart.remove(index);
      } else {
        cart[index] = newQty;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: const Text(
          'Mohalla Mart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: addProduct,
            icon: const Icon(Icons.add_box),
            tooltip: 'Add Product',
          ),
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Center(
              child: Badge(
                label: Text('$totalItems'),
                child: const Icon(Icons.shopping_cart, size: 27),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.deepOrange,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'नमस्ते! 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'आपका अपना मोहल्ले का स्टोर',
                  style: TextStyle(color: Colors.white, fontSize: 17),
                ),
                SizedBox(height: 12),
                Text(
                  '⚡ तेज डिलीवरी | ताजा सामान | सही दाम',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'आज की खरीदारी 🛒',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: addProduct,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Item'),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: products.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.78,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final item = products[index];
                final qty = cart[index] ?? 0;

                return Card(
                  color: Colors.white,
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item['emoji'],
                          style: const TextStyle(fontSize: 43),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          item['name'],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          item['category'],
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '₹${item['price']}',
                          style: const TextStyle(
                            fontSize: 19,
                            color: Colors.deepOrange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (qty == 0)
                          ElevatedButton(
                            onPressed: () => changeQuantity(index, 1),
                            child: const Text('ADD +'),
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconButton(
                                onPressed: () =>
                                    changeQuantity(index, -1),
                                icon: const Icon(
                                  Icons.remove_circle,
                                  color: Colors.deepOrange,
                                ),
                              ),
                              Text(
                                '$qty',
                                style: const TextStyle(fontSize: 18),
                              ),
                              IconButton(
                                onPressed: () =>
                                    changeQuantity(index, 1),
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: Colors.deepOrange,
                                ),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalItems Items',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    Text(
                      '₹$totalPrice',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: totalItems == 0
                      ? null
                      : () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('आपका कार्ट 🛒'),
                              content: Text(
                                'कुल सामान: $totalItems\n'
                                'कुल बिल: ₹$totalPrice',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context),
                                  child: const Text('ठीक है'),
                                ),
                              ],
                            ),
                          );
                        },
                  icon: const Icon(Icons.shopping_bag),
                  label: const Text('VIEW CART'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
