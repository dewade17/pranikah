import 'package:flutter/material.dart';
import 'package:pranikah/constraints/colors.dart';
import 'package:pranikah/shared/widget/app_button.dart';
import 'package:pranikah/shared/widget/app_text_field.dart';

class FormLogin extends StatefulWidget {
  const FormLogin({super.key});

  @override
  State<FormLogin> createState() => _FormLoginState();
}

class _FormLoginState extends State<FormLogin> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          AppTextField(
            width: 348,
            borderRadius: 5,
            isRequired: true,
            borderColor: AppColors.primerpink,
            label: "Email",
            controller: emailController,
          ),
          SizedBox(height: 20),
          AppTextField(
            borderColor: AppColors.primaryColor,
            width: 348,
            borderRadius: 5,
            isPassword: true,
            isRequired: true,
            label: "Password",
            controller: passwordController,
          ),
          SizedBox(height: 20),
          AppButton(
            label: "Login",
            backgroundColor: AppColors.primaryColor,
            textColor: AppColors.backgroundColor,
            onPressed: () {
              Navigator.pushNamed(context, '/home-screen');
            },
          ),
        ],
      ),
    );
  }
}
