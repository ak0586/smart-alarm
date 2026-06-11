import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_alarm/app/constants/app_strings.dart';
import 'package:smart_alarm/app/theme/app_colors.dart';
import 'package:smart_alarm/app/theme/app_spacing.dart';
import 'package:smart_alarm/app/theme/app_text_styles.dart';
import 'package:smart_alarm/core/utils/validators.dart';
import 'package:smart_alarm/core/widgets/app_button.dart';
import 'package:smart_alarm/core/widgets/app_overlays.dart';
import 'package:smart_alarm/core/widgets/app_text_field.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_provider.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_state.dart';
import 'package:smart_alarm/features/auth/presentation/widgets/auth_header.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(authNotifierProvider.notifier).register(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AuthLoading;

    ref.listen<AuthState>(authNotifierProvider, (_, state) {
      if (state is AuthError) showErrorSnackBar(context, state.message);
    });

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xl,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => context.pop(),
                    ).animate().fadeIn(duration: 300.ms),
                    const SizedBox(height: AppSpacing.md),
                    const AuthHeader(
                      headline: AppStrings.registerHeadline,
                      subtitle: AppStrings.registerSubtitle,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AppTextField(
                      label: AppStrings.emailLabel,
                      hint: AppStrings.emailHint,
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.email_outlined,
                      validator: Validators.email,
                      autofillHints: const [AutofillHints.newUsername],
                      onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                    ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: AppStrings.passwordLabel,
                      hint: AppStrings.passwordHint,
                      controller: _passwordCtrl,
                      focusNode: _passwordFocus,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                      prefixIcon: Icons.lock_outline_rounded,
                      validator: Validators.password,
                      autofillHints: const [AutofillHints.newPassword],
                      onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                    ).animate().fadeIn(duration: 400.ms, delay: 280.ms).slideY(begin: 0.1),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      label: AppStrings.confirmPasswordLabel,
                      hint: AppStrings.confirmPasswordHint,
                      controller: _confirmCtrl,
                      focusNode: _confirmFocus,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      prefixIcon: Icons.lock_outline_rounded,
                      validator: (v) => Validators.confirmPassword(v, _passwordCtrl.text),
                      autofillHints: const [AutofillHints.newPassword],
                      onFieldSubmitted: (_) => _submit(),
                    ).animate().fadeIn(duration: 400.ms, delay: 360.ms).slideY(begin: 0.1),
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: AppStrings.signUp,
                      onPressed: isLoading ? null : _submit,
                      isLoading: isLoading,
                      icon: Icons.person_add_rounded,
                    ).animate().fadeIn(duration: 400.ms, delay: 420.ms).slideY(begin: 0.1),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: Colors.white10)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          child: Text(
                            AppStrings.orContinueWith,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: Colors.white10)),
                      ],
                    ).animate().fadeIn(duration: 400.ms, delay: 440.ms),
                    const SizedBox(height: AppSpacing.md),
                    AppOutlinedButton(
                      label: AppStrings.googleSignUp,
                      iconWidget: Image.asset(
                        'assets/images/google_logo.png',
                        width: 20,
                        height: 20,
                      ),
                      onPressed: isLoading
                          ? null
                          : () async {
                              try {
                                await ref.read(authNotifierProvider.notifier).signInWithGoogle();
                              } catch (_) {}
                            },
                    ).animate().fadeIn(duration: 400.ms, delay: 460.ms).slideY(begin: 0.1),
                    const SizedBox(height: AppSpacing.lg),
                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: AppStrings.alreadyHaveAccount,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                          children: [
                            WidgetSpan(
                              child: GestureDetector(
                                onTap: () => context.pop(),
                                child: Text(
                                  AppStrings.backToLogin,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 490.ms),
                  ],
                ),
              ),
            ),
          ),
          if (isLoading) const LoadingOverlay(),
        ],
      ),
    );
  }
}
