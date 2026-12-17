
import 'package:flutter/material.dart';

void main() {
  runApp(const MohallaMart());
}

const orange = Color(0xFFFF7900);
const dark = Color(0xFF252525);
const bg = Color(0xFFFFF8F0);

class MohallaMart extends StatelessWidget {
  const MohallaMart({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mohalla Mart',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: orange),
        fontFamily: 'Roboto',
      ),
      home: const MartHome(),
    );
  }
}

class Product {
  String name;
  String category;
  String emoji;
  int price;
  int quantity;

  Product(this.name, this.category, this.emoji, this.price,
      {this.quantity = 0});
}

class MartHome extends StatefulWidget {
  const MartHome({super.key});

  @override
  State<MartHome> createState() => _MartHomeState();
}

class _MartHomeState extends State<MartHome> {
  int tab = 0;
  String category = 'All';
  String search = '';

  final List<Product> products = [
    Product('Amul Milk', 'Dairy', '🥛', 30),
    Product('Fresh Bread', 'Bakery', '🍞', 40),
    Product('Potato', 'Vegetables', '🥔', 30),
    Product('Tomato', 'Vegetables', '🍅', 40),
    Product('Onion', 'Vegetables', '🧅', 35),
    Product('Apple', 'Fruits', '🍎', 120),
    Product('Banana', 'Fruits', '🍌', 50),
    Product('Rice 1 KG', 'Grocery', '🍚', 65),
    Product('Sugar 1 KG', 'Grocery', '🧂', 48),
    Product('Cooking Oil', 'Grocery', '🫗', 150),
    Product('Eggs 6 PCS', 'Dairy', '🥚', 45),
    Product('Butter', 'Dairy', '🧈', 55),
    Product('Biscuits', 'Snacks', '🍪', 20),
    Product('Chips', 'Snacks', '🍟', 20),
    Product('Orange', 'Fruits', '🍊', 80),
    Product('Cucumber', 'Vegetables', '🥒', 35),
  ];

  final List<String> categories = [
    'All', 'Fruits', 'Vegetables', 'Dairy', 'Grocery', 'Snacks', 'Bakery'
  ];

  int get totalItems =>
      products.fold(0, (sum, p) => sum + p.quantity);

  int get totalPrice =>
      products.fold(0, (sum, p) => sum + p.price * p.quantity);

  List<Product> get cart =>
      products.where((p) => p.quantity > 0).toList();

  List<Product> get visibleProducts => products.where((p) {
    final matchesCategory =
        category == 'All' || p.category == category;
    final matchesSearch =
        p.name.toLowerCase().contains(search.toLowerCase());
    return matchesCategory && matchesSearch;
  }).toList();

  void add(Product p) {
    setState(() => p.quantity++);
  }

  void remove(Product p) {
    setState(() {
      if (p.quantity > 0) p.quantity--;
    });
  }

