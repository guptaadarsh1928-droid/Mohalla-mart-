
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
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
      ),
      home: const HomePage(),
    );
  }
}

class Product {
  final String name, unit, emoji;
  final int price, oldPrice;
  const Product(this.name, this.unit, this.emoji, this.price, this.oldPrice);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Color orange = const Color(0xFFFF8C00);
  final Map<int, int> cart = {};
  String search = '';
  int tab = 0;

  final List<Product> products = const [
    Product('Amul Milk', '500 ml', '🥛', 30, 35),
    Product('Fresh Banana', '1 dozen', '🍌', 45, 60),
    Product('Fresh Apple', '1 kg', '🍎', 120, 150),
    Product('Potato', '1 kg', '🥔', 25, 35),
    Product('Tomato', '1 kg', '🍅', 30, 45),
    Product('Amul Butter', '100 g', '🧈', 58, 65),
    Product('Fresh Bread', '1 pack', '🍞', 40, 50),
    Product('Basmati Rice', '1 kg', '🍚', 90, 110),
    Product('Atta', '1 kg', '🌾', 45, 55),
    Product('Eggs', '6 pieces', '🥚', 40, 50),
    Product('Orange', '1 kg', '🍊', 70, 90),
    Product('Biscuits', '1 pack', '🍪', 20, 25),
  ];

  int get count => cart.values.fold(0, (a, b) => a + b);

  int get total => cart.entries.fold(
      0, (a, b) => a + products[b.key].price * b.value);

  @override
  Widget build(BuildContext context) {
    final items = products.asMap().entries.where((e) =>
        e.value.name.toLowerCase().contains(search.toLowerCase())).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: orange,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            color: Colors.white, size: 27),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('DELIVERING TO',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 10)),
                              Text('Khushi Vihar Colony, Lucknow',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                              Text('Delivery in 20-30 minutes',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 11)),
                            ],
                          ),
                        ),
                        const CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person, color: Colors.deepOrange),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      onChanged: (v) => setState(() => search = v),
                      decoration: InputDecoration(
                        hintText: 'Search for milk, fruits, groceries...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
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
                padding: const EdgeInsets.all(16),
                child: Container(
                  height: 160,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD54F), Color(0xFFFFA000)],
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
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13)),
                            SizedBox(height: 8),
                            Text('Grocery Shopping\nMade Easy!',
                                style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 23,
                                    color: Colors.white)),
                            SizedBox(height: 8),
                            Text('Fresh deals every day!',
                                style: TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      const Text('🛒🥦🍎',
                          style: TextStyle(fontSize: 42)),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Shop by Category',
                        style: TextStyle(
                            fontSize: 19, fontWeight: FontWeight.bold)),
                    Text('See all', style: TextStyle(color: orange)),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 115,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(12),
                  children: const [
                    Category('🥦', 'Vegetables'),
                    Category('🍎', 'Fruits'),
                    Category('🥛', 'Dairy'),
                    Category('🌾', 'Atta & Rice'),
                    Category('🍪', 'Snacks'),
                    Category('🥚', 'Eggs'),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Popular Products',
                        style: TextStyle(
                            fontSize: 19, fontWeight: FontWeight.bold)),
                    Text('Best deals',
                        style: TextStyle(color: orange)),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final entry = items[index];
                    final p = entry.value;
                    final q = cart[entry.key] ?? 0;
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              children: [
                                Center(
                                  child: Text(p.emoji,
                                      style: const TextStyle(fontSize: 57)),
                                ),
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8F5E9),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text('DEAL',
                                        style: TextStyle(
                                            fontSize: 9,
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(p.name,
                              maxLines: 1,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(p.unit,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 11)),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Text('₹${p.price}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                              const SizedBox(width: 5),
                              Text('₹${p.oldPrice}',
                                  style: const TextStyle(
                                      color: Colors.grey,
                                      decoration: TextDecoration.lineThrough,
                                      fontSize: 11)),
                            ],
                          ),
                          const SizedBox(height: 5),
                          SizedBox(
                            width: double.infinity,
                            height: 34,
                            child: q == 0
                                ? ElevatedButton(
                                    onPressed: () => setState(
                                        () => cart[entry.key] = 1),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFE8F5E9),
                                      foregroundColor: Colors.green.shade800,
                                      elevation: 0,
                                      padding: EdgeInsets.zero,
                                    ),
                                    child: const Text('ADD',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                  )
                                : Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    children: [
                                      InkWell(
                                        onTap: () => setState(() {
                                          if (q == 1) {
                                            cart.remove(entry.key);
                                          } else {
                                            cart[entry.key] = q - 1;
                                          }
                                        }),
                                        child: const Icon(Icons.remove_circle,
                                            color: Colors.green),
                                      ),
                                      Text('$q',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      InkWell(
                                        onTap: () => setState(
                                            () => cart[entry.key] = q + 1),
                                        child: const Icon(Icons.add_circle,
                                            color: Colors.green),
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: items.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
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
          if (count > 0)
            Container(
              color: Colors.green.shade700,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text('$count items  |  ₹$total',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                  ),
                  TextButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) => Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Your Cart',
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 15),
                              ...cart.entries.map((e) => ListTile(
                                    title: Text(products[e.key].name),
                                    subtitle: Text('${e.value} x ₹${products[e.key].price}'),
                                    trailing: Text('₹${e.value * products[e.key].price}'),
                                  )),
                              const Divider(),
                              Text('Total: ₹$total',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20)),
                            ],
                          ),
                        ),
                      );
                    },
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
              if (v == 2 && count > 0) {
                showModalBottomSheet(
                  context: context,
                  builder: (context) => Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('Your Cart: $count items | Total ₹$total',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                );
              }
            },
            selectedItemColor: orange,
            unselectedItemColor: Colors.grey,
            type: BottomNavigationBarType.fixed,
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

class Category extends StatelessWidget {
  final String emoji, name;
  const Category(this.emoji, this.name, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 78,
      margin: const EdgeInsets.only(right: 10),
      child: Column(
        children: [
          CircleAvatar(
            radius: 29,
            backgroundColor: const Color(0xFFFFE9C2),
            child: Text(emoji, style: const TextStyle(fontSize: 27)),
          ),
          const SizedBox(height: 7),
          Text(name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
