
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
        primaryColor: const Color(0xFF0C831F),
        scaffoldBackgroundColor: const Color(0xFFF7F8F7),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class Product {
  final String name;
  final String price;
  final String emoji;

  const Product(this.name, this.price, this.emoji);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Product> products = const [
    Product('Amul Milk', '₹30', '🥛'),
    Product('Fresh Bread', '₹40', '🍞'),
    Product('Basmati Rice', '₹80', '🍚'),
    Product('Aashirvaad Atta', '₹55', '🌾'),
    Product('Cooking Oil', '₹140', '🛢️'),
    Product('Fresh Apples', '₹120', '🍎'),
    Product('Potato', '₹25', '🥔'),
    Product('Tomato', '₹30', '🍅'),
  ];
final Map<int, int> cart = {};

int get totalItems =>
    cart.values.fold(0, (sum, quantity) => sum + quantity);

int get totalAmount => cart.entries.fold(
  0,
  (sum, entry) =>
      sum +
      (int.parse(products[entry.key].price.replaceAll('₹', '')) *
          entry.value),
);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0C831F),
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MOHALLA MART',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Khushi Vihar Colony, Lucknow',
                style: TextStyle(fontSize: 11)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Badge(
                label: Text('$totalItems'),
                isLabelVisible: totalItems > 0,
                child: const Icon(Icons.shopping_cart, size: 27),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9C7),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GROCERY SHOPPING',
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Sab kuch ghar ke paas!',
                    style: TextStyle(
                        fontSize: 23, fontWeight: FontWeight.bold)),
                Text('Aapka apna Mohalla Mart 🛒'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            decoration: InputDecoration(
              hintText: 'Search grocery products...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text('Shop by Category',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              CategoryItem('🥦', 'Vegetables'),
              CategoryItem('🍎', 'Fruits'),
              CategoryItem('🥛', 'Dairy'),
              CategoryItem('🌾', 'Atta & Rice'),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Popular Products',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.82,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final product = products[index];
              final quantity = cart[index] ?? 0;

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Center(
                        child: Text(product.emoji,
                            style: const TextStyle(fontSize: 55)),
                      ),
                    ),
                    Text(product.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(product.price,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17)),
                        quantity == 0
                            ? ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    cart[index] = 1;
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.green.shade800,
                                  backgroundColor: Colors.green.shade50,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                ),
                                child: const Text('ADD'),
                              )
                            : Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        if (quantity == 1) {
                                          cart.remove(index);
                                        } else {
                                          cart[index] = quantity - 1;
                                        }
                                      });
                                    },
                                    icon: const Icon(
                                        Icons.remove_circle_outline),
                                  ),
                                  Text('$quantity'),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        cart[index] = quantity + 1;
                                      });
                                    },
                                    icon: const Icon(
                                        Icons.add_circle_outline),
                                  ),
                                ],
                              ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        color: const Color(0xFF0C831F),
        padding: const EdgeInsets.all(15),
        child: Text(
          '🛒 My Cart: $totalItems Items |
          Total: ₹$totalAmount',
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 17),
        ),
      ),
    );
  }
}

class CategoryItem extends StatelessWidget {
  final String emoji;
  final String name;

  const CategoryItem(this.emoji, this.name, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 27,
          backgroundColor: const Color(0xFFE7F5E9),
          child: Text(emoji, style: const TextStyle(fontSize: 25)),
        ),
        const SizedBox(height: 7),
        Text(name, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
