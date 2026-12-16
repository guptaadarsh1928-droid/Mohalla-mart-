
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
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
      ),
      home: const HomePage(),
    );
  }
}

class Product {
  final String name, emoji, unit;
  final int price;
  const Product(this.name, this.emoji, this.unit, this.price);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Map<int, int> cart = {};
  final TextEditingController searchController =
      TextEditingController();

  String search = '';
  String category = 'All';
  int tab = 0;

  final List<List<dynamic>> baseProducts = const [
    ['Milk', '🥛', 'Dairy', 30],
    ['Curd', '🥣', 'Dairy', 35],
    ['Butter', '🧈', 'Dairy', 58],
    ['Paneer', '🧀', 'Dairy', 90],
    ['Cheese', '🧀', 'Dairy', 100],
    ['Ghee', '🫙', 'Dairy', 150],
    ['Banana', '🍌', 'Fruits', 45],
    ['Apple', '🍎', 'Fruits', 120],
    ['Orange', '🍊', 'Fruits', 70],
    ['Mango', '🥭', 'Fruits', 100],
    ['Grapes', '🍇', 'Fruits', 80],
    ['Papaya', '🍈', 'Fruits', 50],
    ['Watermelon', '🍉', 'Fruits', 40],
    ['Pomegranate', '🍎', 'Fruits', 140],
    ['Potato', '🥔', 'Vegetables', 25],
    ['Tomato', '🍅', 'Vegetables', 30],
    ['Onion', '🧅', 'Vegetables', 35],
    ['Carrot', '🥕', 'Vegetables', 40],
    ['Cabbage', '🥬', 'Vegetables', 30],
    ['Cauliflower', '🥦', 'Vegetables', 40],
    ['Brinjal', '🍆', 'Vegetables', 35],
    ['Capsicum', '🫑', 'Vegetables', 50],
    ['Cucumber', '🥒', 'Vegetables', 30],
    ['Spinach', '🥬', 'Vegetables', 25],
    ['Green Chilli', '🌶️', 'Vegetables', 20],
    ['Rice', '🍚', 'Rice & Atta', 65],
    ['Basmati Rice', '🍚', 'Rice & Atta', 90],
    ['Wheat Atta', '🌾', 'Rice & Atta', 45],
    ['Besan', '🟡', 'Rice & Atta', 70],
    ['Maida', '🌾', 'Rice & Atta', 40],
    ['Sugar', '🍬', 'Rice & Atta', 45],
    ['Salt', '🧂', 'Rice & Atta', 20],
    ['Poha', '🍚', 'Rice & Atta', 50],
    ['Dal Arhar', '🫘', 'Pulses', 120],
    ['Dal Masoor', '🫘', 'Pulses', 90],
    ['Chana Dal', '🫘', 'Pulses', 85],
    ['Moong Dal', '🫘', 'Pulses', 110],
    ['Rajma', '🫘', 'Pulses', 130],
    ['Chole', '🫘', 'Pulses', 100],
    ['Cooking Oil', '🫗', 'Oil & Spices', 140],
    ['Mustard Oil', '🫗', 'Oil & Spices', 160],
    ['Turmeric', '🟡', 'Oil & Spices', 35],
    ['Red Chilli', '🌶️', 'Oil & Spices', 45],
    ['Cumin', '🟤', 'Oil & Spices', 55],
    ['Coriander', '🌿', 'Oil & Spices', 40],
    ['Black Pepper', '⚫', 'Oil & Spices', 70],
    ['Tea', '🍵', 'Snacks & Drinks', 100],
    ['Coffee', '☕', 'Snacks & Drinks', 120],
    ['Biscuits', '🍪', 'Snacks & Drinks', 20],
    ['Bread', '🍞', 'Snacks & Drinks', 40],
    ['Noodles', '🍜', 'Snacks & Drinks', 15],
  ];

  final List<List<dynamic>> packs = const [
    ['Small', 1, 'pack'],
    ['Regular', 2, 'pack'],
    ['Large', 3, 'pack'],
    ['Family', 4, 'pack'],
    ['Value', 5, 'pack'],
    ['500 g', 2, 'pack'],
    ['1 kg', 4, 'pack'],
    ['2 kg', 8, 'pack'],
    ['5 kg', 20, 'pack'],
    ['10 kg', 40, 'pack'],
  ];

  late final List<Product> products = List.generate(500, (i) {
    final item = baseProducts[i ~/ 10];
    final pack = packs[i % 10];
    final price = ((item[3] as int) * (pack[1] as int) / 4).round();
    return Product(
      '${item[0]} ${pack[0]}',
      item[1],
      pack[2],
      price < 5 ? 5 : price,
    );
  });

  int get totalItems =>
      cart.values.fold(0, (sum, value) => sum + value);

  int get total =>
      cart.entries.fold(0, (sum, e) =>
          sum + products[e.key].price * e.value);

