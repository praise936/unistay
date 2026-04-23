import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/api_client.dart';
import 'package:dio/dio.dart';

class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key});

  @override
  State<CreateListingScreen> createState() => _CreateListingState();
}

class _CreateListingState extends State<CreateListingScreen> {
  final _form = GlobalKey<FormState>();
  final _title    = TextEditingController();
  final _desc     = TextEditingController();
  final _price    = TextEditingController();
  final _location = TextEditingController();
  final _address  = TextEditingController();
  final _contact  = TextEditingController();
  String _houseType = 'bedsitter';
  List<File> _images = [];
  bool _submitting = false;

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    setState(() => _images = picked.map((x) => File(x.path)).toList());
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _submitting = true);

    final formData = FormData.fromMap({
      'title':         _title.text,
      'description':   _desc.text,
      'price':         _price.text,
      'location':      _location.text,
      'exact_address': _address.text,
      'contact_phone': _contact.text,
      'house_type':    _houseType,
      'amenities':     '[]',
      ..._images.asMap().map((i, f) => MapEntry(
        'images',
        MultipartFile.fromFileSync(f.path, filename: 'image_$i.jpg'),
      )),
    });

    try {
      await ApiClient.instance.post('/listings/create/', data: formData);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Listing posted! Students are being notified.')));
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Post Vacancy')),
      body: Form(key: _form, child: ListView(padding: const EdgeInsets.all(20), children: [
        TextFormField(controller: _title, decoration: const InputDecoration(labelText: 'Title *'),
          validator: (v) => v!.isEmpty ? 'Required' : null),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _houseType,
          decoration: const InputDecoration(labelText: 'House Type'),
          items: ['bedsitter','single','double','studio']
              .map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
          onChanged: (v) => setState(() => _houseType = v!),
        ),
        const SizedBox(height: 12),
        TextFormField(controller: _price, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Monthly Rent (KES) *', prefixText: 'KES '),
          validator: (v) => v!.isEmpty ? 'Required' : null),
        const SizedBox(height: 12),
        TextFormField(controller: _location,
          decoration: const InputDecoration(labelText: 'Area (e.g. Kesses, Annex) *'),
          validator: (v) => v!.isEmpty ? 'Required' : null),
        const SizedBox(height: 12),
        TextFormField(controller: _address,
          decoration: const InputDecoration(labelText: 'Exact Address (hidden from guests)')),
        const SizedBox(height: 12),
        TextFormField(controller: _contact,
          decoration: const InputDecoration(labelText: 'Your Phone Number *'),
          validator: (v) => v!.isEmpty ? 'Required' : null),
        const SizedBox(height: 12),
        TextFormField(controller: _desc, maxLines: 4,
          decoration: const InputDecoration(labelText: 'Description')),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _pickImages,
          icon: const Icon(Icons.photo_library),
          label: Text(_images.isEmpty ? 'Add Photos' : '${_images.length} photos selected'),
        ),
        if (_images.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _images.length,
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(_images[i], width: 80, height: 80, fit: BoxFit.cover),
                ),
              ),
            )),
        ],
        const SizedBox(height: 24),
        SizedBox(width: double.infinity,
          child: ElevatedButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Post Vacancy — Notify Students Instantly'),
          )),
        const SizedBox(height: 24),
      ])),
    );
  }
}
