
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
        colorSchemeSeed: orange,
        scaffoldBackgroundColor: Colors.white,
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
  String name;
  String emoji;
  int price;
  String category;

  Product(this.name, this.emoji, this.price, this.category);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedTab = 0;
  String search = '';
  String selectedCategory = 'All';

  final Map<String, int> cart = {};

  final List<Category> categories = const [
    Category('Vegetables & Fruits', '🍉'),
    Category('Atta, Rice & Dal', '🌾'),
    Category('Oil, Ghee & Masala', '🫙'),
    Category('Dairy, Bread & Eggs', '🥛'),
    Category('Bakery & Biscuits', '🍞'),
    Category('Dry Fruits & Cereals', '🥜'),
    Category('Chicken, Meat & Fish', '🍗'),
    Category('Kitchenware & Appliances', '🍳'),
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
    Product('Amul Milk', '🥛', 30, 'Dairy, Bread & Eggs'),
    Product('Fresh Tomato', '🍅', 35, 'Vegetables & Fruits'),
    Product('Bread Pav', '🍞', 20, 'Bakery & Biscuits'),
    Product('Fresh Apple', '🍎', 120, 'Vegetables & Fruits'),
    Product('Potato', '🥔', 25, 'Vegetables & Fruits'),
    Product('Cooking Oil', '🫗', 140, 'Oil, Ghee & Masala'),
    Product('Lays Chips', '🍟', 20, 'Chips & Namkeen'),
    Product('Chocolate', '🍫', 40, 'Sweets & Chocolates'),
    Product('Basmati Rice', '🍚', 80, 'Atta, Rice & Dal'),
    Product('Wheat Atta', '🌾', 45, 'Atta, Rice & Dal'),
    Product('Toor Dal', '🫘', 110, 'Atta, Rice & Dal'),
  ];

  int get cartCount =>
      cart.values.fold(0, (sum, quantity) => sum + quantity);

  int get cartTotal {
    int total = 0;
    for (var p in products) {
      total += p.price * (cart[p.name] ?? 0);
    }
    return total;
  }

  void addProduct(Product p) {
    setState(() {
      cart[p.name] = (cart[p.name] ?? 0) + 1;
    });
  }

  void changeQuantity(Product p, int amount) {
    setState(() {
      int qty = (cart[p.name] ?? 0) + amount;
      if (qty <= 0) {
        cart.remove(p.name);
      } else {
        cart[p.name] = qty;
      }
    });
  }

  void openCategory(String category) {
    setState(() {
      selectedCategory = category;
      search = '';
    });
  }

  void showProductForm({Product? existing}) {
    final nameController =
        TextEditingController(text: existing?.name ?? '');
    final priceController =
        TextEditingController(text: existing?.price.toString() ?? '');
    final emojiController =
        TextEditingController(text: existing?.emoji ?? '🛒');

    String category = existing?.category ?? categories.first.name;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: Text(existing == null ? 'नया सामान जोड़ें' : 'सामान बदलें'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'सामान का नाम',
                        prefixIcon: Icon(Icons.shopping_bag_outlined),
                      ),
                    ),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'कीमत (₹)',
                        prefixIcon: Icon(Icons.currency_rupee),
                      ),
                    ),
                    TextField(
                      controller: emojiController,
                      decoration: const InputDecoration(
                        labelText: 'सामान का Emoji',
                        hintText: 'जैसे 🍎',
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: category,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'कैटेगरी चुनें',
                      ),
                      items: categories.map((c) {
                        return DropdownMenuItem(
                          value: c.name,
                          child: Text(
                            '${c.emoji} ${c.name}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          updateDialog(() => category = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: orange,
                  ),
                  onPressed: () {
                    String name = nameController.text.trim();
                    int? price = int.tryParse(priceController.text.trim());

                    if (name.isEmpty || price == null || price <= 0) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('सही नाम और कीमत भरें'),
                        ),
                      );
                      return;
                    }

                    setState(() {
                      if (existing == null) {
                        products.add(Product(
                          name,
                          emojiController.text.trim().isEmpty
                              ? '🛒'
                              : emojiController.text.trim(),
                          price,
                          category,
                        ));
                      } else {
                        String oldName = existing.name;
                        existing.name = name;
                        existing.price = price;
                        existing.emoji = emojiController.text.trim().isEmpty
                            ? '🛒'
                            : emojiController.text.trim();
                        existing.category = category;

                        if (cart.containsKey(oldName)) {
                          cart[name] = (cart[name] ?? 0) + cart[oldName]!;
                          cart.remove(oldName);
                        }
                      }
                    });

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void deleteProduct(Product p) {
    setState(() {
      products.remove(p);
      cart.remove(p.name);
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = products.where((p) {
      bool matchesSearch =
          p.name.toLowerCase().contains(search.toLowerCase());
      bool matchesCategory =
          selectedCategory == 'All' || p.category == selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: cream,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (v) {
                        setState(() => search = v);
                      },
                      decoration: InputDecoration(
                        hintText: 'सामान खोजें...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => showProductForm(),
                    icon: const Icon(Icons.add),
                    tooltip: 'नया सामान जोड़ें',
                  ),
                ],
              ),
            ),

            SizedBox(
              height: 76,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  topCategory('All', '🛍️'),
                  topCategory('Winter', '❄️'),
                  topCategory('Electronics', '🎧'),
                  topCategory('Beauty', '💄'),
                  topCategory('Pharmacy', '💊'),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 100),
                children: [
                  if (selectedCategory == 'All') ...[
                    categorySection('Grocery & Kitchen',
                        categories.sublist(0, 8)),
                    categorySection('Snacks & Drinks',
                        categories.sublist(8, 16)),
                  ] else ...[
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        children: [
                          const Icon(Icons.arrow_back, color: orange),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              selectedCategory,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => openCategory('All'),
                            child: const Text('All Categories'),
                          ),
                        ],
                      ),
                    ),
                  ],

                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 15, 14, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            selectedCategory == 'All'
                                ? 'आज के शानदार ऑफर 🔥'
                                : '$_selectedTitle सामान',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => showProductForm(),
                          icon: const Icon(Icons.add),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                  ),

                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(35),
                      child: Center(
                        child: Text('इस कैटेगरी में अभी सामान नहीं है।'),
                      ),
                    )
                  else
                    GridView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filtered.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.83,
                      ),
                      itemBuilder: (context, index) {
                        final p = filtered[index];
                        int qty = cart[p.name] ?? 0;

                        return Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.black12),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  InkWell(
                                    onTap: () => showProductForm(existing: p),
                                    child: const Icon(
                                      Icons.edit_outlined,
                                      size: 19,
                                      color: Colors.blueGrey,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  InkWell(
                                    onTap: () => deleteProduct(p),
                                    child: const Icon(
                                      Icons.delete_outline,
                                      size: 19,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                              Expanded(
                                child: Center(
                                  child: Text(
                                    p.emoji,
                                    style: const TextStyle(fontSize: 53),
                                  ),
                                ),
                              ),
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
                                '₹${p.price}',
                                style: const TextStyle(
                                  color: orange,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    IconButton(
                                      onPressed: () =>
                                          changeQuantity(p, -1),
                                      icon: const Icon(Icons.remove_circle),
                                    ),
                                    Text('$qty'),
                                    IconButton(
                                      onPressed: () => addProduct(p),
                                      icon: const Icon(Icons.add_circle),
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
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedTab,
        selectedItemColor: orange,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() => selectedTab = index);
          if (index == 2) showCart();
          if (index == 0) openCategory('All');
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
              onPressed: showCart,
              icon: const Icon(Icons.shopping_basket),
              label: Text('Cart • $cartCount'),
            )
          : null,
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat,
    );
  }

  String get _selectedTitle =>
      selectedCategory == 'All' ? 'सभी' : selectedCategory;

  Widget topCategory(String name, String emoji) {
    return InkWell(
      onTap: () => openCategory('All'),
      child: SizedBox(
        width: 88,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 23)),
            Text(name, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget categorySection(String title, List<Category> list) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(13, 18, 13, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 13),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 9,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final c = list[index];
              return InkWell(
                borderRadius: BorderRadius.circular(15),
                onTap: () => openCategory(c.name),
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5F3),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                          child: Text(
                            c.emoji,
                            style: const TextStyle(fontSize: 35),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      c.name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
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

  void showCart() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            final cartProducts = products
                .where((p) => (cart[p.name] ?? 0) > 0)
                .toList();

            return SizedBox(
              height: 500,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'My Cart',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView(
                        children: cartProducts.map((p) {
                          return ListTile(
                            leading: Text(
                              p.emoji,
                              style: const TextStyle(fontSize: 28),
                            ),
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
                        const Text(
                          'Grand Total',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '₹$cartTotal',
                          style: const TextStyle(
                            fontSize: 23,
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
                                Navigator.pop(sheetContext);
                                ScaffoldMessenger.of(this.context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Order सुविधा अगले चरण में जोड़ेंगे।',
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
