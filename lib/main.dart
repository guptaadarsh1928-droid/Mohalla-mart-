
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
        scaffoldBackgroundColor: Colors.white,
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
  final Map<int, int> cart = {};

  final List<Map<String, dynamic>> products = [
    {'name': 'Aata', 'price': 250, 'emoji': '🌾'},
    {'name': 'Rice', 'price': 60, 'emoji': '🍚'},
    {'name': 'Milk', 'price': 30, 'emoji': '🥛'},
    {'name': 'Sugar', 'price': 45, 'emoji': '🧂'},
    {'name': 'Oil', 'price': 150, 'emoji': '🫗'},
    {'name': 'Potato', 'price': 30, 'emoji': '🥔'},
    {'name': 'Tomato', 'price': 40, 'emoji': '🍅'},
    {'name': 'Banana', 'price': 50, 'emoji': '🍌'},
  ];

  int get cartCount =>
      cart.values.fold(0, (sum, quantity) => sum + quantity);

  int get total {
    int amount = 0;
    cart.forEach((id, quantity) {
      amount += products[id]['price'] as int * quantity;
    });
    return amount;
  }

  void updateCart(int id, int quantity) {
    setState(() {
      if (quantity <= 0) {
        cart.remove(id);
      } else {
        cart[id] = quantity;
      }
    });
  }

  void openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartPage(
          products: products,
          cart: cart,
          onUpdate: updateCart,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        title: const Text(
          'Mohalla Mart 🛒',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: openCart,
            child: Text(
              'Cart: $cartCount',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.orange.shade50,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome to Mohalla Mart!',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('Fresh Grocery at Your Doorstep'),
                  SizedBox(height: 8),
                  Text('📍 Khushi Vihar Colony, Lucknow'),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Popular Products',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: products.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.95,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final product = products[index];

                return Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          product['emoji'],
                          style: const TextStyle(fontSize: 38),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product['name'],
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text('₹${product['price']}'),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            updateCart(
                              index,
                              (cart[index] ?? 0) + 1,
                            );
                          },
                          child: const Text('ADD +'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  final List<Map<String, dynamic>> products;
  final Map<int, int> cart;
  final Function(int, int) onUpdate;

  const CartPage({
    super.key,
    required this.products,
    required this.cart,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    int total = 0;

    cart.forEach((id, quantity) {
      total += (products[id]['price'] as int) * quantity;
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Shopping Cart 🛒'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: cart.isEmpty
          ? const Center(
              child: Text(
                'Your Cart is Empty!',
                style: TextStyle(fontSize: 20),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    children: cart.entries.map((entry) {
                      int id = entry.key;
                      int quantity = entry.value;
                      final product = products[id];

                      return Card(
                        margin: const EdgeInsets.all(8),
                        child: ListTile(
                          leading: Text(
                            product['emoji'],
                            style: const TextStyle(fontSize: 30),
                          ),
                          title: Text(product['name']),
                          subtitle: Text(
                            '₹${product['price']} x $quantity = ₹${product['price'] * quantity}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                                  onUpdate(id, quantity - 1);
                                },
                                icon: const Icon(
                                  Icons.remove_circle,
                                  color: Colors.orange,
                                ),
                              ),
                              Text('$quantity'),
                              IconButton(
                                onPressed: () {
                                  onUpdate(id, quantity + 1);
                                },
                                icon: const Icon(
                                  Icons.add_circle,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(20),
                  width: double.infinity,
                  child: Column(
                    children: [
                      Text(
                        'Total Bill: ₹$total',
                        style: const TextStyle(
                          fontSize: 23,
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
                            padding: const EdgeInsets.all(14),
                          ),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Order system will be added next!',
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
