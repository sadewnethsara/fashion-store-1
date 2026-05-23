import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
    _imageUrlCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final controller = context.read<ProductController>();
    final id = widget.product?.id ?? const Uuid().v4();
    final imageUrl = _imageUrlCtrl.text.trim();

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

  Widget _imagePreview() {
    final url = _imageUrlCtrl.text.trim();
    if (url.isEmpty) {
      return CircleAvatar(
        radius: 48,
        backgroundColor: Colors.grey.shade200,
        child: const Icon(Icons.image_outlined, size: 32, color: Colors.grey),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 96,
        height: 96,
        child: CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(
            color: Colors.grey.shade200,
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          errorWidget: (_, __, ___) => Container(
            color: Colors.grey.shade200,
            child: const Icon(Icons.broken_image, color: Colors.grey),
          ),
        ),
      ),
    );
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
              _imagePreview(),
              const SizedBox(height: 8),
              Text(
                'Preview updates as you type the URL',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
              ),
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
                label: 'Image URL',
                hint: 'https://example.com/product.jpg',
                controller: _imageUrlCtrl,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Image URL is required';
                  final uri = Uri.tryParse(v.trim());
                  if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
                    return 'Enter a valid URL (https://...)';
                  }
                  return null;
                },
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
