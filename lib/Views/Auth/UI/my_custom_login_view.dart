import 'package:flutter/material.dart';
import 'package:my_chat_app/Views/Auth/Widgets/my_custom_login_view_body.dart';

class MyCustomLoginView extends StatelessWidget {
  const MyCustomLoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(child: Scaffold(body: MyCustomLoginViewBody()));
  }
}
