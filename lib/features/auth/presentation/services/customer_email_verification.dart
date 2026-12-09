enum EmailVerificationResult { verified, invalidCode, unavailable }

abstract interface class CustomerEmailVerification {
  Future<EmailVerificationResult> verifyCode(String email, String code);
}

class DemoCustomerEmailVerification implements CustomerEmailVerification {
  const DemoCustomerEmailVerification();

  static const demoCode = '123456';

  @override
  Future<EmailVerificationResult> verifyCode(String email, String code) async {
    return code == demoCode
        ? EmailVerificationResult.verified
        : EmailVerificationResult.invalidCode;
  }
}
