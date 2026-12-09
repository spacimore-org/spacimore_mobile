class CustomerRegistrationData {
  const CustomerRegistrationData({
    this.firstName = '',
    this.lastName = '',
    this.dateOfBirth = '',
    this.gender = '',
    this.email = '',
    this.phone = '',
    this.password = '',
  });

  final String firstName;
  final String lastName;
  final String dateOfBirth;
  final String gender;
  final String email;
  final String phone;
  final String password;

  String get fullName => '$firstName $lastName'.trim();

  CustomerRegistrationData copyWith({
    String? firstName,
    String? lastName,
    String? dateOfBirth,
    String? gender,
    String? email,
    String? phone,
    String? password,
  }) {
    return CustomerRegistrationData(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
    );
  }
}
