import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';
import '../../routes/app_routes.dart';

class LoginPage extends StatefulWidget { const LoginPage({super.key}); @override State<LoginPage> createState() => _LoginPageState(); }
class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController(); final password = TextEditingController();
  @override void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => AuthForm(title: 'مرحباً بعودتك', subtitle: 'سجّل الدخول لإدارة الأقسام', email: email, password: password,
    buttonText: 'تسجيل الدخول', onSubmit: () => Get.find<AuthController>().login(email.text.trim(), password.text),
    footer: TextButton(onPressed: () => Get.toNamed(AppRoutes.register), child: const Text('ليس لديك حساب؟ أنشئ حساباً')));
}
class RegisterPage extends StatefulWidget { const RegisterPage({super.key}); @override State<RegisterPage> createState() => _RegisterPageState(); }
class _RegisterPageState extends State<RegisterPage> {
  final email = TextEditingController(); final password = TextEditingController();
  @override void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => AuthForm(title: 'إنشاء حساب', subtitle: 'ابدأ بإدارة أقسامك بسهولة', email: email, password: password,
    buttonText: 'إنشاء الحساب', onSubmit: () => Get.find<AuthController>().register(email.text.trim(), password.text),
    footer: TextButton(onPressed: () => Get.offNamed(AppRoutes.login), child: const Text('لديك حساب بالفعل؟ تسجيل الدخول')));
}

class AuthForm extends StatelessWidget {
  const AuthForm({super.key, required this.title, required this.subtitle, required this.email, required this.password, required this.buttonText, required this.onSubmit, required this.footer});
  final String title, subtitle, buttonText; final TextEditingController email, password; final VoidCallback onSubmit; final Widget footer;
  @override Widget build(BuildContext context) => Scaffold(body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 430), child: Card(elevation: 3, child: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const Icon(Icons.category_rounded, size: 54, color: Color(0xff3457D5)), const SizedBox(height: 18), Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)), const SizedBox(height: 8), Text(subtitle, textAlign: TextAlign.center), const SizedBox(height: 28),
    TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email_outlined))), const SizedBox(height: 14),
    TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور', prefixIcon: Icon(Icons.lock_outline))), const SizedBox(height: 18),
    Obx(() { final c = Get.find<AuthController>(); return Column(children: [if (c.error.value.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(c.error.value, style: const TextStyle(color: Colors.red))), SizedBox(width: double.infinity, child: FilledButton(onPressed: c.loading.value ? null : onSubmit, child: c.loading.value ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(buttonText)))]); }),
    const SizedBox(height: 12), footer
  ])))))));
}
