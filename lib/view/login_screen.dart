import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import 'theme.dart';
import 'widgets/app_button.dart';
import 'widgets/app_text_field.dart';
import 'widgets/brand.dart';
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
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, box) {
        // Tablets and landscape phones: brand on one side, form on the other.
        final sideBySide =
            box.maxWidth >= AppBreakpoints.tablet &&
            box.maxWidth > box.maxHeight * 0.9;
        return sideBySide ? _wide() : _phone();
      },
    ),
  );

  Widget _phone() => BrandPage(
    header: const Padding(
      padding: EdgeInsets.only(top: AppSpacing.xxl, bottom: AppSpacing.md),
      child: _Brand(),
    ),
    card: AppCard(padding: const EdgeInsets.all(AppSpacing.lg), child: _form()),
    children: const [
      Text(
        'الدخول مخصص لمفتشي مصلحة الضرائب',
        textAlign: TextAlign.center,
        style: AppTypography.caption,
      ),
    ],
  );

  Widget _wide() => AnnotatedRegion(
    value: AppSystemBars.onBrand,
    child: Row(
      children: [
        const Expanded(
          child: BrandSurface(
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
          const SizedBox(height: AppSpacing.lg),
          _emailField(),
          const SizedBox(height: AppSpacing.md),
          _passwordField(),
          AnimatedSize(
            duration: AppMotion.of(context, AppMotion.normal),
            curve: AppMotion.curve,
            child: widget.controller.message == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: InfoBanner(
                      key: const Key('server-error'),
                      text: widget.controller.message!,
                      color: AppColors.danger,
                      icon: Icons.error_outline_rounded,
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'دخول',
            loading: widget.controller.busy,
            onPressed: _submit,
          ),
        ],
      ),
    ),
  );

  Widget _emailField() => AppTextField(
    controller: _email,
    label: 'البريد الإلكتروني',
    icon: Icons.alternate_email_rounded,
    ltr: true,
    keyboardType: TextInputType.emailAddress,
    textInputAction: TextInputAction.next,
    autofillHints: const [AutofillHints.username, AutofillHints.email],
    validator: (value) {
      final v = value?.trim() ?? '';
      if (v.isEmpty) return 'أدخل البريد الإلكتروني';
      if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)) {
        return 'أدخل بريدًا إلكترونيًا صحيحًا';
      }
      return null;
    },
  );

  Widget _passwordField() => AppTextField(
    controller: _password,
    label: 'كلمة المرور',
    icon: Icons.lock_outline_rounded,
    ltr: true,
    obscure: _obscure,
    textInputAction: TextInputAction.done,
    autofillHints: const [AutofillHints.password],
    onSubmitted: (_) => widget.controller.busy ? null : _submit(),
    suffix: IconButton(
      tooltip: _obscure ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
      onPressed: () => setState(() => _obscure = !_obscure),
      icon: Icon(
        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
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

/// Emblem, product name and authority on the navy surface.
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
        style: AppTypography.display.copyWith(color: Colors.white),
      ),
      const SizedBox(height: AppSpacing.xxs),
      Text(
        'مصلحة الضرائب · تطبيق المفتش الميداني',
        style: AppTypography.body.copyWith(color: AppColors.onDarkMuted),
      ),
    ],
  );
}
