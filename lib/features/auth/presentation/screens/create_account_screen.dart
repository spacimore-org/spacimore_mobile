import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/backend/supabase_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/auth_components.dart';
import 'customer_registration_flow.dart';
import 'individual_vendor_registration_flow.dart';
import 'marketplace_selection_screen.dart';
import 'business_vendor_registration_flow.dart';
import 'vs_screen.dart';

class CreateAccountRoleScreen extends StatefulWidget {
  const CreateAccountRoleScreen({required this.onLogin, super.key});

  final VoidCallback onLogin;

  @override
  State<CreateAccountRoleScreen> createState() =>
      _CreateAccountRoleScreenState();
}

class _CreateAccountRoleScreenState extends State<CreateAccountRoleScreen>
    with SingleTickerProviderStateMixin {
  static const _roles = <_AccountRole>[
    _AccountRole(
      title: 'Marketplace',
      description: 'Shop & buy from stores or sell products customers.',
      icon: Icons.storefront_outlined,
    ),
    _AccountRole(
      title: 'Artisans',
      description:
          'Book professionals for services or offer services to clients',
      icon: Icons.engineering_outlined,
    ),
    _AccountRole(
      title: 'Storage',
      description:
          'Find and rent storage spaces nearby or lease space to tenant',
      icon: Icons.warehouse_outlined,
    ),
    _AccountRole(
      title: 'Marketers',
      description: 'Promote products/services and earn rewards on every sale.',
      icon: Icons.link,
    ),
    _AccountRole(
      title: 'Agents',
      description: 'List, manage properties for businesses or individuals.',
      icon: Icons.people_outline,
    ),
  ];

  late final AnimationController _controller;
  late final List<Animation<double>> _cardAnimations;
  static const _cardDuration = Duration(milliseconds: 333);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _cardDuration * _roles.length,
    );
    _cardAnimations = List.generate(_roles.length, (index) {
      final start = index / _roles.length;
      return CurvedAnimation(
        parent: _controller,
        curve: Interval(
          start,
          (index + 1) / _roles.length,
          curve: Curves.easeOutCubic,
        ),
      );
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openVendorRegistration() async {
    try {
      final opened = await launchUrl(
        Uri.parse('${SupabaseConfig.apiBaseUrl}/signup?role=seller'),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        showAppNotice(context, 'Could not open vendor registration.');
      }
    } catch (error) {
      if (mounted) {
        showAppNotice(context, 'Could not open vendor registration: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 4),
        children: [
          AuthHeader(onBack: () => Navigator.of(context).pop()),
          const SizedBox(height: 12),
          const Text(
            'How would you like to join?',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.purple,
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Choose your role to get started',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < _roles.length; index++) ...[
            FadeTransition(
              opacity: reduceMotion
                  ? const AlwaysStoppedAnimation(1.0)
                  : _cardAnimations[index],
              child: SlideTransition(
                position: reduceMotion
                    ? const AlwaysStoppedAnimation(Offset.zero)
                    : Tween<Offset>(
                        begin: Offset(index.isEven ? 1 : -1, 0),
                        end: Offset.zero,
                      ).animate(_cardAnimations[index]),
                child: _RoleCard(
                  role: _roles[index],
                  onTap: () {
                    if (_roles[index].title == 'Marketplace') {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MarketplaceSelectionScreen(
                            onBack: () => Navigator.of(context).pop(),
                            onSelect: (accountType) {
                              if (accountType == 'customer') {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const CustomerRegistrationFlow(),
                                  ),
                                );
                              } else {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => VsScreen(
                                      onBack: () => Navigator.of(context).pop(),
                                      onSelectIndividual: () {
                                        if (SupabaseConfig.isConfigured) {
                                          _openVendorRegistration();
                                        } else {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  const IndividualVendorRegistrationFlow(),
                                            ),
                                          );
                                        }
                                      },
                                      onSelectBusiness: () {
                                        if (SupabaseConfig.isConfigured) {
                                          _openVendorRegistration();
                                        } else {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  const BusinessVendorRegistrationFlow(),
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      );
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => CreateAccountDetailsScreen(
                            role: _roles[index].title,
                            onLogin: widget.onLogin,
                          ),
                        ),
                      );
                    }
                  },
                ),
              ),
            ),
            if (index < _roles.length - 1) const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.role, required this.onTap});

  final _AccountRole role;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: ValueKey('role-card-${role.title}'),
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 101),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFD8D8D8)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: Color(0xFFE9E1FC),
                  shape: BoxShape.circle,
                ),
                child: Icon(role.icon, color: AppColors.purple, size: 34),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      role.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.purple,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      role.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 15,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountRole {
  const _AccountRole({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}

class CreateAccountDetailsScreen extends StatefulWidget {
  const CreateAccountDetailsScreen({
    required this.role,
    required this.onLogin,
    super.key,
  });

  final String role;
  final VoidCallback onLogin;

  @override
  State<CreateAccountDetailsScreen> createState() =>
      _CreateAccountDetailsScreenState();
}

class _CreateAccountDetailsScreenState
    extends State<CreateAccountDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _createAccount() {
    if (!_formKey.currentState!.validate()) return;
    showAppNotice(context, 'Account creation is not connected yet.');
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          AuthHeader(onBack: () => Navigator.of(context).pop()),
          const SizedBox(height: 28),
          ScreenHeading(
            title: 'Create Account',
            subtitle: 'Create your ${widget.role} account to get started',
            centered: false,
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              children: [
                AppFormField(
                  controller: _nameController,
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  icon: Icons.person_outline,
                  validator: (value) =>
                      requiredFieldValidator(value, 'Enter your name'),
                ),
                const SizedBox(height: 18),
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
                  controller: _phoneController,
                  label: 'Phone Number',
                  hint: 'Enter your phone number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) =>
                      requiredFieldValidator(value, 'Enter your phone number'),
                ),
                const SizedBox(height: 18),
                AppFormField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Create a password',
                  icon: Icons.lock_outline,
                  obscureText: _obscurePassword,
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
                const SizedBox(height: 28),
                PrimaryButton(
                  label: 'Create Account',
                  onPressed: _createAccount,
                ),
                const SizedBox(height: 18),
                InlineLink(
                  prefix: 'Already have an account?',
                  label: 'Login',
                  onTap: widget.onLogin,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
