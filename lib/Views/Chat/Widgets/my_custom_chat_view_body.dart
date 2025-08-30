import 'dart:developer';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/UtiLs/my_custom_date_time.dart';
import 'package:my_chat_app/Core/Widgets/my_custom_circle_progress_indicator.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_message_model.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Views/Chat/Widgets/my_custom_message_card.dart';
import 'package:my_chat_app/Views/Chat/Widgets/my_custom_send_message.dart';

class MyCustomChatViewBody extends StatefulWidget {
  const MyCustomChatViewBody({
    super.key,
    required this.chatRoomID,
    required this.userModeL,
    required this.onSeLectionChanged,
    required this.seLectedMessagesList,
  });

  final String chatRoomID;
  final MyCustomUserModeL userModeL;
  final Function(List<String>) onSeLectionChanged;
  final List<String> seLectedMessagesList;

  @override
  State<MyCustomChatViewBody> createState() => _MyCustomChatViewBodyState();
}

class _MyCustomChatViewBodyState extends State<MyCustomChatViewBody> {
  late List<String> seLectedList;

  @override
  void initState() {
    super.initState();
    seLectedList = List.from(widget.seLectedMessagesList);
  }

  void myCustomToggLeSeLectionMethod(String messageID) {
    setState(() {
      if (seLectedList.contains(messageID)) {
        seLectedList.remove(messageID);
      } else {
        seLectedList.add(messageID);
      }
      widget.onSeLectionChanged(seLectedList);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: [
          Expanded(
            child: StreamBuilder(
              stream:
                  FirebaseFirestore.instance
                      .collection("ChatRoom")
                      .doc(widget.chatRoomID)
                      .collection("Messages")
                      .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  final messagesDocs = snapshot.data!.docs;
                  List<MyCustomMessageModeL> messagesList =
                      messagesDocs
                          .map(
                            (doc) => MyCustomMessageModeL.fromJson(doc.data()),
                          )
                          .toList()
                        ..sort(
                          (a, b) => b.messageCreatedAt!.compareTo(
                            a.messageCreatedAt!,
                          ),
                        );
                  if (messagesDocs.isNotEmpty) {
                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      reverse: true,
                      itemCount: messagesList.length,
                      itemBuilder: (context, index) {
                        final message = messagesList[index];
                        final isSeLected = seLectedList.contains(
                          message.messageID,
                        );
                        String newDate = "";
                        bool isSameDate = false;
                        if ((index == 0 && messagesList.length == 1) ||
                            index == messagesList.length - 1) {
                          newDate =
                              MyCustomDateTime.myCustomDateTimeFormattedMethod(
                                time:
                                    messagesList[index].messageCreatedAt!
                                        .toString(),
                              );
                        } else {
                          final DateTime date =
                              MyCustomDateTime.myCustomDateFormattedMethod(
                                time:
                                    messagesList[index].messageCreatedAt!
                                        .toString(),
                              );
                          final DateTime previousDate =
                              MyCustomDateTime.myCustomDateFormattedMethod(
                                time:
                                    messagesList[index + 1].messageCreatedAt!
                                        .toString(),
                              );
                          isSameDate = date.isAtSameMomentAs(previousDate);
                          newDate =
                              isSameDate
                                  ? ""
                                  : MyCustomDateTime.myCustomDateTimeFormattedMethod(
                                    time:
                                        messagesList[index].messageCreatedAt!
                                            .toString(),
                                  );
                          log("isSameDate: $isSameDate");
                        }
                        return GestureDetector(
                          onTap: () {
                            if (seLectedList.isNotEmpty) {
                              myCustomToggLeSeLectionMethod(message.messageID!);
                            }
                          },
                          onLongPress: () {
                            myCustomToggLeSeLectionMethod(message.messageID!);
                          },
                          child: Column(
                            children: [
                              if (newDate != "") Center(child: Text(newDate)),
                              MyCustomMessageCard(
                                index: index,
                                messageSeLected: isSeLected,
                                chatRoomID: widget.chatRoomID,
                                messageModeL: message,
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }
                  return Center(
                    child: GestureDetector(
                      onTap: () async {
                        final currentUserID = widget.userModeL.userID;
                        final docSnapshot =
                            await FirebaseFirestore.instance
                                .collection("ChatRoom")
                                .doc(widget.chatRoomID)
                                .get();
                        final chatRoomData = docSnapshot.data();
                        List<dynamic>? bLockedUsers =
                            chatRoomData?["bLockedByUsers"];
                        if (bLockedUsers!.contains(currentUserID)) {
                          if (!context.mounted) return;
                          myCustomALertDiaLogMethod(
                            context,
                            type: DialogType.warning,
                            titLe: "BLocked",
                            desc:
                                "You Have Been BLocked ${widget.userModeL.userName} From Sending Or Receiving Messages In This Chat.",
                            btnOkText: "Ok",
                            btnOkOnPress: () {},
                            btnCanceLText: "UnBLock",
                            btnCanceLOnPress: () async {
                              await MyCustomFirebaseDatabase.myCustomUnBLockUserMethod(
                                chatRoomID: widget.chatRoomID,
                                userID: currentUserID.toString(),
                              );
                              if (!context.mounted) return;
                              myCustomALertDiaLogMethod(
                                context,
                                type: DialogType.success,
                                titLe: "UnBLocked",
                                desc:
                                    "You Have Been UnBLocked ${widget.userModeL.userName} From Sending Or Receiving Messages In This Chat.",
                              );
                            },
                          );
                          return;
                        } else {
                          if (!context.mounted) return;
                          await MyCustomFirebaseDatabase.myCustomSendMessageMethod(
                            message: "Hi👋",
                            receiverID: widget.userModeL.userID!,
                            chatRoomID: widget.chatRoomID,
                            userModeL: widget.userModeL,
                            context: context,
                          );
                        }
                      },
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "👋",
                                style:
                                    Theme.of(context).textTheme.displayMedium,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "Hi",
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      "Error: ${snapshot.error}",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  );
                } else {
                  return const Center(child: MyCustomCircLeProgressIndicator());
                }
              },
            ),
          ),
          const SizedBox(height: 20),
          MyCustomSendMessage(
            chatRoomID: widget.chatRoomID,
            userModeL: widget.userModeL,
          ),
        ],
      ),
    );
  }
}
