import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/providers.dart';

class CreateOrderScreen extends ConsumerStatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  ConsumerState<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends ConsumerState<CreateOrderScreen> {
  final _title = TextEditingController();
  final _category = TextEditingController();
  final _description = TextEditingController();
  final _budget = TextEditingController();
  final _location = TextEditingController();
  final _picker = ImagePicker();
  final List<File> _photos = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новый заказ')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'Название')),
          TextField(controller: _category, decoration: const InputDecoration(labelText: 'Категория')),
          TextField(controller: _location, decoration: const InputDecoration(labelText: 'Локация')),
          TextField(
            controller: _description,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Описание (можно с markdown-подобным форматированием)',
            ),
          ),
          TextField(
            controller: _budget,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Бюджет (необязательно)'),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _pickFromGallery,
                icon: const Icon(Icons.photo),
                label: const Text('Галерея'),
              ),
              FilledButton.icon(
                onPressed: _pickFromCamera,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Камера'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _photos.map((f) => Image.file(f, width: 90, height: 90, fit: BoxFit.cover)).toList(),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _publish,
            child: const Text('Опубликовать'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFromGallery() async {
    final files = await _picker.pickMultiImage(limit: 5 - _photos.length);
    setState(() => _photos.addAll(files.map((x) => File(x.path))));
  }

  Future<void> _pickFromCamera() async {
    final image = await _picker.pickImage(source: ImageSource.camera);
    if (image == null) return;
    setState(() {
      if (_photos.length < 5) {
        _photos.add(File(image.path));
      }
    });
  }

  Future<void> _publish() async {
    await ref.read(orderRepositoryProvider).createOrder(
          title: _title.text.trim(),
          category: _category.text.trim(),
          description: _description.text.trim(),
          photos: _photos,
          location: _location.text.trim(),
          budget: num.tryParse(_budget.text.trim()),
        );
    if (mounted) {
      context.go('/orders');
    }
  }
}
