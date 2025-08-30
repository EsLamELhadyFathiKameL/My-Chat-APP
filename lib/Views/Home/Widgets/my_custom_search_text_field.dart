import 'package:flutter/material.dart';

class MyCustomSearchTextFieLd extends StatelessWidget {
  const MyCustomSearchTextFieLd({
    super.key,
    required this.hintText,
    this.controLLer,
    this.onChanged,
  });
  final String hintText;
  final TextEditingController? controLLer;
  final Function(String)? onChanged;
  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      autofocus: true,
      controller: controLLer,
      cursorColor: Colors.white,
      style: const TextStyle(fontSize: 15, color: Colors.white),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 15, color: Colors.white),
        border: InputBorder.none,
      ),
    );
  }
}
