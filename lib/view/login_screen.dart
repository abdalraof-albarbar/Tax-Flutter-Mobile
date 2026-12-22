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
                    color: AppColors.primary,
                    child: SafeArea(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.xl),
                          child: _Brand(),
                        ),
                      ),
                    ),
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
          // Phones: the brand on blue, the form on a white sheet that fills
          // the rest of the screen.
          return ColoredBox(
            color: AppColors.primary,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      MediaQuery.paddingOf(context).top + AppSpacing.xxl,
                      AppSpacing.xl,
                      AppSpacing.xxl,
                    ),
                    child: const _Brand(),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.sheet,
                    ),
                    child: SafeArea(
                      top: false,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: _form(),
                        ),
                      ),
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

  Widget _form() => AutofillGroup(
    child: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('تسجيل الدخول', style: AppTypography.headline),
          const Text(
            'استخدم الحساب الذي أنشأته لك الإدارة.',
            style: AppTypography.bodyMuted,
          ),
          const SizedBox(height: AppSpacing.xl),
          _emailField(),
          const SizedBox(height: AppSpacing.md),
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
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: widget.controller.busy ? null : _submit,
            child: widget.controller.busy
                ? const ButtonSpinner()
                : const Text('دخول'),
          ),
        ],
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

/// Emblem, product name and authority on the blue background.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppEmblem(),
      const SizedBox(height: AppSpacing.lg),
      Text(
        'منظومة التفتيش الضريبي',
        style: AppTypography.headline.copyWith(
          color: Colors.white,
          fontSize: 28,
        ),
      ),
      const SizedBox(height: AppSpacing.xxs),
      Text(
        'مصلحة الضرائب · تطبيق المفتش الميداني',
        style: AppTypography.body.copyWith(color: AppColors.onDarkMuted),
      ),
    ],
  );
}
