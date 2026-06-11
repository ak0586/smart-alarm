import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_alarm/app/constants/app_strings.dart';
import 'package:smart_alarm/app/theme/app_colors.dart';
import 'package:smart_alarm/app/theme/app_spacing.dart';
import 'package:smart_alarm/core/utils/validators.dart';
import 'package:smart_alarm/core/widgets/app_button.dart';
import 'package:smart_alarm/core/widgets/app_overlays.dart';
import 'package:smart_alarm/core/widgets/app_text_field.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_provider.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_state.dart';
import 'package:smart_alarm/features/auth/presentation/widgets/auth_header.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(authNotifierProvider.notifier).resetPassword(_emailCtrl.text);
    if (mounted) {
      setState(() => _sent = true);
      showSuccessSnackBar(context, AppStrings.resetEmailSent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState is AuthLoading;

    ref.listen<AuthState>(authNotifierProvider, (_, state) {
      if (state is AuthError) showErrorSnackBar(context, state.message);
    });

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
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
                      headline: AppStrings.forgotHeadline,
                      subtitle: AppStrings.forgotSubtitle,
                      showLogo: false,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    if (!_sent) ...[
                      AppTextField(
                        label: AppStrings.emailLabel,
                        hint: AppStrings.emailHint,
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        prefixIcon: Icons.email_outlined,
                        validator: Validators.email,
                        autofillHints: const [AutofillHints.email],
                        onFieldSubmitted: (_) => _submit(),
                      ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1),
                      const SizedBox(height: AppSpacing.xl),
                      AppPrimaryButton(
                        label: AppStrings.sendResetLink,
                        onPressed: isLoading ? null : _submit,
                        isLoading: isLoading,
                        icon: Icons.send_rounded,
                      ).animate().fadeIn(duration: 400.ms, delay: 280.ms),
                    ] else ...[
                      _SentConfirmation()
                          .animate()
                          .scale(begin: const Offset(0.8, 0.8), duration: 500.ms, curve: Curves.elasticOut)
                          .fadeIn(duration: 300.ms),
                      const SizedBox(height: AppSpacing.xl),
                      AppPrimaryButton(
                        label: AppStrings.backToSignIn,
                        onPressed: () => context.go('/auth/login'),
                        icon: Icons.login_rounded,
                      ),
                    ],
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

class _SentConfirmation extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mark_email_read_rounded,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.resetEmailSent,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
