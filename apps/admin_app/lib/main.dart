import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

const maroon = Color(0xFF800020);
const gold = Color(0xFFD4AF37);
String normalizeOwnerPhone(String raw) { final digits = raw.replaceAll(RegExp('[^0-9]'), ''); if (digits.length == 10) return '+91$digits'; if (digits.length == 12 && digits.startsWith('91')) return '+$digits'; if (raw.trim().startsWith('+') && digits.length >= 10) return '+$digits'; return raw.trim(); }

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
    title: 'BookMyFarm Admin', debugShowCheckedModeBanner: false,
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
          if (result.hasError) return Scaffold(body: Center(child: Text('Sign-in error: ${result.error}')));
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
  final phone = TextEditingController(), otp = TextEditingController();
  String? id;
  bool sent = false, busy = false;
  Future<void> send() async {
    setState(() => busy = true);
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone.text.trim(),
        verificationCompleted: (c) async { await FirebaseAuth.instance.signInWithCredential(c); },
        verificationFailed: (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? e.code))); },
        codeSent: (v, _) { if (mounted) setState(() { id = v; sent = true; }); },
        codeAutoRetrievalTimeout: (v) => id = v,
      );
    } finally { if (mounted) setState(() => busy = false); }
  }
  Future<void> verify() async {
    if (id == null) return;
    setState(() => busy = true);
    try {
      await FirebaseAuth.instance.signInWithCredential(PhoneAuthProvider.credential(verificationId: id!, smsCode: otp.text.trim()));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('OTP failed: $e')));
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('BookMyFarm Super Admin', style: TextStyle(fontSize: 24, color: maroon)),
      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone (+91...)')),
      if (sent) TextField(controller: otp, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'OTP')),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: busy ? null : (sent ? verify : send), child: Text(busy ? 'Please wait...' : (sent ? 'Verify OTP' : 'Send OTP'))),
    ]))),
  );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}
class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  late final TabController tabs;
  @override
  void initState() { super.initState(); tabs = TabController(length: 2, vsync: this)..addListener(() { if (mounted) setState(() {}); }); }
  @override
  void dispose() { tabs.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final farms = tabs.index == 0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [IconButton(onPressed: () => FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout))],
        bottom: TabBar(controller: tabs, tabs: const [Tab(text: 'Farms'), Tab(text: 'Ad banners')]),
      ),
      body: TabBarView(controller: tabs, children: const [FarmList(), BannerList()]),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: maroon, foregroundColor: Colors.white,
        onPressed: () => farms ? farmDialog(context) : bannerDialog(context),
        icon: const Icon(Icons.add), label: Text(farms ? 'Add Farm' : 'Add Banner'),
      ),
    );
  }
}

class FarmList extends StatelessWidget {
  const FarmList({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection('farms').snapshots(),
    builder: (context, s) {
      if (s.hasError) return ErrorState('Could not load farms: ${s.error}');
      if (!s.hasData) return const Center(child: CircularProgressIndicator());
      final docs = s.data!.docs;
      if (docs.isEmpty) return EmptyState('No farms added yet', 'Add First Farm', () => farmDialog(context));
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 90), itemCount: docs.length,
        itemBuilder: (context, i) {
          final d = docs[i], v = d.data();
          return Card(child: ListTile(
            title: Text('${v['farmName'] ?? 'Farm'}'),
            subtitle: Text('${v['area'] ?? ''} • ${v['ownerPhone'] ?? ''}\n${v['isApproved'] == true ? 'Approved' : 'Pending'}'),
            isThreeLine: true,
            onTap: () => farmDialog(context, doc: d),
            trailing: PopupMenuButton<String>(
              onSelected: (x) async {
                if (x == 'edit') await farmDialog(context, doc: d);
                if (x == 'approve') await d.reference.update({'isApproved': true});
                if (x == 'delete') await d.reference.delete();
              },
              itemBuilder: (_) => [const PopupMenuItem(value: 'edit', child: Text('Edit')), if (v['isApproved'] != true) const PopupMenuItem(value: 'approve', child: Text('Approve')), const PopupMenuItem(value: 'delete', child: Text('Delete'))],
            ),
          ));
        },
      );
    },
  );
}

