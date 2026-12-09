class VendorRegistrationData {
  const VendorRegistrationData({
    this.storeName = '',
    this.description = '',
    this.socialMedia = '',
    this.category = '',
    this.address = '',
    this.openingTime = '09:00 AM',
    this.closingTime = '05:00 PM',
    this.bankName = '',
    this.accountNumber = '',
    this.accountName = '',
    this.email = '',
    this.password = '',
  });

  final String storeName;
  final String description;
  final String socialMedia;
  final String category;
  final String address;
  final String openingTime;
  final String closingTime;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final String email;
  final String password;

  VendorRegistrationData copyWith({
    String? storeName,
    String? description,
    String? socialMedia,
    String? category,
    String? address,
    String? openingTime,
    String? closingTime,
    String? bankName,
    String? accountNumber,
    String? accountName,
    String? email,
    String? password,
  }) {
    return VendorRegistrationData(
      storeName: storeName ?? this.storeName,
      description: description ?? this.description,
      socialMedia: socialMedia ?? this.socialMedia,
      category: category ?? this.category,
      address: address ?? this.address,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      accountName: accountName ?? this.accountName,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }
}
