import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_build_app_bar_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/ModeLs/my_custom_group_model.dart';
import 'package:my_chat_app/Views/Group/UI/my_custom_edit_group_view.dart';
import 'package:my_chat_app/Views/Group/Widgets/my_custom_group_members_view_body.dart';

class MyCustomGroupMembersView extends StatefulWidget {
  const MyCustomGroupMembersView({super.key, required this.myCustomGroupModeL});
  final MyCustomGroupModeL myCustomGroupModeL;

  @override
  State<MyCustomGroupMembersView> createState() =>
      _MyCustomGroupMembersViewState();
}

class _MyCustomGroupMembersViewState extends State<MyCustomGroupMembersView> {
  @override
  Widget build(BuildContext context) {
    bool isAdmin = widget.myCustomGroupModeL.groupAdmins!.contains(
      FirebaseAuth.instance.currentUser!.uid,
    );
    String myID = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: myCustomBuiLdAppBarMethod(
        context,
        actions: [
          isAdmin
              ? Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomRight,
                children: [
                  IconButton(
                    onPressed: () {
                      myCustomNavigationMethod(
                        context,
                        MyCustomEditGroupView(
                          myCustomGroupModeL: widget.myCustomGroupModeL,
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.person,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),
                  Positioned(
                    bottom: -5,
                    right: -5,
                    child: IconButton(
                      onPressed: () {
                        myCustomNavigationMethod(
                          context,
                          MyCustomEditGroupView(
                            myCustomGroupModeL: widget.myCustomGroupModeL,
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit, size: 15, color: Colors.red),
                    ),
                  ),
                ],
              )
              : const SizedBox(),
        ],
        titLe: "Group Members",
        isBackButton: true,
      ),
      body: MyCustomGroupMembersViewBody(
        isAdmin: isAdmin,
        myID: myID,
        myCustomGroupModeL: widget.myCustomGroupModeL,
      ),
    );
  }
}
