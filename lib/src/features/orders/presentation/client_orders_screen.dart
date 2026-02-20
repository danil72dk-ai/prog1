import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../widgets/loading_shimmer.dart';

class ClientOrdersScreen extends ConsumerWidget {
  const ClientOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(orderRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Мои заказы')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/orders/create'),
        label: const Text('Создать'),
        icon: const Icon(Icons.add),
      ),
      body: StreamBuilder(
        stream: repo.watchMyOrders(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return ListView.builder(
              itemBuilder: (_, __) => const LoadingShimmer(),
              itemCount: 5,
            );
          }
          final orders = snapshot.data!;
          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (_, i) {
              final o = orders[i];
              return ListTile(
                title: Text(o.title),
                subtitle: Text('${o.category} • ${o.status.name}'),
                trailing: Text(o.budget?.toString() ?? 'Без бюджета'),
                onTap: () => context.go('/orders/${o.id}'),
              );
            },
          );
        },
      ),
    );
  }
}
