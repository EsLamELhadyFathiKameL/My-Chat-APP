import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class MyCustomQRCodeViewBody extends StatelessWidget {
  const MyCustomQRCodeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            Card(
              color: Colors.white,
              child: QrImageView(data: "1234567890", version: 3, size: 200),
            ),
          ],
        ),
      ),
    );
  }
}
