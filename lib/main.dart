
import 'package:flutter/material.dart';

void main() {
  runApp(const MohallaMart());
}

const yellow = Color(0xFFF7E900);
const green = Color(0xFF2E9E45);
const cream = Color(0xFFFFFDEB);

class MohallaMart extends StatelessWidget {
  const MohallaMart({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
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
  int cart = 0;
  int tab = 0;
  String search = '';

  final categories = [
    ['Fruits', '🍎'],
    ['Vegetables', '🥦'],
    ['Dairy', '🥛'],
    ['Atta & Rice', '🌾'],
    ['Snacks', '🍪'],
    ['Drinks', '🥤'],
    ['Personal Care', '🧴'],
    ['Household', '🧹'],
  ];

  final products = [
    ['Fresh Apples', '₹120', '1 kg',
      'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=400'],
    ['Fresh Milk', '₹30', '500 ml',
      'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400'],
    ['Fresh Bananas', '₹40', '1 dozen',
      'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400'],
    ['Fresh Tomatoes', '₹30', '500 g',
      'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=400'],
    ['Fresh Carrots', '₹40', '500 g',
      'https://images.unsplash.com/photo-1445282768818-728615cc910a?w=400'],
    ['Fresh Bread', '₹40', '1 pack',
      'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400'],
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = products.where((p) =>
      p[0].toLowerCase().contains(search.toLowerCase())).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // HEADER
            Container(
              color: yellow,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shopping_basket,
                          size: 34, color: Colors.black),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'MOHALLA MART',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.person, size: 30),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('DELIVERY IN 14 MINUTES',
                      style: TextStyle(
                          fontWeight: FontWeight.w900, fontSize: 19)),
                  const SizedBox(height: 5),
                  const Row(
                    children: [
                      Icon(Icons.location_on, size: 18),
                      SizedBox(width: 4),
                      Text('Khushi Vihar Colony, Lucknow',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    onChanged: (v) => setState(() => search = v),
                    decoration: InputDecoration(
                      hintText: 'Search for groceries...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // OFFER BANNER
            Padding(
              padding: const EdgeInsets.all(14),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: green,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SPECIAL OFFER',
                              style: TextStyle(
                                  color: yellow,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: 8),
                          Text('Fresh Grocery\nAt Your Doorstep!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                              )),
                          SizedBox(height: 8),
                          Text('Shop now at Mohalla Mart',
                              style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                    Text('🛒', style: TextStyle(fontSize: 65)),
                  ],
                ),
              ),
            ),

            // CATEGORIES
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Shop by Category',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w900)),
            ),

            GridView.builder(
              padding: const EdgeInsets.all(14),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: .85,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, i) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(categories[i][1],
                          style: const TextStyle(fontSize: 30)),
                      const SizedBox(height: 6),
                      Text(categories[i][0],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                );
              },
            ),

            // PRODUCTS
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Popular Products',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w900)),
                  Text('${filtered.length} items'),
                ],
              ),
            ),

            GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: .67,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, i) {
                final p = filtered[i];
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Center(
                          child: Image.network(
                            p[3],
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                const Text('🛒',
                                    style: TextStyle(fontSize: 65)),
                          ),
                        ),
                      ),
                      Text(p[0],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold)),
                      Text(p[2],
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(p[1],
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900)),
                          ElevatedButton(
                            onPressed: () {
                              setState(() => cart++);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${p[0]} added to cart'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12),
                            ),
                            child: const Text('ADD +'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tab,
        onTap: (v) {
          setState(() => tab = v);
          if (v == 2) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Cart items: $cart')),
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: green,
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.grid_view), label: 'Categories'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.shopping_cart),
              label: 'Cart ($cart)'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
