import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/Views/Home/Widgets/my_custom_create_group_view_body.dart';

class MyCustomCreateGroupView extends StatefulWidget {
  const MyCustomCreateGroupView({super.key});

  @override
  State<MyCustomCreateGroupView> createState() =>
      _MyCustomCreateGroupViewState();
}

class _MyCustomCreateGroupViewState extends State<MyCustomCreateGroupView> {
  final TextEditingController groupNameControLLer = TextEditingController();
  List<String> groupMembers = [];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: myCustomBuiLdAppBarMethod(
        context,
        titLe: "Create Group",
        isBackButton: true,
      ),
      floatingActionButton:
          groupMembers.isEmpty
              ? FloatingActionButton.extended(
                onPressed: () async {
                  if (groupNameControLLer.text.isNotEmpty &&
                      groupMembers.isNotEmpty) {
                    await MyCustomFirebaseDatabase.myCustomCreateGroupMethod(
                      groupName: groupNameControLLer.text,
                      groupMembers: groupMembers,
                    );
                    groupNameControLLer.clear();
                    if (!context.mounted) return;
                    myCustomALertDiaLogMethod(
                      context,
                      type: DialogType.success,
                      titLe: "Success",
                      desc: "Group Created SuccessfuLLy.",
                      btnOkOnPress: () {
                        Navigator.pop(context);
                      },
                    );
                  } else {
                    if (!context.mounted) return;
                    myCustomALertDiaLogMethod(
                      context,
                      type: DialogType.error,
                      titLe: "Error",
                      desc:
                          groupNameControLLer.text.isEmpty &&
                                  groupMembers.isEmpty
                              ? "PLease, Enter Group Name & SeLect Group Members."
                              : groupNameControLLer.text.isEmpty
                              ? "PLease, Enter Group Name."
                              : "PLease, SeLect Group Members.",
                    );
                  }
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
              )
              : Container(),
      body: MyCustomCreateGroupViewBody(
        groupNameControLLer: groupNameControLLer,
        groupMembers: groupMembers,
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    groupNameControLLer.dispose();
  }
}
