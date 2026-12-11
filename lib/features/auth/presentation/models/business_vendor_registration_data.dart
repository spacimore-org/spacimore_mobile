class BusinessVendorRegistrationData {
  const BusinessVendorRegistrationData({this.fields = const {}});

  final Map<String, String> fields;

  String value(String key) => fields[key] ?? '';

  String get storeName => value('Business Name').isEmpty
      ? 'Your Business Store'
      : value('Business Name');

  String get ownerEmail => value('Email Address');

  BusinessVendorRegistrationData update(Map<String, String> values) {
    return BusinessVendorRegistrationData(
      fields: Map.unmodifiable({...fields, ...values}),
    );
  }
}
