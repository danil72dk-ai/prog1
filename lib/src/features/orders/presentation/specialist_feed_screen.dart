import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../widgets/loading_shimmer.dart';

class SpecialistFeedScreen extends ConsumerStatefulWidget {
  const SpecialistFeedScreen({super.key});

  @override
  ConsumerState<SpecialistFeedScreen> createState() => _SpecialistFeedScreenState();
}

class _SpecialistFeedScreenState extends ConsumerState<SpecialistFeedScreen> {
  final _categoryController = TextEditingController();
  final _cityController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(orderRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Лента заказов')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _categoryController,
                    decoration: const InputDecoration(labelText: 'Категория'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _cityController,
                    decoration: const InputDecoration(labelText: 'Локация'),
                  ),
                ),
                IconButton(onPressed: () => setState(() {}), icon: const Icon(Icons.search)),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: repo.watchOpenOrders(
                category: _categoryController.text,
                city: _cityController.text,
              ),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return ListView.builder(itemBuilder: (_, __) => const LoadingShimmer(height: 120), itemCount: 6);
                }
                final orders = snapshot.data!;
                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (_, i) {
                    final o = orders[i];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: o.photoUrls.isEmpty
                            ? const Icon(Icons.image_not_supported)
                            : Image.network(o.photoUrls.first, width: 56, fit: BoxFit.cover),
                        title: Text(o.title),
                        subtitle: Text(
                          o.description.length > 80
                              ? '${o.description.substring(0, 80)}...'
                              : o.description,
                        ),
                        trailing: Text(o.budget?.toString() ?? 'Договорная'),
                        onTap: () => context.go('/orders/${o.id}'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
