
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
        colorSchemeSeed: Colors.orange,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int cartCount = 0;
  String search = '';

  final products = [
    ['Aata 5kg', '₹220', '🌾'],
    ['Rice 5kg', '₹280', '🍚'],
    ['Milk 1L', '₹60', '🥛'],
    ['Sugar 1kg', '₹48', '🧂'],
    ['Potato 1kg', '₹30', '🥔'],
    ['Onion 1kg', '₹40', '🧅'],
    ['Cooking Oil 1L', '₹140', '🫗'],
    ['Maggi Pack', '₹14', '🍜'],
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = products.where((p) =>
        p[0].toLowerCase().contains(search.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        title: const Text(
          'Mohalla Mart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Badge(
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Khushi Vihar Colony, Lucknow',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              hintText: 'Search grocery products...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onChanged: (value) => setState(() => search = value),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to Mohalla Mart!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('Your Local Grocery Store'),
                SizedBox(height: 8),
                Text('Fresh Grocery at Your Doorstep 🛵'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Shop by Category',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              Chip(label: Text('🥦 Vegetables')),
              Chip(label: Text('🍎 Fruits')),
              Chip(label: Text('🥛 Dairy')),
              Chip(label: Text('🍚 Grocery')),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Popular Products',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.85,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final p = filtered[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(p[2], style: const TextStyle(fontSize: 38)),
                      const SizedBox(height: 8),
                      Text(p[0],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold)),
                      Text(p[1]),
                      const SizedBox(height: 6),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        onPressed: () {
                          setState(() => cartCount++);
                        },
                        child: const Text('Add to Cart'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
