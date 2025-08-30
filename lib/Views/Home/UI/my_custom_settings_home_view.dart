import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:my_chat_app/Views/Home/Widgets/my_custom_settings_home_view_body.dart';

class MyCustomSettingsHomeView extends StatelessWidget {
  const MyCustomSettingsHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: myCustomBuiLdAppBarMethod(
          context,
          titLe: "Settings",
          isBackButton: false,
        ),
        body: const MyCustomSettingsHomeViewBody(),
      ),
    );
  }
}
