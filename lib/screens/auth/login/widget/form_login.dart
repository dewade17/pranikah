import 'package:flutter/material.dart';
import 'package:pranikah/constraints/colors.dart';
import 'package:pranikah/provider/auth_provider.dart';
import 'package:pranikah/shared/widget/app_button.dart';
import 'package:pranikah/shared/widget/app_text_field.dart';
import 'package:provider/provider.dart';

class FormLogin extends StatefulWidget {
  const FormLogin({super.key});

  @override
  State<FormLogin> createState() => _FormLoginState();
}

class _FormLoginState extends State<FormLogin> {
  final _formKey = GlobalKey<FormState>();
  final _emailC = TextEditingController();
  final _passC = TextEditingController();

  @override
  void dispose() {
    _emailC.dispose();
    _passC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // Validasi form lebih dulu
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final email = _emailC.text.trim();
    final password = _passC.text;

    final ok = await auth.login(email, password);

    if (!mounted) return;

    if (ok) {
      // (opsional) jika kamu punya pengecekan role:
      // final isUser = await auth.isUser();
      // if (isUser) { ... }

      // Ganti rute sesuai kebutuhanmu
      Navigator.of(context).pushReplacementNamed('/home-screen');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login gagal. Periksa email/kata sandi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          AppTextField(
            width: 348,
            borderRadius: 5,
            isRequired: true,
            borderColor: AppColors.primerpink,
            label: "Email",
            controller: _emailC,
            // validasi sederhana
            validator: (v) {
              final s = (v ?? '').trim();
              if (s.isEmpty) return 'Email wajib diisi';
              final ok = RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(s);
              if (!ok) return 'Format email tidak valid';
              return null;
            },
          ),
          const SizedBox(height: 20),
          AppTextField(
            borderColor: AppColors.primaryColor,
            width: 348,
            borderRadius: 5,
            isPassword: true,
            isRequired: true,
            label: "Password",
            controller: _passC,
            validator: (v) {
              final s = v ?? '';
              if (s.isEmpty) return 'Password wajib diisi';
              if (s.length < 6) return 'Minimal 6 karakter';
              return null;
            },
          ),
          const SizedBox(height: 20),
          // Pakai provider.isLoading untuk disable tombol
          AppButton(
            label: isLoading ? "Memproses..." : "Login",
            backgroundColor: AppColors.primaryColor,
            textColor: AppColors.backgroundColor,
            onPressed: isLoading ? null : _submit,
          ),
        ],
      ),
    );
  }
}
