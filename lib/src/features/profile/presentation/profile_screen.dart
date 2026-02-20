import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final auth = ref.watch(firebaseAuthProvider);
    final repo = ref.watch(orderRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: profile.when(
        data: (p) {
          if (p == null) {
            return const Center(child: Text('Профиль отсутствует'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundImage: p.photoUrl != null ? NetworkImage(p.photoUrl!) : null,
                  child: p.photoUrl == null ? const Icon(Icons.person) : null,
                ),
                title: Text(p.displayName),
                subtitle: Text(p.phone),
                trailing: Text('⭐ ${p.rating.toStringAsFixed(1)}'),
              ),
              const SizedBox(height: 12),
              Text('Роли: ${p.roles.map((e) => e.name).join(', ')}'),
              const Divider(),
              const Text('Мои отклики', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              StreamBuilder(
                stream: repo.watchMyOffers(),
                builder: (_, snapshot) {
                  if (!snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(),
                    );
                  }
                  final offers = snapshot.data!;
                  return Column(
                    children: offers
                        .map(
                          (o) => ListTile(
                            title: Text('Заказ: ${o.orderId}'),
                            subtitle: Text('Статус: ${o.status.name}'),
                            trailing: Text('${o.price} ₽'),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () async => auth.signOut(),
                child: const Text('Выйти'),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Ошибка загрузки профиля')),
      ),
    );
  }
}