class BannerList extends StatelessWidget {
  const BannerList({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection('ad_banners').snapshots(),
    builder: (context, s) {
      if (s.hasError) return ErrorState('Could not load ad banners: ${s.error}');
      if (!s.hasData) return const Center(child: CircularProgressIndicator());
      final docs = s.data!.docs;
      if (docs.isEmpty) return EmptyState('No ad banners added yet', 'Add First Banner', () => bannerDialog(context));
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 90), itemCount: docs.length,
        itemBuilder: (context, i) {
          final d = docs[i], v = d.data(), active = v['isActive'] == true;
          return Card(child: ListTile(
            title: Text('${v['businessName'] ?? 'Advertiser'}'),
            subtitle: Text('${v['category'] ?? ''} • ${v['position'] ?? ''}\n${active ? 'Active' : 'Inactive'} • Clicks: ${v['clickCount'] ?? 0}'),
            isThreeLine: true, onTap: () => bannerDialog(context, doc: d),
            trailing: PopupMenuButton<String>(
              onSelected: (x) async {
                if (x == 'edit') await bannerDialog(context, doc: d);
                if (x == 'toggle') await d.reference.update({'isActive': !active});
                if (x == 'delete') await d.reference.delete();
              },
              itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'toggle', child: Text('Toggle active')), PopupMenuItem(value: 'delete', child: Text('Delete'))],
            ),
          ));
        },
      );
    },
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.message, this.label, this.action, {super.key});
  final String message, label;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.inbox_outlined, size: 56, color: maroon),
    const SizedBox(height: 12), Text(message, style: Theme.of(context).textTheme.titleMedium),
    const SizedBox(height: 16), FilledButton.icon(onPressed: action, icon: const Icon(Icons.add), label: Text(label)),
  ]));
}
class ErrorState extends StatelessWidget {
  const ErrorState(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(24), child: SelectableText(message, textAlign: TextAlign.center)));
}

Future<void> farmDialog(BuildContext context, {QueryDocumentSnapshot<Map<String, dynamic>>? doc}) async {
  final v = doc?.data() ?? <String, dynamic>{};
  final ctrls = <String, TextEditingController>{
    'farmName': TextEditingController(text: '${v['farmName'] ?? ''}'),
    'ownerName': TextEditingController(text: '${v['ownerName'] ?? ''}'),
    'ownerPhone': TextEditingController(text: '${v['ownerPhone'] ?? ''}'),
    'area': TextEditingController(text: '${v['area'] ?? ''}'),
    'address': TextEditingController(text: '${v['address'] ?? ''}'),
    'rent': TextEditingController(text: '${v['rent'] ?? ''}'),
    'guestCapacity': TextEditingController(text: '${v['guestCapacity'] ?? ''}'),
    'description': TextEditingController(text: '${v['description'] ?? ''}'),
    'googleMapsLink': TextEditingController(text: '${v['googleMapsLink'] ?? ''}'),
    'youtubeVideoLink': TextEditingController(text: '${v['youtubeVideoLink'] ?? ''}'),
    'whatsappNumber': TextEditingController(text: '${v['whatsappNumber'] ?? ''}'),
  };
  bool approved = v['isApproved'] == true, catering = v['outsideCateringAllowed'] == true;
  await showDialog<void>(context: context, builder: (dc) => StatefulBuilder(builder: (dc, set) => AlertDialog(
    title: Text(doc == null ? 'Add Farm' : 'Edit Farm'),
    content: SizedBox(width: 460, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      for (final entry in ctrls.entries) Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: TextField(controller: entry.value, maxLines: entry.key == 'description' ? 3 : 1,
          keyboardType: ['ownerPhone','rent','guestCapacity','whatsappNumber'].contains(entry.key) ? TextInputType.text : TextInputType.text,
          decoration: InputDecoration(labelText: '${{
            'farmName':'Farm name *','ownerName':'Owner name','ownerPhone':'Owner phone *','area':'Area','address':'Address','rent':'Rent / price','guestCapacity':'Guest capacity','description':'Description','googleMapsLink':'Google Maps link','youtubeVideoLink':'YouTube link','whatsappNumber':'WhatsApp number'
          }[entry.key]}', border: const OutlineInputBorder())),
      ),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Outside catering allowed'), value: catering, onChanged: (x) => set(() => catering = x)),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Approved / visible to customers'), value: approved, onChanged: (x) => set(() => approved = x)),
    ]))),
    actions: [
      TextButton(onPressed: () => Navigator.pop(dc), child: const Text('Cancel')),
      FilledButton(onPressed: () async {
        if (ctrls['farmName']!.text.trim().isEmpty || ctrls['ownerPhone']!.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Farm name and owner phone are required.'))); return;
        }
        final p = <String, dynamic>{
          for (final e in ctrls.entries) e.key: e.value.text.trim(),
          'ownerPhone': normalizeOwnerPhone(ctrls['ownerPhone']!.text),
          'rent': num.tryParse(ctrls['rent']!.text.trim()) ?? ctrls['rent']!.text.trim(),
          'guestCapacity': int.tryParse(ctrls['guestCapacity']!.text.trim()) ?? 0,
          'outsideCateringAllowed': catering, 'isApproved': approved, 'updatedAt': FieldValue.serverTimestamp(),
        };
        try {
          final db = FirebaseFirestore.instance;
          final batch = db.batch();
          final farmRef = doc?.reference ?? db.collection('farms').doc();
          if (doc == null) { p.addAll({'ownerId':'', 'photos':<String>[], 'acRooms':0, 'parkingCapacity':0, 'bookedDates':<String>[], 'createdAt':FieldValue.serverTimestamp()}); }
          batch.set(farmRef, p, SetOptions(merge: true));
          final normalizedPhone = normalizeOwnerPhone(ctrls['ownerPhone']!.text);
          if (normalizedPhone.startsWith('+91') && normalizedPhone.length == 13) {
            final ownerRef = db.collection('users').doc('owner_$normalizedPhone');
            batch.set(ownerRef, {
              'phone': normalizedPhone,
              'role': 'farm_owner',
              'updatedAt': FieldValue.serverTimestamp(),
              if (doc == null) 'createdAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
          }
          await batch.commit();
          if (dc.mounted) Navigator.pop(dc);
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
        }
      }, child: Text(doc == null ? 'Add Farm' : 'Save Changes')),
    ],
  )));
  for (final c in ctrls.values) { c.dispose(); }
}

