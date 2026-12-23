import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

const telegramUsername = 'Senat_Lucifer';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Add Firebase platform configuration before enabling cloud sync.
  // Run `flutterfire configure` and then uncomment Firebase.initializeApp().
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const KatalogApp());
}

class KatalogApp extends StatelessWidget {
  const KatalogApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BAMBELA KATALOG',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2457D6)),
      useMaterial3: true,
    ),
    home: const CatalogHome(),
  );
}

class Product {
  final String id, name, imageUrl;
  final int price;
  const Product({required this.id, required this.name, required this.price, required this.imageUrl});
}

class CatalogHome extends StatefulWidget {
  const CatalogHome({super.key});
  @override
  State<CatalogHome> createState() => _CatalogHomeState();
}

class _CatalogHomeState extends State<CatalogHome> {
  int tab = 0;
  final List<Product> products = [];
  final Map<String, int> cart = {};
  final nameController = TextEditingController();
  final priceController = TextEditingController();

  int get total => products.fold(0, (sum, p) => sum + p.price * (cart[p.id] ?? 0));

  Future<void> openTelegramOrder() async {
    if (cart.isEmpty) return;
    final lines = products.where((p) => (cart[p.id] ?? 0) > 0)
      .map((p) => '${p.name} — ${cart[p.id]} dona — ${(p.price * cart[p.id]!).toString()} so‘m')
      .join('\n');
    final message = Uri.encodeComponent(
      'YANGI BUYURTMA — KATALOG\n\n$lines\n\nJAMI: $total so‘m\n\nMijoz ismi: \nTelefon: \nManzil: ');
    final uri = Uri.parse('https://t.me/$telegramUsername?text=$message');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Telegram ochilmadi. Telegram o‘rnatilganini tekshiring.')),
      );
    }
  }

  void addDemoProduct() {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    setState(() => products.add(Product(
      id: id,
      name: 'Namuna mahsulot',
      price: 150000,
      imageUrl: '',
    )));
  }

  void showAdminInfo() {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Admin panel'),
      content: const Text(
        'Admin mahsulot qo‘shishi, narxini o‘zgartirishi va rasmini yuklashi uchun Firebase '
        'loyihasi hamda admin autentifikatsiyasi sozlanadi. Bu boshlang‘ich maketda '
        'bulutga yuklash hali ulanmagan.',
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tushunarli'))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      products.isEmpty
        ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.photo_library_outlined, size: 58, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('Hozircha mahsulotlar yo‘q'),
            const Text('Admin mahsulot qo‘shgach shu yerda ko‘rinadi'),
          ]))
        : GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .72),
            itemCount: products.length,
            itemBuilder: (context, i) {
              final p = products[i];
              return Card(clipBehavior: Clip.antiAlias, child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: p.imageUrl.isEmpty
                    ? const ColoredBox(color: Color(0xFFF0F2F6), child: Icon(Icons.image, size: 54, color: Colors.grey))
                    : Image.network(p.imageUrl, fit: BoxFit.cover)),
                  Padding(padding: const EdgeInsets.all(10), child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('${p.price} so‘m', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () => setState(() => cart[p.id] = (cart[p.id] ?? 0) + 1),
                        icon: const Icon(Icons.add_shopping_cart, size: 17),
                        label: const Text('Savatga'),
                      ),
                    ],
                  )),
                ],
              ));
            }),
      Center(child: cart.isEmpty ? const Text('Korzinka hozircha bo‘sh') : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...products.where((p) => (cart[p.id] ?? 0) > 0).map((p) => ListTile(
            title: Text(p.name),
            subtitle: Text('${p.price} so‘m'),
            leading: IconButton(icon: const Icon(Icons.remove_circle_outline),
              onPressed: () => setState(() {
                final n = (cart[p.id] ?? 0) - 1;
                if (n <= 0) { cart.remove(p.id); } else { cart[p.id] = n; }
              })),
            trailing: Text('${cart[p.id]} dona'),
          )),
          const Divider(),
          ListTile(title: const Text('Jami'), trailing: Text('$total so‘m',
            style: const TextStyle(fontWeight: FontWeight.bold))),
          FilledButton.icon(onPressed: openTelegramOrder,
            icon: const Icon(Icons.send), label: const Text('Telegram orqali buyurtma')),
        ],
      )),
      const Center(child: Text('Buyurtmalar tarixi keyingi bosqichda ulanadi')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('BAMBELA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        actions: [IconButton(onPressed: showAdminInfo, icon: const Icon(Icons.admin_panel_settings_outlined))],
      ),
      body: pages[tab],
      floatingActionButton: tab == 0 ? FloatingActionButton.extended(
        onPressed: showAdminInfo, icon: const Icon(Icons.add), label: const Text('Admin')) : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Katalog'),
          NavigationDestination(icon: Icon(Icons.shopping_basket_outlined), label: 'Korzinka'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Buyurtmalar'),
        ],
      ),
    );
  }
}
