
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

const orange = Color(0xFFFF7900);
const green = Color(0xFF176B4D);
const cream = Color(0xFFFFF8F0);

// अपना shopkeeper नंबर यहां लिखना है।
const shopkeeperPhone = '+91XXXXXXXXXX';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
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
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: green,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}

final db = FirebaseFirestore.instance;
final auth = FirebaseAuth.instance;
final storage = FirebaseStorage.instance;

const categories = [
  'सभी सामान',
  'दूध और डेयरी',
  'ब्रेड और बेकरी',
  'बिस्कुट',
  'नमकीन और स्नैक्स',
  'चावल और दाल',
  'आटा',
  'तेल और मसाले',
  'कोल्ड ड्रिंक और जूस',
  'चॉकलेट और मिठाई',
  'साबुन और शैम्पू',
  'सफाई का सामान',
  'पर्सनल केयर',
  'अन्य सामान',
];

class Product {
  final String id, name, category, image;
  final double price;
  final int stock;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.image,
    required this.price,
    required this.stock,
  });

  factory Product.fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      name: d['name'] ?? '',
      category: d['category'] ?? 'अन्य सामान',
      image: d['image'] ?? '',
      price: (d['price'] as num? ?? 0).toDouble(),
      stock: (d['stock'] as num? ?? 0).toInt(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String category = 'सभी सामान';
  String search = '';
  int tab = 0;
  final Map<String, int> cart = {};

  CollectionReference get products => db.collection('products');
  CollectionReference get orders => db.collection('orders');

  int get cartCount => cart.values.fold(0, (a, b) => a + b);

  double cartTotal(List<Product> items) {
    double total = 0;
    for (final p in items) {
      total += p.price * (cart[p.id] ?? 0);
    }
    return total;
  }

  void add(Product p) {
    setState(() => cart[p.id] = (cart[p.id] ?? 0) + 1);
  }

  void remove(Product p) {
    setState(() {
      final n = (cart[p.id] ?? 0) - 1;
      if (n <= 0) {
        cart.remove(p.id);
      } else {
        cart[p.id] = n;
      }
    });
  }

  Future<void> openShopkeeper() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ShopkeeperLogin()),
    );
  }

  Future<void> checkout(List<Product> all) async {
    if (cart.isEmpty) return;
    final name = TextEditingController();
    final address = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ऑर्डर की जानकारी'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'आपका नाम'),
            ),
            TextField(
              controller: address,
              decoration: const InputDecoration(labelText: 'पूरा पता'),
            ),
            const SizedBox(height: 12),
            const Text('पेमेंट: Cash on Delivery'),
            const Text('ऑनलाइन पेमेंट बाद में जोड़ा जाएगा।'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('वापस'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ऑर्डर करें'),
          ),
        ],
      ),
    );

    if (ok != true) return;
    if (name.text.trim().isEmpty || address.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('नाम और पता भरें')),
        );
      }
      return;
    }

    final lines = <Map<String, dynamic>>[];
    for (final p in all) {
      final qty = cart[p.id] ?? 0;
      if (qty > 0) {
        lines.add({
          'productId': p.id,
          'name': p.name,
          'price': p.price,
          'quantity': qty,
        });
      }
    }

    try {
      await orders.add({
        'customerUid': auth.currentUser?.uid ?? 'guest',
        'customerName': name.text.trim(),
        'address': address.text.trim(),
        'items': lines,
        'total': cartTotal(all),
        'paymentMethod': 'COD',
        'paymentStatus': 'Pending',
        'status': 'नया ऑर्डर',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() => cart.clear());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('आपका ऑर्डर सफलतापूर्वक भेज दिया गया!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ऑर्डर नहीं हुआ: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: products.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Mohalla Mart')),
            body: Center(child: Text('Firestore Error: ${snapshot.error}')),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final all = snapshot.data!.docs
            .map((d) => Product.fromDoc(d))
            .where((p) => p.stock > 0)
            .toList();

        final shown = all.where((p) {
          final matchCategory =
              category == 'सभी सामान' || p.category == category;
          final matchSearch =
              p.name.toLowerCase().contains(search.toLowerCase());
          return matchCategory && matchSearch;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Mohalla Mart',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: 'Shopkeeper',
                onPressed: openShopkeeper,
                icon: const Icon(Icons.storefront),
              ),
              IconButton(
                onPressed: () => setState(() => tab = 1),
                icon: Badge(
                  label: Text('$cartCount'),
                  isLabelVisible: cartCount > 0,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              ),
            ],
          ),
          body: tab == 1
              ? cartPage(all)
              : tab == 2
                  ? myOrders()
                  : shopPage(shown),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (v) => setState(() => tab = v),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                label: 'होम',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart_outlined),
                label: 'कार्ट',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                label: 'ऑर्डर',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget shopPage(List<Product> items) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [green, Color(0xFF27966B)],
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('आपके मोहल्ले की दुकान',
                  style: TextStyle(color: Colors.white, fontSize: 22,
                      fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Text('जरूरत का हर सामान, अब आपके फोन पर!',
                  style: TextStyle(color: Colors.white)),
              SizedBox(height: 8),
              Text('तेज डिलीवरी • आसान ऑर्डर',
                  style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 15),
        TextField(
          onChanged: (v) => setState(() => search = v),
          decoration: InputDecoration(
            hintText: 'सामान खोजें...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 15),
        const Text('कैटेगरी',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 45,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: categories.map((c) => Padding(
              padding: const EdgeInsets.only(right: 7),
              child: ChoiceChip(
                label: Text(c),
                selected: category == c,
                selectedColor: const Color(0xFFFFD6B3),
                onSelected: (_) => setState(() => category = c),
              ),
            )).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Text('आपके लिए सामान (${items.length})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(25),
            child: Center(child: Text('अभी इस कैटेगरी में सामान नहीं है')),
          ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: .70,
          ),
          itemBuilder: (context, i) => productCard(items[i]),
        ),
      ],
    );
  }

  Widget productCard(Product p) {
    final qty = cart[p.id] ?? 0;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: p.image.isEmpty
                ? const Center(
                    child: Icon(Icons.shopping_basket_outlined,
                        size: 55, color: green))
                : Image.network(
                    p.image,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image_not_supported, size: 50),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(9, 7, 9, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(p.category,
                    style: const TextStyle(fontSize: 11, color: Colors.grey)),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('₹${p.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    qty == 0
                        ? FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: green,
                              minimumSize: const Size(55, 34),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            onPressed: () => add(p),
                            child: const Text('ADD'),
                          )
                        : Row(
                            children: [
                              miniButton(Icons.remove, () => remove(p)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 7),
                                child: Text('$qty'),
                              ),
                              miniButton(Icons.add, () => add(p)),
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

  Widget miniButton(IconData icon, VoidCallback action) {
    return InkWell(
      onTap: action,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: green,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 15, color: Colors.white),
      ),
    );
  }

  Widget cartPage(List<Product> all) {
    final selected = all.where((p) => (cart[p.id] ?? 0) > 0).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('आपका कार्ट',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        if (selected.isEmpty)
          const Padding(
            padding: EdgeInsets.all(35),
            child: Center(child: Text('आपका कार्ट खाली है')),
          ),
        ...selected.map((p) => Card(
          child: ListTile(
            title: Text(p.name),
            subtitle: Text('₹${p.price} × ${cart[p.id]}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                miniButton(Icons.remove, () => remove(p)),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text('${cart[p.id]}'),
                ),
                miniButton(Icons.add, () => add(p)),
              ],
            ),
          ),
        )),
        const SizedBox(height: 15),
        Text('कुल: ₹${cartTotal(all).toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: orange,
            padding: const EdgeInsets.all(15),
          ),
          onPressed: selected.isEmpty ? null : () => checkout(all),
          child: const Text('Cash on Delivery से ऑर्डर करें'),
        ),
      ],
    );
  }

  Widget myOrders() {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return const Center(child: Text('ऑर्डर देखने के लिए लॉगिन जरूरी है'));
    }
    return StreamBuilder<QuerySnapshot>(
      stream: orders.where('customerUid', isEqualTo: uid)
          .orderBy('createdAt', descending: true).snapshots(),
      builder: (context, s) {
        if (s.hasError) return Center(child: Text('Error: ${s.error}'));
        if (!s.hasData) return const Center(child: CircularProgressIndicator());
        if (s.data!.docs.isEmpty) {
          return const Center(child: Text('अभी कोई ऑर्डर नहीं है'));
        }
        return ListView(
          padding: const EdgeInsets.all(12),
          children: s.data!.docs.map((d) {
            final x = d.data() as Map<String, dynamic>;
            return Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long, color: green),
                title: Text('ऑर्डर ₹${x['total'] ?? 0}'),
                subtitle: Text('${x['status'] ?? 'नया ऑर्डर'} • COD'),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class ShopkeeperLogin extends StatefulWidget {
  const ShopkeeperLogin({super.key});

  @override
  State<ShopkeeperLogin> createState() => _ShopkeeperLoginState();
}

class _ShopkeeperLoginState extends State<ShopkeeperLogin> {
  final phone = TextEditingController(text: shopkeeperPhone);
  final otp = TextEditingController();
  String verificationId = '';
  bool sent = false;
  bool busy = false;
  String message = '';

  Future<void> sendOtp() async {
    setState(() { busy = true; message = ''; });
    await auth.verifyPhoneNumber(
      phoneNumber: phone.text.trim(),
      verificationCompleted: (credential) async {
        await login(credential);
      },
      verificationFailed: (e) {
        if (mounted) setState(() {
          busy = false;
          message = e.message ?? e.code;
        });
      },
      codeSent: (id, token) {
        if (mounted) setState(() {
          verificationId = id;
          sent = true;
          busy = false;
          message = 'OTP भेज दिया गया है';
        });
      },
      codeAutoRetrievalTimeout: (id) {
        verificationId = id;
      },
    );
  }

  Future<void> verifyOtp() async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp.text.trim(),
      );
      await login(credential);
    } catch (e) {
      setState(() { busy = false; message = 'OTP गलत है: $e'; });
    }
  }

  Future<void> login(PhoneAuthCredential credential) async {
    try {
      final result = await auth.signInWithCredential(credential);
      if (result.user?.phoneNumber != shopkeeperPhone) {
        await auth.signOut();
        throw Exception('यह नंबर Shopkeeper के लिए अधिकृत नहीं है');
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ShopkeeperPanel()),
      );
    } catch (e) {
      if (mounted) setState(() { busy = false; message = '$e'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopkeeper Login')),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(Icons.storefront, size: 65, color: green),
            const SizedBox(height: 15),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'मोबाइल नंबर'),
            ),
            if (sent)
              TextField(
                controller: otp,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'OTP डालें'),
              ),
            const SizedBox(height: 15),
            if (busy) const CircularProgressIndicator(),
            FilledButton(
              onPressed: busy ? null : (sent ? verifyOtp : sendOtp),
              child: Text(sent ? 'OTP Verify करें' : 'OTP भेजें'),
            ),
            Text(message),
          ],
        ),
      ),
    );
  }
}