Future<void> bannerDialog(BuildContext context, {QueryDocumentSnapshot<Map<String, dynamic>>? doc}) async {
  final v = doc?.data() ?? <String, dynamic>{};
  final name = TextEditingController(text: '${v['businessName'] ?? ''}');
  final image = TextEditingController(text: '${v['imageUrl'] ?? ''}');
  final phone = TextEditingController(text: '${v['phone'] ?? v['whatsappNumber'] ?? ''}');
  final link = TextEditingController(text: '${v['link'] ?? ''}');
  const cats = ['Jewellery','Saree & Bridal','Ladies Wear','Catering','Decor'];
  String category = cats.contains(v['category']) ? v['category'] as String : 'Jewellery';
  String position = ['top','in_feed'].contains(v['position']) ? v['position'] as String : 'top';
  bool active = v['isActive'] != false;
  await showDialog<void>(context: context, builder: (dc) => StatefulBuilder(builder: (dc, set) => AlertDialog(
    title: Text(doc == null ? 'Add Ad Banner' : 'Edit Ad Banner'),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      for (final item in [(name,'Business name *'),(image,'Banner image URL *'),(phone,'WhatsApp / phone'),(link,'Website URL')])
        Padding(padding: const EdgeInsets.only(bottom: 9), child: TextField(controller: item.$1, decoration: InputDecoration(labelText: item.$2, border: const OutlineInputBorder()))),
      DropdownButtonFormField<String>(value: category, decoration: const InputDecoration(labelText: 'Category'), items: cats.map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(), onChanged: (x) { if (x != null) set(() => category = x); }),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: position, decoration: const InputDecoration(labelText: 'Placement'), items: const [DropdownMenuItem(value:'top',child:Text('Top carousel')),DropdownMenuItem(value:'in_feed',child:Text('In feed'))], onChanged: (x) { if (x != null) set(() => position = x); }),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Active'), value: active, onChanged: (x) => set(() => active = x)),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(dc), child: const Text('Cancel')),
      FilledButton(onPressed: () async {
        if (name.text.trim().isEmpty || image.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Business name and image URL are required.'))); return; }
        final p = <String,dynamic>{'businessName':name.text.trim(),'imageUrl':image.text.trim(),'category':category,'position':position,'phone':phone.text.trim(),'whatsappNumber':phone.text.trim(),'link':link.text.trim(),'isActive':active,'updatedAt':FieldValue.serverTimestamp()};
        try {
          if (doc == null) { p.addAll({'clickCount':0,'startDate':Timestamp.now(),'expiryDate':Timestamp.fromDate(DateTime.now().add(const Duration(days:30))),'createdAt':FieldValue.serverTimestamp()}); await FirebaseFirestore.instance.collection('ad_banners').add(p); }
          else { await doc.reference.update(p); }
          if (dc.mounted) Navigator.pop(dc);
        } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e'))); }
      }, child: Text(doc == null ? 'Add Banner' : 'Save Changes')),
    ],
  )));
  name.dispose(); image.dispose(); phone.dispose(); link.dispose();
}
).hasMatch(normalizedPhone)) {
            final ownerRef = db.collection('users').doc('owner_$normalizedPhone');
            batch.set(ownerRef, {
              'phone': normalizedPhone,
              'role': 'farm_owner',
              'updatedAt': FieldValue.serverTimestamp(),
              if (doc == null) 'createdAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
          }
          await batch.commit();
          if (dc.mounted) Navigator.pop(dc);
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e')));
        }
      }, child: Text(doc == null ? 'Add Farm' : 'Save Changes')),
    ],
  )));
  for (final c in ctrls.values) { c.dispose(); }
}

