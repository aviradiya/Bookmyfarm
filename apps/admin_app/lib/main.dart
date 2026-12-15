import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

const maroon = Color(0xFF800020);
const gold = Color(0xFFD4AF37);
const options = FirebaseOptions(apiKey: 'AIzaSyB_RDSyuL2mZq1OtZW5kAtNuDn28hy-ePY', appId: '1:679906557666:android:4fc36cf3d9f6ac4bc6e8bb', messagingSenderId: '679906557666', projectId: 'bookmyfarm-9c4f5', storageBucket: 'bookmyfarm-9c4f5.firebasestorage.app');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: options);
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BookMyFarm Admin',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: maroon, primary: maroon, secondary: gold), useMaterial3: true),
    home: const Gate(),
  );
}

class Gate extends StatelessWidget {
  const Gate({super.key});
  Future<bool> check(User user) async {
    final phone = user.phoneNumber ?? '';
    if (!phone.endsWith('9723038427')) return false;
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final doc = await ref.get();
    if (!doc.exists || doc.data()?['role'] == 'customer') {
      await ref.set({'uid': user.uid, 'phone': phone, 'role': 'super_admin', 'createdAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      return true;
    }
    return doc.data()?['role'] == 'super_admin';
  }
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, auth) {
      if (auth.data == null) return const Login();
      return FutureBuilder<bool>(
        future: check(auth.data!),
        builder: (context, result) {
          if (!result.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
          return result.data! ? const Home() : const Scaffold(body: Center(child: Text('Super Admin access only')));
        },
      );
    },
  );
}

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}
class _LoginState extends State<Login> {
  final phone = TextEditingController();
  final otp = TextEditingController();
  String? id;
  bool sent = false;
  Future<void> send() async {
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phone.text.trim(),
      verificationCompleted: (credential) async { await FirebaseAuth.instance.signInWithCredential(credential); },
      verificationFailed: (error) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message ?? error.code))); },
      codeSent: (verificationId, _) { setState(() { id = verificationId; sent = true; }); },
      codeAutoRetrievalTimeout: (verificationId) { id = verificationId; },
    );
  }
  Future<void> verify() async {
    await FirebaseAuth.instance.signInWithCredential(PhoneAuthProvider.credential(verificationId: id!, smsCode: otp.text.trim()));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('BookMyFarm Super Admin', style: TextStyle(fontSize: 24, color: maroon)),
      TextField(controller: phone, decoration: const InputDecoration(labelText: 'Phone (+91...)')),
      if (sent) TextField(controller: otp, decoration: const InputDecoration(labelText: 'OTP')),
      ElevatedButton(onPressed: sent ? verify : send, child: Text(sent ? 'Verify OTP' : 'Send OTP')),
    ]))),
  );
}

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(title: const Text('BookMyFarm Admin'), actions: [IconButton(onPressed: () => FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout))], bottom: const TabBar(tabs: [Tab(text: 'Farms'), Tab(text: 'Ad banners')])),
      body: const TabBarView(children: [FarmList(), BannerList()]),
    ),
  );
}

class FarmList extends StatelessWidget {
  const FarmList({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection('farms').snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      return ListView(children: snapshot.data!.docs.map((doc) {
        final data = doc.data();
        return ListTile(
          title: Text(data['farmName'] ?? 'Farm'),
          subtitle: Text('${data['ownerPhone'] ?? ''} • ${data['isApproved'] == true ? 'Approved' : 'Pending'}'),
          trailing: IconButton(icon: const Icon(Icons.check_circle), onPressed: () => doc.reference.update({'isApproved': true})),
        );
      }).toList());
    },
  );
}

class BannerList extends StatelessWidget {
  const BannerList({super.key});
  Future<void> add(BuildContext context) async {
    final name = TextEditingController();
    final image = TextEditingController();
    final phone = TextEditingController();
    final link = TextEditingController();
    String category = 'Jewellery';
    String position = 'top';
    await showDialog<void>(context: context, builder: (dialog) => StatefulBuilder(builder: (dialog, set) => AlertDialog(
      title: const Text('Add local ad banner'),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: const InputDecoration(labelText: 'Business name')),
        TextField(controller: image, decoration: const InputDecoration(labelText: 'Banner image URL')),
        TextField(controller: phone, decoration: const InputDecoration(labelText: 'WhatsApp / phone')),
        TextField(controller: link, decoration: const InputDecoration(labelText: 'Website URL')),
        DropdownButtonFormField<String>(initialValue: category, items: ['Jewellery', 'Saree & Bridal', 'Ladies Wear', 'Catering', 'Decor'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) { if (v != null) set(() { category = v; }); }),
        DropdownButtonFormField<String>(initialValue: position, items: ['top', 'in_feed'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) { if (v != null) set(() { position = v; }); }),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancel')),
        ElevatedButton(onPressed: () async {
          if (name.text.trim().isEmpty || image.text.trim().isEmpty) return;
          await FirebaseFirestore.instance.collection('ad_banners').add({
            'businessName': name.text.trim(), 'imageUrl': image.text.trim(),
            'category': category, 'position': position,
            'whatsappNumber': phone.text.trim(), 'phone': phone.text.trim(),
            'link': link.text.trim(), 'isActive': true, 'clickCount': 0,
            'startDate': Timestamp.now(), 'expiryDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 30))),
            'createdAt': FieldValue.serverTimestamp(),
          });
          if (dialog.mounted) Navigator.pop(dialog);
        }, child: const Text('Save banner')),
      ],
    )));
  }
  @override
  Widget build(BuildContext context) => Column(children: [
    Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () => add(context), icon: const Icon(Icons.add), label: const Text('Add banner'))),
    Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('ad_banners').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return ListView(children: snapshot.data!.docs.map((doc) {
          final data = doc.data();
          return ListTile(
            title: Text(data['businessName'] ?? 'Advertiser'),
            subtitle: Text('${data['category'] ?? ''} • ${data['position'] ?? ''} • Clicks: ${data['clickCount'] ?? 0}'),
            trailing: PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'toggle') await doc.reference.update({'isActive': !(data['isActive'] == true)});
                if (value == 'delete') await doc.reference.delete();
              },
              itemBuilder: (context) => const [PopupMenuItem(value: 'toggle', child: Text('Toggle active')), PopupMenuItem(value: 'delete', child: Text('Delete'))],
            ),
          );
        }).toList());
      },
    )),
  ]);
}