class ShopkeeperPanel extends StatefulWidget {
  const ShopkeeperPanel({super.key});

  @override
  State<ShopkeeperPanel> createState() => _ShopkeeperPanelState();
}

class _ShopkeeperPanelState extends State<ShopkeeperPanel> {
  final db = FirebaseFirestore.instance;
  final picker = ImagePicker();

  Future<void> productForm([Product? old]) async {
    final name = TextEditingController(text: old?.name ?? '');
    final price = TextEditingController(text: old?.price.toString() ?? '');
    final stock = TextEditingController(text: old?.stock.toString() ?? '10');
    String cat = old?.category ?? categories[1];
    XFile? photo;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(old == null ? 'नया सामान जोड़ें' : 'सामान बदलें'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: name,
                    decoration: const InputDecoration(labelText: 'सामान का नाम')),
                TextField(controller: price,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'कीमत ₹')),
                TextField(controller: stock,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'स्टॉक')),
                DropdownButtonFormField<String>(
                  value: cat,
                  decoration: const InputDecoration(labelText: 'कैटेगरी'),
                  items: categories.where((c) => c != 'सभी सामान')
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setD(() => cat = v ?? cat),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final f = await picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 75,
                    );
                    if (f != null) setD(() => photo = f);
                  },
                  icon: const Icon(Icons.photo_library),
                  label: Text(photo == null ? 'प्रोडक्ट फोटो चुनें' : 'फोटो चुनी गई'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('रद्द'),
            ),
            FilledButton(
              onPressed: () async {
                if (name.text.trim().isEmpty ||
                    double.tryParse(price.text) == null ||
                    int.tryParse(stock.text) == null) return;
                try {
                  String image = old?.image ?? '';
                  final id = old?.id ??
                      db.collection('products').doc().id;
                  if (photo != null) {
                    final ref = FirebaseStorage.instance
                        .ref('products/$id.jpg');
                    await ref.putFile(File(photo!.path));
                    image = await ref.getDownloadURL();
                  }
                  final data = {
                    'name': name.text.trim(),
                    'category': cat,
                    'price': double.parse(price.text),
                    'stock': int.parse(stock.text),
                    'image': image,
                    'updatedAt': FieldValue.serverTimestamp(),
                  };
                  await db.collection('products').doc(id).set(
                    data,
                    SetOptions(merge: true),
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Save Error: $e')),
                    );
                  }
                }
              },
              child: const Text('सेव करें'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> deleteProduct(Product p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('सामान डिलीट करें?'),
        content: Text('${p.name} हट जाएगा।'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('नहीं')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true),
              child: const Text('डिलीट')),
        ],
      ),
    );
    if (ok == true) {
      await db.collection('products').doc(p.id).delete();
    }
  }

  Future<void> updateOrder(String id, String status) async {
    await db.collection('orders').doc(id).update({'status': status});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopkeeper Dashboard'),
        actions: [
          IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (mounted) Navigator.pop(context);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: orange,
        foregroundColor: Colors.white,
        onPressed: () => productForm(),
        icon: const Icon(Icons.add),
        label: const Text('सामान जोड़ें'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text('आपके प्रोडक्ट',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          StreamBuilder<QuerySnapshot>(
            stream: db.collection('products').snapshots(),
            builder: (context, s) {
              if (s.hasError) return Text('Product Error: ${s.error}');
              if (!s.hasData) return const CircularProgressIndicator();
              return Column(
                children: s.data!.docs.map((d) {
                  final p = Product.fromDoc(d);
                  return Card(
                    child: ListTile(
                      leading: p.image.isEmpty
                          ? const Icon(Icons.inventory_2)
                          : Image.network(p.image, width: 45, height: 45,
                              fit: BoxFit.cover),
                      title: Text(p.name),
                      subtitle: Text('₹${p.price} • स्टॉक ${p.stock}'),
                      trailing: Wrap(
                        children: [
                          IconButton(
                            onPressed: () => productForm(p),
                            icon: const Icon(Icons.edit, color: green),
                          ),
                          IconButton(
                            onPressed: () => deleteProduct(p),
                            icon: const Icon(Icons.delete, color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const Divider(height: 30),
          const Text('नए ऑर्डर और डिलीवरी',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          StreamBuilder<QuerySnapshot>(
            stream: db.collection('orders')
                .orderBy('createdAt', descending: true).snapshots(),
            builder: (context, s) {
              if (s.hasError) return Text('Order Error: ${s.error}');
              if (!s.hasData) return const CircularProgressIndicator();
              return Column(
                children: s.data!.docs.map((d) {
                  final x = d.data() as Map<String, dynamic>;
                  final status = x['status'] ?? 'नया ऑर्डर';
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${x['customerName'] ?? ''} • ₹${x['total'] ?? 0}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(x['address'] ?? ''),
                          Text('पेमेंट: ${x['paymentMethod'] ?? 'COD'}'),
                          Text('स्टेटस: $status'),
                          Wrap(
                            spacing: 5,
                            children: [
                              'स्वीकार किया',
                              'तैयार है',
                              'डिलीवरी में',
                              'डिलीवर हो गया',
                            ].map((v) => TextButton(
                              onPressed: () => updateOrder(d.id, v),
                              child: Text(v),
                            )).toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