Future<void> bannerDialog(BuildContext context, {QueryDocumentSnapshot<Map<String, dynamic>>? doc}) async {
  final v = doc?.data() ?? <String, dynamic>{};
  final name = TextEditingController(text: '${v['businessName'] ?? ''}');
  final image = TextEditingController(text: '${v['imageUrl'] ?? ''}');
  final phone = TextEditingController(text: '${v['phone'] ?? v['whatsappNumber'] ?? ''}');
  final link = TextEditingController(text: '${v['link'] ?? ''}');
  const cats = ['Jewellery','Saree & Bridal','Ladies Wear','Catering','Decor'];
  String category = cats.contains(v['category']) ? v['category'] as String : 'Jewellery';
  String position = ['top','in_feed'].contains(v['position']) ? v['position'] as String : 'top';
  bool active = v['isActive'] != false;
  await showDialog<void>(context: context, builder: (dc) => StatefulBuilder(builder: (dc, set) => AlertDialog(
    title: Text(doc == null ? 'Add Ad Banner' : 'Edit Ad Banner'),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      for (final item in [(name,'Business name *'),(image,'Banner image URL *'),(phone,'WhatsApp / phone'),(link,'Website URL')])
        Padding(padding: const EdgeInsets.only(bottom: 9), child: TextField(controller: item.$1, decoration: InputDecoration(labelText: item.$2, border: const OutlineInputBorder()))),
      DropdownButtonFormField<String>(value: category, decoration: const InputDecoration(labelText: 'Category'), items: cats.map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(), onChanged: (x) { if (x != null) set(() => category = x); }),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(value: position, decoration: const InputDecoration(labelText: 'Placement'), items: const [DropdownMenuItem(value:'top',child:Text('Top carousel')),DropdownMenuItem(value:'in_feed',child:Text('In feed'))], onChanged: (x) { if (x != null) set(() => position = x); }),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Active'), value: active, onChanged: (x) => set(() => active = x)),
    ])),
    actions: [
      TextButton(onPressed: () => Navigator.pop(dc), child: const Text('Cancel')),
      FilledButton(onPressed: () async {
        if (name.text.trim().isEmpty || image.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Business name and image URL are required.'))); return; }
        final p = <String,dynamic>{'businessName':name.text.trim(),'imageUrl':image.text.trim(),'category':category,'position':position,'phone':phone.text.trim(),'whatsappNumber':phone.text.trim(),'link':link.text.trim(),'isActive':active,'updatedAt':FieldValue.serverTimestamp()};
        try {
          if (doc == null) { p.addAll({'clickCount':0,'startDate':Timestamp.now(),'expiryDate':Timestamp.fromDate(DateTime.now().add(const Duration(days:30))),'createdAt':FieldValue.serverTimestamp()}); await FirebaseFirestore.instance.collection('ad_banners').add(p); }
          else { await doc.reference.update(p); }
          if (dc.mounted) Navigator.pop(dc);
        } catch (e) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Save failed: $e'))); }
      }, child: Text(doc == null ? 'Add Banner' : 'Save Changes')),
    ],
  )));
  name.dispose(); image.dispose(); phone.dispose(); link.dispose();
}
