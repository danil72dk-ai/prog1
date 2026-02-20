import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';

class PhoneAuthScreen extends ConsumerStatefulWidget {
  const PhoneAuthScreen({super.key});

  @override
  ConsumerState<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends ConsumerState<PhoneAuthScreen> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  String? _verificationId;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Вход по телефону')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Номер телефона (+79990000000)',
              ),
            ),
            const SizedBox(height: 12),
            if (_verificationId != null)
              TextField(
                controller: _codeController,
                decoration: const InputDecoration(labelText: 'SMS-код'),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loading ? null : _onSubmit,
              child: Text(_verificationId == null ? 'Получить код' : 'Подтвердить'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onSubmit() async {
    setState(() => _loading = true);
    final auth = ref.read(firebaseAuthProvider);
    try {
      if (_verificationId == null) {
        await auth.verifyPhoneNumber(
          phoneNumber: _phoneController.text.trim(),
          verificationCompleted: (credential) => auth.signInWithCredential(credential),
          verificationFailed: (_) {},
          codeSent: (verificationId, _) {
            setState(() => _verificationId = verificationId);
          },
          codeAutoRetrievalTimeout: (_) {},
        );
      } else {
        final credential = PhoneAuthProvider.credential(
          verificationId: _verificationId!,
          smsCode: _codeController.text.trim(),
        );
        await auth.signInWithCredential(credential);
        if (mounted) {
          context.go('/onboarding');
        }
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
}
