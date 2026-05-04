// lib/features/shared/presentation/screens/restaurant_register_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myapp/features/shared/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import '../../../../../../../core/constants/app_colors.dart';
import '../../../../../../../core/constants/app_routes.dart';

class RestaurantRegisterScreen extends StatefulWidget {
  const RestaurantRegisterScreen({super.key});

  @override
  State<RestaurantRegisterScreen> createState() =>
      _RestaurantRegisterScreenState();
}

class _RestaurantRegisterScreenState extends State<RestaurantRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ownerNameCtrl = TextEditingController();
  final _restNameCtrl = TextEditingController();
  final _cnicCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  String _city = 'Islamabad';
  String _cuisine = 'Pakistani / Desi';

  final _cities = [
    'Islamabad', 'Lahore', 'Karachi', 'Peshawar',
    'Quetta', 'Multan', 'Rawalpindi', 'Faisalabad',
  ];
  final _cuisines = [
    'Pakistani / Desi', 'Fast Food', 'Chinese', 'BBQ',
    'Burgers', 'Pizza', 'Biryani', 'Sweets / Desserts', 'Other',
  ];

  @override
  void dispose() {
    _ownerNameCtrl.dispose();
    _restNameCtrl.dispose();
    _cnicCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    await auth.restaurantRegister(
      ownerName: _ownerNameCtrl.text.trim(),
      restaurantName: _restNameCtrl.text.trim(),
      cnic: _cnicCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city: _city,
      cuisineType: _cuisine,
    );
    if (!mounted) return;
    if (auth.status == AuthStatus.pendingApproval) {
      context.go(AppRoutes.pendingApproval);
    } else if (auth.status == AuthStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(auth.errorMessage ?? 'Error'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ));
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.black)),
      );

  Widget _drop(String val, List<String> items, ValueChanged<String?> fn) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.grey100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: val,
            isExpanded: true,
            icon: const Icon(Icons.expand_more, color: AppColors.grey400),
            items:
                items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
            onChanged: fn,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text('Restaurant Register',
            style: TextStyle(
                color: AppColors.black,
                fontSize: 18,
                fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ withOpacity fix + const fix
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.warningLight,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.3),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: AppColors.warning, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Register ke baad admin review karega.\nApproval mein 24 ghante lag sakte hain.',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.warning,
                              height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _label('Owner Ka Naam'),
                TextFormField(
                  controller: _ownerNameCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Muhammad Ali',
                    prefixIcon:
                        Icon(Icons.person_outline, color: AppColors.grey400),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Owner naam daalo' : null,
                ),
                const SizedBox(height: 16),
                _label('Restaurant Ka Naam'),
                TextFormField(
                  controller: _restNameCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Karachi Biryani House',
                    prefixIcon:
                        Icon(Icons.store_outlined, color: AppColors.grey400),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Restaurant naam daalo' : null,
                ),
                const SizedBox(height: 16),
                _label('CNIC Number'),
                TextFormField(
                  controller: _cnicCtrl,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: '42201-1234567-1',
                    prefixIcon:
                        Icon(Icons.credit_card_outlined, color: AppColors.grey400),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'CNIC daalo';
                    final clean = v.replaceAll('-', '');
                    if (clean.length != 13) {
                      return 'Valid CNIC daalo (13 digits)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _label('Business Email'),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'restaurant@example.com',
                    prefixIcon:
                        Icon(Icons.email_outlined, color: AppColors.grey400),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email daalo';
                    if (!v.contains('@')) return 'Valid email daalo';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _label('Phone Number'),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: '03001234567',
                    prefixIcon:
                        Icon(Icons.phone_outlined, color: AppColors.grey400),
                  ),
                  validator: (v) =>
                      v == null || v.length < 10 ? 'Valid number daalo' : null,
                ),
                const SizedBox(height: 16),
                _label('Restaurant Address'),
                TextFormField(
                  controller: _addressCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Shop No. 5, Jinnah Super...',
                    prefixIcon:
                        Icon(Icons.location_on_outlined, color: AppColors.grey400),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Address daalo' : null,
                ),
                const SizedBox(height: 16),
                _label('City'),
                _drop(_city, _cities, (v) => setState(() => _city = v!)),
                const SizedBox(height: 16),
                _label('Cuisine Type'),
                _drop(_cuisine, _cuisines, (v) => setState(() => _cuisine = v!)),
                const SizedBox(height: 16),
                _label('Password'),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _register(),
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
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: auth.isLoading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sellerGreen,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: auth.isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2.5))
                        : const Text('Register Karo',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
