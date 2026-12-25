
import 'package:flutter/material.dart';

void main() => runApp(const MohallaMart());

const orange = Color(0xFF176B4D);
const cream = Color(0xFFF7FAF7);
const green = Color(0xFF238B20);
const dark = Color(0xFF24352D);

class Product {
  int id;
  String name, category, emoji;
  double price;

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
        colorScheme: ColorScheme.fromSeed(seedColor: orange),
        scaffoldBackgroundColor: cream,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: orange,
          foregroundColor: Colors.white,
          elevation: 0,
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
  int tab = 0;
  int nextId = 9;
  String category = 'सभी सामान';
  String search = '';

  final searchController = TextEditingController();

  final categories = [
    ['फल', '🍎'],
    ['सब्जियां', '🥦'],
    ['दूध', '🥛'],
    ['ब्रेड', '🍞'],
    ['नाश्ता', '🍪'],
    ['कोल्ड ड्रिंक', '🥤'],
    ['चावल', '🍚'],
    ['दाल', '🫘'],
    ['तेल', '🫗'],
    ['मसाले', '🌶️'],
    ['सफाई', '🧹'],
    ['पर्सनल केयर', '🧴'],
    ['बिस्कुट', '🍘'],
    ['चॉकलेट', '🍫'],
    ['आटा', '🌾'],
    ['अन्य', '🛒'],
  ];

  final Map<String, String> categoryPhotos = {
    'फल':
        'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=300',
    'सब्जियां':
        'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=300',
    'दूध':
        'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=300',
    'ब्रेड':
        'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=300',
    'नाश्ता':
        'https://images.unsplash.com/photo-1621939514649-280e2aa1e3a2?w=300',
    'कोल्ड ड्रिंक':
        'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=300',
    'चावल':
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=300',
    'दाल':
        'https://images.unsplash.com/photo-1515543904379-3d757afe72e4?w=300',
    'तेल':
        'https://images.unsplash.com/photo-1474979266404-7eaacbcd87c5?w=300',
    'मसाले':
        'https://images.unsplash.com/photo-1532336414038-cf19250c5757?w=300',
    'सफाई':
        'https://images.unsplash.com/photo-1563453392212-326f5e854473?w=300',
    'पर्सनल केयर':
        'https://images.unsplash.com/photo-1608248543803-ba4f8c70ae0b?w=300',
    'बिस्कुट':
        'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=300',
    'चॉकलेट':
        'https://images.unsplash.com/photo-1548907040-4d42c6c7b2d9?w=300',
    'आटा':
        'https://images.unsplash.com/photo-1627485937980-221c88ac04f9?w=300',
    'अन्य':
        'https://images.unsplash.com/photo-1542838132-92c53300491e?w=300',
  };

  final List<Product> products = [
    Product(1, 'अमूल दूध', 'दूध', 30, '🥛'),
    Product(2, 'ताजा टमाटर', 'सब्जियां', 30, '🍅'),
    Product(3, 'ब्रेड', 'ब्रेड', 40, '🍞'),
    Product(4, 'ताजा सेब', 'फल', 120, '🍎'),
    Product(5, 'आलू', 'सब्जियां', 25, '🥔'),
    Product(6, 'खाने का तेल', 'तेल', 150, '🫗'),
    Product(7, 'चिप्स', 'नाश्ता', 20, '🍟'),
    Product(8, 'चॉकलेट', 'चॉकलेट', 40, '🍫'),
  ];

  final Map<int, int> cart = {};
  final List<String> orders = [];

  int get cartCount =>
      cart.values.fold(0, (sum, value) => sum + value);

  double get total {
    double amount = 0;
    for (final entry in cart.entries) {
      final matches = products.where((p) => p.id == entry.key);
      if (matches.isNotEmpty) {
        amount += matches.first.price * entry.value;
      }
    }
    return amount;
  }

  List<Product> get filteredProducts => products.where((p) {
        final categoryMatch =
            category == 'सभी सामान' || p.category == category;
        final searchMatch =
            p.name.toLowerCase().contains(search.toLowerCase());
        return categoryMatch && searchMatch;
      }).toList();

  void add(Product p) {
    setState(() => cart[p.id] = (cart[p.id] ?? 0) + 1);
  }

  void minus(Product p) {
    setState(() {
      final count = cart[p.id] ?? 0;
      if (count <= 1) {
        cart.remove(p.id);
      } else {
        cart[p.id] = count - 1;
      }
    });
  }

