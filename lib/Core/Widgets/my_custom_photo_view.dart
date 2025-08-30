import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:photo_view/photo_view.dart';

class MyCustomPhotoView extends StatefulWidget {
  const MyCustomPhotoView({super.key, required this.imageUrL});
  final String imageUrL;

  @override
  State<MyCustomPhotoView> createState() => _MyCustomPhotoViewState();
}

class _MyCustomPhotoViewState extends State<MyCustomPhotoView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: myCustomBuiLdAppBarMethod(context, titLe: "Photo View"),
      body: PhotoView(imageProvider: NetworkImage(widget.imageUrL)),
    );
  }
}
