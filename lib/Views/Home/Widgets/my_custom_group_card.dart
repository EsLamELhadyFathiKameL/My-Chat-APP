import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Functions/my_custom_navigation_method.dart';
import 'package:my_chat_app/Core/UtiLs/my_custom_date_time.dart';
import 'package:my_chat_app/ModeLs/my_custom_group_model.dart';
import 'package:my_chat_app/ModeLs/my_custom_message_model.dart';
import 'package:my_chat_app/Views/Group/UI/my_custom_group_chat_view.dart';

class MyCustomGroupCard extends StatelessWidget {
  const MyCustomGroupCard({super.key, required this.myCustomGroupModeL});
  final MyCustomGroupModeL myCustomGroupModeL;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        myCustomNavigationMethod(
          context,
          MyCustomGroupChatView(myCustomGroupModeL: myCustomGroupModeL),
        );
      },
      child: Card(
        child: ListTile(
          leading:
              myCustomGroupModeL.groupImage == ""
                  ? const CircleAvatar(
                    backgroundColor: Colors.teal,
                    child: Text("G"),
                  )
                  : CircleAvatar(
                    backgroundImage: NetworkImage(
                      myCustomGroupModeL.groupImage!,
                    ),
                  ),
          title: Text(
            myCustomGroupModeL.groupName!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: StreamBuilder(
            stream:
                FirebaseFirestore.instance
                    .collection("Groups")
                    .doc(myCustomGroupModeL.groupID)
                    .collection("Messages")
                    .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                return Text(
                  myCustomGroupModeL.lastMessage!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                );
              } else {
                return const Text(
                  "Send First Message",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                );
              }
            },
          ),
          trailing: StreamBuilder(
            stream:
                FirebaseFirestore.instance
                    .collection("Groups")
                    .doc(myCustomGroupModeL.groupID)
                    .collection("Messages")
                    .snapshots(),
            builder: (context, snapshot) {
              final unReadMessagesList =
                  snapshot.data?.docs
                      .map((doc) => MyCustomMessageModeL.fromJson(doc.data()))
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
                      time: myCustomGroupModeL.lastMessageTime!,
                    ).toString(),
                  );
            },
          ),
        ),
      ),
    );
  }
}
