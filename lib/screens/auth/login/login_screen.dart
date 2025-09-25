// ignore_for_file: deprecated_member_use

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:pranikah/constraints/colors.dart';
import 'package:pranikah/screens/auth/login/widget/form_login.dart';
import 'package:pranikah/shared/widget/app_text.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background base (optional soft gradient)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF9F9FB), Color(0xFFF4F6FF)],
              ),
            ),
          ),

          // ----- GLOW BLOBS -----
          // Pink/Red glow (top-left)
          const Positioned(
            top: -120,
            left: -80,
            child: BlurBlob(
              size: 340,
              color: Color(0xFFFF7C8B), // pinkish
              blurSigma: 130,
              opacity: 0.55,
            ),
          ),

          // Blue glow (bottom-right)
          const Positioned(
            right: -100,
            bottom: -110,
            child: BlurBlob(
              size: 380,
              color: Color(0xFF6DA8FF), // soft blue
              blurSigma: 140,
              opacity: 0.55,
            ),
          ),

          // Your card/content
          Center(
            child: Container(
              width: 348,
              height: 448,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 20,
                    spreadRadius: 2,
                    color: Colors.black.withOpacity(0.08),
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  AppText(
                    "Masuk Ke Akun Anda",
                    weight: FontWeight.w700,
                    size: 20,
                  ),
                  SizedBox(height: 10),
                  AppText(
                    "Silakan masuk menggunakan email dan kata sandi.",
                    size: 11,
                    weight: FontWeight.w400,
                  ),
                  SizedBox(height: 20),
                  FormLogin(),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        "Belum Memiliki Akun ? ",
                        size: 16,
                        weight: FontWeight.w500,
                        color: AppColors.textDefaultColor,
                      ),
                      AppText(
                        "Daftar",
                        size: 16,
                        weight: FontWeight.w500,
                        color: AppColors.primaryColor,
                        decoration: TextDecoration.underline,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BlurBlob extends StatelessWidget {
  final double size;
  final Color color;
  final double blurSigma;
  final double opacity;

  const BlurBlob({
    super.key,
    required this.size,
    required this.color,
    this.blurSigma = 120,
    this.opacity = 0.6,
  });

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
      child: Opacity(
        opacity: opacity,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }
}
