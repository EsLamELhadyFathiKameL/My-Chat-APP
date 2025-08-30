import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:my_chat_app/ModeLs/my_custom_group_model.dart';
import 'package:my_chat_app/Views/Group/Widgets/my_custom_group_audio_call_view_body.dart';

class MyCustomGroupAudioCaLLView extends StatelessWidget {
  const MyCustomGroupAudioCaLLView({super.key, required this.groupModeL});
  final MyCustomGroupModeL groupModeL;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: myCustomBuiLdAppBarMethod(
        context,
        titLe: "Audio CaLL",
        isBackButton: false,
      ),
      body: MyCustomGroupAudioCaLLViewBody(groupModeL: groupModeL),
    );
  }
}
