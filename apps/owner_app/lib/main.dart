import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:table_calendar/table_calendar.dart';

const maroon=Color(0xFF800020), gold=Color(0xFFD4AF37), ivory=Color(0xFFFAF8F5);
const firebaseOptions=FirebaseOptions(apiKey:'AIzaSyB_RDSyuL2mZq1OtZW5kAtNuDn28hy-ePY',appId:'1:679906557666:android:4fc36cf3d9f6ac4bc6e8bb',messagingSenderId:'679906557666',projectId:'bookmyfarm-9c4f5',storageBucket:'bookmyfarm-9c4f5.firebasestorage.app');
Future<void> main() async { WidgetsFlutterBinding.ensureInitialized(); await Firebase.initializeApp(options:firebaseOptions); runApp(const OwnerApp()); }
class OwnerApp extends StatelessWidget { const OwnerApp({super.key}); @override Widget build(BuildContext c)=>MaterialApp(title:'BookMyFarm Owner',debugShowCheckedModeBanner:false,theme:ThemeData(colorScheme:ColorScheme.fromSeed(seedColor:maroon,primary:maroon,secondary:gold),scaffoldBackgroundColor:ivory,useMaterial3:true),home:const Gate()); }
class Gate extends StatefulWidget {
  const Gate({super.key});
  @override State<Gate> createState() => _GateState();
}
class _GateState extends State<Gate> {
  late final Stream<User?> _authStream;
  @override void initState() { super.initState(); _authStream = FirebaseAuth.instance.authStateChanges(); }
  @override Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: _authStream,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      final user = snapshot.data;
      if (user == null) return const PhoneLogin();
      return OwnerAccessGate(key: ValueKey(user.uid), user: user);
    },
  );
}
class OwnerAccessGate extends StatefulWidget {
  const OwnerAccessGate({super.key, required this.user});
  final User user;
  @override State<OwnerAccessGate> createState() => _OwnerAccessGateState();
}
class _OwnerAccessGateState extends State<OwnerAccessGate> {
  late Future<bool> _activation;
  @override void initState() { super.initState(); _activation = _activateOwner(); }
  Future<bool> _activateOwner() async {
    final user = widget.user;
    final raw = user.phoneNumber ?? '';
    final digits = raw.replaceAll(RegExp('[^0-9]'), '');
    final national = digits.length >= 10 ? digits.substring(digits.length - 10) : digits;
    final intl = national.length == 10 ? '+91$national' : raw;
    if (national.length != 10) return false;
    final db = FirebaseFirestore.instance;
    final userRef = db.collection('users').doc(user.uid);
    final userDoc = await userRef.get();
    final userData = userDoc.data();
    if (userData?['role'] == 'farm_owner') {
      await userRef.set({'uid': user.uid, 'phone': intl, 'role': 'farm_owner', 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      return true;
    }

    // Super Admin creates this phone-keyed activation record. The client
    // cannot grant itself owner access without this trusted record.
    final activation = await db.collection('users').doc('owner_$intl').get();
    if (!activation.exists
        || activation.data()?['role'] != 'farm_owner'
        || activation.data()?['phone'] != intl) {
      return false;
    }

    // Farm ownership and Firestore rules use one canonical +91 phone format.
    final matches = await db.collection('farms')
        .where('ownerPhone', isEqualTo: intl).limit(1).get();
    if (matches.docs.isEmpty) return false;

    await userRef.set({
      'uid': user.uid,
      'phone': intl,
      'role': 'farm_owner',
      'updatedAt': FieldValue.serverTimestamp(),
      if (!userDoc.exists) 'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return true;
  }
  @override Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _activation,
    builder: (context, snapshot) {
      if (snapshot.hasError) return Scaffold(body: Center(child: Text('Owner activation failed: ${snapshot.error}')));
      if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
      if (snapshot.data != true || widget.user.phoneNumber == null) return const Denied();
      return OwnerHome(phone: widget.user.phoneNumber!);
    },
  );
}
class PhoneLogin extends StatefulWidget {const PhoneLogin({super.key});@override State<PhoneLogin> createState()=>_PhoneLoginState();}
class _PhoneLoginState extends State<PhoneLogin> {
  final phone=TextEditingController(), otp=TextEditingController();
  String? verification; bool sent=false, busy=false;
  @override void dispose() { phone.dispose(); otp.dispose(); super.dispose(); }
  void _message(String value) { if (!mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value))); }
  Future<void> start() async {
    if (busy) return; setState(()=>busy=true);
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phone.text.trim(),
        verificationCompleted: (credential) async { try { await FirebaseAuth.instance.signInWithCredential(credential); } catch(e) { _message('Sign-in failed: $e'); } },
        verificationFailed: (e) { _message(e.message ?? e.code); },
        codeSent: (id, _) { if (!mounted) return; setState(() { verification=id; sent=true; busy=false; }); },
        codeAutoRetrievalTimeout: (id) { verification=id; },
      );
    } catch(e) { _message('Could not send OTP: $e'); }
    finally { if (mounted) setState(()=>busy=false); }
  }
  Future<void> verify() async {
    if (verification == null || busy) return;
    setState(()=>busy=true);
    try { await FirebaseAuth.instance.signInWithCredential(PhoneAuthProvider.credential(verificationId:verification!,smsCode:otp.text.trim())); }
    catch(e) { _message('OTP verification failed: $e'); }
    finally { if (mounted) setState(()=>busy=false); }
  }
  @override Widget build(BuildContext c)=>Scaffold(body:Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[
    const Text('BookMyFarm Owner',style:TextStyle(fontSize:26,fontWeight:FontWeight.bold,color:maroon)),
    TextField(controller:phone,keyboardType:TextInputType.phone,decoration:const InputDecoration(labelText:'Phone number (+91...)')),
    if(sent) TextField(controller:otp,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'OTP')),
    const SizedBox(height:16), ElevatedButton(onPressed:busy?null:sent?verify:start,child:Text(busy?'Please wait...':sent?'Verify OTP':'Send OTP'))
  ])))); 
}
class Denied extends StatelessWidget{const Denied({super.key});@override Widget build(BuildContext c)=>Scaffold(body:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Owner access only. Ask BookMyFarm admin to activate your owner account.'),TextButton(onPressed:()=>FirebaseAuth.instance.signOut(),child:const Text('Sign out'))])));}
class OwnerHome extends StatefulWidget{const OwnerHome({super.key,required this.phone});final String phone;@override State<OwnerHome> createState()=>_OwnerHomeState();}
class _OwnerHomeState extends State<OwnerHome>{
  final db=FirebaseFirestore.instance;
  late final Stream<QuerySnapshot<Map<String,dynamic>>> _farmsStream;
  @override void initState() { super.initState(); final digits=widget.phone.replaceAll(RegExp('[^0-9]'),''); final national=digits.length>=10?digits.substring(digits.length-10):digits; final intl=national.length==10?'+91$national':widget.phone; _farmsStream=db.collection('farms').where('ownerPhone',isEqualTo:intl).snapshots(); }
Future<void> edit(String id,Map<String,dynamic> data)async{final rent=TextEditingController(text:'${data['rent']??''}');final amenities=TextEditingController(text:(data['amenities'] as List? ?? []).join(', '));await showDialog(context:context,builder:(c)=>AlertDialog(title:const Text('Update farm details'),content:Column(mainAxisSize:MainAxisSize.min,children:[TextField(controller:rent,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'Rent')),TextField(controller:amenities,decoration:const InputDecoration(labelText:'Amenities (comma separated)'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Cancel')),ElevatedButton(onPressed:()async{await db.collection('farms').doc(id).update({'rent':num.tryParse(rent.text)??rent.text,'amenities':amenities.text.split(',').map((x)=>x.trim()).where((x)=>x.isNotEmpty).toList()});if(c.mounted)Navigator.pop(c);},child:const Text('Save'))]));}
Future<void> photo(String id)async{final x=await ImagePicker().pickImage(source:ImageSource.gallery,imageQuality:80);if(x==null)return;final ref=FirebaseStorage.instance.ref('farm_photos/${widget.phone}/$id/${DateTime.now().millisecondsSinceEpoch}.jpg');await ref.putData(await x.readAsBytes());final url=await ref.getDownloadURL();await db.collection('farms').doc(id).update({'photos':FieldValue.arrayUnion([url])});}
@override Widget build(BuildContext c)=>Scaffold(appBar:AppBar(title:const Text('My Farms'),actions:[IconButton(onPressed:()=>FirebaseAuth.instance.signOut(),icon:const Icon(Icons.logout))]),body:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:_farmsStream,builder:(c,s){if(s.hasError)return Center(child:Text('Could not load farms: ${s.error}'));if(!s.hasData)return const Center(child:CircularProgressIndicator());if(s.data!.docs.isEmpty)return const Center(child:Text('No farm is linked to this phone number yet.'));return ListView(children:s.data!.docs.map((doc){final d=doc.data();final booked=List<String>.from(d['bookedDates']??[]);return Card(margin:const EdgeInsets.all(12),child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(d['farmName']??'Farm',style:Theme.of(c).textTheme.titleLarge),Text('${d['area']??''} • ${d['address']??''}'),Text('Rent: ${d['rent']??'—'}'),Wrap(spacing:8,children:[TextButton.icon(onPressed:()=>edit(doc.id,d),icon:const Icon(Icons.edit),label:const Text('Edit rent & amenities')),TextButton.icon(onPressed:()=>photo(doc.id),icon:const Icon(Icons.photo),label:const Text('Add photo'))]),const Text('Booked / Available calendar'),TableCalendar(firstDay:DateTime(2020),lastDay:DateTime(2035),focusedDay:DateTime.now(),selectedDayPredicate:(day)=>booked.contains('${day.year.toString().padLeft(4,'0')}-${day.month.toString().padLeft(2,'0')}-${day.day.toString().padLeft(2,'0')}'),onDaySelected:(day,_)async{final key='${day.year.toString().padLeft(4,'0')}-${day.month.toString().padLeft(2,'0')}-${day.day.toString().padLeft(2,'0')}';await db.collection('farms').doc(doc.id).update({'bookedDates':booked.contains(key)?FieldValue.arrayRemove([key]):FieldValue.arrayUnion([key])});},calendarStyle:const CalendarStyle(selectedDecoration:BoxDecoration(color:maroon,shape:BoxShape.circle),todayDecoration:BoxDecoration(color:gold,shape:BoxShape.circle))) ])));}).toList());}));}
