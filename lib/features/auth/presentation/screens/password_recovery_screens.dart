import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/marketplace_login_type.dart';
import '../../../../core/backend/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    required this.loginType,
    required this.loginScreenBuilder,
    super.key,
  });

  final MarketplaceLoginType loginType;
  final Widget Function(String? notice) loginScreenBuilder;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  bool _sending = false;

  Future<void> _sendResetLink() async {
    setState(() => _sending = true);
    try {
      final launched = await launchUrl(
        Uri.parse('${SupabaseConfig.apiBaseUrl}/forgot-password'),
        mode: LaunchMode.externalApplication,
      );
      if (!launched) throw StateError('Could not open password recovery.');
    } catch (error) {
      if (mounted) showAppNotice(context, error.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 26),
        children: [
          AuthHeader(onBack: () => Navigator.of(context).pop()),
          const SizedBox(height: 12),
          Center(
            child: Image.asset(
              'assets/images/password-recovery.png',
              width: 340,
              height: 214,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 8),
          const ScreenHeading(
            title: 'Forgot Password',
            subtitle:
                'Open the secure SpaciMore website to reset your password.',
          ),
          const SizedBox(height: 30),
          PrimaryButton(
            label: _sending ? 'Opening...' : 'Open password recovery',
            onPressed: _sending ? () {} : _sendResetLink,
          ),
          const SizedBox(height: 22),
          const OrDivider(label: 'or'),
          const SizedBox(height: 16),
          SecondaryButton(
            label: 'Back to Login',
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 24),
          InlineLink(
            prefix: 'Need Help?',
            label: 'Contact Support',
            onTap: () => showAppNotice(
              context,
              'Contact support from the SpaciMore help centre.',
            ),
          ),
        ],
      ),
    );
  }
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    required this.loginType,
    required this.loginScreenBuilder,
    super.key,
  });

  final MarketplaceLoginType loginType;
  final Widget Function(String? notice) loginScreenBuilder;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _resetPassword() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => widget.loginScreenBuilder(
          'Password reset is not connected to an account service yet.',
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final password = _passwordController.text;

    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 26),
        children: [
          AuthHeader(onBack: () => Navigator.of(context).maybePop()),
          const SizedBox(height: 12),
          Center(
            child: Image.asset(
              'assets/images/password-recovery.png',
              width: 340,
              height: 214,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 8),
          const ScreenHeading(
            title: 'Reset Password',
            subtitle: 'Enter your new password below',
          ),
          const SizedBox(height: 26),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppFormField(
                  controller: _passwordController,
                  label: 'New Password',
                  hint: 'Enter New Password',
                  icon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  onChanged: (_) => setState(() {}),
                  validator: newPasswordValidator,
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.purple,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _PasswordRule(
                  label: 'At least 8 characters',
                  fulfilled: password.length >= 8,
                ),
                _PasswordRule(
                  label: 'Include a letter and a number',
                  fulfilled:
                      RegExp(r'[A-Za-z]').hasMatch(password) &&
                      RegExp(r'\d').hasMatch(password),
                ),
                const _PasswordRule(
                  label: 'Use special characters (Optional)',
                  fulfilled: true,
                ),
                const SizedBox(height: 20),
                AppFormField(
                  controller: _confirmController,
                  label: 'Confirm New Password',
                  hint: 'Confirm New Password',
                  icon: Icons.lock_outline,
                  obscureText: _obscureConfirm,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Confirm your new password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.purple,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                PrimaryButton(
                  label: 'Reset Password',
                  onPressed: _resetPassword,
                ),
                const SizedBox(height: 16),
                SecondaryButton(
                  label: 'Back to Login',
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute<void>(
                      builder: (_) => widget.loginScreenBuilder(null),
                    ),
                    (route) => false,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordRule extends StatelessWidget {
  const _PasswordRule({required this.label, required this.fulfilled});

  final String label;
  final bool fulfilled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: fulfilled ? AppColors.purple : const Color(0xFFBDBDBD),
            size: 23,
          ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }
}
