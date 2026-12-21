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
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x400F766E),
                            blurRadius: 20,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.account_balance_outlined,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'منظومة التفتيش الضريبي',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'تطبيق المفتش الميداني',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: cardDecoration(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'تسجيل الدخول',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'استخدم الحساب الذي أنشأته لك الإدارة.',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 18),
                        _emailField(),
                        const SizedBox(height: 14),
                        _passwordField(),
                        if (widget.controller.message != null) ...[
                          const SizedBox(height: 14),
                          InfoBanner(
                            key: const Key('server-error'),
                            text: widget.controller.message!,
                            color: AppColors.danger,
                            icon: Icons.error_outline,
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: widget.controller.busy ? null : _submit,
                          child: widget.controller.busy
                              ? const ButtonSpinner()
                              : const Text('دخول'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _emailField() => TextFormField(
    controller: _email,
    textDirection: TextDirection.ltr,
    keyboardType: TextInputType.emailAddress,
    autofillHints: const [AutofillHints.username, AutofillHints.email],
    decoration: const InputDecoration(
      labelText: 'البريد الإلكتروني',
      prefixIcon: Icon(Icons.alternate_email),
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
    autofillHints: const [AutofillHints.password],
    onFieldSubmitted: (_) => widget.controller.busy ? null : _submit(),
    decoration: InputDecoration(
      labelText: 'كلمة المرور',
      prefixIcon: const Icon(Icons.lock_outline),
      suffixIcon: IconButton(
        tooltip: _obscure ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
      ),
    ),
    validator: (value) =>
        value == null || value.isEmpty ? 'أدخل كلمة المرور' : null,
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.controller.login(_email.text.trim(), _password.text);
  }
}
