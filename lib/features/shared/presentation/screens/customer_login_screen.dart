  // lib/features/shared/presentation/screens/customer_login_screen.dart

  import 'package:flutter/material.dart';
  import 'package:go_router/go_router.dart';
  import 'package:myapp/features/shared/presentation/providers/auth_provider.dart';
  import 'package:provider/provider.dart';
  import '../../../../../../../core/constants/app_colors.dart';
  import '../../../../../../../core/constants/app_routes.dart';

  class CustomerLoginScreen extends StatefulWidget {
    const CustomerLoginScreen({super.key});

    @override
    State<CustomerLoginScreen> createState() => _CustomerLoginScreenState();
  }

  class _CustomerLoginScreenState extends State<CustomerLoginScreen> {
    final _formKey = GlobalKey<FormState>();
    final _emailCtrl = TextEditingController();
    final _passCtrl = TextEditingController();
    bool _obscure = true;

    @override
    void dispose() {
      _emailCtrl.dispose();
      _passCtrl.dispose();
      super.dispose();
    }

    Future<void> _login() async {
      if (!_formKey.currentState!.validate()) return;
      FocusScope.of(context).unfocus();
      final auth = context.read<AuthProvider>();
      await auth.customerLogin(_emailCtrl.text.trim(), _passCtrl.text.trim());
      if (!mounted) return;

      switch (auth.status) {
        case AuthStatus.customerAuthenticated:
          context.go(AppRoutes.customerHome);
          break;
        case AuthStatus.error:
          _showSnack(auth.errorMessage ?? 'Login fail hui', AppColors.error);
          break;
        default:
          break;
      }
    }

    void _showSnack(String msg, Color color) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ));
    }

    @override
    Widget build(BuildContext context) {
      final auth = context.watch<AuthProvider>();
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.black),
            onPressed: () => context.pop(),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: AppColors.primary, size: 30),
                  ),
                  const SizedBox(height: 20),
                  const Text('Khush Amdeed!',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black)),
                  const SizedBox(height: 6),
                  const Text('Apne account mein login karo',
                      style: TextStyle(fontSize: 14, color: AppColors.grey600)),
                  const SizedBox(height: 32),
                  _label('Email Address'),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'aap@example.com',
                      prefixIcon: Icon(Icons.email_outlined, color: AppColors.grey400),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email daalo';
                      if (!v.contains('@') || !v.contains('.')) {
                        return 'Valid email daalo';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _label('Password'),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _login(),
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      prefixIcon:
                          const Icon(Icons.lock_outline, color: AppColors.grey400),
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.grey400),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password daalo';
                      if (v.length < 6) return 'Kam se kam 6 characters';
                      return null;
                    },
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        // TODO: Forgot password screen
                      },
                      child: const Text('Password bhool gaye?',
                          style: TextStyle(color: AppColors.primary)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: auth.isLoading ? null : _login,
                      child: auth.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5))
                          : const Text('Login Karo',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // ✅ const fix
                  const Row(
                    children: [
                      Expanded(child: Divider(color: AppColors.grey400)),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('ya',
                            style: TextStyle(
                                color: AppColors.grey600, fontSize: 13)),
                      ),
                      Expanded(child: Divider(color: AppColors.grey400)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Account nahi hai? ',
                          style: TextStyle(color: AppColors.grey600)),
                      GestureDetector(
                        onTap: () => context.push(AppRoutes.customerRegister),
                        child: const Text('Register Karo',
                            style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget _label(String t) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(t,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black)),
        );
  }
