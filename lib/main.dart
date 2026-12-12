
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
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF7900),
        ),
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
  int cartCount = 0;
  int selectedTab = 0;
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
    {
      'name': 'Fresh Tomatoes',
      'price': '₹30',
      'unit': '500 g',
      'image': 'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=400'
    },
    {
      'name': 'Fresh Apples',
      'price': '₹120',
      'unit': '1 kg',
      'image': 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=400'
    },
    {
      'name': 'Fresh Milk',
      'price': '₹30',
      'unit': '500 ml',
      'image': 'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=400'
    },
    {
      'name': 'Fresh Bananas',
      'price': '₹40',
      'unit': '1 dozen',
      'image': 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=400'
    },
    {
      'name': 'Fresh Carrots',
      'price': '₹40',
      'unit': '500 g',
      'image': 'https://images.unsplash.com/photo-1445282768818-728615cc910a?w=400'
    },
    {
      'name': 'Bread',
      'price': '₹40',
      'unit': '1 pack',
      'image': 'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=400'
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = products.where((p) =>
      p['name']!.toLowerCase().contains(search.toLowerCase())
    ).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [

            // HEADER
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shopping_basket,
                          color: Color(0xFFFF7900), size: 32),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Mohalla Mart',
                          style: TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFF7900),
                          ),
                        ),
                      ),
                      CircleAvatar(
                        backgroundColor: const Color(0xFFFFF0E3),
                        child: IconButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Profile coming soon')),
                            );
                          },
                          icon: const Icon(Icons.person,
                              color: Color(0xFFFF7900)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Icon(Icons.location_on,
                          color: Color(0xFFFF7900)),
                      SizedBox(width: 6),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('DELIVERING TO',
                              style: TextStyle(fontSize: 10)),
                          Text(
                            'Khushi Vihar Colony, Lucknow',
                            style: TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    onChanged: (value) {
                      setState(() => search = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search for groceries...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: const Color(0xFFF3F3F3),
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // DELIVERY STRIP
            Container(
              color: const Color(0xFFFFF0E3),
              padding: const EdgeInsets.all(13),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bolt, color: Color(0xFFFF7900)),
                  SizedBox(width: 7),
                  Text(
                    'FAST DELIVERY  |  YOUR LOCAL GROCERY STORE',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      color: Color(0xFF9B4A00),
                    ),
                  ),
                ],
              ),
            ),

            // BANNER
            Padding(
              padding: const EdgeInsets.all(15),
              child: Container(
                height: 175,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFF7900),
                      Color(0xFFFFB347),
                    ],
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('WELCOME TO MOHALLA MART',
                        style: TextStyle(
                            color: Colors.white, fontSize: 12)),
                    SizedBox(height: 10),
                    Text(
                      'Fresh Grocery\nAt Your Doorstep!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 27,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Your neighbourhood, your grocery store.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),

            // CATEGORIES
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Shop By Category',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),

            GridView.builder(
              padding: const EdgeInsets.all(14),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                childAspectRatio: 0.85,
                crossAxisSpacing: 10,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(categories[index][1],
                          style: const TextStyle(fontSize: 30)),
                      const SizedBox(height: 7),
                      Text(
                        categories[index][0],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                );
              },
            ),

            // PRODUCT TITLE
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Popular Products',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${filtered.length} items',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            // PRODUCTS
            GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final product = filtered[index];

                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Center(
                          child: Image.network(
                            product['image']!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stack) =>
                                const Icon(Icons.shopping_basket,
                                    size: 65,
                                    color: Color(0xFFFF7900)),
                          ),
                        ),
                      ),
                      Text(
                        product['name']!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product['unit']!,
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 12),
                      ),
                      const SizedBox(height: 9),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            product['price']!,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17),
                          ),
                          SizedBox(
                            height: 34,
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() => cartCount++);
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        '${product['name']} added to cart'),
                                    duration:
                                        const Duration(seconds: 1),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    const Color(0xFFFF7900),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 13),
                              ),
                              child: const Text('ADD +'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),

      // BOTTOM MENU
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedTab,
        onTap: (index) {
          setState(() => selectedTab = index);
          if (index == 2) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Cart items: $cartCount')),
            );
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFFF7900),
        unselectedItemColor: Colors.grey,
        items: [
          const BottomNavigationBarItem(
              icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.grid_view), label: 'Categories'),
          BottomNavigationBarItem(
              icon: const Icon(Icons.shopping_cart),
              label: 'Cart ($cartCount)'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
