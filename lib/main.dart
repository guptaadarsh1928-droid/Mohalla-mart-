
import 'package:flutter/material.dart';

void main() {
  runApp(const MohallaMart());
}

const orange = Color(0xFFFF7900);
const cream = Color(0xFFFFFDF5);
const green = Color(0xFF238B20);

class MohallaMart extends StatelessWidget {
  const MohallaMart({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mohalla Mart',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorSchemeSeed: orange,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class Category {
  final String name;
  final String emoji;

  const Category(this.name, this.emoji);
}

class Product {
  final String name;
  final String emoji;
  final int price;

  Product(this.name, this.emoji, this.price);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;
  String search = '';
  final Map<String, int> cart = {};

  final List<Category> grocery = const [
    Category('Vegetables & Fruits', '🍉'),
    Category('Atta, Rice & Dal', '🌾'),
    Category('Oil, Ghee & Masala', '🫙'),
    Category('Dairy, Bread & Eggs', '🥛'),
    Category('Bakery & Biscuits', '🍞'),
    Category('Dry Fruits & Cereals', '🥜'),
    Category('Chicken, Meat & Fish', '🍗'),
    Category('Kitchenware & Appliances', '🍳'),
  ];

  final List<Category> snacks = const [
    Category('Chips & Namkeen', '🍟'),
    Category('Sweets & Chocolates', '🍫'),
    Category('Drinks & Juices', '🧃'),
    Category('Tea, Coffee & Milk Drinks', '☕'),
    Category('Instant Food', '🍜'),
    Category('Sauces & Spreads', '🥫'),
    Category('Paan Corner', '🌿'),
    Category('Ice Creams', '🍨'),
  ];

  final List<Product> products = [
    Product('Amul Milk', '🥛', 30),
    Product('Fresh Tomato', '🍅', 35),
    Product('Bread Pav', '🍞', 20),
    Product('Fresh Apple', '🍎', 120),
    Product('Potato', '🥔', 25),
    Product('Cooking Oil', '🫗', 140),
    Product('Lays Chips', '🍟', 20),
    Product('Chocolate', '🍫', 40),
  ];

  int get cartCount =>
      cart.values.fold(0, (sum, quantity) => sum + quantity);

  int get cartTotal {
    int total = 0;
    for (var product in products) {
      total += product.price * (cart[product.name] ?? 0);
    }
    return total;
  }

  void addProduct(Product product) {
    setState(() {
      cart[product.name] = (cart[product.name] ?? 0) + 1;
    });
  }

  void changeQuantity(Product product, int amount) {
    setState(() {
      int newQty = (cart[product.name] ?? 0) + amount;
      if (newQty <= 0) {
        cart.remove(product.name);
      } else {
        cart[product.name] = newQty;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _searchBar(),
            _topCategories(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 110),
                children: [
                  _categorySection('Grocery & Kitchen', grocery),
                  _categorySection('Snacks & Drinks', snacks),
                  _productSection(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedTab,
        selectedItemColor: orange,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        iconSize: 21,
        onTap: (index) {
          setState(() => selectedTab = index);
          if (index == 2) _showCart();
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Cart',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_offer_outlined),
            label: 'Offers',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
      floatingActionButton: cartCount > 0
          ? FloatingActionButton.extended(
              backgroundColor: green,
              foregroundColor: Colors.white,
              onPressed: _showCart,
              icon: const Icon(Icons.shopping_basket_outlined),
              label: Text('View Cart  •  $cartCount items'),
            )
          : null,
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _searchBar() {
    return Container(
      color: cream,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.black12),
              ),
              child: TextField(
                onChanged: (value) {
                  setState(() => search = value);
                },
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search, size: 25),
                  hintText: 'Search for atta, dal, coke and ...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.only(top: 15),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            height: 54,
            width: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.graphic_eq, size: 27),
          ),
        ],
      ),
    );
  }

  Widget _topCategories() {
    final items = [
      ('All', Icons.shopping_bag_outlined),
      ('Winter', Icons.ac_unit),
      ('Electronics', Icons.headphones_outlined),
      ('Beauty', Icons.face_retouching_natural),
      ('Pharmacy', Icons.medical_services_outlined),
    ];

    return Container(
      color: cream,
      height: 78,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        itemBuilder: (context, index) {
          return SizedBox(
            width: 94,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(items[index].$2, size: 22),
                const SizedBox(height: 5),
                Text(
                  items[index].$1,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _categorySection(String title, List<Category> categories) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 20, 13, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 9,
              mainAxisSpacing: 13,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final item = categories[index];
              return Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5F3),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Center(
                        child: Text(
                          item.emoji,
                          style: const TextStyle(fontSize: 37),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _productSection() {
    final filtered = products
        .where((p) =>
            p.name.toLowerCase().contains(search.toLowerCase()))
        .toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 20, 13, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'आज के शानदार ऑफर 🔥',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 13),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final p = filtered[index];
              int qty = cart[p.name] ?? 0;

              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.black12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Center(
                        child: Text(
                          p.emoji,
                          style: const TextStyle(fontSize: 58),
                        ),
                      ),
                    ),
                    Text(
                      p.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '₹${p.price}',
                      style: const TextStyle(
                        color: orange,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 5),
                    if (qty == 0)
                      SizedBox(
                        width: double.infinity,
                        height: 34,
                        child: OutlinedButton(
                          onPressed: () => addProduct(p),
                          child: const Text('ADD'),
                        ),
                      )
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => changeQuantity(p, -1),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('$qty'),
                          IconButton(
                            onPressed: () => addProduct(p),
                            icon: const Icon(Icons.add_circle_outline),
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
    );
  }

  void _showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            return Padding(
              padding: const EdgeInsets.all(18),
              child: SizedBox(
                height: 420,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'My Cart',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView(
                        children: products.where((p) =>
                            (cart[p.name] ?? 0) > 0).map((p) {
                          return ListTile(
                            leading: Text(p.emoji,
                                style: const TextStyle(fontSize: 30)),
                            title: Text(p.name),
                            subtitle: Text('₹${p.price}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () {
                                    changeQuantity(p, -1);
                                    updateSheet(() {});
                                  },
                                  icon: const Icon(Icons.remove),
                                ),
                                Text('${cart[p.name] ?? 0}'),
                                IconButton(
                                  onPressed: () {
                                    addProduct(p);
                                    updateSheet(() {});
                                  },
                                  icon: const Icon(Icons.add),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Grand Total',
                            style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold)),
                        Text(
                          '₹$cartTotal',
                          style: const TextStyle(
                            fontSize: 22,
                            color: orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: orange,
                          padding: const EdgeInsets.all(14),
                        ),
                        onPressed: cartCount == 0
                            ? null
                            : () {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(this.context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Order system agle step mein jodega!',
                                    ),
                                  ),
                                );
                              },
                        child: const Text('Proceed to Order'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
