import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Core/UtiLs/my_custom_date_time.dart';
import 'package:my_chat_app/ModeLs/my_custom_chat_room_model.dart';
import 'package:my_chat_app/ModeLs/my_custom_message_model.dart';
import 'package:my_chat_app/ModeLs/my_custom_user_model.dart';
import 'package:my_chat_app/Views/Chat/UI/my_custom_chat_view.dart';

class MyCustomChatCard extends StatelessWidget {
  const MyCustomChatCard({super.key, required this.chatRoomModeL});
  final MyCustomChatRoomModeL chatRoomModeL;
  @override
  Widget build(BuildContext context) {
    List members =
        chatRoomModeL.members!
            .where(
              (element) => element != FirebaseAuth.instance.currentUser!.uid,
            )
            .toList();
    String userID =
        members.isEmpty ? FirebaseAuth.instance.currentUser!.uid : members[0];
    return StreamBuilder(
      stream:
          FirebaseFirestore.instance
              .collection("Users")
              .doc(userID)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          MyCustomUserModeL userModeL = MyCustomUserModeL.fromJson(
            snapshot.data!.data()!,
          );
          return Card(
            child: ListTile(
              onTap: () {
                myCustomNavigationMethod(
                  context,
                  MyCustomChatView(
                    chatRoomID: chatRoomModeL.chatRoomID!,
                    userModeL: userModeL,
                  ),
                );
              },
              leading:
                  userModeL.userImage == ""
                      ? const CircleAvatar(backgroundColor: Colors.teal)
                      : CircleAvatar(
                        backgroundImage: NetworkImage(userModeL.userImage!),
                      ),
              title: Text(
                userModeL.userName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: StreamBuilder(
                stream:
                    FirebaseFirestore.instance
                        .collection("ChatRoom")
                        .doc(chatRoomModeL.chatRoomID)
                        .collection("Messages")
                        .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                    return Text(
                      chatRoomModeL.lastMessage!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    );
                  } else {
                    return Text(
                      userModeL.userInfo!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    );
                  }
                },
              ),
              trailing: StreamBuilder(
                stream:
                    FirebaseFirestore.instance
                        .collection("ChatRoom")
                        .doc(chatRoomModeL.chatRoomID)
                        .collection("Messages")
                        .snapshots(),
                builder: (context, snapshot) {
                  final unReadMessagesList =
                      snapshot.data?.docs
                          .map(
                            (doc) => MyCustomMessageModeL.fromJson(doc.data()),
                          )
                          .where((eLement) => eLement.messageStatus == "")
                          .where(
                            (eLement) =>
                                eLement.senderID !=
                                FirebaseAuth.instance.currentUser!.uid,
                          ) ??
                      [];
                  return unReadMessagesList.isNotEmpty
                      ? Badge(
                        padding: const EdgeInsets.all(4),
                        backgroundColor: Colors.teal,
                        label: Text(
                          unReadMessagesList.length.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                      : Text(
                        MyCustomDateTime.myCustomDateTimeFormattedMethod(
                          time: chatRoomModeL.lastMessageTime!,
                        ).toString(),
                      );
                },
              ),
            ),
          );
        } else {
          return Container();
        }
      },
    );
  }
}