  void addProduct() {
    final name = TextEditingController();
    final price = TextEditingController();
    final emoji = TextEditingController(text: '🛒');
    String selected = 'Grocery';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          title: const Text('नया सामान जोड़ें'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(
                    labelText: 'सामान का नाम',
                  ),
                ),
                TextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'कीमत ₹',
                  ),
                ),
                TextField(
                  controller: emoji,
                  decoration: const InputDecoration(
                    labelText: 'सामान का Emoji',
                  ),
                ),
                DropdownButtonFormField<String>(
                  value: selected,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                  ),
                  items: categories.where((c) => c != 'All')
                      .map((c) => DropdownMenuItem(
                        value: c, child: Text(c),
                      )).toList(),
                  onChanged: (v) =>
                      setDialog(() => selected = v ?? 'Grocery'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final n = name.text.trim();
                final pr = int.tryParse(price.text.trim());
                if (n.isEmpty || pr == null || pr <= 0) return;

                setState(() {
                  products.add(Product(
                    n, selected,
                    emoji.text.trim().isEmpty ? '🛒' : emoji.text,
                    pr,
                  ));
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(content: Text('सामान जोड़ दिया गया!')),
                );
              },
              child: const Text('Add Product'),
            ),
          ],
        ),
      ),
    );
  }

  Widget header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 15, 18, 18),
      decoration: const BoxDecoration(
        color: orange,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.location_on, color: Colors.white),
              SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('DELIVERING TO',
                      style: TextStyle(
                        color: Colors.white70, fontSize: 10,
                      )),
                    Text('Khushi Vihar Colony, Lucknow',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      )),
                  ],
                ),
              ),
              Icon(Icons.account_circle,
                  color: Colors.white, size: 32),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Mohalla Mart',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            )),
          const Text('आपके मोहल्ले की अपनी दुकान ❤️',
            style: TextStyle(color: Colors.white)),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextField(
              onChanged: (v) => setState(() => search = v),
              decoration: const InputDecoration(
                hintText: 'Search for milk, fruits, groceries...',
                prefixIcon: Icon(Icons.search, color: orange),
                border: InputBorder.none,
                contentPadding: EdgeInsets.all(15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget categoryList() {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: categories.map((c) {
          final selected = category == c;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(c),
              selected: selected,
              selectedColor: orange,
              labelStyle: TextStyle(
                color: selected ? Colors.white : dark,
                fontWeight: FontWeight.bold,
              ),
              onSelected: (_) => setState(() => category = c),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget productCard(Product p) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.orange.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF2E4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(p.emoji,
                  style: const TextStyle(fontSize: 53)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(p.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.bold, fontSize: 14,
            )),
          Text(p.category,
            style: const TextStyle(
              color: Colors.grey, fontSize: 11,
            )),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text('₹${p.price}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 16,
                  )),
              ),
              if (p.quantity == 0)
                InkWell(
                  onTap: () => add(p),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13, vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: orange),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('ADD',
                      style: TextStyle(
                        color: orange, fontWeight: FontWeight.bold,
                      )),
                  ),
                )
              else
                quantityControl(p),
            ],
          ),
        ],
      ),
    );
  }

  Widget quantityControl(Product p) {
    return Container(
      decoration: BoxDecoration(
        color: orange,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: () => remove(p),
            child: const Padding(
              padding: EdgeInsets.all(5),
              child: Icon(Icons.remove, color: Colors.white, size: 17),
            ),
          ),
          Text('${p.quantity}',
            style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold,
            )),
          InkWell(
            onTap: () => add(p),
            child: const Padding(
              padding: EdgeInsets.all(5),
              child: Icon(Icons.add, color: Colors.white, size: 17),
            ),
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header(),
        Padding(
          padding: const EdgeInsets.fromLTRB(15, 16, 15, 8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF272727),
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('GROCERY AT YOUR DOOR',
                        style: TextStyle(
                          color: Colors.orange, fontSize: 10,
                          fontWeight: FontWeight.bold,
                        )),
                      SizedBox(height: 6),
                      Text('सब कुछ मिलेगा,\nबस एक क्लिक में!',
                        style: TextStyle(
                          color: Colors.white, fontSize: 20,
                          fontWeight: FontWeight.bold,
                        )),
                    ],
                  ),
                ),
                Text('🛵', style: TextStyle(fontSize: 52)),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: categoryList(),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 17, 16, 12),
          child: Text('Popular Products 🛒',
            style: TextStyle(
              fontWeight: FontWeight.w900, fontSize: 19,
            )),
        ),
        Expanded(
          child: visibleProducts.isEmpty
              ? const Center(child: Text('कोई सामान नहीं मिला'))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(13, 0, 13, 15),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.78,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: visibleProducts.length,
                  itemBuilder: (context, index) =>
                      productCard(visibleProducts[index]),
                ),
        ),
      ],
    );
  }

  Widget cartPage() {
    return Column(
      children: [
        Container(
          color: orange,
          padding: const EdgeInsets.all(20),
          width: double.infinity,
          child: const Text('My Shopping Cart 🛒',
            style: TextStyle(
              color: Colors.white, fontSize: 23,
              fontWeight: FontWeight.bold,
            )),
        ),
        Expanded(
          child: cart.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('🛒', style: TextStyle(fontSize: 65)),
                      SizedBox(height: 12),
                      Text('Your Cart is Empty',
                        style: TextStyle(
                          fontSize: 19, fontWeight: FontWeight.bold,
                        )),
                      Text('अपनी पसंद का सामान जोड़ें'),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(15),
                  children: cart.map((p) => Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: Text(p.emoji,
                        style: const TextStyle(fontSize: 32)),
                      title: Text(p.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        )),
                      subtitle: Text('₹${p.price} × ${p.quantity}'),
                      trailing: quantityControl(p),
                    ),
                  )).toList(),
                ),
        ),
        if (cart.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            color: Colors.white,
            child: Column(
              children: [
                billRow('Total Items', '$totalItems'),
                billRow('Delivery Fee', '₹0'),
                const Divider(),
                billRow('Total Amount', '₹$totalPrice',
                    bold: true),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: checkout,
                    child: Text('PLACE ORDER  •  ₹$totalPrice',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16,
                      )),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget billRow(String title, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 18 : 14,
            )),
          Text(value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: bold ? 20 : 14,
              color: bold ? orange : dark,
            )),
        ],
      ),
    );
  }

  void checkout() {
    final name = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Checkout 🛵'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  prefixIcon: Icon(Icons.phone),
                ),
              ),
              TextField(
                controller: address,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Full Delivery Address',
                  prefixIcon: Icon(Icons.location_on),
                ),
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(Icons.payments, color: orange),
                  SizedBox(width: 8),
                  Text('Cash on Delivery (COD)'),
                ],
              ),
              const SizedBox(height: 10),
              Text('Total Payable: ₹$totalPrice',
                style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 18,
                  color: orange,
                )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (name.text.trim().isEmpty ||
                  phone.text.trim().length != 10 ||
                  address.text.trim().isEmpty) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('सही नाम, 10 अंकों का मोबाइल और पता भरें'),
                  ),
                );
                return;
              }

              final orderTotal = totalPrice;
              final customer = name.text.trim();
              final orderAddress = address.text.trim();

              setState(() {
                for (final p in products) {
                  p.quantity = 0;
                }
                tab = 0;
              });

              Navigator.pop(dialogContext);

              showDialog(
                context: this.context,
                barrierDismissible: false,
                builder: (ctx) => AlertDialog(
                  icon: const Icon(Icons.check_circle,
                    color: Colors.green, size: 65),
                  title: const Text('Order Confirmed!'),
                  content: Text(
                    'धन्यवाद $customer!\n\n'
                    'आपका ऑर्डर तैयार हो गया है।\n'
                    'पता: $orderAddress\n'
                    'कुल बिल: ₹$orderTotal\n'
                    'Payment: Cash on Delivery',
                  ),
                  actions: [
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Continue Shopping'),
                    ),
                  ],
                ),
              );
            },
            child: const Text('CONFIRM ORDER'),
          ),
        ],
      ),
    );
  }

  Widget otherPage() {
    if (tab == 1) {
      return Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(18),
            child: Text('All Categories',
              style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 22,
              )),
          ),
          Expanded(
            child: ListView(
              children: categories.where((c) => c != 'All').map((c) =>
                ListTile(
                  leading: const Icon(Icons.shopping_basket,
                    color: orange),
                  title: Text(c),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => setState(() {
                    category = c;
                    tab = 0;
                  }),
                )).toList(),
            ),
          ),
        ],
      );
    }

    if (tab == 2) return cartPage();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('My Account',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        const ListTile(
          leading: Icon(Icons.store, color: orange),
          title: Text('Mohalla Mart'),
          subtitle: Text('Your local grocery store'),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.add_box, color: orange),
          title: const Text('Add New Product'),
          subtitle: const Text('Shopkeeper: Add grocery items'),
          onTap: addProduct,
        ),
        const ListTile(
          leading: Icon(Icons.delivery_dining, color: orange),
          title: Text('Delivery Partner'),
          subtitle: Text('Delivery section coming next'),
        ),
        const ListTile(
          leading: Icon(Icons.support_agent, color: orange),
          title: Text('Customer Support'),
        ),
        const SizedBox(height: 20),
        const Text(
          'Mohalla Mart ❤️\nKhushi Vihar Colony, Lucknow',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: tab == 0 ? homePage() : otherPage(),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFFE1C2),
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: orange),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category, color: orange),
            label: 'Categories',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart_outlined),
            selectedIcon: Icon(Icons.shopping_cart, color: orange),
            label: 'Cart',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: orange),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
