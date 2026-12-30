import 'package:material_ui/material_ui.dart';

import '../controllers/auth_controller.dart';
import 'theme.dart';
import 'widgets/app_button.dart';
import 'widgets/app_text_field.dart';
import 'widgets/brand.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, required this.controller});

  final AuthController controller;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.controller.busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.controller.changePassword(_current.text, _new.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = widget.controller;
    return Scaffold(
      appBar: AppBar(title: const Text('تغيير كلمة المرور')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _form,
                child: AutofillGroup(
                  onDisposeAction: AutofillContextAction.cancel,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: AppEmblem()),
                      const SizedBox(height: AppSpacing.lg),
                      const Text(
                        'غيّر كلمة المرور المؤقتة للمتابعة إلى المهام والمحاضر.',
                        style: AppTypography.body,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        controller: _current,
                        label: 'كلمة المرور الحالية',
                        autofillHints: const [AutofillHints.password],
                        textInputAction: TextInputAction.next,
                        ltr: true,
                        obscure: true,
                        validator: (value) => value == null || value.isEmpty
                            ? 'أدخل كلمة المرور الحالية.'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _new,
                        label: 'كلمة المرور الجديدة',
                        autofillHints: const [AutofillHints.newPassword],
                        textInputAction: TextInputAction.next,
                        ltr: true,
                        obscure: true,
                        validator: (value) {
                          if (value == null || value.runes.length < 8) {
                            return 'استخدم 8 أحرف على الأقل.';
                          }
                          if (value == _current.text) {
                            return 'اختر كلمة مرور مختلفة عن الحالية.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: _confirmation,
                        label: 'تأكيد كلمة المرور الجديدة',
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        ltr: true,
                        obscure: true,
                        validator: (value) => value != _new.text
                            ? 'كلمتا المرور غير متطابقتين.'
                            : null,
                      ),
                      if (auth.message case final message?) ...[
                        const SizedBox(height: AppSpacing.md),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            message,
                            style: AppTypography.body.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(
                        label: 'حفظ كلمة المرور',
                        loading: auth.busy,
                        onPressed: _submit,
                      ),
                      TextButton(
                        onPressed: auth.busy ? null : auth.logout,
                        child: const Text('تسجيل الخروج'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
