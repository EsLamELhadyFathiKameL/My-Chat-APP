import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/ModeLs/my_custom_chat_room_model.dart';
import 'package:my_chat_app/Views/Home/Widgets/my_custom_chat_card.dart';

class MyCustomChatsHomeViewBody extends StatefulWidget {
  const MyCustomChatsHomeViewBody({super.key});

  @override
  State<MyCustomChatsHomeViewBody> createState() =>
      _MyCustomChatsHomeViewBodyState();
}

class _MyCustomChatsHomeViewBodyState extends State<MyCustomChatsHomeViewBody> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: StreamBuilder(
        stream:
            FirebaseFirestore.instance
                .collection("ChatRoom")
                .where(
                  "members",
                  arrayContains: FirebaseAuth.instance.currentUser!.uid,
                )
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final chatsRoomsDocs = snapshot.data!.docs;
            List<MyCustomChatRoomModeL> chatsRoomsList =
                snapshot.data!.docs
                    .map((doc) => MyCustomChatRoomModeL.fromJson(doc.data()))
                    .toList()
                  ..sort((a, b) {
                    return b.lastMessageTime!.compareTo(a.lastMessageTime!);
                  });
            if (chatsRoomsDocs.isEmpty) {
              return Center(
                child: Text(
                  "No Chats Found",
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              );
            }
            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: chatsRoomsList.length,
              itemBuilder: (context, index) {
                return MyCustomChatCard(chatRoomModeL: chatsRoomsList[index]);
              },
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            );
          } else {
            return const Center(
              child: CircularProgressIndicator(color: Colors.teal),
            );
          }
        },
      ),
    );
  }
}
