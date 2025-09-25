import 'package:flutter/material.dart';
import 'package:pranikah/constraints/colors.dart';
import 'package:pranikah/shared/widget/app_button.dart';

class OpeningScreen extends StatefulWidget {
  const OpeningScreen({super.key});

  @override
  State<OpeningScreen> createState() => _OpeningScreenState();
}

class _OpeningScreenState extends State<OpeningScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      body: SafeArea(
        child: Center(
          child: Column(
            children: [
              SizedBox(height: 170),
              Image.asset(
                "lib/assets/images/opening_screen.png",
                width: 276,
                height: 276,
              ),
              SizedBox(height: 130),
              AppButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                label: "Masuk",
                backgroundColor: AppColors.primaryColor,
                fullWidth: false,
                width: 300,
              ),
              SizedBox(height: 10),
              AppButton(
                borderColor: AppColors.primerpink,
                textColor: AppColors.primerpink,
                backgroundColor: Colors.white,
                label: "Daftar",
                borderWidth: 1,
                fullWidth: false,
                width: 300,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
