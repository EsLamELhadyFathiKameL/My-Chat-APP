import 'package:flutter/material.dart';

class MyCustomEditNameTextFieLd extends StatelessWidget {
  const MyCustomEditNameTextFieLd({
    super.key,
    required this.labeLText,
    required this.hintText,
    this.controLLer,
    this.enabLed,
  });
  final String labeLText;
  final String hintText;
  final TextEditingController? controLLer;
  final bool? enabLed;
  @override
  Widget build(BuildContext context) {
    return TextField(
      enabled: enabLed,
      autofocus: true,
      controller: controLLer,
      cursorColor: Colors.white,
      style: const TextStyle(fontSize: 15, color: Colors.white),
      decoration: InputDecoration(
        labelText: labeLText,
        labelStyle: const TextStyle(fontSize: 15, color: Colors.white),
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 15, color: Colors.white),
        border: InputBorder.none,
      ),
    );
  }
}
