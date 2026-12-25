
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const MohallaMart());

const green = Color(0xFF176B4D);
const cream = Color(0xFFF5F8F5);
const mint = Color(0xFFE3F2E9);
const dark = Color(0xFF24352D);

class Product {
  int id;
  String name;
  String category;
  String emoji;
  double price;
  File? image;

  Product(this.id, this.name, this.category, this.price, this.emoji,
      {this.image});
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
        colorScheme: ColorScheme.fromSeed(seedColor: green),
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
  String selectedCategory = 'सभी सामान';
  String search = '';

  final picker = ImagePicker();
  final searchController = TextEditingController();

  final categories = [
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

  final List<Product> products = [
    Product(1, 'अमूल दूध', 'दूध', 30, '🥛'),
    Product(2, 'ब्रेड', 'ब्रेड', 40, '🍞'),
    Product(3, 'चिप्स', 'नाश्ता', 20, '🍟'),
    Product(4, 'खाने का तेल', 'तेल', 150, '🫗'),
    Product(5, 'चॉकलेट', 'चॉकलेट', 40, '🍫'),
    Product(6, 'बासमती चावल', 'चावल', 90, '🍚'),
    Product(7, 'बिस्कुट', 'बिस्कुट', 25, '🍪'),
    Product(8, 'आटा', 'आटा', 45, '🌾'),
  ];

  final Map<int, int> cart = {};
  final List<String> orders = [];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  int get cartCount =>
      cart.values.fold(0, (sum, quantity) => sum + quantity);

  double get total {
    double amount = 0;
    for (final entry in cart.entries) {
      for (final p in products) {
        if (p.id == entry.key) {
          amount += p.price * entry.value;
        }
      }
    }
    return amount;
  }

  List<Product> get filteredProducts {
    return products.where((p) {
      final categoryMatch = selectedCategory == 'सभी सामान' ||
          p.category == selectedCategory;
      final searchMatch =
          p.name.toLowerCase().contains(search.toLowerCase());
      return categoryMatch && searchMatch;
    }).toList();
  }

  void addToCart(Product p) {
    setState(() => cart[p.id] = (cart[p.id] ?? 0) + 1);
  }

  void removeFromCart(Product p) {
    setState(() {
      final quantity = cart[p.id] ?? 0;
      if (quantity <= 1) {
        cart.remove(p.id);
      } else {
        cart[p.id] = quantity - 1;
      }
    });
  }

  Future<File?> choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('फोटो चुनें',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: green),
              title: const Text('गैलरी से फोटो चुनें'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: green),
              title: const Text('कैमरे से फोटो खींचें'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null) return null;

    try {
      final file = await picker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1200,
      );
      if (file == null) return null;
      return File(file.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('फोटो नहीं चुनी जा सकी')),
        );
      }
      return null;
    }
  }

  Widget photo(Product p, {double size = 105}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: mint,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: p.image != null
          ? Image.file(
              p.image!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Center(
                child: Text(p.emoji, style: const TextStyle(fontSize: 38)),
              ),
            )
          : Center(
              child: Text(p.emoji, style: const TextStyle(fontSize: 38)),
            ),
    );
  }

  Future<void> productForm({Product? old}) async {
    final name = TextEditingController(text: old?.name ?? '');
    final price = TextEditingController(
        text: old == null ? '' : old.price.toString());
    final emoji = TextEditingController(text: old?.emoji ?? '🛒');

    String category = old?.category ?? categories.first[0];
    File? selectedImage = old?.image;
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text(old == null ? 'नया सामान जोड़ें' : 'सामान एडिट करें'),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: SizedBox(
            width: 400,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final file = await choosePhoto();
                        if (file != null) {
                          refresh(() => selectedImage = file);
                        }
                      },
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          color: mint,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: selectedImage != null
                            ? Image.file(selectedImage!, fit: BoxFit.cover)
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo,
                                      size: 38, color: green),
                                  SizedBox(height: 8),
                                  Text('फोटो लगाएं',
                                      style: TextStyle(color: green)),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(
                        labelText: 'सामान का नाम',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'नाम लिखें' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: price,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'कीमत (₹)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final value = double.tryParse(v ?? '');
                        if (value == null || value <= 0) {
                          return 'सही कीमत लिखें';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(
                        labelText: 'कैटेगरी',
                        border: OutlineInputBorder(),
                      ),
                      items: categories.map((c) {
                        return DropdownMenuItem(
                          value: c[0],
                          child: Text('${c[1]} ${c[0]}'),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) refresh(() => category = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emoji,
                      decoration: const InputDecoration(
                        labelText: 'इमोजी (फोटो नहीं हो तो)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('रद्द करें'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: green),
              onPressed: () {
                if (!formKey.currentState!.validate()) return;

                setState(() {
                  if (old == null) {
                    products.add(Product(
                      nextId++,
                      name.text.trim(),
                      category,
                      double.parse(price.text),
                      emoji.text.trim().isEmpty ? '🛒' : emoji.text.trim(),
                      image: selectedImage,
                    ));
                  } else {
                    old.name = name.text.trim();
                    old.category = category;
                    old.price = double.parse(price.text);
                    old.emoji =
                        emoji.text.trim().isEmpty ? '🛒' : emoji.text.trim();
                    old.image = selectedImage;
                  }
                });

                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(old == null
                        ? 'सामान जोड़ दिया गया'
                        : 'सामान अपडेट हो गया'),
                  ),
                );
              },
              child: const Text('सेव करें'),
            ),
          ],
        ),
      ),
    );

    name.dispose();
    price.dispose();
    emoji.dispose();
  }

  void deleteProduct(Product p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('सामान हटाएं?'),
        content: Text('${p.name} को हटाना चाहते हैं?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('नहीं'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                products.remove(p);
                cart.remove(p.id);
              });
              Navigator.pop(ctx);
            },
            child: const Text('हटाएं'),
          ),
        ],
      ),
    );
  }

  Widget categoryTile(String name, String emoji) {
    final active = selectedCategory == name;
    return GestureDetector(
      onTap: () => setState(() => selectedCategory = name),
      child: Container(
        decoration: BoxDecoration(
          color: active ? mint : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? green : Colors.black12,
            width: active ? 1.5 : 0.7,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 25)),
            const SizedBox(height: 6),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.bold : FontWeight.w500,
                color: dark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget productCard(Product p) {
    final quantity = cart[p.id] ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Colors.black12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: 125,
                child: photo(p, size: double.infinity),
              ),
              Positioned(
                top: 7,
                right: 7,
                child: PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  onSelected: (v) {
                    if (v == 'edit') productForm(old: p);
                    if (v == 'delete') deleteProduct(p);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('एडिट करें')),
                    PopupMenuItem(value: 'delete', child: Text('डिलीट करें')),
                  ],
                  icon: const CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.more_vert, size: 19, color: dark),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 5),
                Text(p.category,
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '₹${p.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: green,
                        ),
                      ),
                    ),
                    if (quantity == 0)
                      InkWell(
                        onTap: () => addToCart(p),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 7),
                          decoration: BoxDecoration(
                            color: mint,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Text(
                            'ADD +',
                            style: TextStyle(
                              color: green,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                    else
                      Row(
                        children: [
                          smallButton(Icons.remove, () => removeFromCart(p)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text('$quantity',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                          smallButton(Icons.add, () => addToCart(p)),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget smallButton(IconData icon, VoidCallback action) {
    return InkWell(
      onTap: action,
      child: Container(
        width: 27,
        height: 27,
        decoration: BoxDecoration(
          color: green,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, color: Colors.white, size: 17),
      ),
    );
  }

  Widget homePage() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            color: green,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.white),
                    const SizedBox(width: 7),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('आपकी लोकेशन',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 11)),
                          Text(
                            'Khushi Vihar Colony, Lucknow',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => tab = 2),
                      icon: const Icon(Icons.shopping_cart_outlined,
                          color: Colors.white),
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
                    suffixIcon: IconButton(
                      onPressed: () {
                        searchController.clear();
                        setState(() => search = '');
                      },
                      icon: const Icon(Icons.close),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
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
            padding: const EdgeInsets.all(15),
            child: Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [green, Color(0xFF2D8C68)],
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
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'आपके मोहल्ले की दुकान,\nअब आपके फोन पर!',
                          style: TextStyle(
                              color: Colors.white, fontSize: 13),
                        ),
                        SizedBox(height: 9),
                        Text(
                          'तेज डिलीवरी • आसान खरीदारी',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.shopping_bag_rounded,
                      color: Colors.white, size: 65),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                const Expanded(
                  child: Text('कैटेगरी',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => selectedCategory = 'सभी सामान'),
                  child: const Text('सभी देखें'),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          sliver: SliverGrid(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index == 0) {
                  return categoryTile('सभी सामान', '🛍️');
                }
                final c = categories[index - 1];
                return categoryTile(c[0], c[1]);
              },
              childCount: categories.length + 1,
            ),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 9,
              crossAxisSpacing: 9,
              childAspectRatio: 1.05,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 22, 15, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text('आपके लिए सामान',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                Text('${filteredProducts.length} सामान',
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
        if (filteredProducts.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Center(child: Text('कोई सामान नहीं मिला')),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => productCard(filteredProducts[index]),
                childCount: filteredProducts.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.70,
              ),
            ),
          ),
      ],
    );
  }

  Widget cartPage() {
    final items = products.where((p) => (cart[p.id] ?? 0) > 0).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('आपका कार्ट'),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: items.isEmpty
          ? const Center(child: Text('आपका कार्ट खाली है'))
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final p = items[index];
                      return Card(
                        color: Colors.white,
                        child: ListTile(
                          leading: photo(p, size: 58),
                          title: Text(p.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('₹${p.price} × ${cart[p.id]}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              smallButton(Icons.remove,
                                  () => removeFromCart(p)),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 9),
                                child: Text('${cart[p.id]}'),
                              ),
                              smallButton(Icons.add, () => addToCart(p)),
                            ],
                          ),
                        ),
                      );
                    },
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
                          const Text('कुल कीमत',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('₹${total.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontSize: 20,
                                  color: green,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: green,
                            padding: const EdgeInsets.all(14),
                          ),
                          onPressed: checkout,
                          child: const Text('ऑर्डर करें'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> checkout() async {
    final name = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();
    String payment = 'कैश ऑन डिलीवरी';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: const Text('ऑर्डर की जानकारी'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'आपका नाम'),
                ),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'मोबाइल नंबर'),
                ),
                TextField(
                  controller: address,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'पूरा पता'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: payment,
                  decoration:
                      const InputDecoration(labelText: 'पेमेंट का तरीका'),
                  items: const [
                    DropdownMenuItem(
                      value: 'कैश ऑन डिलीवरी',
                      child: Text('कैश ऑन डिलीवरी'),
                    ),
                    DropdownMenuItem(
                      value: 'ऑनलाइन पेमेंट',
                      child: Text('ऑनलाइन पेमेंट'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) refresh(() => payment = v);
                  },
                ),
                const SizedBox(height: 10),
                Text('कुल रकम: ₹${total.toStringAsFixed(0)}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('वापस'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: green),
              onPressed: () {
                if (name.text.trim().isEmpty ||
                    phone.text.trim().length != 10 ||
                    address.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('नाम, सही 10 अंकों का नंबर और पता भरें'),
                    ),
                  );
                  return;
                }

                if (payment == 'ऑनलाइन पेमेंट') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('ऑनलाइन पेमेंट अभी कनेक्ट नहीं है'),
                    ),
                  );
                  return;
                }

                setState(() {
                  orders.insert(
                    0,
                    'नाम: ${name.text}\nमोबाइल: ${phone.text}\nपता: ${address.text}\nरकम: ₹${total.toStringAsFixed(0)}\nपेमेंट: $payment',
                  );
                  cart.clear();
                  tab = 1;
                });

                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ऑर्डर दर्ज हो गया')),
                );
              },
              child: const Text('ऑर्डर पक्का करें'),
            ),
          ],
        ),
      ),
    );

    name.dispose();
    phone.dispose();
    address.dispose();
  }

  Widget ordersPage() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('मेरे ऑर्डर'),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: orders.isEmpty
          ? const Center(child: Text('अभी कोई ऑर्डर नहीं है'))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: orders.length,
              itemBuilder: (context, index) => Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'ऑर्डर #${orders.length - index}\n\n${orders[index]}',
                    style: const TextStyle(height: 1.5),
                  ),
                ),
              ),
            ),
    );
  }

  Widget profilePage() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('प्रोफाइल'),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const CircleAvatar(
            radius: 42,
            backgroundColor: mint,
            child: Icon(Icons.storefront, size: 45, color: green),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text('Mohalla Mart',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(Icons.add_box, color: green),
              title: const Text('नया सामान जोड़ें'),
              onTap: () => productForm(),
            ),
          ),
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(Icons.inventory, color: green),
              title: const Text('कुल सामान'),
              trailing: Text('${products.length}'),
            ),
          ),
          Card(
            color: Colors.white,
            child: ListTile(
              leading: const Icon(Icons.receipt_long, color: green),
              title: const Text('कुल ऑर्डर'),
              trailing: Text('${orders.length}'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      ordersPage(),
      cartPage(),
      profilePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: pages,
      ),
      floatingActionButton: tab == 0
          ? FloatingActionButton.extended(
              onPressed: () => productForm(),
              backgroundColor: green,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('सामान जोड़ें'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        backgroundColor: Colors.white,
        indicatorColor: mint,
        onDestinationSelected: (index) => setState(() => tab = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: green),
            label: 'होम',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long, color: green),
            label: 'ऑर्डर',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: const Icon(Icons.shopping_cart, color: green),
            label: 'कार्ट',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: green),
            label: 'प्रोफाइल',
          ),
        ],
      ),
    );
  }
}
