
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
        colorSchemeSeed: const Color(0xFFFF6D00),
      ),
      home: const HomePage(),
    );
  }
}

class Product {
  final String name;
  final String category;
  final String price;
  final String unit;
  final String image;

  const Product(
    this.name,
    this.category,
    this.price,
    this.unit,
    this.image,
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Color orange = const Color(0xFFFF6D00);
  final TextEditingController searchController =
      TextEditingController();

  String search = '';
  String selectedCategory = 'All';
  Map<String, int> cart = {};

  final List<Product> products = const [
    Product('Fresh Milk', 'Dairy', '30', '500 ml',
        'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=500'),
    Product('White Bread', 'Bakery', '40', '1 pack',
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500'),
    Product('Red Apple', 'Fruits', '120', '1 kg',
        'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?w=500'),
    Product('Banana', 'Fruits', '50', '1 dozen',
        'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?w=500'),
    Product('Potato', 'Vegetables', '30', '1 kg',
        'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=500'),
    Product('Fresh Tomato', 'Vegetables', '40', '1 kg',
        'https://images.unsplash.com/photo-1546094096-0df4bcaaa337?w=500'),
    Product('Eggs', 'Dairy', '70', '6 pieces',
        'https://images.unsplash.com/photo-1518569656558-1f25e69d93d7?w=500'),
    Product('Cooking Oil', 'Grocery', '150', '1 litre',
        'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=500'),
  ];

  final List<Map<String, dynamic>> categories = [
    {'name': 'All', 'icon': '🛒'},
    {'name': 'Dairy', 'icon': '🥛'},
    {'name': 'Fruits', 'icon': '🍎'},
    {'name': 'Vegetables', 'icon': '🥦'},
    {'name': 'Bakery', 'icon': '🍞'},
    {'name': 'Grocery', 'icon': '🛍️'},
  ];

  int get cartCount =>
      cart.values.fold(0, (sum, qty) => sum + qty);

  int get cartTotal {
    int total = 0;
    for (var p in products) {
      total += (int.parse(p.price) * (cart[p.name] ?? 0));
    }
    return total;
  }

  List<Product> get filteredProducts {
    return products.where((p) {
      final matchesSearch =
          p.name.toLowerCase().contains(search.toLowerCase());
      final matchesCategory =
          selectedCategory == 'All' ||
          p.category == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void addProduct(Product product) {
    setState(() {
      cart[product.name] = (cart[product.name] ?? 0) + 1;
    });
  }

  void removeProduct(Product product) {
    setState(() {
      int qty = cart[product.name] ?? 0;
      if (qty <= 1) {
        cart.remove(product.name);
      } else {
        cart[product.name] = qty - 1;
      }
    });
  }

  void openCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'My Shopping Cart 🛒',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                if (cart.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(25),
                    child: Text('Your cart is empty!'),
                  )
                else
                  ...products.where((p) =>
                    (cart[p.name] ?? 0) > 0
                  ).map((p) => ListTile(
                    leading: const Icon(
                      Icons.shopping_bag,
                      color: Colors.orange,
                    ),
                    title: Text(p.name),
                    subtitle: Text(
                      '${cart[p.name]} x ₹${p.price}',
                    ),
                    trailing: Text(
                      '₹${int.parse(p.price) * cart[p.name]!}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )),
                const Divider(),
                ListTile(
                  title: const Text(
                    'Total Amount',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Text(
                    '₹$cartTotal',
                    style: const TextStyle(
                      fontSize: 22,
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(this.context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Order checkout will be added next!',
                          ),
                        ),
                      );
                    },
                    child: const Text('CONTINUE'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F0),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 15, 18, 20),
                decoration: BoxDecoration(
                  color: orange,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.shopping_basket,
                          color: Colors.white,
                          size: 35,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'MOHALLA MART',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: openCart,
                          icon: const Icon(
                            Icons.shopping_cart,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'DELIVERING TO',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Row(
                      children: [
                        Icon(Icons.location_on,
                            color: Colors.white),
                        SizedBox(width: 5),
                        Text(
                          'Khushi Vihar Colony, Lucknow',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() => search = value);
                        },
                        decoration: const InputDecoration(
                          hintText: 'Search milk, fruits, groceries...',
                          prefixIcon: Icon(Icons.search),
                          border: InputBorder.none,
                          contentPadding:
                              EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                child: Container(
                  height: 145,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFF8A00),
                        Color(0xFFFFB300),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          mainAxisAlignment:
                              MainAxisAlignment.center,
                          children: [
                            Text(
                              'FRESH & FAST!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 7),
                            Text(
                              'Daily groceries at your doorstep.',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'SHOP NOW  →',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Text('🛍️',
                          style: TextStyle(fontSize: 65)),
                    ],
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Shop by Category',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 93,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          final selected =
                              selectedCategory == cat['name'];
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedCategory = cat['name'];
                              });
                            },
                            child: Container(
                              width: 76,
                              decoration: BoxDecoration(
                                color: selected
                                    ? const Color(0xFFFFE0B2)
                                    : Colors.white,
                                borderRadius:
                                    BorderRadius.circular(15),
                                border: Border.all(
                                  color: selected
                                      ? orange
                                      : Colors.black12,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Text(
                                    cat['icon'],
                                    style: const TextStyle(
                                      fontSize: 29,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    cat['name'],
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Popular Products',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${filteredProducts.length} items',
                      style: TextStyle(
                        color: orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final p = filteredProducts[index];
                    final qty = cart[p.name] ?? 0;

                    return Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(9),
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(12),
                                child: Image.network(
                                  p.image,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stack) =>
                                          Container(
                                    color: const Color(0xFFFFF3E0),
                                    child: const Center(
                                      child: Icon(
                                        Icons.shopping_basket,
                                        size: 50,
                                        color: Colors.orange,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 11),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  p.unit,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '₹${p.price}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 17,
                                      ),
                                    ),
                                    if (qty == 0)
                                      SizedBox(
                                        height: 34,
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: Colors.green,
                                            side: const BorderSide(
                                                color: Colors.green),
                                            padding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 13),
                                          ),
                                          onPressed: () =>
                                              addProduct(p),
                                          child: const Text(
                                            'ADD +',
                                            style: TextStyle(
                                                fontWeight:
                                                    FontWeight.bold),
                                          ),
                                        ),
                                      )
                                    else
                                      Container(
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: orange,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          children: [
                                            IconButton(
                                              padding: EdgeInsets.zero,
                                              constraints:
                                                  const BoxConstraints(
                                                minWidth: 30,
                                                minHeight: 30,
                                              ),
                                              onPressed: () =>
                                                  removeProduct(p),
                                              icon: const Icon(
                                                Icons.remove,
                                                color: Colors.white,
                                                size: 17,
                                              ),
                                            ),
                                            Text(
                                              '$qty',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight:
                                                    FontWeight.bold,
                                              ),
                                            ),
                                            IconButton(
                                              padding: EdgeInsets.zero,
                                              constraints:
                                                  const BoxConstraints(
                                                minWidth: 30,
                                                minHeight: 30,
                                              ),
                                              onPressed: () =>
                                                  addProduct(p),
                                              icon: const Icon(
                                                Icons.add,
                                                color: Colors.white,
                                                size: 17,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: filteredProducts.length,
                ),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 13,
                  crossAxisSpacing: 13,
                  mainAxisExtent: 235,
                ),
              ),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: 25),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 10),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.home, color: Colors.deepOrange),
                  Text('Home', style: TextStyle(fontSize: 11)),
                ],
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    selectedCategory = 'All';
                  });
                },
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.grid_view),
                    Text('Categories',
                        style: TextStyle(fontSize: 11)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: openCart,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Badge(
                      label: Text('$cartCount'),
                      isLabelVisible: cartCount > 0,
                      child: const Icon(Icons.shopping_cart),
                    ),
                    const Text('Cart',
                        style: TextStyle(fontSize: 11)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: openCart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 11),
                  decoration: BoxDecoration(
                    color: orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '₹$cartTotal  VIEW CART',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
