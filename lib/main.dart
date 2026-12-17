
import 'package:flutter/material.dart';

void main() => runApp(const MohallaMart());

const orange = Color(0xFFFF8500);

class Product {
  String name, category, emoji;
  double price;
  int qty;
  Product(this.name, this.category, this.emoji, this.price, {this.qty = 0});
}

class MohallaMart extends StatelessWidget {
  const MohallaMart({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: orange, useMaterial3: true),
    home: const MartHome(),
  );
}

class MartHome extends StatefulWidget {
  const MartHome({super.key});
  @override
  State<MartHome> createState() => _MartHomeState();
}

class _MartHomeState extends State<MartHome> {
  int tab = 0;
  String category = 'All', search = '';
  final name = TextEditingController();
  final price = TextEditingController();
  final emoji = TextEditingController(text: '🛍️');

  final categories = ['All', 'Fruits', 'Vegetables', 'Dairy', 'Grocery'];

  final List<Product> products = [
    Product('Apple', 'Fruits', '🍎', 120),
    Product('Banana', 'Fruits', '🍌', 50),
    Product('Orange', 'Fruits', '🍊', 80),
    Product('Grapes', 'Fruits', '🍇', 60),
    Product('Tomato', 'Vegetables', '🍅', 30),
    Product('Potato', 'Vegetables', '🥔', 25),
    Product('Carrot', 'Vegetables', '🥕', 40),
    Product('Broccoli', 'Vegetables', '🥦', 50),
    Product('Milk', 'Dairy', '🥛', 30),
    Product('Butter', 'Dairy', '🧈', 55),
    Product('Cheese', 'Dairy', '🧀', 90),
    Product('Curd', 'Dairy', '🥣', 35),
    Product('Rice', 'Grocery', '🍚', 65),
    Product('Flour', 'Grocery', '🌾', 40),
    Product('Cooking Oil', 'Grocery', '🫗', 140),
    Product('Sugar', 'Grocery', '🍬', 45),
  ];

  int get count => products.fold(0, (s, p) => s + p.qty);
  double get total => products.fold(0, (s, p) => s + p.price * p.qty);

  List<Product> get filtered => products.where((p) =>
    (category == 'All' || p.category == category) &&
    p.name.toLowerCase().contains(search.toLowerCase())
  ).toList();

  void add(Product p) => setState(() => p.qty++);
  void minus(Product p) {
    if (p.qty > 0) setState(() => p.qty--);
  }

