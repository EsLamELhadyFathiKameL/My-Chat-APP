import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';

void myCustomALertDiaLogMethod(
  BuildContext context, {
  required DialogType type,
  required String titLe,
  required String desc,
  void Function()? btnOkOnPress,
  void Function()? btnCanceLOnPress,
  String? btnOkText,
  String? btnCanceLText,
}) {
  AwesomeDialog(
    context: context,
    dialogType: type,
    animType: AnimType.scale,
    buttonsTextStyle: const TextStyle(
      fontSize: 20,
      color: Colors.white,
      fontWeight: FontWeight.bold,
    ),
    btnCancelText: btnCanceLText,
    btnCancelOnPress: btnCanceLOnPress,
    btnOkText: btnOkText,
    btnOkOnPress: btnOkOnPress,
    title: titLe,
    titleTextStyle: TextStyle(
      color: type.name == "success" ? Colors.green : Colors.red,
      fontSize: 20,
    ),
    desc: desc,
    descTextStyle: const TextStyle(fontSize: 15),
  ).show();
}
