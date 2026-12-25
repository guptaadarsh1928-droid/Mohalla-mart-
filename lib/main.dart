
import 'package:flutter/material.dart';

void main() {
  runApp(const MohallaMart());
}

const orange = Color(0xFFFF7900);
const cream = Color(0xFFFFF8F0);
const green = Color(0xFF238B20);

class Product {
  int id;
  String name;
  String category;
  double price;
  String emoji;

  Product(this.id, this.name, this.category, this.price, this.emoji);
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
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: orange),
        appBarTheme: const AppBarTheme(
          backgroundColor: orange,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  int nextId = 20;
  String search = '';
  String category = 'सभी';

  final List<String> categories = [
    'सभी', 'फल', 'सब्जियां', 'दूध', 'ब्रेड',
    'नाश्ता', 'कोल्ड ड्रिंक', 'चावल', 'दाल',
    'तेल', 'मसाले', 'सफाई', 'बिस्कुट'
  ];

  final List<Product> products = [
    Product(1, 'अमूल दूध', 'दूध', 30, '🥛'),
    Product(2, 'ताजा टमाटर', 'सब्जियां', 30, '🍅'),
    Product(3, 'ब्रेड', 'ब्रेड', 40, '🍞'),
    Product(4, 'ताजा सेब', 'फल', 120, '🍎'),
    Product(5, 'आलू', 'सब्जियां', 25, '🥔'),
    Product(6, 'खाने का तेल', 'तेल', 150, '🫙'),
    Product(7, 'चिप्स', 'नाश्ता', 20, '🍟'),
    Product(8, 'चॉकलेट', 'बिस्कुट', 40, '🍫'),
    Product(9, 'केला', 'फल', 50, '🍌'),
    Product(10, 'चावल', 'चावल', 60, '🍚'),
    Product(11, 'दाल', 'दाल', 100, '🫘'),
    Product(12, 'कोल्ड ड्रिंक', 'कोल्ड ड्रिंक', 40, '🥤'),
  ];

  final Map<int, int> cart = {};

  List<Product> get filteredProducts {
    return products.where((p) {
      final matchesSearch =
          p.name.toLowerCase().contains(search.toLowerCase());
      final matchesCategory =
          category == 'सभी' || p.category == category;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  int get cartCount => cart.values.fold(0, (a, b) => a + b);

  double get total => cart.entries.fold(0, (sum, e) {
    final p = products.firstWhere((p) => p.id == e.key);
    return sum + p.price * e.value;
  });

  void addProduct() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    String selectedCategory = 'फल';
    String emoji = '🛒';

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('नया सामान जोड़ें'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'सामान का नाम',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'कीमत ₹',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'कैटेगरी',
                    border: OutlineInputBorder(),
                  ),
                  items: categories.where((c) => c != 'सभी')
                      .map((c) => DropdownMenuItem(
                        value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => refresh(() {
                    selectedCategory = v!;
                  }),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: emoji,
                  decoration: const InputDecoration(
                    labelText: 'आइकन',
                    border: OutlineInputBorder(),
                  ),
                  items: ['🛒','🍎','🥛','🍞','🥔','🍅','🍌','🍚','🫙','🍫']
                      .map((e) => DropdownMenuItem(
                        value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => refresh(() => emoji = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('रद्द करें'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final name = nameController.text.trim();
                final price = double.tryParse(priceController.text);
                if (name.isEmpty || price == null || price <= 0) return;
                setState(() {
                  products.add(Product(
                    nextId++, name, selectedCategory, price, emoji));
                });
                Navigator.pop(dialogContext);
              },
              child: const Text('जोड़ें'),
            ),
          ],
        ),
      ),
    );
  }

  void changeQuantity(Product p, int change) {
    setState(() {
      final qty = (cart[p.id] ?? 0) + change;
      if (qty <= 0) {
        cart.remove(p.id);
      } else {
        cart[p.id] = qty;
      }
    });
  }

  void checkout() {
    if (cart.isEmpty) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ऑर्डर की जानकारी'),
        content: Text(
          'कुल सामान: $cartCount\nकुल राशि: ₹${total.toStringAsFixed(0)}\n\nडिलीवरी पता: Khushi Vihar Colony, Lucknow\n\nपेमेंट: कैश ऑन डिलीवरी',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('वापस'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => cart.clear());
              Navigator.pop(context);
              ScaffoldMessenger.of(this.context).showSnackBar(
                const SnackBar(content: Text('ऑर्डर दर्ज हो गया!')));
            },
            child: const Text('ऑर्डर करें'),
          ),
        ],
      ),
    );
  }

  Widget productCard(Product p) {
    final qty = cart[p.id] ?? 0;
    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: Text(p.emoji, style: const TextStyle(fontSize: 42)),
              ),
            ),
            Text(p.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(p.category,
              style: const TextStyle(color: Colors.grey, fontSize: 11)),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  child: Text('₹${p.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                if (qty == 0)
                  InkWell(
                    onTap: () => changeQuantity(p, 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: green,
                        borderRadius: BorderRadius.circular(8)),
                      child: const Text('ADD',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                    ),
                  )
                else
                  Row(
                    children: [
                      InkWell(
                        onTap: () => changeQuantity(p, -1),
                        child: const Icon(Icons.remove_circle,
                          color: orange)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text('$qty'),
                      ),
                      InkWell(
                        onTap: () => changeQuantity(p, 1),
                        child: const Icon(Icons.add_circle,
                          color: green)),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget customerPage() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          color: orange,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.location_on, color: Colors.white),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text('Khushi Vihar Colony, Lucknow',
                      style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text('Mohalla Mart',
                style: TextStyle(
                  color: Colors.white, fontSize: 25,
                  fontWeight: FontWeight.bold)),
              const Text('आपके मोहल्ले की दुकान, अब आपके फोन पर!',
                style: TextStyle(color: Colors.white)),
              const SizedBox(height: 12),
              TextField(
                onChanged: (v) => setState(() => search = v),
                decoration: InputDecoration(
                  hintText: 'सामान खोजें...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: categories.map((c) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: ChoiceChip(
                label: Text(c),
                selected: category == c,
                selectedColor: orange.withValues(alpha: 0.2),
                onSelected: (_) => setState(() => category = c),
              ),
            )).toList(),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.88,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) =>
              productCard(filteredProducts[index]),
          ),
        ),
      ],
    );
  }

  Widget shopkeeperPage() {
    return Column(
      children: [
        Container(
          color: orange,
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Shopkeeper Dashboard',
                style: TextStyle(
                  color: Colors.white, fontSize: 23,
                  fontWeight: FontWeight.bold)),
              Text('अपने स्टोर का सामान संभालें',
                style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(child: _stat('कुल सामान', '${products.length}',
                Icons.inventory_2)),
              const SizedBox(width: 10),
              Expanded(child: _stat('कार्ट में', '$cartCount',
                Icons.shopping_cart)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: addProduct,
              icon: const Icon(Icons.add),
              label: const Text('नया सामान जोड़ें'),
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(15)),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final p = products[index];
              return Card(
                child: ListTile(
                  leading: Text(p.emoji,
                    style: const TextStyle(fontSize: 28)),
                  title: Text(p.name),
                  subtitle: Text('${p.category} • ₹${p.price}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                      color: Colors.red),
                    onPressed: () {
                      setState(() {
                        products.removeAt(index);
                        cart.remove(p.id);
                      });
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget deliveryPage() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.delivery_dining,
              size: 80, color: orange),
            SizedBox(height: 16),
            Text('Delivery Partner',
              style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('डिलीवरी ऑर्डर यहाँ दिखाई देंगे।',
              textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _stat(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: orange, size: 28),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(
              fontSize: 23, fontWeight: FontWeight.bold)),
            Text(title),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      customerPage(),
      shopkeeperPage(),
      deliveryPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mohalla Mart',
          style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => SizedBox(
                  height: 350,
                  child: Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('आपकी कार्ट',
                          style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      Expanded(
                        child: ListView(
                          children: products.where((p) =>
                            (cart[p.id] ?? 0) > 0).map((p) =>
                            ListTile(
                              title: Text(p.name),
                              subtitle: Text('₹${p.price} × ${cart[p.id]}'),
                              trailing: Text(
                                '₹${p.price * cart[p.id]!}'),
                            )).toList(),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(child: Text(
                              'कुल: ₹${total.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18))),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                checkout();
                              },
                              child: const Text('ऑर्डर करें'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) =>
          setState(() => selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Customer'),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.store),
            label: 'Shopkeeper'),
          NavigationDestination(
            icon: Icon(Icons.delivery_dining),
            label: 'Delivery'),
        ],
      ),
    );
  }
}