  void addProduct() {
    name.clear();
    price.clear();
    emoji.text = '🛍️';
    String cat = 'Grocery';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: const Text('➕ अपना सामान जोड़ें'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: name,
                decoration: const InputDecoration(labelText: 'सामान का नाम')),
              TextField(controller: price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'कीमत ₹')),
              TextField(controller: emoji,
                decoration: const InputDecoration(labelText: 'Emoji')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: cat,
                decoration: const InputDecoration(labelText: 'Category'),
                items: categories.where((c) => c != 'All').map((c) =>
                  DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) { if (v != null) refresh(() => cat = v); },
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx),
              child: const Text('रद्द करें')),
            ElevatedButton(
              onPressed: () {
                final n = name.text.trim();
                final v = double.tryParse(price.text);
                if (n.isEmpty || v == null || v <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('सही नाम और कीमत भरें')));
                  return;
                }
                setState(() {
                  products.insert(0, Product(n, cat,
                    emoji.text.trim().isEmpty ? '🛍️' : emoji.text.trim(), v));
                  category = 'All';
                  search = '';
                  tab = 0;
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('सामान जोड़ दिया गया!')));
              },
              child: const Text('जोड़ें')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: orange,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('MOHALLA MART', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('📍 Khushi Vihar Colony, Lucknow',
              style: TextStyle(fontSize: 11)),
          ],
        ),
        actions: [
          IconButton(onPressed: addProduct,
            icon: const Icon(Icons.add_circle_outline, size: 30)),
        ],
      ),
      body: IndexedStack(index: tab, children: [
        homePage(), categoryPage(), cartPage(), profilePage(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.grid_view), label: 'Categories'),
          NavigationDestination(
            icon: Badge(isLabelVisible: count > 0, label: Text('$count'),
              child: const Icon(Icons.shopping_cart)), label: 'Cart'),
          const NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget section(String title) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(title, style: const TextStyle(
      fontSize: 19, fontWeight: FontWeight.bold)),
  );

  Widget categoryTile(String c, String e) => GestureDetector(
    onTap: () => setState(() { category = c; tab = 0; }),
    child: Container(
      width: 78, margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: Colors.white,
        borderRadius: BorderRadius.circular(14)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(e, style: const TextStyle(fontSize: 30)),
        const SizedBox(height: 5),
        Text(c, style: const TextStyle(fontSize: 11)),
      ]),
    ),
  );

  Widget productCard(Product p) => Container(
    decoration: BoxDecoration(color: Colors.white,
      borderRadius: BorderRadius.circular(15)),
    padding: const EdgeInsets.all(10),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Center(child: Text(p.emoji,
        style: const TextStyle(fontSize: 65)))),
      Text(p.name, maxLines: 1,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      Text(p.category, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      const SizedBox(height: 5),
      Row(children: [
        Expanded(child: Text('₹${p.price.toStringAsFixed(0)}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
        if (p.qty == 0)
          SizedBox(height: 34, child: OutlinedButton(
            onPressed: () => add(p),
            style: OutlinedButton.styleFrom(
              foregroundColor: orange, side: const BorderSide(color: orange)),
            child: const Text('ADD')))
        else
          Container(
            decoration: BoxDecoration(color: orange,
              borderRadius: BorderRadius.circular(8)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(onPressed: () => minus(p),
                icon: const Icon(Icons.remove, color: Colors.white, size: 17)),
              Text('${p.qty}', style: const TextStyle(color: Colors.white)),
              IconButton(onPressed: () => add(p),
                icon: const Icon(Icons.add, color: Colors.white, size: 17)),
            ]),
          ),
      ]),
    ]),
  );

  Widget homePage() => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      TextField(
        decoration: InputDecoration(
          hintText: 'Search milk, fruits, grocery...',
          prefixIcon: const Icon(Icons.search),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none)),
        onChanged: (v) => setState(() => search = v),
      ),
      const SizedBox(height: 15),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [orange, Color(0xFFFFB74D)]),
          borderRadius: BorderRadius.circular(18)),
        child: const Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MOHALLA MART', style: TextStyle(color: Colors.white,
                fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Fresh Grocery at Your Doorstep!',
                style: TextStyle(color: Colors.white, fontSize: 18,
                  fontWeight: FontWeight.bold)),
              Text('Your Local Shopping Partner',
                style: TextStyle(color: Colors.white)),
            ])),
          Text('🛒', style: TextStyle(fontSize: 55)),
        ]),
      ),
      section('Shop By Category'),
      SizedBox(height: 105, child: ListView(scrollDirection: Axis.horizontal,
        children: [
          categoryTile('All', '🛍️'),
          categoryTile('Fruits', '🍎'),
          categoryTile('Vegetables', '🥦'),
          categoryTile('Dairy', '🥛'),
          categoryTile('Grocery', '🛒'),
        ])),
      section('Popular Products'),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: filtered.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, mainAxisSpacing: 12,
          crossAxisSpacing: 12, childAspectRatio: 0.72),
        itemBuilder: (ctx, i) => productCard(filtered[i]),
      ),
      if (filtered.isEmpty)
        const Center(child: Padding(
          padding: EdgeInsets.all(20), child: Text('सामान नहीं मिला'))),
    ],
  );

  Widget categoryPage() => ListView(
    padding: const EdgeInsets.all(14),
    children: [
      section('All Categories'),
      ...categories.where((c) => c != 'All').map((c) => ListTile(
        tileColor: Colors.white,
        leading: Text({'Fruits':'🍎','Vegetables':'🥦',
          'Dairy':'🥛','Grocery':'🛒'}[c]!,
          style: const TextStyle(fontSize: 28)),
        title: Text(c),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => setState(() { category = c; tab = 0; }),
      )),
      const SizedBox(height: 20),
      ElevatedButton.icon(
        onPressed: addProduct,
        icon: const Icon(Icons.add),
        label: const Text('अपना नया सामान जोड़ें')),
    ],
  );

  Widget cartPage() {
    final items = products.where((p) => p.qty > 0).toList();
    return ListView(padding: const EdgeInsets.all(14), children: [
      section('My Shopping Cart 🛒'),
      if (items.isEmpty)
        const Center(child: Padding(
          padding: EdgeInsets.all(40),
          child: Text('आपका Cart खाली है 🛍️'))),
      ...items.map((p) => Card(
        child: ListTile(
          leading: Text(p.emoji, style: const TextStyle(fontSize: 30)),
          title: Text(p.name),
          subtitle: Text('₹${p.price} × ${p.qty}'),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(onPressed: () => minus(p),
              icon: const Icon(Icons.remove_circle_outline)),
            Text('${p.qty}'),
            IconButton(onPressed: () => add(p),
              icon: const Icon(Icons.add_circle, color: orange)),
          ]),
        ),
      )),
      if (items.isNotEmpty) ...[
        const Divider(),
        Text('Total: ₹${total.toStringAsFixed(2)}',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: orange,
            foregroundColor: Colors.white, padding: const EdgeInsets.all(15)),
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Order system जल्द जोड़ा जाएगा।'))),
          child: const Text('Place Order'),
        ),
      ],
    ]);
  }

  Widget profilePage() => ListView(padding: const EdgeInsets.all(18), children: [
    const CircleAvatar(radius: 45, child: Icon(Icons.person, size: 50)),
    section('My Profile'),
    const ListTile(leading: Icon(Icons.location_on), title: Text('Khushi Vihar Colony, Lucknow')),
    const ListTile(leading: Icon(Icons.phone), title: Text('Phone Login')),
    ListTile(leading: const Icon(Icons.inventory_2),
      title: const Text('Manage Products'),
      trailing: const Icon(Icons.add),
      onTap: addProduct),
    const ListTile(leading: Icon(Icons.info), title: Text('About Mohalla Mart')),
  ]);
}
