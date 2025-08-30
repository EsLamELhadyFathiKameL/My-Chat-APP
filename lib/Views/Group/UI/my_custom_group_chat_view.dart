import 'dart:developer';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_group_model.dart';
import 'package:my_chat_app/Views/Group/UI/my_custom_group_audio_call_view.dart';
import 'package:my_chat_app/Views/Group/UI/my_custom_group_members_view.dart';
import 'package:my_chat_app/Views/Group/UI/my_custom_group_video_call_view.dart';
import 'package:my_chat_app/Views/Group/Widgets/my_custom_group_chat_view_body.dart';

class MyCustomGroupChatView extends StatefulWidget {
  const MyCustomGroupChatView({super.key, required this.myCustomGroupModeL});
  final MyCustomGroupModeL myCustomGroupModeL;

  @override
  State<MyCustomGroupChatView> createState() => _MyCustomGroupChatViewState();
}

class _MyCustomGroupChatViewState extends State<MyCustomGroupChatView> {
  List<String> seLectedMessagesList = [];
  @override
  void initState() {
    super.initState();
    myCustomMarkGroupMessagesAsReadMethod(widget.myCustomGroupModeL.groupID!);
  }

  void myCustomMarkGroupMessagesAsReadMethod(String groupID) async {
    final currentUserID = FirebaseAuth.instance.currentUser!.uid;
    final messagesSnapshot =
        await FirebaseFirestore.instance
            .collection("Groups")
            .doc(groupID)
            .collection("Messages")
            .where("messageStatus", isEqualTo: "")
            .get();
    for (var doc in messagesSnapshot.docs) {
      await doc.reference.update({"messageStatus": "seen"});
      log("Marked ${doc.id} As Seen");
    }
  }

  void myCustomUpdateSeLectedMessagesMethod(List<String> seLected) {
    setState(() {
      seLectedMessagesList = seLected;
    });
  }

