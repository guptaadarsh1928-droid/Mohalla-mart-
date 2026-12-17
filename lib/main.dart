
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
        colorSchemeSeed: Colors.deepOrange,
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
      ),
      home: const HomePage(),
    );
  }
}

class Product {
  String name;
  String price;
  String unit;
  String emoji;

  Product(this.name, this.price, this.unit, this.emoji);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final search = TextEditingController();
  final products = <Product>[
    Product('Amul Milk', '30', '500 ml', '🥛'),
    Product('Fresh Bread', '40', '1 Pack', '🍞'),
    Product('Aashirvaad Atta', '250', '5 kg', '🌾'),
    Product('Fresh Potato', '30', '1 kg', '🥔'),
    Product('Tomato', '40', '1 kg', '🍅'),
    Product('Banana', '50', '1 Dozen', '🍌'),
    Product('Cooking Oil', '140', '1 Litre', '🛢️'),
    Product('Rice', '65', '1 kg', '🍚'),
  ];

  final Map<int, int> cart = {};
  int selected = 0;

  int get totalItems => cart.values.fold(0, (a, b) => a + b);

  int get totalPrice => cart.entries.fold(
    0,
    (sum, entry) =>
        sum + int.parse(products[entry.key].price) * entry.value,
  );

  @override
  Widget build(BuildContext context) {
    final shown = products.asMap().entries.where((entry) {
      return entry.value.name.toLowerCase().contains(
        search.text.toLowerCase(),
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        title: const Text('Mohalla Mart',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            onPressed: () => showAddProduct(),
            icon: const Icon(Icons.add_box_outlined),
          ),
          IconButton(
            onPressed: () => showCart(),
            icon: const Icon(Icons.shopping_cart),
          ),
          Center(child: Text('$totalItems  ')),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: Colors.deepOrange,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('आपका अपना मोहल्ला स्टोर 🧡',
                    style: TextStyle(color: Colors.white, fontSize: 21,
                    fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Khushi Vihar Colony, Lucknow',
                    style: TextStyle(color: Colors.white)),
                const SizedBox(height: 15),
                TextField(
                  controller: search,
                  onChanged: (_) => setState(() {}),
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
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(15),
            child: Row(
              children: [
                Text('Shop by Category',
                    style: TextStyle(fontSize: 19,
                    fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          SizedBox(
            height: 85,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                category('🥦', 'सब्जियां', 0),
                category('🥛', 'डेयरी', 1),
                category('🍎', 'फल', 2),
                category('🍚', 'राशन', 3),
                category('🍪', 'स्नैक्स', 4),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('लोकप्रिय सामान',
                    style: TextStyle(fontSize: 19,
                    fontWeight: FontWeight.bold)),
                Text('${products.length} Items',
                    style: const TextStyle(color: Colors.deepOrange)),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.78,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: shown.length,
              itemBuilder: (context, index) {
                final entry = shown[index];
                final p = entry.value;
                final qty = cart[entry.key] ?? 0;
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(p.emoji,
                                style: const TextStyle(fontSize: 65)),
                          ),
                        ),
                        Text(p.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold)),
                        Text(p.unit,
                            style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 7),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text('₹${p.price}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                )),
                            qty == 0
                                ? ElevatedButton(
                                    onPressed: () => setState(() {
                                      cart[entry.key] = 1;
                                    }),
                                    child: const Text('ADD'),
                                  )
                                : Row(
                                    children: [
                                      IconButton(
                                        onPressed: () => setState(() {
                                          if (qty == 1) {
                                            cart.remove(entry.key);
                                          } else {
                                            cart[entry.key] = qty - 1;
                                          }
                                        }),
                                        icon: const Icon(Icons.remove),
                                      ),
                                      Text('$qty'),
                                      IconButton(
                                        onPressed: () => setState(() {
                                          cart[entry.key] = qty + 1;
                                        }),
                                        icon: const Icon(Icons.add),
                                      ),
                                    ],
                                  ),
                          ],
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
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.deepOrange,
        currentIndex: selected,
        onTap: (i) {
          setState(() => selected = i);
          if (i == 2) showCart();
          if (i == 1) showAddProduct();
        },
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.add_circle), label: 'Add Items'),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget category(String emoji, String name, int index) {
    return GestureDetector(
      onTap: () => setState(() => selected = index),
      child: Container(
        width: 85,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            Text(name, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void showAddProduct() {
    final name = TextEditingController();
    final price = TextEditingController();
    final unit = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('नया सामान जोड़ें'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name,
                decoration: const InputDecoration(labelText: 'सामान का नाम')),
            TextField(controller: price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'कीमत ₹')),
            TextField(controller: unit,
                decoration: const InputDecoration(labelText: 'वजन / मात्रा')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (name.text.isNotEmpty &&
                  int.tryParse(price.text) != null) {
                setState(() {
                  products.add(Product(
                    name.text,
                    price.text,
                    unit.text.isEmpty ? '1 Piece' : unit.text,
                    '🛒',
                  ));
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add Product'),
          ),
        ],
      ),
    );
  }

  void showCart() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SizedBox(
        height: 350,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('My Cart',
                  style: TextStyle(fontSize: 23,
                  fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  children: cart.entries.map((e) {
                    final p = products[e.key];
                    return ListTile(
                      title: Text(p.name),
                      subtitle: Text('₹${p.price} × ${e.value}'),
                    );
                  }).toList(),
                ),
              ),
              Text('Total: ₹$totalPrice',
                  style: const TextStyle(fontSize: 21,
                  fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}
