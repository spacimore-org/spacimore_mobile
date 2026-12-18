import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/backend/supabase_config.dart';
import '../models/customer_registration_data.dart';

class MarketplaceAuthService {
  static String userFacingError(Object error) {
    if (error is AuthException) {
      switch (error.code) {
        case 'invalid_credentials':
        case 'user_not_found':
          return "We couldn't sign you in. Check your email and password. If you deleted this account, sign up again.";
        case 'email_not_confirmed':
          return 'Please verify your email before signing in. Check your inbox or request a new verification email from SpaciMore.';
        case 'user_banned':
          return 'This account is currently unavailable. Contact SpaciMore support for help.';
      }
      if (error is AuthRetryableFetchException) {
        return 'Could not connect to SpaciMore. Check your internet connection and try again.';
      }
      return 'Sign-in is temporarily unavailable. Please try again.';
    }

    if (error is StateError) {
      return error.message.toString();
    }
    return 'Something went wrong while signing in. Please try again.';
  }

  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw StateError(
        'Connect this app to the SpaciMore Supabase project before continuing.',
      );
    }
    return Supabase.instance.client;
  }

  Future<User> signIn({
    required String email,
    required String password,
    required String expectedRole,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim().toLowerCase(),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw StateError('We could not load your account. Please try again.');
    }

    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final role = metadata['account_role'];
    if (role != expectedRole) {
      await _client.auth.signOut();
      throw StateError(
        expectedRole == 'buyer'
            ? 'This email belongs to a vendor account. Choose Vendor to sign in.'
            : 'This email belongs to a customer account. Choose Customer to sign in.',
      );
    }
    if (metadata['account_verified'] == false) {
      await _client.auth.signOut();
      throw StateError(
        'Verify your email address before signing in. You can request a new code from the SpaciMore web app.',
      );
    }

    return user;
  }

  static Map<String, dynamic> customerSignupMetadata(
    CustomerRegistrationData data,
  ) {
    final gender = switch (data.gender) {
      'Female' => 'female',
      'Male' => 'male',
      'Prefer not to say' => 'prefer_not_to_say',
      _ => null,
    };

    return {
      'account_type': 'customer',
      'account_role': 'buyer',
      'first_name': data.firstName.trim(),
      'middle_name': null,
      'last_name': data.lastName.trim(),
      'phone': '+234${data.phone.replaceAll(RegExp(r'\D'), '')}',
      'phone_country_code': '+234',
      'date_of_birth': data.dateOfBirth.isEmpty ? null : data.dateOfBirth,
      'gender': gender,
      'account_verified': false,
    };
  }

  Future<bool> registerCustomer(CustomerRegistrationData data) async {
    final response = await _client.auth.signUp(
      email: data.email.trim().toLowerCase(),
      password: data.password,
      data: customerSignupMetadata(data),
    );
    final user = response.user;
    if (user == null) {
      throw StateError('We could not create your account. Please try again.');
    }

    if (response.session == null) return true;

    await _setAccountVerified(user);
    return false;
  }

  Future<bool> verifyCustomerEmail(String email, String code) async {
    final response = await _client.auth.verifyOTP(
      email: email.trim().toLowerCase(),
      token: code,
      type: OtpType.signup,
    );
    final user = response.user;
    if (user == null) {
      throw StateError('We could not verify your account. Please try again.');
    }
    await _setAccountVerified(user);
    return true;
  }

  Future<void> resendCustomerEmailCode(String email) async {
    await _client.auth.resend(
      email: email.trim().toLowerCase(),
      type: OtpType.signup,
    );
  }

  Future<void> _setAccountVerified(User user) async {
    await _client.auth.updateUser(
      UserAttributes(
        data: {
          ...?user.userMetadata,
          'account_verified': true,
          'email_verified': true,
        },
      ),
    );
  }
}
