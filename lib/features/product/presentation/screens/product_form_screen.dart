import 'package:flutter/material.dart';
import '../../../../core/di/injection_container.dart'; // IMPORT THE SERVICE LOCATOR
import '../../domain/entities/product.dart';
import '../../domain/usecases/create_product.dart';
import '../../domain/usecases/update_product.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? existingProduct;

  // The constructor now only takes an optional product for editing.
  const ProductFormScreen({
    super.key,
    this.existingProduct,
  });

  @override
  _ProductFormScreenState createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;

  bool get _isEditing => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.existingProduct?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.existingProduct?.description ?? '');
    _priceController = TextEditingController(
        text: widget.existingProduct?.price.toStringAsFixed(0) ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _saveForm() async {
    // Validate the form first
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Create the product entity from the form fields
    final product = Product(
      id: widget.existingProduct?.id ?? DateTime.now().toIso8601String(),
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      price: double.tryParse(_priceController.text.trim()) ?? 0.0,
      imageUrl: widget.existingProduct?.imageUrl ??
          'https://i.imgur.com/sIagB4m.png', // Placeholder image
    );

    try {
      if (_isEditing) {
        // Fetch the UpdateProductUseCase and call it
        await sl<UpdateProductUseCase>().call(params: product);
      } else {
        // Fetch the CreateProductUseCase and call it
        await sl<CreateProductUseCase>().call(params: product);
      }
      // If successful, pop the screen with 'true' to signal a refresh
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save product: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Lighter grey background
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 32),
                _buildImageUploader(),
                const SizedBox(height: 24),
                _buildTextFormField(
                  label: 'Name',
                  controller: _nameController,
                  hint: 'Enter product name',
                ),
                _buildTextFormField(
                  label: 'Description',
                  controller: _descriptionController,
                  hint: 'Enter product description',
                  maxLines: 4,
                ),
                _buildTextFormField(
                  label: 'Price',
                  controller: _priceController,
                  hint: 'Enter price',
                  isPrice: true,
                ),
                const SizedBox(height: 32),
                _buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black),
          ),
        ),
        const SizedBox(width: 16),
        Text(_isEditing ? 'Update Product' : 'Add Product',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildImageUploader() {
    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
          color: Colors.grey[200], borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_outlined, size: 50, color: Colors.grey[600]),
          const SizedBox(height: 8),
          Text('Upload Image', style: TextStyle(color: Colors.grey[700]))
        ],
      ),
    );
  }

  Widget _buildTextFormField({
    required String label,
    required TextEditingController controller,
    required String hint,
    bool isPrice = false,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: isPrice
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              suffixIcon: isPrice ? const Icon(Icons.attach_money) : null,
            ),
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'Please enter a $label'
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF4A55A7),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text(_isEditing ? 'UPDATE' : 'ADD',
            style: const TextStyle(color: Colors.white, fontSize: 16)),
      ),
    );
  }
}
