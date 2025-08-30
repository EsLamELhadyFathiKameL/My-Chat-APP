import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:my_chat_app/Views/Settings/Widgets/my_custom_qr_code_view_body.dart';

class MyCustomQRCodeView extends StatelessWidget {
  const MyCustomQRCodeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: myCustomBuiLdAppBarMethod(context, titLe: "QR Code"),
      body: const MyCustomQRCodeViewBody(),
    );
  }
}
