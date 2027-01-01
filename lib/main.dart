
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const green = Color(0xFF176B4D);
const orange = Color(0xFFFF8A32);
const cream = Color(0xFFF5F8F5);

// यहां अपना अधिकृत Shopkeeper नंबर डालना है।
const shopkeeperPhone = '+91XXXXXXXXXX';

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

final db = FirebaseFirestore.instance;
final auth = FirebaseAuth.instance;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // ग्राहक को ऑर्डर हिस्ट्री देने के लिए anonymous account
  if (auth.currentUser == null) {
    await auth.signInAnonymously();
  }

  runApp(const MohallaMart());
}

class MohallaMart extends StatelessWidget {
  const MohallaMart({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mohalla Mart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: cream,
      ),
      home: const HomePage(),
    );
  }
}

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

  double total(List<Product> list) {
    double sum = 0;
    for (final p in list) {
      sum += p.price * (cart[p.id] ?? 0);
    }
    return sum;
  }

  void add(Product p) {
    if ((cart[p.id] ?? 0) >= p.stock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('इतना स्टॉक उपलब्ध नहीं है')),
      );
      return;
    }
    setState(() => cart[p.id] = (cart[p.id] ?? 0) + 1);
  }

  void minus(Product p) {
    setState(() {
      final q = (cart[p.id] ?? 0) - 1;
      if (q <= 0) {
        cart.remove(p.id);
      } else {
        cart[p.id] = q;
      }
    });
  }

  Future<void> checkout(List<Product> list) async {
    if (cart.isEmpty) return;

    final name = TextEditingController();
    final phone = TextEditingController();
    final address = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ऑर्डर की जानकारी'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: name,
                decoration: const InputDecoration(labelText: 'नाम')),
              TextField(controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'मोबाइल नंबर')),
              TextField(controller: address,
                decoration: const InputDecoration(labelText: 'पूरा पता')),
              const SizedBox(height: 12),
              const Text('पेमेंट: Cash on Delivery'),
            ],
          ),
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
    if (name.text.trim().isEmpty ||
        phone.text.trim().length < 10 ||
        address.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('सही नाम, मोबाइल और पता भरें')),
        );
      }
      return;
    }

    final items = <Map<String, dynamic>>[];
    for (final p in list) {
      final q = cart[p.id] ?? 0;
      if (q > 0) {
        items.add({
          'productId': p.id,
          'name': p.name,
          'price': p.price,
          'quantity': q,
        });
      }
    }

    try {
      await orders.add({
        'customerUid': auth.currentUser!.uid,
        'customerName': name.text.trim(),
        'phone': phone.text.trim(),
        'address': address.text.trim(),
        'items': items,
        'total': total(list),
        'paymentMethod': 'COD',
        'paymentStatus': 'Pending',
        'status': 'नया ऑर्डर',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() => cart.clear());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ऑर्डर भेज दिया गया!')),
      );
      setState(() => tab = 2);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ऑर्डर Error: $e')),
        );
      }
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
          final c = category == 'सभी सामान' || p.category == category;
          final s = p.name.toLowerCase().contains(search.toLowerCase());
          return c && s;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Mohalla Mart',
              style: TextStyle(fontWeight: FontWeight.bold, color: green)),
            actions: [
              IconButton(
                tooltip: 'Shopkeeper Login',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ShopkeeperLogin(),
                  ),
                ),
                icon: const Icon(Icons.storefront, color: green),
              ),
              IconButton(
                onPressed: () => setState(() => tab = 1),
                icon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              ),
            ],
          ),
          body: tab == 0
              ? home(shown)
              : tab == 1
                  ? cartPage(all)
                  : ordersPage(),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (v) => setState(() => tab = v),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined), label: 'होम'),
              NavigationDestination(
                icon: Icon(Icons.shopping_cart_outlined), label: 'कार्ट'),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined), label: 'ऑर्डर'),
            ],
          ),
        );
      },
    );
  }

  Widget home(List<Product> items) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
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
                style: TextStyle(color: Colors.white,
                  fontSize: 22, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text('हर रोज का सामान, आपके दरवाजे तक!',
                style: TextStyle(color: Colors.white)),
              SizedBox(height: 6),
              Text('Khushi Vihar Colony, Lucknow',
                style: TextStyle(color: Colors.white70)),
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
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 43,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: categories.map((c) => Padding(
              padding: const EdgeInsets.only(right: 7),
              child: ChoiceChip(
                label: Text(c),
                selected: category == c,
                onSelected: (_) => setState(() => category = c),
              ),
            )).toList(),
          ),
        ),
        const SizedBox(height: 15),
        Text('सामान (${items.length})',
          style: const TextStyle(fontSize: 19,
            fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        if (items.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.all(25),
            child: Text('अभी सामान उपलब्ध नहीं है'),
          )),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: .68,
          ),
          itemBuilder: (_, i) => productCard(items[i]),
        ),
      ],
    );
  }

  Widget productCard(Product p) {
    final q = cart[p.id] ?? 0;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: p.image.isEmpty
                ? const Center(child: Icon(Icons.shopping_basket,
                    size: 55, color: green))
                : Image.network(
                    p.image,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image_not_supported, size: 45),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(9),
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
                      style: const TextStyle(fontWeight: FontWeight.bold,
                        fontSize: 16)),
                    q == 0
                        ? FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: green,
                              minimumSize: const Size(55, 34),
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                            ),
                            onPressed: () => add(p),
                            child: const Text('ADD'),
                          )
                        : Row(
                            children: [
                              smallButton(Icons.remove, () => minus(p)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Text('$q'),
                              ),
                              smallButton(Icons.add, () => add(p)),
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
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: green, borderRadius: BorderRadius.circular(6)),
        child: Icon(icon, size: 15, color: Colors.white),
      ),
    );
  }

  Widget cartPage(List<Product> all) {
    final selected = all.where((p) => (cart[p.id] ?? 0) > 0).toList();
    return ListView(
      padding: const EdgeInsets.all(15),
      children: [
        const Text('आपका कार्ट',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        if (selected.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: Text('कार्ट खाली है')),
          ),
        ...selected.map((p) => Card(
          child: ListTile(
            title: Text(p.name),
            subtitle: Text('₹${p.price} × ${cart[p.id]}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                smallButton(Icons.remove, () => minus(p)),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text('${cart[p.id]}'),
                ),
                smallButton(Icons.add, () => add(p)),
              ],
            ),
          ),
        )),
        const SizedBox(height: 15),
        Text('कुल ₹${total(all).toStringAsFixed(0)}',
          style: const TextStyle(fontSize: 21,
            fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: orange, padding: const EdgeInsets.all(15)),
          onPressed: selected.isEmpty ? null : () => checkout(all),
          child: const Text('Cash on Delivery से ऑर्डर करें'),
        ),
      ],
    );
  }

  Widget ordersPage() {
    final uid = auth.currentUser?.uid;
    if (uid == null) return const Center(child: Text('लॉगिन उपलब्ध नहीं'));
    return StreamBuilder<QuerySnapshot>(
      stream: db.collection('orders')
          .where('customerUid', isEqualTo: uid)
          .snapshots(),
      builder: (context, s) {
        if (s.hasError) return Center(child: Text('${s.error}'));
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
                title: Text('ऑर्डर ₹${x['total']}'),
                subtitle: Text('${x['status']} • Cash on Delivery'),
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
  String message = '';
  bool sent = false;
  bool busy = false;

  Future<void> sendOtp() async {
    setState(() { busy = true; message = ''; });
    await auth.verifyPhoneNumber(
      phoneNumber: phone.text.trim(),
      verificationCompleted: (credential) => login(credential),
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
      codeAutoRetrievalTimeout: (id) => verificationId = id,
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
      if (mounted) setState(() { busy = false; message = '$e'; });
    }
  }

  Future<void> login(PhoneAuthCredential credential) async {
    try {
      final result = await auth.signInWithCredential(credential);
      if (result.user?.phoneNumber != shopkeeperPhone) {
        await auth.signOut();
        await auth.signInAnonymously();
        throw Exception('यह Shopkeeper नंबर अधिकृत नहीं है');
      }
      if (!mounted) return;
      Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const ShopkeeperPanel()));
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
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'मोबाइल नंबर'),
            ),
            if (sent)
              TextField(
                controller: otp,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'OTP'),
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
  final name = TextEditingController();
  final price = TextEditingController();
  final stock = TextEditingController();
  final image = TextEditingController();
  String category = categories[1];

  Future<void> productForm([Product? old]) async {
    name.text = old?.name ?? '';
    price.text = old?.price.toString() ?? '';
    stock.text = old?.stock.toString() ?? '10';
    image.text = old?.image ?? '';
    category = old?.category ?? categories[1];

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(old == null ? 'नया सामान जोड़ें' : 'सामान एडिट करें'),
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
                TextField(controller: image,
                  decoration: const InputDecoration(
                    labelText: 'फोटो URL (वैकल्पिक)')),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'कैटेगरी'),
                  items: categories.where((c) => c != 'सभी सामान')
                      .map((c) => DropdownMenuItem(
                        value: c, child: Text(c))).toList(),
                  onChanged: (v) => setD(() => category = v ?? category),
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
                final p = double.tryParse(price.text);
                final s = int.tryParse(stock.text);
                if (name.text.trim().isEmpty || p == null ||
                    p < 0 || s == null || s < 0) return;

                try {
                  final ref = old == null
                      ? db.collection('products').doc()
                      : db.collection('products').doc(old.id);
                  await ref.set({
                    'name': name.text.trim(),
                    'category': category,
                    'price': p,
                    'stock': s,
                    'image': image.text.trim(),
                    'updatedAt': FieldValue.serverTimestamp(),
                  }, SetOptions(merge: true));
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
        title: const Text('सामान हटाएँ?'),
        content: Text('${p.name} डिलीट हो जाएगा।'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('नहीं'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('डिलीट'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await db.collection('products').doc(p.id).delete();
    }
  }

  Future<void> updateStatus(String id, String status) async {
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
              await auth.signOut();
              await auth.signInAnonymously();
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
                          ? const Icon(Icons.inventory_2, color: green)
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
          const Text('ऑर्डर मैनेजमेंट',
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
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${x['customerName']} • ₹${x['total']}',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('मोबाइल: ${x['phone']}'),
                          Text('पता: ${x['address']}'),
                          Text('पेमेंट: Cash on Delivery'),
                          Text('स्टेटस: ${x['status']}'),
                          Wrap(
                            children: [
                              'स्वीकार किया',
                              'तैयार है',
                              'डिलीवरी में',
                              'डिलीवर हो गया',
                            ].map((v) => TextButton(
                              onPressed: () => updateStatus(d.id, v),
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
