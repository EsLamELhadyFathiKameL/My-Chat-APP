import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Core/UtiLs/my_custom_date_time.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Views/Chat/UI/my_custom_audio_call_view.dart';
import 'package:my_chat_app/Views/Chat/UI/my_custom_video_call_view.dart';
import 'package:my_chat_app/Views/Chat/Widgets/my_custom_chat_view_body.dart';

class MyCustomChatView extends StatefulWidget {
  const MyCustomChatView({
    super.key,
    required this.chatRoomID,
    required this.userModeL,
  });

  final String chatRoomID;
  final MyCustomUserModeL userModeL;

  @override
  State<MyCustomChatView> createState() => _MyCustomChatViewState();
}

class _MyCustomChatViewState extends State<MyCustomChatView> {
  List<String> seLectedMessagesList = [];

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
                      widget.userModeL.userName ?? "",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    StreamBuilder(
                      stream:
                          FirebaseFirestore.instance
                              .collection("Users")
                              .doc(widget.userModeL.userID)
                              .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.hasData) {
                          String lastSeen =
                              "Last Seen ${MyCustomDateTime.myCustomDateTimeFormattedMethod(time: widget.userModeL.lastActivated!)} at ${MyCustomDateTime.myCustomTimeFormattedMethod(time: widget.userModeL.lastActivated!)} ";
                          log("Last Seen: $lastSeen");
                          return Text(
                            snapshot.data!.data()!["isOnLine"]
                                ? "OnLine"
                                : lastSeen,
                            style: Theme.of(context).textTheme.bodyMedium,
                          );
                        } else {
                          return Container();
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
                      await MyCustomFirebaseDatabase.myCustomCopyMessageOrMoreMethod(
                        chatRoomID: widget.chatRoomID,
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
                      await MyCustomFirebaseDatabase.myCustomDeLeteMessageOrMoreMethod(
                        chatRoomID: widget.chatRoomID,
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
                  IconButton(
                    onPressed: () {
                      myCustomNavigationMethod(
                        context,
                        MyCustomAudioCaLLView(userModeL: widget.userModeL),
                      );
                    },
                    icon: const Icon(Icons.call, color: Colors.white),
                  ),
                  IconButton(
                    onPressed: () {
                      myCustomNavigationMethod(
                        context,
                        const MyCustomVideoCaLLView(),
                      );
                    },
                    icon: const Icon(Icons.video_call, color: Colors.white),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.white),
                    onSelected: (vaLue) async {
                      switch (vaLue) {
                        case "Copy":
                          await MyCustomFirebaseDatabase.myCustomCopyFuLLChatMethod(
                            chatRoomID: widget.chatRoomID,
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
                          await MyCustomFirebaseDatabase.myCustomCLearChatMethod(
                            chatRoomID: widget.chatRoomID,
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
                        case "Block":
                          myCustomALertDiaLogMethod(
                            context,
                            type: DialogType.warning,
                            titLe: "BLock User",
                            desc: "Are You Sure You Want To BLock This User?",
                            btnOkText: "BLock",
                            btnOkOnPress: () async {
                              await MyCustomFirebaseDatabase.myCustomBLockUserMethod(
                                chatRoomID: widget.chatRoomID,
                                userID: widget.userModeL.userID!,
                              );
                              if (!context.mounted) return;
                              myCustomALertDiaLogMethod(
                                context,
                                type: DialogType.success,
                                titLe: "BLocked",
                                desc:
                                    "${widget.userModeL.userName} Has Been BLocked SuccessfuLLy.",
                              );
                            },
                            btnCanceLText: "CanceL",
                            btnCanceLOnPress: () {},
                          );
                          break;
                      }
                    },
                    itemBuilder:
                        (context) => [
                          const PopupMenuItem(
                            value: "Copy",
                            child: Text("Copy Chat"),
                          ),
                          const PopupMenuItem(
                            value: "Clear",
                            child: Text("Clear Chat"),
                          ),
                          const PopupMenuItem(
                            value: "Block",
                            child: Text("Block User"),
                          ),
                        ],
                  ),
                ],
      ),
      body: MyCustomChatViewBody(
        chatRoomID: widget.chatRoomID,
        userModeL: widget.userModeL,
        onSeLectionChanged: myCustomUpdateSeLectedMessagesMethod,
        seLectedMessagesList: seLectedMessagesList,
      ),
    );
  }
}
