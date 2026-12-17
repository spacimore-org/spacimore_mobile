class BusinessVendorProduct {
  const BusinessVendorProduct({
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    this.description = '',
    this.isActive = true,
    this.id,
    this.persistedStatus,
    this.reviewNote,
    this.imageUrl,
  });

  final String? id;
  final String name;
  final String category;
  final double price;
  final int stock;
  final String description;
  final bool isActive;
  final String? persistedStatus;
  final String? reviewNote;
  final String? imageUrl;

  String get status {
    if (persistedStatus != null) return persistedStatus!;
    if (stock == 0) return 'Out of Stock';
    return isActive ? 'Active' : 'Inactive';
  }
}
