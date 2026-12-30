
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

// Authorized shopkeeper phone
const shopkeeperPhone = '+918573962726';

class Product {
  int id;
  String name;
  String category;
  double price;
  File? image;

  Product(this.id, this.name, this.category, this.price,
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
  String category = 'All Items';
  String search = '';
  bool isShopkeeper = false;

  final picker = ImagePicker();
  final searchController = TextEditingController();

  final categories = [
    'All Items', 'Milk', 'Bread', 'Snacks',
    'Cold Drinks', 'Rice', 'Pulses', 'Oil',
    'Spices', 'Cleaning', 'Personal Care',
    'Biscuits', 'Chocolate', 'Flour', 'Others'
  ];

  final List<Product> products = [
    Product(1, 'Amul Milk', 'Milk', 30),
    Product(2, 'Fresh Bread', 'Bread', 40),
    Product(3, 'Potato Chips', 'Snacks', 20),
    Product(4, 'Cold Drink', 'Cold Drinks', 40),
    Product(5, 'Basmati Rice', 'Rice', 90),
    Product(6, 'Toor Dal', 'Pulses', 120),
    Product(7, 'Cooking Oil', 'Oil', 150),
    Product(8, 'Chocolate', 'Chocolate', 40),
  ];

  final Map<int, int> cart = {};
  final List<String> orders = [];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  int get cartCount =>
      cart.values.fold(0, (a, b) => a + b);

  double get cartTotal {
    double total = 0;
    for (final entry in cart.entries) {
      final matches =
          products.where((p) => p.id == entry.key);
      if (matches.isNotEmpty) {
        total += matches.first.price * entry.value;
      }
    }
    return total;
  }

  List<Product> get filteredProducts {
    return products.where((p) {
      final matchCategory =
          category == 'All Items' || p.category == category;
      final matchSearch =
          p.name.toLowerCase().contains(search.toLowerCase());
      return matchCategory && matchSearch;
    }).toList();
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
    if (isShopkeeper) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const ShopkeeperOtpScreen(),
      ),
    );

