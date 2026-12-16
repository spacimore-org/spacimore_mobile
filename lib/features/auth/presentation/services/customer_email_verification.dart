import '../models/customer_registration_data.dart';
import 'marketplace_auth_service.dart';

enum EmailVerificationResult { verified, invalidCode, unavailable }

abstract interface class CustomerEmailVerification {
  Future<bool> createAccount(CustomerRegistrationData data);
  Future<EmailVerificationResult> verifyCode(String email, String code);
  Future<void> resendCode(String email);
}

class SupabaseCustomerEmailVerification implements CustomerEmailVerification {
  SupabaseCustomerEmailVerification({MarketplaceAuthService? authService})
    : _authService = authService ?? MarketplaceAuthService();

  final MarketplaceAuthService _authService;

  @override
  Future<bool> createAccount(CustomerRegistrationData data) =>
      _authService.registerCustomer(data);

  @override
  Future<EmailVerificationResult> verifyCode(String email, String code) async {
    await _authService.verifyCustomerEmail(email, code);
    return EmailVerificationResult.verified;
  }

  @override
  Future<void> resendCode(String email) =>
      _authService.resendCustomerEmailCode(email);
}