  Future<void> productForm({Product? old}) async {
    final name = TextEditingController(text: old?.name ?? '');
    final price = TextEditingController(
      text: old == null ? '' : old.price.toString(),
    );
    final emoji = TextEditingController(text: old?.emoji ?? '🛒');
    final key = GlobalKey<FormState>();
    String selected = old?.category ?? categories.first[0];

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: Text(old == null ? 'नया सामान जोड़ें' : 'सामान बदलें'),
          content: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(
                      labelText: 'सामान का नाम',
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'नाम लिखें' : null,
                  ),
                  TextFormField(
                    controller: price,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'कीमत ₹'),
                    validator: (v) {
                      final n = double.tryParse(v ?? '');
                      return n == null || n <= 0 ? 'सही कीमत लिखें' : null;
                    },
                  ),
                  TextFormField(
                    controller: emoji,
                    decoration: const InputDecoration(labelText: 'इमोजी'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selected,
                    decoration: const InputDecoration(labelText: 'कैटेगरी'),
                    items: categories
                        .map((c) => DropdownMenuItem(
                              value: c[0],
                              child: Text(c[0]),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) update(() => selected = v);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('रद्द करें'),
            ),
            ElevatedButton(
              onPressed: () {
                if (key.currentState!.validate()) {
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('सेव करें'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      setState(() {
        if (old == null) {
          products.add(Product(
            nextId++,
            name.text.trim(),
            selected,
            double.parse(price.text),
            emoji.text.trim().isEmpty ? '🛒' : emoji.text.trim(),
          ));
        } else {
          old.name = name.text.trim();
          old.category = selected;
          old.price = double.parse(price.text);
          old.emoji =
              emoji.text.trim().isEmpty ? '🛒' : emoji.text.trim();
        }
      });
    }

    name.dispose();
    price.dispose();
    emoji.dispose();
  }

  Future<void> deleteProduct(Product p) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('सामान हटाएं?'),
        content: Text('${p.name} हटाना चाहते हैं?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('नहीं'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('हटाएं'),
          ),
        ],
      ),
    );

    if (yes == true) {
      setState(() {
        products.removeWhere((x) => x.id == p.id);
        cart.remove(p.id);
      });
    }
  }

