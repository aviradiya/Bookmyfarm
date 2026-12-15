import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'constants/app_colors.dart';
import 'models/user_model.dart';
import 'screens/auth/login_screen.dart';
import 'screens/customer/customer_home_screen.dart';
import 'screens/owner/owner_dashboard_screen.dart';
import 'screens/admin/super_admin_screen.dart';
import 'services/auth_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const BookMyFarmApp());
}

class BookMyFarmApp extends StatelessWidget {
  const BookMyFarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BookMyFarm',
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(
              minScaleFactor: 1.0,
              maxScaleFactor: 1.15,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      debugShowCheckedModeBanner: false,
      theme: AppColors.lightTheme,
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<UserModel?> _loadUser(String uid) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data();
    if (data == null) return null;
    return UserModel.fromMap(uid, data);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService.instance.authStateChanges,
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }
        final firebaseUser = authSnapshot.data;
        if (firebaseUser == null) return const LoginScreen();

        return FutureBuilder<UserModel?>(
          future: _loadUser(firebaseUser.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const _LoadingScreen();
            }
            if (profileSnapshot.hasError) {
              return _MessageScreen(
                title: 'Profile could not be loaded',
                message: profileSnapshot.error.toString(),
                actionLabel: 'Sign out',
                onAction: AuthService.instance.signOut,
              );
            }
            final profile = profileSnapshot.data;
            if (profile == null) {
              return _MessageScreen(
                title: 'Account profile missing',
                message: 'Your sign-in succeeded, but the users profile document was not found. Sign out and sign in again.',
                actionLabel: 'Sign out',
                onAction: AuthService.instance.signOut,
              );
            }
            if (profile.role == 'customer') return const CustomerHomeScreen();
            if (profile.role == 'owner' || profile.role == 'farm_owner') {
              return OwnerDashboardScreen(ownerId: profile.uid);
            }
            if (profile.role == 'admin' || profile.role == 'super_admin') {
              return const SuperAdminScreen();
            }
            return RoleLandingScreen(role: profile.role);
          },
        );
      },
    );
  }
}

class RoleLandingScreen extends StatelessWidget {
  const RoleLandingScreen({super.key, required this.role});
  final String role;

  @override
  Widget build(BuildContext context) {
    final labels = {
      'customer': 'Customer home — Part 3 will add farm discovery.',
      'owner': 'Farm owner dashboard — Part 4 will add farm management.',
      'admin': 'Admin dashboard — Part 4 will add approvals and subscriptions.',
    };
    return Scaffold(
      appBar: AppBar(
        title: const Text('BookMyFarm'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: AuthService.instance.signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            labels[role] ?? 'Unknown role: $role. Contact the administrator.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: CircularProgressIndicator(color: AppColors.royalMaroon)),
  );
}

class _MessageScreen extends StatelessWidget {
  const _MessageScreen({
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String message;
  final String actionLabel;
  final Future<void> Function() onAction;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    ),
  );
}
