import 'package:flutter_test/flutter_test.dart';
import 'package:spacimore_mobile/features/auth/presentation/models/customer_registration_data.dart';
import 'package:spacimore_mobile/features/auth/presentation/services/marketplace_auth_service.dart';

void main() {
  test('customer signup metadata matches the web account convention', () {
    final metadata = MarketplaceAuthService.customerSignupMetadata(
      const CustomerRegistrationData(
        firstName: ' Taylor ',
        lastName: 'Customer',
        dateOfBirth: '2000-01-02',
        gender: 'Prefer not to say',
        email: 'TAYLOR@example.com',
        phone: '(800) 123-4567',
      ),
    );

    expect(metadata['account_type'], 'customer');
    expect(metadata['account_role'], 'buyer');
    expect(metadata['first_name'], 'Taylor');
    expect(metadata['last_name'], 'Customer');
    expect(metadata['phone'], '+2348001234567');
    expect(metadata['phone_country_code'], '+234');
    expect(metadata['date_of_birth'], '2000-01-02');
    expect(metadata['gender'], 'prefer_not_to_say');
    expect(metadata['account_verified'], false);
  });
}
