import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../controllers/product_controller.dart';
import '../../models/product_model.dart';
import '../../widgets/custom_textfield.dart';

class AdminProductFormScreen extends StatefulWidget {
  final ProductModel? product;

  const AdminProductFormScreen({super.key, this.product});

  @override
  State<AdminProductFormScreen> createState() => _AdminProductFormScreenState();
}

class _AdminProductFormScreenState extends State<AdminProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _imageUrlCtrl;
  String _category = 'Man';
  Uint8List? _imageBytes;
  bool _saving = false;

  final _categories = ['Man', 'Woman', 'Shirts', 'Pants', 'Outfits'];

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _priceCtrl = TextEditingController(text: p != null ? p.price.toString() : '');
    _imageUrlCtrl = TextEditingController(text: p?.imageUrl ?? '');
    if (p != null) _category = p.category;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      _imageBytes = await picked.readAsBytes();
      setState(() {});
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final controller = context.read<ProductController>();
    final id = widget.product?.id ?? const Uuid().v4();
    var imageUrl = _imageUrlCtrl.text.trim();

    if (_imageBytes != null) {
      final uploaded = await controller.uploadProductImage(id, _imageBytes!);
      if (uploaded != null) imageUrl = uploaded;
    }

    if (imageUrl.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add an image URL or upload an image')),
        );
      }
      setState(() => _saving = false);
      return;
    }

    final product = ProductModel(
      id: id,
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: double.parse(_priceCtrl.text.trim()),
      category: _category,
      imageUrl: imageUrl,
      images: widget.product?.images ?? [imageUrl],
      rating: widget.product?.rating ?? 4.5,
      reviews: widget.product?.reviews ?? 0,
    );

    final ok = _isEdit
        ? await controller.updateProduct(product)
        : await controller.addProduct(product);

    if (mounted) {
      setState(() => _saving = false);
      if (ok) {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(controller.errorMessage ?? 'Save failed')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Product' : 'Add Product'),
        backgroundColor: const Color(0xFFD2BCA8),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.grey.shade200,
                  backgroundImage: _imageBytes != null ? MemoryImage(_imageBytes!) : null,
                  child: _imageBytes == null
                      ? const Icon(Icons.add_a_photo, size: 32)
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              Text('Tap to upload to Firebase Storage',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 24),
              CustomTextField(
                label: 'Name',
                hint: 'Product name',
                controller: _nameCtrl,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Description',
                hint: 'Product description',
                controller: _descCtrl,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Price (Rs.)',
                hint: '0',
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (double.tryParse(v) == null) return 'Invalid price';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Image URL (optional if uploaded)',
                hint: 'https://...',
                controller: _imageUrlCtrl,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v ?? _category),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD2BCA8)),
                  child: _saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(_isEdit ? 'UPDATE' : 'ADD PRODUCT'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