    if (result == true && mounted) {
      setState(() => isShopkeeper = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Shopkeeper Login Successful'),
        ),
      );
    }
  }

  Future<void> shopkeeperLogout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    setState(() => isShopkeeper = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Shopkeeper logged out')),
    );
  }

  Future<File?> chooseImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Select Product Photo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: green),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: green),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 12),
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
      return file == null ? null : File(file.path);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open image picker'),
          ),
        );
      }
      return null;
    }
  }

  void productForm({Product? product}) {
    if (!isShopkeeper) return;

    final nameController =
        TextEditingController(text: product?.name ?? '');
    final priceController = TextEditingController(
      text: product == null ? '' : product.price.toString(),
    );

    String selected = product?.category ?? 'Milk';
    File? photo = product?.image;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            product == null ? 'Add New Product' : 'Edit Product',
            style: const TextStyle(
              color: dark,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    final selectedPhoto = await chooseImage();
                    if (selectedPhoto != null) {
                      refresh(() => photo = selectedPhoto);
                    }
                  },
                  child: Container(
                    height: 125,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: mint,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: photo == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo,
                                size: 34,
                                color: green,
                              ),
                              SizedBox(height: 8),
                              Text('Add Product Photo'),
                            ],
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.file(
                              photo!,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Product Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Price (₹)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selected,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: categories
                      .where((c) => c != 'All Items')
                      .map(
                        (c) => DropdownMenuItem(
                          value: c,
                          child: Text(c),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      refresh(() => selected = v);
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
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: green,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final name = nameController.text.trim();
                final price =
                    double.tryParse(priceController.text.trim());

                if (name.isEmpty ||
                    price == null ||
                    price <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Enter a valid product name and price',
                      ),
                    ),
                  );
                  return;
                }

                setState(() {
                  if (product == null) {
                    products.add(
                      Product(
                        nextId++,
                        name,
                        selected,
                        price,
                        image: photo,
                      ),
                    );
                  } else {
                    product.name = name;
                    product.price = price;
                    product.category = selected;
                    product.image = photo;
                  }
                });

                Navigator.pop(dialogContext);
                nameController.dispose();
                priceController.dispose();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      product == null
                          ? 'Product added successfully'
                          : 'Product updated',
                    ),
                  ),
                );
              },
              child: const Text('Save Product'),
            ),
          ],
        ),
      ),
    );
  }

  void deleteProduct(Product p) {
    if (!isShopkeeper) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text('Do you want to delete ${p.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                products.remove(p);
                cart.remove(p.id);
              });
              Navigator.pop(ctx);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget photo(Product p) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: p.image != null
          ? Image.file(
              p.image!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            )
          : Container(
              color: mint,
              child: const Center(
                child: Icon(
                  Icons.shopping_basket_outlined,
                  size: 43,
                  color: green,
                ),
              ),
            ),
    );
  }

  Widget premiumButton(
    String text,
    VoidCallback action, {
    IconData? icon,
    Color color = green,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color,
            color == green ? darkGreen : orange,
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(.25),
            blurRadius: 9,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: action,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 11,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 17),
                  const SizedBox(width: 6),
                ],
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget productCard(Product p) {
    final count = cart[p.id] ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: green.withOpacity(.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: photo(p)),
                if (isShopkeeper)
                  Positioned(
                    top: 7,
                    right: 7,
                    child: PopupMenuButton<String>(
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.more_vert,
                        color: dark,
                        size: 21,
                      ),
                      onSelected: (v) {
                        if (v == 'edit') {
                          productForm(product: p);
                        }
                        if (v == 'delete') deleteProduct(p);
                      },
                      itemBuilder: (ctx) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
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
                const SizedBox(height: 3),
                Text(
                  p.category,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${p.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: green,
                        fontSize: 16,
                      ),
                    ),
                    if (count == 0)
                      InkWell(
                        onTap: () => addCart(p),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: mint,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: green,
                            size: 19,
                          ),
                        ),
                      )
                    else
                      Row(
                        children: [
                          InkWell(
                            onTap: () => quantity(p, -1),
                            child: const Icon(
                              Icons.remove_circle,
                              color: green,
                              size: 20,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                            ),
                            child: Text(
                              '$count',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => quantity(p, 1),
                            child: const Icon(
                              Icons.add_circle,
                              color: green,
                              size: 20,
                            ),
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

  Widget homePage() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.fromLTRB(18, 15, 18, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [green, darkGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.17),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.storefront,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mohalla Mart',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 21,
                              ),
                            ),
                            Text(
                              'Khushi Vihar Colony, Lucknow',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => tab = 1),
                        icon: Badge(
                          label: Text('$cartCount'),
                          isLabelVisible: cartCount > 0,
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            color: Colors.white,
                            size: 25,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Your Daily Needs,',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Delivered to Your Doorstep!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Fresh products • Great prices • Quick delivery',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 17),
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: (v) =>
                          setState(() => search = v),
                      decoration: const InputDecoration(
                        hintText: 'Search products...',
                        prefixIcon: Icon(
                          Icons.search,
                          color: green,
                        ),
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 13),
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
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                Text(
                  '${categories.length - 1} Categories',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 45,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (ctx, i) {
                final c = categories[i];
                final active = category == c;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                  ),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: active,
                    onSelected: (_) =>
                        setState(() => category = c),
                    selectedColor: green,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : dark,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: active
                          ? green
                          : Colors.grey.shade200,
                    ),
                  ),
                );
              },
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
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                if (isShopkeeper)
                  premiumButton(
                    '＋ Add Product',
                    () => productForm(),
                    color: orange,
                  ),
              ],
            ),
          ),
        ),
        if (filteredProducts.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(35),
              child: Center(
                child: Text('No products found'),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => productCard(filteredProducts[i]),
                childCount: filteredProducts.length,
              ),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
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

  Widget cartPage() {
    final items =
        products.where((p) => (cart[p.id] ?? 0) > 0).toList();

    return Column(
      children: [
        pageHeader('My Cart', 'Your selected products'),
        Expanded(
          child: items.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 65,
                        color: green,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Your cart is empty',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('Add some products to get started'),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(15),
                  children: [
                    ...items.map(
                      (p) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: green.withOpacity(.06),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 65,
                              height: 65,
                              child: photo(p),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '₹${p.price.toStringAsFixed(0)}',
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: () =>
                                      quantity(p, -1),
                                  icon: const Icon(
                                    Icons.remove_circle,
                                    color: green,
                                  ),
                                ),
                                Text('${cart[p.id]}'),
                                IconButton(
                                  onPressed: () =>
                                      quantity(p, 1),
                                  icon: const Icon(
                                    Icons.add_circle,
                                    color: green,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        if (items.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '₹${cartTotal.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 21,
                        color: green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: premiumButton(
                    'Proceed to Checkout',
                    checkout,
                    icon: Icons.arrow_forward,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void checkout() {
    if (cart.isEmpty) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: const Text('Checkout'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Delivery Address'),
            const SizedBox(height: 5),
            const Text(
              'Khushi Vihar Colony, Lucknow',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 25),
            const Text(
              'Payment Method',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Row(
              children: [
                Icon(Icons.money, color: green),
                SizedBox(width: 10),
                Text('Cash on Delivery'),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Total: ₹${cartTotal.toStringAsFixed(0)}',
              style: const TextStyle(
                color: green,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                orders.insert(
                  0,
                  'Order #${orders.length + 1} • ₹${cartTotal.toStringAsFixed(0)} • Cash on Delivery',
                );
                cart.clear();
                tab = 2;
              });

              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Order placed successfully!'),
                ),
              );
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
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 65,
                        color: green,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No orders yet',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: orders.length,
                  itemBuilder: (ctx, i) => Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: mint,
                        child: Icon(
                          Icons.receipt,
                          color: green,
                        ),
                      ),
                      title: Text(
                        orders[i],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      subtitle: const Text('Cash on Delivery'),
                      trailing: const Icon(
                        Icons.check_circle,
                        color: green,
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  Widget profilePage() {
    return Column(
      children: [
        pageHeader('My Profile', 'Your account details'),
        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(22),
          margin: const EdgeInsets.symmetric(horizontal: 18),
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [green, darkGreen],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: green.withOpacity(.2),
                blurRadius: 15,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 38,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  color: green,
                  size: 42,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                isShopkeeper
                    ? 'Mohalla Mart Shopkeeper'
                    : 'Mohalla Mart Customer',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                isShopkeeper
                    ? 'Shopkeeper mode active'
                    : 'Welcome to Mohalla Mart',
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        profileTile(
          Icons.location_on_outlined,
          'Delivery Address',
          'Khushi Vihar Colony, Lucknow',
        ),
        profileTile(
          Icons.shopping_bag_outlined,
          'My Orders',
          '${orders.length} orders',
          onTap: () => setState(() => tab = 2),
        ),
        profileTile(
          Icons.support_agent,
          'Customer Support',
          'Help and assistance',
        ),
        profileTile(
          Icons.info_outline,
          'About Us',
          'Your neighbourhood store',
        ),
        if (!isShopkeeper)
          profileTile(
            Icons.storefront,
            'Shopkeeper Login',
            'Login with mobile OTP',
            onTap: openShopkeeperLogin,
          )
        else
          profileTile(
            Icons.logout,
            'Shopkeeper Logout',
            'Exit shopkeeper mode',
            onTap: shopkeeperLogout,
          ),
      ],
    );
  }

  Widget pageHeader(String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [green, darkGreen],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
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
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget profileTile(
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(18, 5, 18, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: mint,
          child: Icon(icon, color: green),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      cartPage(),
      ordersPage(),
      profilePage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: green.withOpacity(.08),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: Colors.white,
          indicatorColor: mint,
          selectedIndex: tab,
          onDestinationSelected: (index) =>
              setState(() => tab = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: green),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.shopping_cart_outlined),
              selectedIcon: Icon(
                Icons.shopping_cart,
                color: green,
              ),
              label: 'Cart',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(
                Icons.receipt_long,
                color: green,
              ),
              label: 'Orders',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: green),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// SHOPKEEPER OTP LOGIN SCREEN

class ShopkeeperOtpScreen extends StatefulWidget {
  const ShopkeeperOtpScreen({super.key});

  @override
  State<ShopkeeperOtpScreen> createState() =>
      _ShopkeeperOtpScreenState();
}

class _ShopkeeperOtpScreenState
    extends State<ShopkeeperOtpScreen> {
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

        verificationCompleted: (credential) async {
          await verifyCredential(credential);
        },

        verificationFailed: (error) {
          if (!mounted) return;
          setState(() {
            loading = false;
            message = error.message ??
                'OTP भेजने में समस्या हुई';
          });
        },

        codeSent: (id, token) {
          if (!mounted) return;
          setState(() {
            verificationId = id;
            codeSent = true;
            loading = false;
            message = 'OTP आपके मोबाइल पर भेज दिया गया है';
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

  Future<void> verifyCredential(
    PhoneAuthCredential credential,
  ) async {
    try {
      final result =
          await auth.signInWithCredential(credential);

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
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        message = 'Verification failed: $e';
      });
    }
  }

  Future<void> verifyOtp() async {
    if (otpController.text.trim().length != 6) {
      setState(() => message = '6 अंकों का OTP डालें');
      return;
    }

    if (verificationId.isEmpty) {
      setState(() => message = 'पहले OTP प्राप्त करें');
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.storefront,
                size: 70,
                color: green,
              ),
              const SizedBox(height: 20),
              const Text(
                'Shopkeeper Verification',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Registered shopkeeper mobile number',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Text(
                message,
                textAlign: TextAlign.center,
              ),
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
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                  onPressed: loading
                      ? null
                      : (codeSent ? verifyOtp : sendOtp),
                  child: Text(
                    loading
                        ? 'Please wait...'
                        : codeSent
                            ? 'Verify OTP'
                            : 'Send OTP',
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
