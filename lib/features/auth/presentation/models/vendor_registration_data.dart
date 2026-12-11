class VendorRegistrationData {
  const VendorRegistrationData({
    this.ownerName = '',
    this.ownerDateOfBirth = '',
    this.ownerGender = '',
    this.ownerPhone = '',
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

  final String ownerName;
  final String ownerDateOfBirth;
  final String ownerGender;
  final String ownerPhone;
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
    String? ownerName,
    String? ownerDateOfBirth,
    String? ownerGender,
    String? ownerPhone,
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
      ownerName: ownerName ?? this.ownerName,
      ownerDateOfBirth: ownerDateOfBirth ?? this.ownerDateOfBirth,
      ownerGender: ownerGender ?? this.ownerGender,
      ownerPhone: ownerPhone ?? this.ownerPhone,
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
