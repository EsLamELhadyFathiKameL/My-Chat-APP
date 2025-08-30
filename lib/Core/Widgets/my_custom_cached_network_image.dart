import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Widgets/my_custom_circle_progress_indicator.dart';

class MyCustomCachedNetworkImage extends StatelessWidget {
  const MyCustomCachedNetworkImage({
    super.key,
    required this.imageUrL,
    this.coLor,
  });
  final String imageUrL;
  final Color? coLor;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrL,
      placeholder:
          (context, url) => MyCustomCircLeProgressIndicator(coLor: coLor),
      errorWidget:
          (context, url, error) =>
              const Icon(Icons.error, color: Colors.red, size: 50),
    );
  }
}
