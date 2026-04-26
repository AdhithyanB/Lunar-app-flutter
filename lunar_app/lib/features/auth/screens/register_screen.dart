// lib/features/auth/screens/register_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../../../core/theme/app_theme.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final String uid;
  final String phone;

  const RegisterScreen({
    super.key,
    required this.uid,
    required this.phone,
  });

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _nameCtrl    = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl    = TextEditingController();
  final _pinCtrl     = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-fill phone from what OTP screen passed
    _phoneCtrl.text = widget.phone
        .replaceAll('+91', '')
        .replaceAll('+971', '')
        .replaceAll('+1', '')
        .replaceAll('+44', '')
        .replaceAll('+65', '')
        .replaceAll('+', '')
        .trim();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    // Double check uid
    if (widget.uid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Session expired. Please login again.'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ));
      context.go('/login');
      return;
    }

    final saved = await ref.read(authNotifierProvider.notifier).saveUserProfile(
      uid:     widget.uid,
      name:    _nameCtrl.text.trim(),
      email:   _emailCtrl.text.trim(),
      phone:   _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      city:    _cityCtrl.text.trim(),
      pincode: _pinCtrl.text.trim(),
    );

    if (!mounted) return;
    if (saved) context.go('/home');
  }

  Widget _field({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType type = TextInputType.text,
    List<TextInputFormatter>? formatters,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 13)),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          inputFormatters: formatters,
          maxLines: maxLines,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration:
              InputDecoration(hintText: hint, prefixIcon: Icon(icon)),
          validator: validator ??
              (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);

    ref.listen<AuthState>(authNotifierProvider, (_, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.error!),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ));
        ref.read(authNotifierProvider.notifier).clearError();
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Complete Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                Text('One Last Step',
                    style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 6),
                Text('Complete your profile to start shopping.',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 28),

                _field(
                  ctrl: _nameCtrl,
                  label: 'Full Name',
                  hint: 'Arjun Sharma',
                  icon: Icons.person_outline,
                ),
                _field(
                  ctrl: _emailCtrl,
                  label: 'Email Address',
                  hint: 'arjun@email.com',
                  icon: Icons.email_outlined,
                  type: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Required';
                    if (!v.contains('@') || !v.contains('.')) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                _field(
                  ctrl: _phoneCtrl,
                  label: 'Phone Number',
                  hint: '9876543210',
                  icon: Icons.phone_outlined,
                  type: TextInputType.phone,
                  formatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (v.length < 10) return 'Enter 10-digit number';
                    return null;
                  },
                ),
                _field(
                  ctrl: _addressCtrl,
                  label: 'Delivery Address',
                  hint: 'Street, area, landmark',
                  icon: Icons.home_outlined,
                  maxLines: 2,
                ),
                _field(
                  ctrl: _cityCtrl,
                  label: 'City',
                  hint: 'Chennai',
                  icon: Icons.location_city_outlined,
                ),
                _field(
                  ctrl: _pinCtrl,
                  label: 'PIN Code',
                  hint: '600001',
                  icon: Icons.pin_drop_outlined,
                  type: TextInputType.number,
                  formatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (v.length != 6) return 'PIN must be 6 digits';
                    return null;
                  },
                ),

                ElevatedButton(
                  onPressed: authState.isLoading ? null : _submit,
                  child: authState.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation(AppColors.bgDark),
                          ))
                      : const Text('CREATE MY ACCOUNT'),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
