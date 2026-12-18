import 'package:material_ui/material_ui.dart';

import '../models/marketplace_login_type.dart';
import 'create_account_screen.dart';
import 'password_recovery_screens.dart';
import '../services/marketplace_auth_service.dart';
import 'marketplace_dashboard_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    this.initialType = MarketplaceLoginType.customer,
    this.notice,
    this.authService,
    super.key,
  });

  final MarketplaceLoginType initialType;
  final String? notice;
  final MarketplaceAuthService? authService;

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
  bool _isSigningIn = false;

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

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSigningIn = true);
    try {
      final user = await (widget.authService ?? MarketplaceAuthService())
          .signIn(
            email: _emailController.text,
            password: _passwordController.text,
            expectedRole: _type == MarketplaceLoginType.customer
                ? 'buyer'
                : 'seller',
          );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => dashboardForUser(user)),
        (route) => false,
      );
    } catch (error) {
      if (mounted) {
        showAppNotice(context, MarketplaceAuthService.userFacingError(error));
      }
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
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
              width: 131,
              height: 95,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 20),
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
                  validator: (value) =>
                      requiredFieldValidator(value, 'Enter your password'),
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
                PrimaryButton(
                  label: _isSigningIn ? 'Signing in...' : 'Login in',
                  onPressed: _isSigningIn ? () {} : _login,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const OrDivider(),
          const SizedBox(height: 18),
          SocialButton(
            label: 'Continue with Google',
            icon: Image.asset(
              'assets/images/social-google.png',
              width: 31.05,
              height: 31.05,
            ),
          ),
          const SizedBox(height: 12),
          const SocialButton(
            label: 'Continue with Apple',
            icon: Icon(Icons.apple, size: 29.7),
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
      height: 66,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFF4EEFF),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: AppColors.purple.withValues(alpha: 0.12)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeInOutCubic,
            alignment: type == MarketplaceLoginType.vendor
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF9A69FF), Color(0xFF7845EC)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.purple.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              _LoginTypeTab(
                label: 'Vendor',
                icon: Icons.storefront_outlined,
                selected: type == MarketplaceLoginType.vendor,
                onTap: () => onChanged(MarketplaceLoginType.vendor),
              ),
              _LoginTypeTab(
                label: 'Customer',
                icon: Icons.person_outline,
                selected: type == MarketplaceLoginType.customer,
                onTap: () => onChanged(MarketplaceLoginType.customer),
              ),
            ],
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
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 21,
                    color: selected ? Colors.white : AppColors.purple,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected ? Colors.white : AppColors.purple,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
