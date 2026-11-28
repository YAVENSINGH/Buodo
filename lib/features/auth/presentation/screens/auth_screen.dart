import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/layout/responsive_breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_pill_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toast_overlay.dart';
import '../controllers/auth_controller.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isSignup = false;
  bool _obscurePassword = true;
  bool _isLoading = false;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    final auth = ref.read(authControllerProvider.notifier);
    final toast = ref.read(toastProvider.notifier);

    if (_isSignup && _passwordController.text != _confirmController.text) {
      toast.show('Passwords do not match');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final err = _isSignup
          ? await auth.signup(
              name: _nameController.text,
              email: _emailController.text,
              password: _passwordController.text,
            )
          : await auth.login(
              email: _emailController.text,
              password: _passwordController.text,
            );

      if (!mounted) return;
      if (err != null) {
        toast.show(err);
      } else {
        toast.show(_isSignup ? 'Welcome to BUØDO' : 'Welcome back');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleLogin() async {
    if (_isLoading) return;
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);
    try {
      final err =
          await ref.read(authControllerProvider.notifier).signInWithGoogle();
      if (!mounted) return;
      if (err == null) {
        ref.read(toastProvider.notifier).show('Signed in with Google');
      } else if (err != 'cancelled') {
        ref.read(toastProvider.notifier).show(err);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _guestLogin() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authControllerProvider.notifier).continueAsGuest();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _toggleMode(bool signup) {
    if (_isSignup == signup || _isLoading) return;
    setState(() {
      _isSignup = signup;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: ResponsiveBreakpoints.mobileMaxWidth,
            ),
            color: colors.bgPrimary,
            child: Stack(
              children: [
                Positioned.fill(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Brand header
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                decoration: const BoxDecoration(
                                  color: AppColors.splashBg,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: const Text(
                                  'Ø',
                                  style: TextStyle(
                                    fontSize: 38,
                                    fontWeight: FontWeight.w300,
                                    color: AppColors.splashBrandText,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'BUØDO',
                                style: AppTypography.splashBrand.copyWith(
                                  fontSize: 28,
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _isSignup
                                    ? 'Create your private wellness space'
                                    : 'Quiet space for your thoughts & care',
                                textAlign: TextAlign.center,
                                style: AppTypography.bodyMuted,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Auth card
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: colors.surfaceCard,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: colors.borderLine),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Login / Signup Pill Switcher
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: colors.surfaceCardSecondary,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: colors.borderLine),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _ModeTab(
                                        label: 'Log in',
                                        selected: !_isSignup,
                                        onTap: () => _toggleMode(false),
                                      ),
                                    ),
                                    Expanded(
                                      child: _ModeTab(
                                        label: 'Sign up',
                                        selected: _isSignup,
                                        onTap: () => _toggleMode(true),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),

                              if (_isSignup) ...[
                                const Text('NAME', style: AppTypography.label),
                                const SizedBox(height: 8),
                                AppTextField(
                                  controller: _nameController,
                                  hintText: 'How should we call you?',
                                  textInputAction: TextInputAction.next,
                                  prefixIcon: Icon(
                                    Icons.person_outline_rounded,
                                    color: colors.textMuted,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],

                              const Text('EMAIL', style: AppTypography.label),
                              const SizedBox(height: 8),
                              AppTextField(
                                controller: _emailController,
                                hintText: 'you@example.com',
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                prefixIcon: Icon(
                                  Icons.mail_outline_rounded,
                                  color: colors.textMuted,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: 16),

                              const Text('PASSWORD', style: AppTypography.label),
                              const SizedBox(height: 8),
                              AppTextField(
                                controller: _passwordController,
                                hintText: 'At least 6 characters',
                                obscureText: _obscurePassword,
                                textInputAction: _isSignup
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                                onSubmitted: _isSignup ? null : (_) => _submit(),
                                prefixIcon: Icon(
                                  Icons.lock_outline_rounded,
                                  color: colors.textMuted,
                                  size: 20,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: colors.textMuted,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),

                              if (_isSignup) ...[
                                const SizedBox(height: 16),
                                const Text(
                                  'CONFIRM PASSWORD',
                                  style: AppTypography.label,
                                ),
                                const SizedBox(height: 8),
                                AppTextField(
                                  controller: _confirmController,
                                  hintText: 'Re-enter password',
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _submit(),
                                  prefixIcon: Icon(
                                    Icons.lock_outline_rounded,
                                    color: colors.textMuted,
                                    size: 20,
                                  ),
                                ),
                              ],

                              const SizedBox(height: 24),
                              AppPillButton(
                                label: _isLoading
                                    ? 'Please wait...'
                                    : (_isSignup ? 'Create account' : 'Log in'),
                                isFullWidth: true,
                                customBackgroundColor: AppColors.accentEchoes,
                                onPressed: _isLoading ? null : _submit,
                              ),
                              const SizedBox(height: 14),

                              // Divider
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: colors.borderLine,
                                      height: 1,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      'or',
                                      style: AppTypography.caption,
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: colors.borderLine,
                                      height: 1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // Continue with Google
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: _isLoading ? null : _googleLogin,
                                  borderRadius: BorderRadius.circular(999),
                                  child: Ink(
                                    height: 52,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceCardSecondary,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: colors.borderLine,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const _GoogleBadge(),
                                        const SizedBox(width: 10),
                                        Text(
                                          'Continue with Google',
                                          style: AppTypography.pillSmallText
                                              .copyWith(
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Switch mode prompt
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isSignup
                                  ? 'Already have an account? '
                                  : "Don't have an account? ",
                              style: AppTypography.bodySmall.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _toggleMode(!_isSignup),
                              child: Text(
                                _isSignup ? 'Log in' : 'Sign up',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.accentEchoes,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Continue anonymously option
                        AppPillButton(
                          label: 'Continue as guest',
                          variant: AppPillButtonVariant.ghost,
                          isFullWidth: true,
                          isSmall: true,
                          onPressed: _isLoading ? null : _guestLogin,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Journal entries & check-ins stay private on your device.',
                          textAlign: TextAlign.center,
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ),

                // Toast overlay for validation feedback
                const AppToastOverlay(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.buodoColors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.activeNavBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.pillSmallText.copyWith(
            color: selected ? colors.textPrimary : colors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _GoogleBadge extends StatelessWidget {
  const _GoogleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const Text(
        'G',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A73E8),
        ),
      ),
    );
  }
}
