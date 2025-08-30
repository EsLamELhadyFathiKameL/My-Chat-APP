import 'package:flutter/material.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_forgot_password_view_body.dart';

class MyCustomForgotPasswordView extends StatelessWidget {
  const MyCustomForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(automaticallyImplyLeading: true),
        body: const MyCustomForgotPasswordViewBody(),
      ),
    );
  }
}
