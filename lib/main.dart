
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
        primarySwatch: Colors.orange,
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
  final Map<String, int> cart = {};

  final List<Map<String, dynamic>> products = [
    {'name': 'Aata', 'price': 250, 'icon': '🌾'},
    {'name': 'Rice', 'price': 300, 'icon': '🍚'},
    {'name': 'Milk', 'price': 60, 'icon': '🥛'},
    {'name': 'Sugar', 'price': 50, 'icon': '🍬'},
    {'name': 'Oil', 'price': 150, 'icon': '🫗'},
    {'name': 'Potato', 'price': 30, 'icon': '🥔'},
  ];

  int get totalItems =>
      cart.values.fold(0, (sum, quantity) => sum + quantity);

  int get totalPrice {
    int total = 0;
    for (var product in products) {
      total += (cart[product['name']] ?? 0) *
          (product['price'] as int);
    }
    return total;
  }

  void add(String name) {
    setState(() {
      cart[name] = (cart[name] ?? 0) + 1;
    });
  }

  void remove(String name) {
    setState(() {
      int quantity = cart[name] ?? 0;
      if (quantity > 1) {
        cart[name] = quantity - 1;
      } else {
        cart.remove(name);
      }
    });
  }

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartPage(
          cart: cart,
          products: products,
          add: add,
          remove: remove,
        ),
      ),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text(
          'Mohalla Mart',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: openCart,
            child: Text(
              'Cart: $totalItems 🛒',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.orange.shade50,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Khushi Vihar Colony, Lucknow',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('Fresh Grocery at Your Doorstep'),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Grocery Products',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {
                final p = products[index];
                final name = p['name'] as String;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: Text(
                      p['icon'],
                      style: const TextStyle(fontSize: 30),
                    ),
                    title: Text(name),
                    subtitle: Text('₹${p['price']}'),
                    trailing: ElevatedButton(
                      onPressed: () => add(name),
                      child: const Text('ADD +'),
                    ),
                  ),
                );
              },
            ),
          ),
          if (totalItems > 0)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.orange,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: openCart,
                child: Text(
                  'VIEW CART ($totalItems)  •  ₹$totalPrice',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  final Map<String, int> cart;
  final List<Map<String, dynamic>> products;
  final Function(String) add;
  final Function(String) remove;

  const CartPage({
    super.key,
    required this.cart,
    required this.products,
    required this.add,
    required this.remove,
  });

  @override
  Widget build(BuildContext context) {
    final selected = products
        .where((p) => (cart[p['name']] ?? 0) > 0)
        .toList();

    int total = 0;
    for (var p in selected) {
      total += (cart[p['name']] ?? 0) *
          (p['price'] as int);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.orange,
      ),
      body: selected.isEmpty
          ? const Center(child: Text('Your Cart is Empty'))
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    children: selected.map((p) {
                      final name = p['name'] as String;
                      final quantity = cart[name] ?? 0;

                      return ListTile(
                        leading: Text(
                          p['icon'],
                          style: const TextStyle(fontSize: 28),
                        ),
                        title: Text(name),
                        subtitle: Text('₹${p['price']} each'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => remove(name),
                              icon: const Icon(Icons.remove_circle),
                            ),
                            Text('$quantity'),
                            IconButton(
                              onPressed: () => add(name),
                              icon: const Icon(
                                Icons.add_circle,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Total Amount: ₹$total',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(15),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Order feature coming soon!',
                                ),
                              ),
                            );
                          },
                          child: const Text('PLACE ORDER'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
