import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/state_views.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.controller});
  final AuthController controller;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          // Tablets and landscape phones: brand on one side, form on the other.
          if (box.maxWidth >= AppBreakpoints.tablet &&
              box.maxWidth > box.maxHeight * 0.9) {
            return Row(
              children: [
                const Expanded(
                  child: ColoredBox(
                    color: AppColors.secondary,
                    child: SafeArea(child: Center(child: _Brand())),
                  ),
                ),
                Expanded(
                  child: SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: _form(),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          return SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    MediaQuery.paddingOf(context).top + AppSpacing.xxl,
                    AppSpacing.xl,
                    64,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  child: const _Brand(),
                ),
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: _form(),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _form() => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: cardDecoration().copyWith(boxShadow: AppShadows.floating),
    child: AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('تسجيل الدخول', style: AppTypography.titleLarge),
            const Text(
              'استخدم الحساب الذي أنشأته لك الإدارة.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpacing.lg),
            _emailField(),
            const SizedBox(height: AppSpacing.sm),
            _passwordField(),
            AnimatedSize(
              duration: AppMotion.of(context, AppMotion.normal),
              curve: AppMotion.curve,
              child: widget.controller.message == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: InfoBanner(
                        key: const Key('server-error'),
                        text: widget.controller.message!,
                        color: AppColors.danger,
                        icon: Icons.error_outline_rounded,
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: widget.controller.busy ? null : _submit,
              child: widget.controller.busy
                  ? const ButtonSpinner()
                  : const Text('دخول'),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _emailField() => TextFormField(
    controller: _email,
    textDirection: TextDirection.ltr,
    keyboardType: TextInputType.emailAddress,
    textInputAction: TextInputAction.next,
    autocorrect: false,
    autofillHints: const [AutofillHints.username, AutofillHints.email],
    decoration: const InputDecoration(
      labelText: 'البريد الإلكتروني',
      prefixIcon: Icon(Icons.alternate_email_rounded),
    ),
    validator: (value) {
      final v = value?.trim() ?? '';
      if (v.isEmpty) return 'أدخل البريد الإلكتروني';
      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)) {
        return 'أدخل بريدًا إلكترونيًا صحيحًا';
      }
      return null;
    },
  );

  Widget _passwordField() => TextFormField(
    controller: _password,
    textDirection: TextDirection.ltr,
    obscureText: _obscure,
    textInputAction: TextInputAction.done,
    autofillHints: const [AutofillHints.password],
    onFieldSubmitted: (_) => widget.controller.busy ? null : _submit(),
    decoration: InputDecoration(
      labelText: 'كلمة المرور',
      prefixIcon: const Icon(Icons.lock_outline_rounded),
      suffixIcon: IconButton(
        tooltip: _obscure ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        ),
      ),
    ),
    validator: (value) =>
        value == null || value.isEmpty ? 'أدخل كلمة المرور' : null,
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await widget.controller.login(_email.text.trim(), _password.text);
  }
}

/// Emblem, product name and authority on the dark background.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: const Icon(
          Icons.account_balance_outlined,
          color: AppColors.accent,
          size: 32,
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      Text(
        'منظومة التفتيش الضريبي',
        textAlign: TextAlign.center,
        style: AppTypography.headline.copyWith(color: Colors.white),
      ),
      const SizedBox(height: AppSpacing.xxs),
      Text(
        'مصلحة الضرائب · تطبيق المفتش الميداني',
        textAlign: TextAlign.center,
        style: AppTypography.body.copyWith(color: AppColors.onDarkMuted),
      ),
    ],
  );
}