  Future<void> checkout() async {
    if (cart.isEmpty) return;

    final name = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();
    final key = GlobalKey<FormState>();
    String payment = 'Cash on Delivery';

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: const Text('डिलीवरी की जानकारी'),
          content: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'आपका नाम'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'नाम लिखें' : null,
                  ),
                  TextFormField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: const InputDecoration(
                      labelText: 'मोबाइल नंबर',
                    ),
                    validator: (v) =>
                        v == null || !RegExp(r'^[0-9]{10}$').hasMatch(v)
                            ? '10 अंकों का नंबर लिखें'
                            : null,
                  ),
                  TextFormField(
                    controller: address,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'पूरा पता'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'पता लिखें' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: payment,
                    decoration: const InputDecoration(labelText: 'पेमेंट'),
                    items: const [
                      DropdownMenuItem(
                        value: 'Cash on Delivery',
                        child: Text('Cash on Delivery'),
                      ),
                      DropdownMenuItem(
                        value: 'Online Payment',
                        child: Text('Online Payment'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) update(() => payment = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'कुल बिल: ₹${total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('वापस'),
            ),
            ElevatedButton(
              onPressed: () {
                if (key.currentState!.validate()) {
                  Navigator.pop(ctx, payment);
                }
              },
              child: const Text('ऑर्डर करें'),
            ),
          ],
        ),
      ),
    );

    if (result == 'Online Payment') {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Online Payment Gateway अभी जोड़ना बाकी है।'),
          ),
        );
      }
    } else if (result == 'Cash on Delivery') {
      setState(() {
        orders.insert(
          0,
          'ग्राहक: ${name.text}\nमोबाइल: ${phone.text}\n'
          'पता: ${address.text}\n'
          'कुल: ₹${total.toStringAsFixed(0)}\nपेमेंट: COD',
        );
        cart.clear();
        tab = 1;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('आपका डेमो ऑर्डर दर्ज हो गया!')),
        );
      }
    }

    name.dispose();
    phone.dispose();
    address.dispose();
  }

  Widget categoryGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 18, 16, 12),
          child: Text(
            'कैटेगरी देखें',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            childAspectRatio: .88,
            crossAxisSpacing: 9,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (ctx, i) {
            final c = categories[i];
            final active = category == c[0];

            return InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () => setState(() {
                category = active ? 'सभी सामान' : c[0];
              }),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFE1F2E9)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: active
                        ? const Color(0xFF176B4D)
                        : const Color(0xFFE8EEE9),
                    width: active ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.035),
                      blurRadius: 7,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 49,
                      width: 55,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          categoryPhotos[c[0]]!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) {
                            return Container(
                              color: const Color(0xFFF0F5F1),
                              alignment: Alignment.center,
                              child: Text(
                                c[1],
                                style: const TextStyle(fontSize: 23),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        c[0],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: active ? orange : dark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget productGrid() {
    final list = filteredProducts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  category == 'सभी सामान' ? 'लोकप्रिय सामान' : category,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => productForm(),
                icon: const Icon(Icons.add_circle, color: orange),
                label: const Text(
                  'सामान जोड़ें',
                  style: TextStyle(color: orange),
                ),
              ),
            ],
          ),
        ),
        if (list.isEmpty)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(child: Text('कोई सामान नहीं मिला')),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: list.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: .77,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (ctx, i) {
              final p = list[i];
              final count = cart[p.id] ?? 0;

              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE8EEE9)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.025),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        InkWell(
                          onTap: () => productForm(old: p),
                          child: const Icon(
                            Icons.edit_outlined,
                            size: 19,
                            color: dark,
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
                          style: const TextStyle(fontSize: 45),
                        ),
                      ),
                    ),
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                    Text(
                      p.category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '₹${p.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: dark,
                            ),
                          ),
                        ),
                        if (count == 0)
                          SizedBox(
                            height: 34,
                            child: ElevatedButton(
                              onPressed: () => add(p),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: orange,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                ),
                              ),
                              child: const Text('ADD'),
                            ),
                          )
                        else
                          Row(
                            children: [
                              smallButton(Icons.remove, () => minus(p)),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Text(
                                  '$count',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              smallButton(Icons.add, () => add(p)),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget smallButton(IconData icon, VoidCallback action) {
    return InkWell(
      onTap: action,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: orange,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }

  Widget homePage() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              color: orange,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(22),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.white),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'आपका पता',
                            style: TextStyle(color: Colors.white70),
                          ),
                          Text(
                            'Khushi Vihar Colony, Lucknow',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => productForm(),
                      icon: const Icon(
                        Icons.add_box_outlined,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: searchController,
                  onChanged: (v) => setState(() => search = v),
                  decoration: InputDecoration(
                    hintText: 'सामान खोजें...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.zero,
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
          child: Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFE2F1E8),
                  Color(0xFFF2F8F3),
                ],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mohalla Mart',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: dark,
                        ),
                      ),
                      Text('आपके मोहल्ले की दुकान, अब आपके फोन पर!'),
                      SizedBox(height: 8),
                      Text(
                        'तेज डिलीवरी • ताजा सामान',
                        style: TextStyle(
                          color: green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Text('🛍️', style: TextStyle(fontSize: 42)),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: categoryGrid()),
        SliverToBoxAdapter(child: productGrid()),
        const SliverToBoxAdapter(child: SizedBox(height: 25)),
      ],
    );
  }

  Widget cartPage() {
    if (cart.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🛒', style: TextStyle(fontSize: 65)),
            SizedBox(height: 12),
            Text(
              'आपका कार्ट खाली है',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text('पहले कुछ सामान जोड़ें'),
          ],
        ),
      );
    }

    final items = products.where((p) => cart.containsKey(p.id)).toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: items.map((p) {
              return Card(
                color: Colors.white,
                child: ListTile(
                  leading: Text(
                    p.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                  title: Text(p.name),
                  subtitle: Text('₹${p.price.toStringAsFixed(0)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      smallButton(Icons.remove, () => minus(p)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text('${cart[p.id]}'),
                      ),
                      smallButton(Icons.add, () => add(p)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(18),
          color: Colors.white,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'कुल बिल',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '₹${total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: checkout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                  ),
                  child: const Text('ऑर्डर आगे बढ़ाएं'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget ordersPage() {
    if (orders.isEmpty) {
      return const Center(child: Text('अभी कोई ऑर्डर नहीं है'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: orders.length,
      itemBuilder: (ctx, i) => Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(orders[i]),
        ),
      ),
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
      appBar: AppBar(
        title: const Text(
          'Mohalla Mart',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => productForm(),
            icon: const Icon(Icons.add_shopping_cart),
            tooltip: 'सामान जोड़ें',
          ),
        ],
      ),
      body: IndexedStack(
        index: tab,
        children: [
          homePage(),
          ordersPage(),
          cartPage(),
          const Center(child: Text('ऑफर जल्द आएंगे')),
          const Center(child: Text('Mohalla Mart ग्राहक प्रोफाइल')),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        indicatorColor: const Color(0xFFDDEFE5),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'होम',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'ऑर्डर',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            label: 'कार्ट',
          ),
          const NavigationDestination(
            icon: Icon(Icons.local_offer_outlined),
            label: 'ऑफर',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'प्रोफाइल',
          ),
        ],
      ),
    );
  }
}
