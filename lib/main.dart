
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
        colorSchemeSeed: const Color(0xFFFF8C00),
        scaffoldBackgroundColor: const Color(0xFFFFF9EF),
      ),
      home: const HomePage(),
    );
  }
}

class Product {
  final String name;
  final String emoji;
  final int price;
  final String unit;

  const Product(this.name, this.emoji, this.price, this.unit);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<int, int> cart = {};
  String search = '';

  final List<Product> products = const [
    Product('Fresh Milk', '🥛', 30, '500 ml'),
    Product('Amul Butter', '🧈', 58, '100 g'),
    Product('Fresh Bread', '🍞', 40, '1 pack'),
    Product('Banana', '🍌', 50, '1 dozen'),
    Product('Apple', '🍎', 120, '1 kg'),
    Product('Potato', '🥔', 30, '1 kg'),
    Product('Tomato', '🍅', 40, '1 kg'),
    Product('Rice', '🍚', 65, '1 kg'),
    Product('Atta', '🌾', 45, '1 kg'),
    Product('Cooking Oil', '🫗', 140, '1 L'),
    Product('Eggs', '🥚', 70, '6 pieces'),
    Product('Biscuits', '🍪', 20, '1 pack'),
  ];

  int get totalItems =>
      cart.values.fold(0, (sum, quantity) => sum + quantity);

  int get totalAmount => cart.entries.fold(
        0,
        (sum, entry) =>
            sum + products[entry.key].price * entry.value,
      );

  @override
  Widget build(BuildContext context) {
    final visibleProducts = products
        .asMap()
        .entries
        .where((entry) =>
            entry.value.name.toLowerCase().contains(search.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF8C00),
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
              child: Stack(
                children: [
                  const Icon(Icons.shopping_cart, size: 29),
                  if (totalItems > 0)
                    Positioned(
                      right: -5,
                      top: -7,
                      child: CircleAvatar(
                        radius: 9,
                        backgroundColor: Colors.red,
                        child: Text(
                          '$totalItems',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                ],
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
              color: const Color(0xFFFFE9B5),
              borderRadius: BorderRadius.circular(18),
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
            onChanged: (value) => setState(() => search = value),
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
            itemCount: visibleProducts.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.78,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final entry = visibleProducts[index];
              final product = entry.value;
              final quantity = cart[entry.key] ?? 0;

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
                    Text(product.unit,
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 12)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('₹${product.price}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 17)),
                        if (quantity == 0)
                          ElevatedButton(
                            onPressed: () {
                              setState(() => cart[entry.key] = 1);
                            },
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.green.shade800,
                              backgroundColor: Colors.green.shade50,
                            ),
                            child: const Text('ADD'),
                          )
                        else
                          Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    if (quantity == 1) {
                                      cart.remove(entry.key);
                                    } else {
                                      cart[entry.key] = quantity - 1;
                                    }
                                  });
                                },
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('$quantity'),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    cart[entry.key] = quantity + 1;
                                  });
                                },
                                icon: const Icon(Icons.add_circle_outline),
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
        color: const Color(0xFFFF8C00),
        padding: const EdgeInsets.all(15),
        child: Text(
          'My Cart: $totalItems Items | Total: Rs. $totalAmount',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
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
          backgroundColor: const Color(0xFFFFE7B5),
          child: Text(emoji, style: const TextStyle(fontSize: 25)),
        ),
        const SizedBox(height: 7),
        Text(name, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
