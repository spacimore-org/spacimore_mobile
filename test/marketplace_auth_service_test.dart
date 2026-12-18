import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:spacimore_mobile/features/auth/presentation/models/customer_registration_data.dart';
import 'package:spacimore_mobile/features/auth/presentation/services/marketplace_auth_service.dart';

void main() {
  test('invalid credentials produce a helpful sign-in message', () {
    final message = MarketplaceAuthService.userFacingError(
      const AuthApiException(
        'Invalid login credentials',
        statusCode: '400',
        code: 'invalid_credentials',
      ),
    );

    expect(message, contains('Check your email and password'));
    expect(message, contains('If you deleted this account, sign up again.'));
    expect(message, isNot(contains('AuthApiException')));
  });

  test('unverified email produces a specific sign-in message', () {
    expect(
      MarketplaceAuthService.userFacingError(
        const AuthApiException(
          'Email not confirmed',
          statusCode: '400',
          code: 'email_not_confirmed',
        ),
      ),
      contains('verify your email'),
    );
  });

  test('network sign-in errors do not expose exception internals', () {
    expect(
      MarketplaceAuthService.userFacingError(
        AuthRetryableFetchException(message: 'socket failure'),
      ),
      contains('internet connection'),
    );
  });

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
