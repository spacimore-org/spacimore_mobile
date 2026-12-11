import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import '../models/business_vendor_product.dart';
import 'business_vendor_components.dart';

class BusinessVendorAddProductScreen extends StatefulWidget {
  const BusinessVendorAddProductScreen({required this.storeName, super.key});

  final String storeName;

  @override
  State<BusinessVendorAddProductScreen> createState() =>
      _BusinessVendorAddProductScreenState();
}

class _BusinessVendorAddProductScreenState
    extends State<BusinessVendorAddProductScreen> {
  static const _categories = [
    'Fashion & Clothing',
    'Electronics',
    'Home & Living',
    'Beauty & Personal Care',
    'Food & Groceries',
    'Sports & Outdoors',
    'Other',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _category = '';

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addProduct() {
    if (!_formKey.currentState!.validate()) return;
    final product = BusinessVendorProduct(
      name: _nameController.text.trim(),
      category: _category,
      price: double.parse(_priceController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      description: _descriptionController.text.trim(),
    );
    Navigator.of(context).pop(product);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFBFF),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
            children: [
              BusinessVendorHeader(onBack: () => Navigator.of(context).pop()),
              const SizedBox(height: 16),
              const BusinessVendorPageTitle(
                title: 'Add New Product',
                subtitle: 'List your product and reach more customers.',
              ),
              const SizedBox(height: 18),
              _imageUploadPanel(context),
              const SizedBox(height: 16),
              _input(
                controller: _nameController,
                label: 'Product Name *',
                hint: 'Enter product name',
                icon: Icons.sell_outlined,
                validator: (value) =>
                    requiredFieldValidator(value, 'Enter a product name'),
              ),
              const SizedBox(height: 14),
              _categoryField(),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _input(
                      controller: _priceController,
                      label: 'Price (₦) *',
                      hint: 'Enter price',
                      icon: Icons.currency_exchange,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) {
                        final price = double.tryParse(value ?? '');
                        if (price == null || price <= 0) {
                          return 'Enter a valid price';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _input(
                      controller: _stockController,
                      label: 'Stock Quantity *',
                      hint: 'Enter quantity',
                      icon: Icons.inventory_2_outlined,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        final stock = int.tryParse(value ?? '');
                        if (stock == null || stock < 0) {
                          return 'Enter a valid quantity';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _input(
                controller: _descriptionController,
                label: 'Product Description *',
                hint: 'Describe your product...',
                icon: Icons.description_outlined,
                maxLines: 4,
                maxLength: 500,
                validator: (value) => requiredFieldValidator(
                  value,
                  'Enter a product description',
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 56,
                child: FilledButton(
                  onPressed: _addProduct,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.onboardingPurple,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text('Add Product'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    color: AppColors.deepPurple,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageUploadPanel(BuildContext context) {
    return InkWell(
      onTap: () => showAppNotice(
        context,
        'Image upload is not connected in this prototype.',
      ),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 142),
        decoration: BoxDecoration(
          color: const Color(0xFFFBF8FF),
          border: Border.all(
            color: AppColors.onboardingPurple,
            style: BorderStyle.solid,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              color: AppColors.deepPurple,
              size: 48,
            ),
            SizedBox(height: 6),
            Text(
              'Upload Product Images',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 3),
            Text(
              'Tap to upload or choose from gallery',
              style: TextStyle(color: AppColors.deepPurple, fontSize: 13),
            ),
            Text(
              '(Max 5 images, up to 5MB each)',
              style: TextStyle(color: AppColors.deepPurple, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          inputFormatters: keyboardType == TextInputType.number
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.muted),
            prefixIcon: Icon(icon, color: AppColors.onboardingPurple),
            alignLabelWithHint: maxLines > 1,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCEB6F9)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCEB6F9)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.onboardingPurple,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _categoryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 7),
          child: Text(
            'Category *',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: _category.isEmpty ? null : _category,
          validator: (value) => value == null ? 'Select a category' : null,
          decoration: InputDecoration(
            hintText: 'Select category',
            prefixIcon: const Icon(
              Icons.grid_view_rounded,
              color: AppColors.onboardingPurple,
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCEB6F9)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCEB6F9)),
            ),
          ),
          items: [
            for (final category in _categories)
              DropdownMenuItem(value: category, child: Text(category)),
          ],
          onChanged: (value) => setState(() => _category = value ?? ''),
        ),
      ],
    );
  }
}
