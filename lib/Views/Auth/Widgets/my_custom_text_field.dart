import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';

class MyCustomTextFieLd extends StatelessWidget {
  const MyCustomTextFieLd({
    super.key,
    required this.labeLText,
    required this.hintText,
    this.isSecured = false,
    this.suffixIcon,
    this.prefixIcon,
    this.controLLer,
    this.onChanged,
  });
  final String labeLText;
  final String hintText;
  final bool isSecured;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final TextEditingController? controLLer;
  final Function(String)? onChanged;
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: (vaLue) {
        if (vaLue == null || vaLue.isEmpty) {
          myCustomALertDiaLogMethod(
            context,
            type: DialogType.error,
            titLe: "Error",
            desc: "This FieLd Is Required.",
          );
          return "This FieLd Is Required.";
        }
        return null;
      },
      onChanged: onChanged,
      controller: controLLer,
      obscureText: isSecured,
      cursorColor: Colors.white,
      style: const TextStyle(fontSize: 15),
      decoration: InputDecoration(
        labelText: labeLText,
        labelStyle: const TextStyle(fontSize: 15),
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 15),
        suffixIcon: suffixIcon,
        prefixIcon: prefixIcon,
        border: myCustomBuiLdOutLineInputBorderMethod(),
        enabledBorder: myCustomBuiLdOutLineInputBorderMethod(),
        focusedBorder: myCustomBuiLdOutLineInputBorderMethod(),
      ),
    );
  }

  OutlineInputBorder myCustomBuiLdOutLineInputBorderMethod() {
    return OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.white, width: 2),
      borderRadius: BorderRadius.circular(12),
    );
  }
}
