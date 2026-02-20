import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  final _priceCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(orderRepositoryProvider);
    final uid = ref.watch(firebaseAuthProvider).currentUser?.uid;
    final profileAsync = ref.watch(userProfileProvider);

    return StreamBuilder(
      stream: repo.watchOrder(widget.orderId),
      builder: (context, orderSnap) {
        if (!orderSnap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final order = orderSnap.data!;
        final isOwner = order.clientId == uid;

        return Scaffold(
          appBar: AppBar(title: Text(order.title)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(order.category, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(order.description),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: order.photoUrls
                    .map((p) => Image.network(p, width: 110, height: 110, fit: BoxFit.cover))
                    .toList(),
              ),
              const SizedBox(height: 16),
              if (!isOwner)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Откликнуться', style: Theme.of(context).textTheme.titleMedium),
                        TextField(
                          controller: _priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Моя цена'),
                        ),
                        TextField(
                          controller: _commentCtrl,
                          decoration: const InputDecoration(labelText: 'Комментарий'),
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: () async {
                            await repo.createOffer(
                              orderId: widget.orderId,
                              price: num.parse(_priceCtrl.text),
                              comment: _commentCtrl.text.trim(),
                            );
                          },
                          child: const Text('Откликнуться'),
                        ),
                      ],
                    ),
                  ),
                ),
              if (isOwner)
                StreamBuilder(
                  stream: repo.watchOffers(widget.orderId),
                  builder: (_, offersSnap) {
                    if (!offersSnap.hasData) {
                      return const CircularProgressIndicator();
                    }
                    final offers = offersSnap.data!;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Отклики', style: Theme.of(context).textTheme.titleLarge),
                        ...offers.map(
                          (o) => FutureBuilder(
                            future: ref.read(firestoreProvider).collection('users').doc(o.specialistId).get(),
                            builder: (_, profileSnap) {
                              final profile = profileSnap.data?.data();
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundImage: (profile?['photoUrl'] as String?) != null
                                      ? NetworkImage(profile!['photoUrl'] as String)
                                      : null,
                                  child: (profile?['photoUrl'] as String?) == null
                                      ? const Icon(Icons.person)
                                      : null,
                                ),
                                title: Text(profile?['displayName'] as String? ?? 'Исполнитель'),
                                subtitle: Text('Рейтинг: ${(profile?['rating'] ?? 0).toString()}\n${o.comment ?? ''}'),
                                trailing: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(o.price.toString()),
                                    if (o.status.name == 'pending')
                                      TextButton(
                                        onPressed: () => repo.acceptOffer(
                                          orderId: widget.orderId,
                                          offerId: o.id,
                                          specialistId: o.specialistId,
                                        ),
                                        child: const Text('Принять'),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 12),
              profileAsync.when(
                data: (profile) {
                  if (profile == null || !profile.roles.any((r) => r.name == 'specialist')) {
                    return const SizedBox.shrink();
                  }
                  return FutureBuilder(
                    future: ref
                        .read(firestoreProvider)
                        .collectionGroup('offers')
                        .where('specialistId', isEqualTo: uid)
                        .where('orderId', isEqualTo: widget.orderId)
                        .limit(1)
                        .get(),
                    builder: (_, snap) {
                      if (!snap.hasData || snap.data!.docs.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      final st = snap.data!.docs.first.data()['status'];
                      return Chip(label: Text('Мой отклик: $st'));
                    },
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }
}
