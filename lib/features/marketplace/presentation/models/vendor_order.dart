class VendorOrder {
  VendorOrder._(this.id, this.status, this.paymentStatus, this.items);

  final String id;
  final String status;
  final String paymentStatus;
  final List<Map<String, dynamic>> items;

  int get subtotalKobo => items.fold(
    0,
    (total, item) => total + (item['vendor_subtotal_kobo'] as num).toInt(),
  );

  static List<VendorOrder> fromRows(List<Map<String, dynamic>> rows) {
    final grouped = <String, VendorOrder>{};
    for (final row in rows) {
      final id = row['order_id'] as String;
      final order = grouped.putIfAbsent(
        id,
        () => VendorOrder._(
          id,
          row['order_status'] as String,
          row['payment_status'] as String,
          [],
        ),
      );
      order.items.add(row);
    }
    return grouped.values.toList();
  }
}

int vendorGrossSalesKobo(List<Map<String, dynamic>> rows) => rows
    .where(
      (row) =>
          ['paid', 'partially_refunded'].contains(row['payment_status']) &&
          !['cancelled', 'refunded'].contains(row['order_status']),
    )
    .fold(0, (total, row) => total + (row['line_total_kobo'] as num).toInt());

String vendorMoney(int kobo) => '₦${(kobo / 100).toStringAsFixed(2)}';
