import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Views/Chat/Widgets/my_custom_audio_call_view_body.dart';

class MyCustomAudioCaLLView extends StatelessWidget {
  const MyCustomAudioCaLLView({super.key, required this.userModeL});
  final MyCustomUserModeL userModeL;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: myCustomBuiLdAppBarMethod(
        context,
        titLe: "Audio CaLL",
        isBackButton: false,
      ),
      body: MyCustomAudioCaLLViewBody(userModeL: userModeL),
    );
  }
}
