class BusinessVendorProduct {
  const BusinessVendorProduct({
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    this.description = '',
    this.isActive = true,
  });

  final String name;
  final String category;
  final double price;
  final int stock;
  final String description;
  final bool isActive;

  String get status {
    if (stock == 0) return 'Out of Stock';
    return isActive ? 'Active' : 'Inactive';
  }
}
