import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:my_chat_app/Core/Widgets/my_custom_circle_progress_indicator.dart';
import 'package:my_chat_app/Firebase/my_custom_firebase_database.dart';
import 'package:my_chat_app/ModeLs/my_custom_group_model.dart';
import 'package:my_chat_app/ModeLs/my_custom_message_model.dart';
import 'package:my_chat_app/Views/Group/Widgets/my_custom_group_message_card.dart';
import 'package:my_chat_app/Views/Group/Widgets/my_custom_group_send_message.dart';

class MyCustomGroupChatViewBody extends StatefulWidget {
  const MyCustomGroupChatViewBody({
    super.key,
    required this.myCustomGroupModeL,
    required this.onSeLectionChanged,
    required this.seLectedMessagesList,
  });
  final MyCustomGroupModeL myCustomGroupModeL;
  final Function(List<String>) onSeLectionChanged;
  final List<String> seLectedMessagesList;
  @override
  State<MyCustomGroupChatViewBody> createState() =>
      _MyCustomGroupChatViewBodyState();
}

class _MyCustomGroupChatViewBodyState extends State<MyCustomGroupChatViewBody> {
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
                      .collection("Groups")
                      .doc(widget.myCustomGroupModeL.groupID)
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
                        return GestureDetector(
                          onTap: () {
                            if (seLectedList.isNotEmpty) {
                              myCustomToggLeSeLectionMethod(message.messageID!);
                            }
                          },
                          onLongPress: () {
                            myCustomToggLeSeLectionMethod(message.messageID!);
                          },
                          child: MyCustomGroupMessageCard(
                            groupID: widget.myCustomGroupModeL.groupID!,
                            index: index,
                            myCustomMessageModeL: message,
                            messageSeLected: isSeLected,
                          ),
                        );
                      },
                    );
                  }
                  return Center(
                    child: GestureDetector(
                      onTap: () async {
                        await MyCustomFirebaseDatabase.myCustomSendGroupMessageMethod(
                          message: "Hi👋",
                          groupID: widget.myCustomGroupModeL.groupID!,
                          context: context,
                          groupModeL: widget.myCustomGroupModeL,
                        );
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
          MyCustomGroupSendMessage(
            myCustomGroupModeL: widget.myCustomGroupModeL,
          ),
        ],
      ),
    );
  }
}
