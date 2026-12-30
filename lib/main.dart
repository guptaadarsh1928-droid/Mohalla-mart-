
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MohallaMart());
}

const green = Color(0xFF176B4D);
const darkGreen = Color(0xFF104B37);
const cream = Color(0xFFF5F8F5);
const mint = Color(0xFFE3F2E9);
const orange = Color(0xFFFF8A32);
const dark = Color(0xFF24352D);

// अपना पहले वाला अधिकृत Shopkeeper नंबर यहाँ डालें।
const shopkeeperPhone = 'YOUR_SHOPKEEPER_PHONE';

final db = FirebaseFirestore.instance;
final productsRef = db.collection('products');

class Product {
  final String id;
  final String name;
  final String category;
  final double price;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
  });

  factory Product.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? 'Others',
      price: (data['price'] as num? ?? 0).toDouble(),
    );
  }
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
  String category = 'All Items';
  String search = '';
  bool isShopkeeper = false;
  bool loading = false;

  final picker = ImagePicker();
  final searchController = TextEditingController();
  final Map<String, int> cart = {};
  final List<String> orders = [];

  final categories = [
    'All Items', 'Milk', 'Bread', 'Snacks',
    'Cold Drinks', 'Rice', 'Pulses', 'Oil',
    'Spices', 'Cleaning', 'Personal Care',
    'Biscuits', 'Chocolate', 'Flour', 'Others'
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> addSampleProducts() async {
    final snapshot = await productsRef.limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    final samples = [
      ['Amul Milk', 'Milk', 30],
      ['Fresh Bread', 'Bread', 40],
      ['Potato Chips', 'Snacks', 20],
      ['Cold Drink', 'Cold Drinks', 40],
      ['Basmati Rice', 'Rice', 90],
      ['Toor Dal', 'Pulses', 120],
      ['Cooking Oil', 'Oil', 150],
      ['Chocolate', 'Chocolate', 40],
    ];

    final batch = db.batch();
    for (final item in samples) {
      final ref = productsRef.doc();
      batch.set(ref, {
        'name': item[0],
        'category': item[1],
        'price': item[2],
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  int get cartCount =>
      cart.values.fold(0, (a, b) => a + b);

  double cartTotal(List<Product> products) {
    double total = 0;
    for (final p in products) {
      total += p.price * (cart[p.id] ?? 0);
    }
    return total;
  }

  void addCart(Product p) {
    setState(() => cart[p.id] = (cart[p.id] ?? 0) + 1);
  }

  void quantity(Product p, int change) {
    setState(() {
      final count = (cart[p.id] ?? 0) + change;
      if (count <= 0) {
        cart.remove(p.id);
      } else {
        cart[p.id] = count;
      }
    });
  }

  Future<void> openShopkeeperLogin() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const ShopkeeperOtpScreen(),
      ),
    );

    if (result == true && mounted) {
      setState(() => isShopkeeper = true);
      try {
        await addSampleProducts();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Shopkeeper Login Successful'),
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Firestore error: $e')),
        );
      }
    }
  }

  Future<void> shopkeeperLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    setState(() => isShopkeeper = false);
  }

  Future<File?> chooseImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Take Photo'),
            onTap: () => Navigator.pop(ctx, ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choose from Gallery'),
            onTap: () => Navigator.pop(ctx, ImageSource.gallery),
          ),
        ]),
      ),
    );

    if (source == null) return null;
    final file = await picker.pickImage(
      source: source,
      imageQuality: 75,
      maxWidth: 1200,
    );
    return file == null ? null : File(file.path);
  }

  Future<void> productForm({Product? product}) async {
    if (!isShopkeeper) return;

    final nameController =
        TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(
      text: product == null ? '' : product.price.toString(),
    );

    String selected = product?.category ?? 'Milk';
    File? photo;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          title: Text(product == null ? 'Add Product' : 'Edit Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () async {
                    final image = await chooseImage();
                    if (image != null) refresh(() => photo = image);
                  },
                  child: Container(
                    height: 110,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: mint,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: photo == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, color: green, size: 30),
                              Text('Choose Product Photo'),
                            ],
                          )
                        : Image.file(photo!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Price (₹)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selected,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: categories
                      .where((c) => c != 'All Items')
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) refresh(() => selected = v);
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
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final name = nameController.text.trim();
                final price = double.tryParse(priceController.text.trim());

                if (name.isEmpty || price == null || price <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enter valid name and price')),
                  );
                  return;
                }

                try {
                  if (product == null) {
                    await productsRef.add({
                      'name': name,
                      'category': selected,
                      'price': price,
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                  } else {
                    await productsRef.doc(product.id).update({
                      'name': name,
                      'category': selected,
                      'price': price,
                    });
                  }

                  if (!mounted) return;
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(product == null
                          ? 'Product saved online'
                          : 'Product updated online'),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Save failed: $e')),
                  );
                }
              },
              child: const Text('Save Product'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
    priceController.dispose();
  }

  Future<void> deleteProduct(Product p) async {
    if (!isShopkeeper) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text('Delete ${p.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await productsRef.doc(p.id).delete();
      setState(() => cart.remove(p.id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  Widget productPhoto() {
    return Container(
      decoration: BoxDecoration(
        color: mint,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Center(
        child: Icon(
          Icons.shopping_basket_outlined,
          color: green,
          size: 42,
        ),
      ),
    );
  }

  Widget productCard(Product p) {
    final count = cart[p.id] ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: green.withOpacity(.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: productPhoto(),
                  ),
                ),
                if (isShopkeeper)
                  Positioned(
                    right: 4,
                    top: 4,
                    child: PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'edit') productForm(product: p);
                        if (v == 'delete') deleteProduct(p);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 5, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                const SizedBox(height: 7),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${p.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: green,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (count == 0)
                      IconButton(
                        onPressed: () => addCart(p),
                        icon: const Icon(Icons.add_circle, color: green),
                      )
                    else
                      Row(
                        children: [
                          InkWell(
                            onTap: () => quantity(p, -1),
                            child: const Icon(Icons.remove_circle, color: green),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Text('$count'),
                          ),
                          InkWell(
                            onTap: () => quantity(p, 1),
                            child: const Icon(Icons.add_circle, color: green),
                          ),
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

  Widget homePage(List<Product> products) {
    final filtered = products.where((p) {
      final cat = category == 'All Items' || p.category == category;
      final text = p.name.toLowerCase().contains(search.toLowerCase());
      return cat && text;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [green, darkGreen]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.storefront, color: Colors.white, size: 28),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mohalla Mart',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Khushi Vihar Colony, Lucknow',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => tab = 1),
                        icon: Badge(
                          isLabelVisible: cartCount > 0,
                          label: Text('$cartCount'),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 17),
                  const Text(
                    'Your Daily Needs,',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Delivered to Your Doorstep!',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: searchController,
                    onChanged: (v) => setState(() => search = v),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Search products...',
                      prefixIcon: const Icon(Icons.search, color: green),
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
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Shop by Category',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                Text('${categories.length - 1} Categories'),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: categories.map((c) {
                final active = category == c;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: active,
                    onSelected: (_) => setState(() => category = c),
                    selectedColor: green,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : dark,
                      fontSize: 12,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Popular Products',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                if (isShopkeeper)
                  ElevatedButton.icon(
                    onPressed: () => productForm(),
                    icon: const Icon(Icons.add, size: 17),
                    label: const Text('Add Product'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (filtered.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(35),
              child: Center(child: Text('No products found')),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => productCard(filtered[i]),
                childCount: filtered.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 13,
                crossAxisSpacing: 13,
                childAspectRatio: .72,
              ),
            ),
          ),
      ],
    );
  }

  Widget pageHeader(String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [green, darkGreen]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(subtitle, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget cartPage(List<Product> products) {
    final items = products.where((p) => (cart[p.id] ?? 0) > 0).toList();

    return Column(
      children: [
        pageHeader('My Cart', 'Your selected products'),
        Expanded(
          child: items.isEmpty
              ? const Center(child: Text('Your cart is empty'))
              : ListView(
                  padding: const EdgeInsets.all(15),
                  children: items.map((p) => Card(
                    color: Colors.white,
                    child: ListTile(
                      title: Text(p.name),
                      subtitle: Text('₹${p.price}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => quantity(p, -1),
                            icon: const Icon(Icons.remove_circle, color: green),
                          ),
                          Text('${cart[p.id]}'),
                          IconButton(
                            onPressed: () => quantity(p, 1),
                            icon: const Icon(Icons.add_circle, color: green),
                          ),
                        ],
                      ),
                    ),
                  )).toList(),
                ),
        ),
        if (items.isNotEmpty)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Text(
                  'Total: ₹${cartTotal(products).toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
                    color: green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => checkout(products),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Proceed to Checkout'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void checkout(List<Product> products) {
    if (cart.isEmpty) return;
    final total = cartTotal(products);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Order'),
        content: Text(
          'Delivery: Khushi Vihar Colony, Lucknow\n'
          'Payment: Cash on Delivery\n\n'
          'Total: ₹${total.toStringAsFixed(0)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                orders.insert(0, 'Order #${orders.length + 1} • ₹${total.toStringAsFixed(0)}');
                cart.clear();
                tab = 2;
              });
              Navigator.pop(ctx);
            },
            child: const Text('Place Order'),
          ),
        ],
      ),
    );
  }

  Widget ordersPage() {
    return Column(
      children: [
        pageHeader('My Orders', 'Your order history'),
        Expanded(
          child: orders.isEmpty
              ? const Center(child: Text('No orders yet'))
              : ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (_, i) => ListTile(
                    leading: const Icon(Icons.receipt, color: green),
                    title: Text(orders[i]),
                    subtitle: const Text('Cash on Delivery'),
                  ),
                ),
        ),
      ],
    );
  }

  Widget profilePage() {
    return ListView(
      children: [
        pageHeader('My Profile', 'Your account details'),
        const SizedBox(height: 20),
        ListTile(
          leading: const CircleAvatar(
            backgroundColor: mint,
            child: Icon(Icons.person, color: green),
          ),
          title: Text(isShopkeeper ? 'Mohalla Mart Shopkeeper' : 'Mohalla Mart Customer'),
          subtitle: Text(isShopkeeper ? 'Shopkeeper mode active' : 'Welcome to Mohalla Mart'),
        ),
        const ListTile(
          leading: Icon(Icons.location_on, color: green),
          title: Text('Delivery Address'),
          subtitle: Text('Khushi Vihar Colony, Lucknow'),
        ),
        ListTile(
          leading: const Icon(Icons.receipt_long, color: green),
          title: const Text('My Orders'),
          subtitle: Text('${orders.length} orders'),
          onTap: () => setState(() => tab = 2),
        ),
        if (!isShopkeeper)
          ListTile(
            leading: const Icon(Icons.storefront, color: green),
            title: const Text('Shopkeeper Login'),
            subtitle: const Text('Login with mobile OTP'),
            onTap: openShopkeeperLogin,
          )
        else
          ListTile(
            leading: const Icon(Icons.logout, color: redColor),
            title: const Text('Shopkeeper Logout'),
            onTap: shopkeeperLogout,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: productsRef.orderBy('createdAt').snapshots(),
      builder: (context, snapshot) {
        final products = snapshot.hasData
            ? snapshot.data!.docs.map(Product.fromDoc).toList()
            : <Product>[];

        Widget page;
        if (tab == 0) {
          page = homePage(products);
        } else if (tab == 1) {
          page = cartPage(products);
        } else if (tab == 2) {
          page = ordersPage();
        } else {
          page = profilePage();
        }

        return Scaffold(
          body: snapshot.hasError
              ? Center(child: Text('Firestore Error: ${snapshot.error}'))
              : page,
          bottomNavigationBar: NavigationBar(
            height: 68,
            backgroundColor: Colors.white,
            indicatorColor: mint,
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home, color: green),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart_outlined),
                selectedIcon: Icon(Icons.shopping_cart, color: green),
                label: 'Cart',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long, color: green),
                label: 'Orders',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: green),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}

const redColor = Colors.red;

// SHOPKEEPER OTP LOGIN

class ShopkeeperOtpScreen extends StatefulWidget {
  const ShopkeeperOtpScreen({super.key});

  @override
  State<ShopkeeperOtpScreen> createState() => _ShopkeeperOtpScreenState();
}

class _ShopkeeperOtpScreenState extends State<ShopkeeperOtpScreen> {
  final auth = FirebaseAuth.instance;
  final otpController = TextEditingController();

  String verificationId = '';
  String message = 'OTP भेजा जा रहा है...';
  bool codeSent = false;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    sendOtp();
  }

  Future<void> sendOtp() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      message = 'OTP भेजा जा रहा है...';
    });

    try {
      await auth.verifyPhoneNumber(
        phoneNumber: shopkeeperPhone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: verifyCredential,
        verificationFailed: (error) {
          if (!mounted) return;
          setState(() {
            loading = false;
            message = error.message ?? 'OTP भेजने में समस्या हुई';
          });
        },
        codeSent: (id, token) {
          if (!mounted) return;
          setState(() {
            verificationId = id;
            codeSent = true;
            loading = false;
            message = 'OTP भेज दिया गया है';
          });
        },
        codeAutoRetrievalTimeout: (id) {
          verificationId = id;
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        message = 'Error: $e';
      });
    }
  }

  Future<void> verifyCredential(PhoneAuthCredential credential) async {
    try {
      final result = await auth.signInWithCredential(credential);
      final phone = result.user?.phoneNumber;

      if (phone == shopkeeperPhone) {
        if (mounted) Navigator.pop(context, true);
      } else {
        await auth.signOut();
        if (!mounted) return;
        setState(() {
          loading = false;
          message = 'यह नंबर Shopkeeper के लिए अधिकृत नहीं है';
        });
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        message = e.message ?? 'OTP verification failed';
      });
    }
  }

  Future<void> verifyOtp() async {
    if (otpController.text.trim().length != 6 ||
        verificationId.isEmpty) {
      setState(() => message = 'सही 6 अंकों का OTP डालें');
      return;
    }

    setState(() {
      loading = true;
      message = 'OTP जाँचा जा रहा है...';
    });

    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: otpController.text.trim(),
    );
    await verifyCredential(credential);
  }

  @override
  void dispose() {
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text('Shopkeeper Login'),
        backgroundColor: green,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.storefront, size: 70, color: green),
              const SizedBox(height: 18),
              const Text(
                'Shopkeeper Verification',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              if (codeSent)
                TextField(
                  controller: otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: 'Enter OTP',
                    border: OutlineInputBorder(),
                  ),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading
                      ? null
                      : codeSent ? verifyOtp : sendOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                  child: Text(
                    loading
                        ? 'Please wait...'
                        : codeSent ? 'Verify OTP' : 'Send OTP',
                  ),
                ),
              ),
              if (codeSent)
                TextButton(
                  onPressed: loading ? null : sendOtp,
                  child: const Text('Resend OTP'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
