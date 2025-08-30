import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/UtiLs/my_custom_date_time.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_message_model.dart';

class MyCustomGroupMessageCard extends StatefulWidget {
  const MyCustomGroupMessageCard({
    super.key,
    required this.index,
    required this.myCustomMessageModeL,
    required this.groupID,
    required this.messageSeLected,
  });

  final int index;
  final MyCustomMessageModeL myCustomMessageModeL;
  final String groupID;
  final bool messageSeLected;

  @override
  State<MyCustomGroupMessageCard> createState() =>
      _MyCustomGroupMessageCardState();
}

class _MyCustomGroupMessageCardState extends State<MyCustomGroupMessageCard> {
  bool isEditing = false;
  late TextEditingController editMessageControLLer;

  @override
  void initState() {
    super.initState();
    editMessageControLLer = TextEditingController(
      text: widget.myCustomMessageModeL.message,
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isMe =
        widget.myCustomMessageModeL.senderID ==
        FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder(
      stream:
          FirebaseFirestore.instance
              .collection("Users")
              .doc(widget.myCustomMessageModeL.senderID)
              .snapshots(),
      builder: (context, snapshot) {
        return snapshot.hasData
            ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color:
                    widget.messageSeLected ? Colors.grey : Colors.transparent,
              ),
              margin: const EdgeInsets.symmetric(vertical: 1),
              child: Row(
                mainAxisAlignment:
                    isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                children: [
                  Card(
                    color:
                        isMe
                            ? const Color(0xff134D37)
                            : const Color(0xff1F272A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(isMe ? 16 : 0),
                        bottomRight: Radius.circular(isMe ? 0 : 16),
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width / 2,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!isMe)
                              Text(
                                snapshot.data!["userName"],
                                style: Theme.of(context).textTheme.bodyLarge,
                              )
                            else
                              const SizedBox(),
                            const SizedBox(height: 4),
                            if (isEditing && isMe)
                              Column(
                                children: [
                                  TextField(
                                    controller: editMessageControLLer,
                                    maxLines: 5,
                                    minLines: 1,
                                    cursorColor: Colors.white,
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(color: Colors.white),
                                    decoration: InputDecoration(
                                      hintText: "Edit Message",
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      filled: true,
                                      fillColor: Colors.black45,
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            isEditing = false;
                                          });
                                        },
                                        child: Text(
                                          "CanceL",
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.copyWith(
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () async {
                                          if (editMessageControLLer
                                              .text
                                              .isNotEmpty) {
                                            await MyCustomFirebaseDatabase.myCustomEditGroupMessageMethod(
                                              groupID: widget.groupID,
                                              messageID:
                                                  widget
                                                      .myCustomMessageModeL
                                                      .messageID!,
                                              newMessage:
                                                  editMessageControLLer.text,
                                            );
                                            setState(() {
                                              isEditing = false;
                                            });
                                          }
                                        },
                                        child: Text(
                                          "Save",
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodyLarge?.copyWith(
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                            else
                              Text(
                                widget.myCustomMessageModeL.message!,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  MyCustomDateTime.myCustomTimeFormattedMethod(
                                    time:
                                        widget
                                            .myCustomMessageModeL
                                            .messageCreatedAt!,
                                  ),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(width: 8),
                                isMe
                                    ? Icon(
                                      Icons.check_circle,
                                      color:
                                          widget
                                                      .myCustomMessageModeL
                                                      .messageStatus ==
                                                  ""
                                              ? Colors.grey
                                              : Colors.teal,
                                      size: 18,
                                    )
                                    : const SizedBox(),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  isEditing || widget.messageSeLected
                      ? const SizedBox()
                      : isMe
                      ? IconButton(
                        onPressed: () {
                          setState(() {
                            isEditing = true;
                            editMessageControLLer.text =
                                widget.myCustomMessageModeL.message!;
                          });
                        },
                        icon: const Icon(
                          Icons.edit,
                          size: 20,
                          color: Colors.amber,
                        ),
                      )
                      : const SizedBox(),
                ],
              ),
            )
            : const SizedBox();
      },
    );
  }
}