  void myCustomCLearSeLectionMethod() {
    setState(() {
      seLectedMessagesList.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isSeLecting = seLectedMessagesList.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        leading:
            isSeLecting
                ? IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: myCustomCLearSeLectionMethod,
                )
                : null,
        title:
            isSeLecting
                ? Text(
                  "${seLectedMessagesList.length} SeLected",
                  style: Theme.of(context).textTheme.bodyLarge,
                )
                : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.myCustomGroupModeL.groupName ?? "",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    StreamBuilder(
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
                          List membersName = [];
                          for (var element in snapshot.data!.docs) {
                            membersName.add(element.data()["userName"]);
                          }
                          return Text(
                            membersName.join(", "),
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        } else {
                          return const SizedBox();
                        }
                      },
                    ),
                  ],
                ),
        actions:
            isSeLecting
                ? [
                  IconButton(
                    icon: const Icon(Icons.copy, color: Colors.white),
                    onPressed: () async {
                      await MyCustomFirebaseDatabase.myCustomCopyGroupMessageOrMoreMethod(
                        groupID: widget.myCustomGroupModeL.groupID!,
                        messagesList: seLectedMessagesList,
                      );
                      if (!context.mounted) return;
                      myCustomALertDiaLogMethod(
                        context,
                        type: DialogType.success,
                        titLe:
                            seLectedMessagesList.length == 1
                                ? "Message Copied"
                                : "Messages Copied",
                        desc:
                            seLectedMessagesList.length == 1
                                ? "Message Copied To CLipboard."
                                : "Messages Copied To CLipboard.",
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.white),
                    onPressed: () async {
                      await MyCustomFirebaseDatabase.myCustomDeLeteGroupMessageOrMoreMethod(
                        groupID: widget.myCustomGroupModeL.groupID!,
                        messagesList: seLectedMessagesList,
                      );
                      if (!context.mounted) return;
                      myCustomALertDiaLogMethod(
                        context,
                        type: DialogType.success,
                        titLe:
                            seLectedMessagesList.length == 1
                                ? "Message DeLeted"
                                : "Messages DeLeted",
                        desc:
                            seLectedMessagesList.length == 1
                                ? "Message DeLeted SuccessfuLLy."
                                : "Messages DeLeted SuccessfuLLy.",
                      );
                    },
                  ),
                ]
                : [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {},
                      child: PopupMenuButton<String>(
                        onSelected: (vaLue) {
                          switch (vaLue) {
                            case "Voice":
                              myCustomNavigationMethod(
                                context,
                                MyCustomGroupAudioCaLLView(
                                  groupModeL: widget.myCustomGroupModeL,
                                ),
                              );
                              break;
                            case "Video":
                              myCustomNavigationMethod(
                                context,
                                const MyCustomGroupVideoCaLLView(),
                              );
                              break;
                          }
                        },
                        offset: const Offset(0, 40),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        itemBuilder:
                            (context) => [
                              const PopupMenuItem(
                                value: "Voice",
                                child: Text("Voice Call"),
                              ),
                              const PopupMenuItem(
                                value: "Video",
                                child: Text("Video Call"),
                              ),
                            ],
                        child: const Row(
                          children: [
                            Icon(Icons.videocam, color: Colors.white),
                            Icon(Icons.arrow_drop_down, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      myCustomNavigationMethod(
                        context,
                        MyCustomGroupMembersView(
                          myCustomGroupModeL: widget.myCustomGroupModeL,
                        ),
                      );
                    },
                    icon: const Icon(Icons.people, color: Colors.white),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onSelected: (value) async {
                      switch (value) {
                        case "Copy":
                          await MyCustomFirebaseDatabase.myCustomCopyFuLLGroupChatMethod(
                            groupID: widget.myCustomGroupModeL.groupID!,
                          );
                          if (!context.mounted) return;
                          myCustomALertDiaLogMethod(
                            context,
                            type: DialogType.success,
                            titLe: "Chat Copied",
                            desc: "Chat Copied To CLipboard.",
                          );
                          break;
                        case "Clear":
                          await MyCustomFirebaseDatabase.myCustomCLearGroupChatMethod(
                            groupID: widget.myCustomGroupModeL.groupID!,
                          );
                          if (!context.mounted) return;
                          myCustomALertDiaLogMethod(
                            context,
                            type: DialogType.success,
                            titLe: "Chat CLeared",
                            desc:
                                "ALL Messages Have Been DeLeted SuccessfuLLy.",
                          );
                          break;
                        case "Exit":
                          myCustomALertDiaLogMethod(
                            context,
                            type: DialogType.warning,
                            titLe: "Exit Group",
                            desc:
                                "Are You Sure You Want To Exit From This Group?",
                            btnOkText: "Exit",
                            btnOkOnPress: () async {
                              final myID =
                                  FirebaseAuth.instance.currentUser!.uid;
                              await MyCustomFirebaseDatabase.myCustomExitGroupMethod(
                                groupID: widget.myCustomGroupModeL.groupID!,
                                userID: myID,
                              );
                              if (!context.mounted) return;
                              myCustomALertDiaLogMethod(
                                context,
                                type: DialogType.success,
                                titLe: "Exited",
                                desc:
                                    "You Have Exited From ${widget.myCustomGroupModeL.groupName} Group SuccessfuLLy.",
                                btnOkOnPress: () {
                                  Navigator.pop(context);
                                },
                              );
                            },
                            btnCanceLText: "CanceL",
                            btnCanceLOnPress: () {},
                          );
                          break;
                      }
                    },
                    itemBuilder:
                        (context) => const [
                          PopupMenuItem(
                            value: "Copy",
                            child: Text("Copy Chat"),
                          ),
                          PopupMenuItem(
                            value: "Clear",
                            child: Text("Clear Chat"),
                          ),
                          PopupMenuItem(
                            value: "Exit",
                            child: Text("Exit Group"),
                          ),
                        ],
                  ),
                ],
      ),
      body: MyCustomGroupChatViewBody(
        myCustomGroupModeL: widget.myCustomGroupModeL,
        seLectedMessagesList: seLectedMessagesList,
        onSeLectionChanged: myCustomUpdateSeLectedMessagesMethod,
      ),
    );
  }
}
