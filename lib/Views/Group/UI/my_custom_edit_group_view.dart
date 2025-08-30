import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_group_model.dart';
import 'package:my_chat_app/Views/Group/Widgets/my_custom_edit_group_view_body.dart';

class MyCustomEditGroupView extends StatelessWidget {
  const MyCustomEditGroupView({super.key, required this.myCustomGroupModeL});
  final MyCustomGroupModeL myCustomGroupModeL;

  @override
  Widget build(BuildContext context) {
    final GlobalKey<MyCustomCreateGroupViewBodyState> editGroupBodyKey =
        GlobalKey<MyCustomCreateGroupViewBodyState>();
    return Scaffold(
      appBar: myCustomBuiLdAppBarMethod(
        context,
        titLe: "Edit Group",
        isBackButton: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await MyCustomFirebaseDatabase.myCustomEditGroupMethod(
            groupID: myCustomGroupModeL.groupID!,
            groupName: editGroupBodyKey.currentState!.groupNameControLLer.text,
            groupMembers: List<String>.from(
              editGroupBodyKey.currentState!.groupMembers,
            ),
          );
          if (!context.mounted) return;
          Navigator.pop(context);
        },
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.done),
        label: Text(
          "Done",
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: MyCustomEditGroupViewBody(
        myCustomGroupModeL: myCustomGroupModeL,
        key: editGroupBodyKey,
      ),
    );
  }
}
