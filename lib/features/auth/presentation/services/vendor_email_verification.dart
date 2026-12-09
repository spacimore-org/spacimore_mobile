enum VendorEmailVerificationResult { verified, invalidCode }

abstract interface class VendorEmailVerification {
  Future<VendorEmailVerificationResult> verifyCode(String email, String code);
}

class DemoVendorEmailVerification implements VendorEmailVerification {
  const DemoVendorEmailVerification();

  static const demoCode = '123456';

  @override
  Future<VendorEmailVerificationResult> verifyCode(
    String email,
    String code,
  ) async {
    return code == demoCode
        ? VendorEmailVerificationResult.verified
        : VendorEmailVerificationResult.invalidCode;
  }
}
