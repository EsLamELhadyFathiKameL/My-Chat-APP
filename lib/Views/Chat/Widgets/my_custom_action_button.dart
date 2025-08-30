import 'package:flutter/material.dart';

class MyCustomActionButton extends StatelessWidget {
  const MyCustomActionButton({
    super.key,
    required this.icon,
    required this.iconLabeL,
    this.onPressed,
  });
  final IconData icon;
  final String iconLabeL;
  final Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Colors.teal,
          child: IconButton(
            onPressed: onPressed,
            icon: Icon(icon, color: Colors.white),
          ),
        ),
        const SizedBox(height: 10),
        Text(iconLabeL, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