  @override
  Widget build(BuildContext context) {
    final categories = [
      'All',
      'Fruits',
      'Vegetables',
      'Dairy',
      'Rice & Atta',
      'Pulses',
      'Oil & Spices',
      'Snacks & Drinks'
    ];

    final visible = products.asMap().entries.where((e) {
      final matchesSearch =
          e.value.name.toLowerCase().contains(search.toLowerCase());
      final matchesCategory = category == 'All' ||
          baseProducts[e.key ~/ 10][2] == category;
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: const Color(0xFFFF8C00),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.location_on,
                            color: Colors.white, size: 28),
                        SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('DELIVERING TO',
                                  style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11)),
                              Text('Khushi Vihar Colony, Lucknow',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                              Text('Your local grocery store',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11)),
                            ],
                          ),
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person,
                              color: Colors.deepOrange),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: searchController,
                      onChanged: (v) => setState(() => search = v),
                      decoration: InputDecoration(
                        hintText: 'Search 500+ grocery products',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Container(
                  height: 165,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFFD54F),
                        Color(0xFFFF9800)
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('MOHALLA MART',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold)),
                            SizedBox(height: 8),
                            Text('Grocery at\nyour doorstep!',
                                style: TextStyle(
                                    fontSize: 25,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900)),
                            SizedBox(height: 7),
                            Text('Freshness • Quality • Savings'),
                          ],
                        ),
                      ),
                      const Text('🛒🥦🍎',
                          style: TextStyle(fontSize: 43)),
                    ],
                  ),
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('Shop by Category',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
              ),
            ),

            SliverToBoxAdapter(
              child: SizedBox(
                height: 112,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(12),
                  children: [
                    for (final c in categories)
                      GestureDetector(
                        onTap: () => setState(() => category = c),
                        child: Container(
                          width: 83,
                          margin: const EdgeInsets.only(right: 9),
                          decoration: BoxDecoration(
                            color: category == c
                                ? const Color(0xFFFFE0B2)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: category == c
                                  ? Colors.orange
                                  : Colors.transparent,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                c == 'All' ? '🛍️' :
                                c == 'Fruits' ? '🍎' :
                                c == 'Vegetables' ? '🥦' :
                                c == 'Dairy' ? '🥛' :
                                c == 'Rice & Atta' ? '🌾' :
                                c == 'Pulses' ? '🫘' :
                                c == 'Oil & Spices' ? '🫙' : '🍪',
                                style: const TextStyle(fontSize: 26),
                              ),
                              const SizedBox(height: 5),
                              Text(c,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 10)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Text(
                  category == 'All' ? 'Popular Products' : category,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            if (visible.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('No products found')),
                ),
              ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final entry = visible[index];
                    final p = entry.value;
                    final q = cart[entry.key] ?? 0;

                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              children: [
                                Center(
                                  child: Text(p.emoji,
                                      style: const TextStyle(fontSize: 55)),
                                ),
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: const Text('DEAL',
                                        style: TextStyle(
                                            color: Colors.green,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(p.name,
                              maxLines: 1,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14)),
                          Text(p.unit,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 11)),
                          const SizedBox(height: 5),
                          Text('₹${p.price}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17)),
                          const SizedBox(height: 5),
                          SizedBox(
                            height: 34,
                            width: double.infinity,
                            child: q == 0
                                ? ElevatedButton(
                                    onPressed: () => setState(
                                        () => cart[entry.key] = 1),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green.shade50,
                                      foregroundColor: Colors.green.shade800,
                                      elevation: 0,
                                    ),
                                    child: const Text('ADD'),
                                  )
                                : Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    children: [
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        onPressed: () => setState(() {
                                          if (q == 1) {
                                            cart.remove(entry.key);
                                          } else {
                                            cart[entry.key] = q - 1;
                                          }
                                        }),
                                        icon: const Icon(
                                            Icons.remove_circle,
                                            color: Colors.green),
                                      ),
                                      Text('$q'),
                                      IconButton(
                                        padding: EdgeInsets.zero,
                                        onPressed: () => setState(
                                            () => cart[entry.key] = q + 1),
                                        icon: const Icon(Icons.add_circle,
                                            color: Colors.green),
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: visible.length,
                ),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 11,
                  mainAxisSpacing: 11,
                  childAspectRatio: 0.70,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (totalItems > 0)
            Container(
              color: Colors.green.shade700,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text('$totalItems Items  |  ₹$total',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                  ),
                  TextButton(
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('My Cart',
                                  style: TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              ...cart.entries.map((e) => ListTile(
                                title: Text(products[e.key].name),
                                subtitle: Text('${e.value} x ₹${products[e.key].price}'),
                                trailing: Text('₹${e.value * products[e.key].price}'),
                              )),
                              const Divider(),
                              Text('Total: ₹$total',
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    child: const Text('VIEW CART →',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          BottomNavigationBar(
            currentIndex: tab,
            onTap: (v) {
              setState(() => tab = v);
              if (v == 2) {
                showModalBottomSheet(
                  context: context,
                  builder: (context) => Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Cart: $totalItems Items | Total ₹$total',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              }
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFFFF8C00),
            items: const [
              BottomNavigationBarItem(
                  icon: Icon(Icons.home), label: 'Home'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view), label: 'Categories'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_cart), label: 'Cart'),
              BottomNavigationBarItem(
                  icon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        ],
      ),
    );
  }
}
