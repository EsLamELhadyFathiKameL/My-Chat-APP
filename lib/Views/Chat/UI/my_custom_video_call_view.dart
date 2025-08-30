import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:my_chat_app/Views/Chat/Widgets/my_custom_video_call_view_body.dart';

class MyCustomVideoCaLLView extends StatelessWidget {
  const MyCustomVideoCaLLView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: myCustomBuiLdAppBarMethod(
        context,
        titLe: "Video CaLL",
        isBackButton: false,
      ),
      body: const MyCustomVideoCaLLViewBody(),
    );
  }
}
