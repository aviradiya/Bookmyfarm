import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  String? _verificationId;
  int? _resendToken;
  bool _isGujarati = true;
  bool _loading = false;
  String? _error;

  String t(String gu, String en) => _isGujarati ? gu : en;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _showError(Object error) {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error is FirebaseAuthException
          ? (error.message ?? error.code)
          : error.toString();
    });
  }

  Future<void> _sendOtp() async {
    final digits = _phoneController.text.trim().replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(() => _error = t('યોગ્ય 10 અંકનો મોબાઇલ નંબર લખો.', 'Enter a valid 10-digit mobile number.'));
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await AuthService.instance.sendPhoneOtp(
        phoneNumber: '+91$digits',
        forceResendingToken: _resendToken,
        onCodeSent: (id, token) {
          if (!mounted) return;
          setState(() {
            _verificationId = id;
            _resendToken = token;
            _loading = false;
          });
        },
        onAutoVerified: (_) {
          if (!mounted) return;
          setState(() => _loading = false);
        },
        onError: _showError,
      );
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _verifyOtp() async {
    final id = _verificationId;
    if (id == null) return;
    if (_otpController.text.trim().length != 6) {
      setState(() => _error = t('6 અંકનો OTP લખો.', 'Enter the 6-digit OTP.'));
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await AuthService.instance.verifyPhoneOtp(
        verificationId: id,
        smsCode: _otpController.text.trim(),
      );
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() { _loading = true; _error = null; });
    try {
      await AuthService.instance.signInWithGoogle();
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, label: Text('ગુજરાતી')),
                        ButtonSegment(value: false, label: Text('English')),
                      ],
                      selected: {_isGujarati},
                      onSelectionChanged: (value) => setState(() => _isGujarati = value.first),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Container(
                    height: 86,
                    width: 86,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.royalMaroon,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Icon(Icons.villa_outlined, color: Colors.white, size: 46),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'BookMyFarm',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.royalMaroon,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t('લગ્ન અને પ્રસંગ માટે યોગ્ય ફાર્મ શોધો', 'Find the perfect farm for your celebration'),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 30),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    decoration: InputDecoration(
                      labelText: t('મોબાઇલ નંબર', 'Mobile number'),
                      prefixText: '+91  ',
                      prefixIcon: const Icon(Icons.phone_android),
                    ),
                  ),
                  if (_verificationId != null) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        labelText: t('SMS દ્વારા મળેલો OTP', 'SMS verification code'),
                        prefixIcon: const Icon(Icons.lock_outline),
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!, style: const TextStyle(color: AppColors.danger)),
                  ],
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loading ? null : (_verificationId == null ? _sendOtp : _verifyOtp),
                    child: _loading
                        ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : Text(_verificationId == null
                            ? t('OTP મોકલો', 'Send OTP')
                            : t('લોગિન કરો', 'Verify & Login')),
                  ),
                  if (_verificationId != null)
                    TextButton(
                      onPressed: _loading ? null : _sendOtp,
                      child: Text(t('ફરી OTP મોકલો', 'Resend OTP')),
                    ),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(t('અથવા', 'OR')),
                    ),
                    const Expanded(child: Divider()),
                  ]),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _googleSignIn,
                    icon: const Icon(Icons.g_mobiledata, size: 30),
                    label: Text(t('Google સાથે ચાલુ રાખો', 'Continue with Google')),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    t('આગળ વધવાથી તમે અમારી ઉપયોગની શરતો સ્વીકારો છો.', 'By continuing, you agree to our terms of use.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
