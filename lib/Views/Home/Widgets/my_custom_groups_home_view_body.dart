import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/ModeLs/my_custom_group_model.dart';
import 'package:my_chat_app/Views/Home/Widgets/my_custom_group_card.dart';

class MyCustomGroupsHomeViewBody extends StatelessWidget {
  const MyCustomGroupsHomeViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: StreamBuilder(
        stream:
            FirebaseFirestore.instance
                .collection("Groups")
                .where(
                  "groupMembers",
                  arrayContains: FirebaseAuth.instance.currentUser!.uid,
                )
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            List<MyCustomGroupModeL> groupsList =
                snapshot.data!.docs
                    .map((doc) => MyCustomGroupModeL.fromJson(doc.data()))
                    .toList()
                  ..sort(
                    (a, b) => b.lastMessageTime!.compareTo(a.lastMessageTime!),
                  );
            if (groupsList.isEmpty) {
              return Center(
                child: Text(
                  "No Groups Found",
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              );
            }
            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              itemCount: groupsList.length,
              itemBuilder:
                  (context, index) =>
                      MyCustomGroupCard(myCustomGroupModeL: groupsList[index]),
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
