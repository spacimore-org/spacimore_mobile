import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/marketplace_login_type.dart';
import 'create_account_screen.dart';
import 'password_recovery_screens.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    this.initialType = MarketplaceLoginType.customer,
    this.notice,
    super.key,
  });

  final MarketplaceLoginType initialType;
  final String? notice;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  MarketplaceLoginType _type = MarketplaceLoginType.customer;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    if (widget.notice case final notice?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showAppNotice(context, notice);
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    showAppNotice(context, 'Sign in is not connected yet.');
  }

  void _forgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ForgotPasswordScreen(
          loginType: _type,
          loginScreenBuilder: (notice) =>
              LoginScreen(initialType: _type, notice: notice),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCustomer = _type == MarketplaceLoginType.customer;

    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        children: [
          AuthHeader(onBack: () => Navigator.of(context).maybePop()),
          const SizedBox(height: 10),
          Center(
            child: Image.asset(
              'assets/images/marketplace-logo.png',
              width: 218,
              height: 158,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 4),
          ScreenHeading(
            title: 'Welcome Back',
            subtitle: isCustomer
                ? 'Sign in to access your account\nand start shopping'
                : 'Sign in to access your account\nand manage your store',
          ),
          const SizedBox(height: 26),
          _LoginTypeSwitch(
            type: _type,
            onChanged: (type) {
              setState(() => _type = type);
            },
          ),
          const SizedBox(height: 26),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppFormField(
                  controller: _emailController,
                  label: 'Email Address',
                  hint: 'Enter your email address',
                  icon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  validator: emailValidator,
                ),
                const SizedBox(height: 18),
                AppFormField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
                  icon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  validator: (value) => requiredFieldValidator(value, 'Enter your password'),
                  suffix: IconButton(
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(
                      _obscurePassword
                          ? CupertinoIcons.eye_slash
                          : CupertinoIcons.eye,
                      color: AppColors.purple,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      height: 40,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            activeColor: AppColors.purple,
                            visualDensity: VisualDensity.compact,
                            onChanged: (value) =>
                                setState(() => _rememberMe = value ?? false),
                          ),
                          const Text('Remember me'),
                        ],
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _forgotPassword,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.purple,
                        padding: EdgeInsets.zero,
                      ),
                      child: const Text('Forgot Password?'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PrimaryButton(label: 'Login in', onPressed: _login),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const OrDivider(),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SocialButton(
                  label: 'Continue with Google',
                  icon: Image.asset(
                    'assets/images/social-google.png',
                    width: 23,
                    height: 23,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SocialButton(
                  label: 'Continue with Apple',
                  icon: const Icon(Icons.phone_iphone, size: 22),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          InlineLink(
            prefix: "Don't have an account?",
            label: 'Sign up',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CreateAccountRoleScreen(
                  onLogin: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute<void>(
                      builder: (_) => LoginScreen(initialType: _type),
                    ),
                    (route) => false,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginTypeSwitch extends StatelessWidget {
  const _LoginTypeSwitch({required this.type, required this.onChanged});

  final MarketplaceLoginType type;
  final ValueChanged<MarketplaceLoginType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.palePurple,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          _LoginTypeTab(
            label: 'Vendor Login',
            icon: Icons.storefront_outlined,
            selected: type == MarketplaceLoginType.vendor,
            onTap: () => onChanged(MarketplaceLoginType.vendor),
          ),
          _LoginTypeTab(
            label: 'Customer Login',
            icon: Icons.person_outline,
            selected: type == MarketplaceLoginType.customer,
            onTap: () => onChanged(MarketplaceLoginType.customer),
          ),
        ],
      ),
    );
  }
}

class _LoginTypeTab extends StatelessWidget {
  const _LoginTypeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? AppColors.purple : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: selected ? Colors.white : AppColors.purple),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.purple,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
