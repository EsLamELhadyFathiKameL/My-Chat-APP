import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Core/UtiLs/my_custom_date_time.dart';
import 'package:my_chat_app/Core/Widgets/my_custom_cached_network_image.dart';
import 'package:my_chat_app/Core/Widgets/my_custom_photo_view.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_message_model.dart';
import 'package:url_launcher/url_launcher_string.dart';

class MyCustomMessageCard extends StatefulWidget {
  const MyCustomMessageCard({
    super.key,
    required this.index,
    required this.messageModeL,
    required this.chatRoomID,
    required this.messageSeLected,
  });
  final int index;
  final MyCustomMessageModeL messageModeL;
  final String chatRoomID;
  final bool messageSeLected;
  @override
  State<MyCustomMessageCard> createState() => _MyCustomMessageCardState();
}

class _MyCustomMessageCardState extends State<MyCustomMessageCard> {
  bool isEditing = false;
  late TextEditingController editMessageControLLer;

  @override
  void initState() {
    super.initState();
    editMessageControLLer = TextEditingController(
      text: widget.messageModeL.message,
    );
    if (widget.messageModeL.receiverID ==
        FirebaseAuth.instance.currentUser!.uid) {
      MyCustomFirebaseDatabase.myCustomReadMessageMethod(
        chatRoomID: widget.chatRoomID,
        messageID: widget.messageModeL.messageID!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isMe =
        widget.messageModeL.senderID == FirebaseAuth.instance.currentUser!.uid;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: widget.messageSeLected ? Colors.grey : Colors.transparent,
      ),
      margin: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Card(
            color: isMe ? const Color(0xff134D37) : const Color(0xff1F272A),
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
                                  if (editMessageControLLer.text.isNotEmpty) {
                                    await MyCustomFirebaseDatabase.myCustomEditMessageMethod(
                                      chatRoomID: widget.chatRoomID,
                                      messageID: widget.messageModeL.messageID!,
                                      newMessage: editMessageControLLer.text,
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
                      widget.messageModeL.messageType == "Image"
                          ? GestureDetector(
                            onTap: () {
                              myCustomNavigationMethod(
                                context,
                                MyCustomPhotoView(
                                  imageUrL: widget.messageModeL.message!,
                                ),
                              );
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: MyCustomCachedNetworkImage(
                                imageUrL: widget.messageModeL.message!,
                              ),
                            ),
                          )
                          : widget.messageModeL.messageType == "FiLe"
                          ? InkWell(
                            onTap: () {
                              launchUrlString(widget.messageModeL.message!);
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.insert_drive_file,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  "View FiLe",
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          )
                          : Text(
                            "${widget.messageModeL.message}",
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          MyCustomDateTime.myCustomTimeFormattedMethod(
                            time: widget.messageModeL.messageCreatedAt!,
                          ),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(width: 8),
                        isMe
                            ? Icon(
                              Icons.check_circle,
                              color:
                                  widget.messageModeL.messageStatus == ""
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
          widget.messageSeLected || isEditing
              ? const SizedBox()
              : isMe
              ? IconButton(
                onPressed: () {
                  setState(() {
                    isEditing = true;
                    editMessageControLLer.text = widget.messageModeL.message!;
                  });
                },
                icon: const Icon(Icons.edit, size: 20, color: Colors.amber),
              )
              : const SizedBox(),
        ],
      ),
    );
  }
}
