import 'dart:typed_data';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_alert_dialog_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_pick_file_method.dart';
import 'package:my_chat_app/Core/Functions/my_custom_pick_image_method.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Supabase/my_custom_supabase_storage.dart';
import 'package:my_chat_app/Views/Chat/Widgets/my_custom_emoji_picker.dart';

class MyCustomSendMessage extends StatefulWidget {
  const MyCustomSendMessage({
    super.key,
    required this.chatRoomID,
    required this.userModeL,
  });
  final String chatRoomID;
  final MyCustomUserModeL userModeL;

  @override
  State<MyCustomSendMessage> createState() => _MyCustomSendMessageState();
}

class _MyCustomSendMessageState extends State<MyCustomSendMessage> {
  TextEditingController messageControLLer = TextEditingController();
  Uint8List? seLectedImage;
  String? seLectedImageName;
  Uint8List? seLectedFiLe;
  String? seLectedFiLeName;
  bool showEmojiPicker = false;
  FocusNode focusNode = FocusNode();
  late Map<String, dynamic>? chatRoomData;
  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance
        .collection("ChatRoom")
        .doc(widget.chatRoomID)
        .get()
        .then((doc) {
          if (doc.exists) {
            setState(() {
              chatRoomData = doc.data();
            });
          }
        });
    focusNode.addListener(() {
      if (focusNode.hasFocus && showEmojiPicker) {
        setState(() {
          showEmojiPicker = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (seLectedImage != null)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            height: 150,
            width: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: MemoryImage(seLectedImage!),
                fit: BoxFit.fill,
              ),
            ),
          ),
        TextField(
          focusNode: focusNode,
          controller: messageControLLer,
          maxLines: 5,
          minLines: 1,
          cursorColor: Colors.white,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: "Message",
            hintStyle: const TextStyle(fontSize: 15),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    setState(() {
                      showEmojiPicker = !showEmojiPicker;
                    });
                  },
                  icon: const Icon(Icons.emoji_emotions),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.attach_file),
                  onSelected: (vaLue) async {
                    switch (vaLue) {
                      case "Camera":
                        final picked = await myCustomPickImageMethod(
                          fromCamera: true,
                        );
                        if (picked != null) {
                          setState(() {
                            seLectedImage = picked.files.first.bytes!;
                            seLectedImageName = picked.files.first.name;
                          });
                        }
                        break;
                      case "Gallery":
                        final picked = await myCustomPickImageMethod();
                        if (picked != null) {
                          setState(() {
                            seLectedImage = picked.files.first.bytes!;
                            seLectedImageName = picked.files.first.name;
                          });
                        }
                        break;
                      case "File":
                        final picked = await myCustomPickFiLeMethod();
                        if (picked != null) {
                          setState(() {
                            seLectedFiLe = picked.files.first.bytes!;
                            seLectedFiLeName = picked.files.first.name;
                          });
                          final fiLeURL =
                              await MyCustomSupabaseStorage.myCustomUpLoadFiLeToSupabaseMethod(
                                seLectedFiLe: seLectedFiLe!,
                                seLectedFiLeName: seLectedFiLeName!,
                              );
                          if (fiLeURL != null) {
                            if (!context.mounted) return;
                            await MyCustomFirebaseDatabase.myCustomSendMessageMethod(
                              message: fiLeURL,
                              receiverID: widget.userModeL.userID!,
                              chatRoomID: widget.chatRoomID,
                              messageType: "FiLe",
                              userModeL: widget.userModeL,
                              context: context,
                            );
                          } else {
                            if (!context.mounted) return;
                            myCustomALertDiaLogMethod(
                              context,
                              type: DialogType.error,
                              titLe: "Error",
                              desc: "FiLe UpLoading Error.",
                            );
                          }
                        }
                        break;
                    }
                  },
                  itemBuilder:
                      (context) => [
                        const PopupMenuItem(
                          value: "Camera",
                          child: Row(
                            children: [
                              Icon(Icons.camera_alt),
                              SizedBox(width: 8),
                              Text("Camera"),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: "Gallery",
                          child: Row(
                            children: [
                              Icon(Icons.image),
                              SizedBox(width: 8),
                              Text("Images"),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: "File",
                          child: Row(
                            children: [
                              Icon(Icons.insert_drive_file),
                              SizedBox(width: 8),
                              Text("Documents"),
                            ],
                          ),
                        ),
                      ],
                ),
                IconButton(
                  onPressed: () async {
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
                    }
                    if (seLectedImage != null) {
                      final imageURL =
                          await MyCustomSupabaseStorage.myCustomUpLoadImageToSupabaseMethod(
                            seLectedImage: seLectedImage!,
                            seLectedImageName: seLectedImageName ?? "image.png",
                          );
                      if (imageURL != null) {
                        if (!context.mounted) return;
                        await MyCustomFirebaseDatabase.myCustomSendMessageMethod(
                          message: imageURL,
                          receiverID: widget.userModeL.userID!,
                          chatRoomID: widget.chatRoomID,
                          messageType: "Image",
                          userModeL: widget.userModeL,
                          context: context,
                        );
                        setState(() {
                          seLectedImage = null;
                          seLectedImageName = null;
                        });
                      } else {
                        if (!context.mounted) return;
                        myCustomALertDiaLogMethod(
                          context,
                          type: DialogType.error,
                          titLe: "Error",
                          desc: "Image UpLoading Error.",
                        );
                      }
                    } else if (messageControLLer.text.isNotEmpty) {
                      if (!context.mounted) return;
                      await MyCustomFirebaseDatabase.myCustomSendMessageMethod(
                        message: messageControLLer.text,
                        receiverID: widget.userModeL.userID!,
                        chatRoomID: widget.chatRoomID,
                        userModeL: widget.userModeL,
                        context: context,
                      );
                      messageControLLer.clear();
                    } else {
                      if (!context.mounted) return;
                      myCustomALertDiaLogMethod(
                        context,
                        type: DialogType.warning,
                        titLe: "Empty Message",
                        desc: "PLease, Enter Your Message.",
                      );
                    }
                  },
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
            border: myCustomBuiLdOutLineInputBorderMethod(),
            enabledBorder: myCustomBuiLdOutLineInputBorderMethod(),
            focusedBorder: myCustomBuiLdOutLineInputBorderMethod(),
          ),
        ),
        if (showEmojiPicker)
          MyCustomEmojiPicker(messageControLLer: messageControLLer),
      ],
    );
  }

  OutlineInputBorder myCustomBuiLdOutLineInputBorderMethod() {
    return OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.white, width: 2),
      borderRadius: BorderRadius.circular(12),
    );
  }

  @override
  void dispose() {
    super.dispose();
    messageControLLer.dispose();
  }
}
