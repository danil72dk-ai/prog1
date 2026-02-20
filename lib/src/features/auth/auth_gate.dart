import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models.dart';
import '../../core/providers.dart';
import '../orders/presentation/client_orders_screen.dart';
import '../orders/presentation/specialist_feed_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    final profile = ref.watch(userProfileProvider);

    return auth.when(
      data: (user) {
        if (user == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/auth'));
          return const SizedBox.shrink();
        }

        return profile.when(
          data: (p) {
            if (p == null) {
              return _RoleSetup(uid: user.uid, phone: user.phoneNumber ?? '');
            }
            ref.read(fcmBootstrapProvider);
            final isClient = p.roles.contains(UserRole.client);
            final isSpecialist = p.roles.contains(UserRole.specialist);
            if (isSpecialist && !isClient) {
              return const SpecialistFeedScreen();
            }
            return const ClientOrdersScreen();
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => const Center(child: Text('Ошибка профиля')),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(child: Text('Ошибка авторизации')),
    );
  }
}

class _RoleSetup extends ConsumerStatefulWidget {
  const _RoleSetup({required this.uid, required this.phone});

  final String uid;
  final String phone;

  @override
  ConsumerState<_RoleSetup> createState() => _RoleSetupState();
}

class _RoleSetupState extends ConsumerState<_RoleSetup> {
  final _nameController = TextEditingController();
  bool _client = true;
  bool _specialist = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Создание профиля')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Имя'),
            ),
            CheckboxListTile(
              value: _client,
              title: const Text('Клиент'),
              onChanged: (v) => setState(() => _client = v ?? false),
            ),
            CheckboxListTile(
              value: _specialist,
              title: const Text('Исполнитель'),
              onChanged: (v) => setState(() => _specialist = v ?? false),
            ),
            FilledButton(
              onPressed: _save,
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final roles = <String>[
      if (_client) UserRole.client.name,
      if (_specialist) UserRole.specialist.name,
    ];
    await ref.read(firestoreProvider).collection('users').doc(widget.uid).set({
      'uid': widget.uid,
      'phone': widget.phone,
      'displayName': _nameController.text.trim(),
      'roles': roles,
      'rating': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (mounted) {
      context.go('/orders');
    }
  }
}
