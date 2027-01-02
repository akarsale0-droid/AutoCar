import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/supabase/supabase_init.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final configured = supabaseClient != null;
    return Scaffold(
      appBar: AppBar(title: Text(_register ? 'إنشاء حساب' : 'تسجيل الدخول')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.directions_car_filled_rounded,
                        size: 54, color: Color(0xFFFF6B1A)),
                    const SizedBox(height: 12),
                    Text(
                      _register ? 'انضم إلى متجر السيارات' : 'مرحبًا بعودتك',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _register
                          ? 'أنشئ حسابًا لإدارة إعلاناتك بأمان.'
                          : 'سجّل الدخول للوصول إلى حسابك وصلاحياتك.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (!configured)
                      const Card(
                        color: Color(0xFFFFF3E8),
                        child: Padding(
                          padding: EdgeInsets.all(14),
                          child: Text(
                            'تسجيل الدخول يتطلب إعداد اتصال Supabase للتطبيق. وضع العرض التجريبي لا يمنح صلاحية مدير.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    if (_register) ...[
                      TextFormField(
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'الاسم الظاهر',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) => _register &&
                                (value == null || value.trim().isEmpty)
                            ? 'أدخل الاسم الظاهر'
                            : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'البريد الإلكتروني',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (!email.contains('@') || !email.contains('.')) {
                          return 'أدخل بريدًا إلكترونيًا صحيحًا';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'كلمة المرور',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                        ),
                      ),
                      validator: (value) => (value?.length ?? 0) < 8
                          ? 'كلمة المرور يجب ألا تقل عن 8 أحرف'
                          : null,
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: !configured || _busy ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: _busy
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_register ? 'إنشاء الحساب' : 'دخول'),
                      ),
                    ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() => _register = !_register),
                      child: Text(_register
                          ? 'لديك حساب؟ سجّل الدخول'
                          : 'مستخدم جديد؟ أنشئ حسابًا'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final client = supabaseClient;
    if (client == null) return;
    setState(() => _busy = true);
    try {
      if (_register) {
        final response = await client.auth.signUp(
          email: _email.text.trim(),
          password: _password.text,
          data: {'display_name': _name.text.trim()},
        );
        if (!mounted) return;
        if (response.session == null) {
          _message('تم إنشاء الحساب. أكّد بريدك الإلكتروني ثم سجّل الدخول.');
          setState(() => _register = false);
        } else {
          context.go('/profile');
        }
      } else {
        await client.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        if (mounted) context.go('/profile');
      }
    } catch (error) {
      if (mounted) _message('تعذّر إكمال العملية: ${_friendlyError(error)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString();
    if (message.contains('Invalid login credentials')) {
      return 'البريد أو كلمة المرور غير صحيحة.';
    }
    if (message.contains('User already registered')) {
      return 'هذا البريد مسجل مسبقًا. سجّل الدخول بدلًا من إنشاء حساب جديد.';
    }
    return message;
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
