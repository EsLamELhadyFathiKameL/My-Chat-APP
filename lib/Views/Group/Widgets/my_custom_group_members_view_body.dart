import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_group_model.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';

class MyCustomGroupMembersViewBody extends StatefulWidget {
  const MyCustomGroupMembersViewBody({
    super.key,
    required this.isAdmin,
    required this.myID,
    required this.myCustomGroupModeL,
  });
  final bool isAdmin;
  final MyCustomGroupModeL myCustomGroupModeL;
  final String myID;

  @override
  State<MyCustomGroupMembersViewBody> createState() =>
      _MyCustomGroupMembersViewBodyState();
}

class _MyCustomGroupMembersViewBodyState
    extends State<MyCustomGroupMembersViewBody> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream:
                  FirebaseFirestore.instance
                      .collection("Users")
                      .where(
                        "userID",
                        whereIn: widget.myCustomGroupModeL.groupMembers,
                      )
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  List<MyCustomUserModeL> usersList =
                      snapshot.data!.docs
                          .map((e) => MyCustomUserModeL.fromJson(e.data()))
                          .toList();
                  return ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: usersList.length,
                    itemBuilder: (context, index) {
                      bool admin = widget.myCustomGroupModeL.groupAdmins!
                          .contains(usersList[index].userID);
                      return ListTile(
                        title: Text(usersList[index].userName!),
                        subtitle:
                            admin
                                ? const Text(
                                  "Admin",
                                  style: TextStyle(color: Colors.green),
                                )
                                : const Text("Member"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            widget.isAdmin &&
                                    widget.myID != usersList[index].userID
                                ? IconButton(
                                  onPressed: () async {
                                    myCustomALertDiaLogMethod(
                                      context,
                                      type: DialogType.warning,
                                      titLe: "Remove Member",
                                      desc:
                                          "Are You Sure You Want To Remove This Member?",
                                      btnOkText: "Remove",
                                      btnOkOnPress: () async {
                                        await MyCustomFirebaseDatabase.myCustomRemoveMemberMethod(
                                          groupID:
                                              widget
                                                  .myCustomGroupModeL
                                                  .groupID!,
                                          memberID: usersList[index].userID!,
                                        );
                                        setState(() {
                                          widget
                                              .myCustomGroupModeL
                                              .groupMembers!
                                              .remove(usersList[index].userID!);
                                        });
                                        if (!context.mounted) return;
                                        myCustomALertDiaLogMethod(
                                          context,
                                          type: DialogType.success,
                                          titLe: "Removed",
                                          desc:
                                              "${usersList[index].userName} Removed SuccessfuLLy.",
                                        );
                                      },
                                      btnCanceLText: "CanceL",
                                      btnCanceLOnPress: () {},
                                    );
                                  },
                                  icon: const Icon(Icons.delete),
                                )
                                : const SizedBox(),
                            widget.isAdmin &&
                                    widget.myID != usersList[index].userID
                                ? IconButton(
                                  onPressed: () async {
                                    admin
                                        ? await MyCustomFirebaseDatabase.myCustomRemoveAdminMethod(
                                          groupID:
                                              widget
                                                  .myCustomGroupModeL
                                                  .groupID!,
                                          memberID: usersList[index].userID!,
                                        ).then(
                                          (context) => setState(() {
                                            widget
                                                .myCustomGroupModeL
                                                .groupAdmins!
                                                .remove(
                                                  usersList[index].userID!,
                                                );
                                          }),
                                        )
                                        : await MyCustomFirebaseDatabase.myCustomAddAdminMethod(
                                          groupID:
                                              widget
                                                  .myCustomGroupModeL
                                                  .groupID!,
                                          memberID: usersList[index].userID!,
                                        ).then(
                                          (context) => setState(() {
                                            widget
                                                .myCustomGroupModeL
                                                .groupAdmins!
                                                .add(usersList[index].userID!);
                                          }),
                                        );
                                  },
                                  icon: const Icon(Icons.add_moderator),
                                )
                                : const SizedBox(),
                          ],
                        ),
                      );
                    },
                  );
                } else {
                  return Container();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
